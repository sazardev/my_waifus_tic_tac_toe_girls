import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/core/services/notification_messages_en.dart';
import 'package:my_waifu_playground/core/services/notification_messages_es.dart';
import 'package:my_waifu_playground/core/services/notification_messages_fr.dart';
import 'package:my_waifu_playground/core/services/notification_messages_it.dart';
import 'package:my_waifu_playground/core/services/notification_messages_zh.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

/// Programa los recordatorios de las waifus.
///
/// Ventana rodante de 7 días a las 19:00 hora local (convertida a UTC para
/// el scheduling, con [AndroidScheduleMode.inexactAllowWhileIdle] para no
/// necesitar alarma exacta): la categoría sube de tono según los días sin
/// jugar, y cada día escribe una waifu distinta en rotación. Al jugar se
/// reprograma todo y se anota una revancha a +5h de la última waifu.
class NotificationService {
  NotificationService(this._prefs);

  static const String _enabledKey = 'notifications_enabled';
  static const String _lastPlayKey = 'last_played_at';
  static const String _channelId = 'waifu_reminders';
  static const List<int> _dailyIds = [100, 101, 102, 103, 104, 105, 106];
  static const int _rematchId = 200;

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _tzReady = false;

  /// Ruta pendiente si la app se abrió tocando una notificación.
  String? _launchPayload;

  bool get enabled => _prefs.getBool(_enabledKey) ?? false;

  /// Inicializa el plugin. [onTap] recibe la ruta (payload) al tocar.
  /// Devuelve la ruta de lanzamiento si la app nació de una notificación.
  ///
  /// NUNCA debe impedir el arranque: cualquier fallo (plataforma sin
  /// settings, canal colgado, BD de zonas corruptas) se captura y el
  /// servicio queda simplemente inactivo. En `main()` además se lanza
  /// en segundo plano con timeout: la UI jamás espera a esto.
  Future<String?> init({required void Function(String route) onTap}) async {
    try {
      if (!_initialized) {
        if (!_tzReady) {
          tzdata.initializeTimeZones();
          _tzReady = true;
        }
        await _plugin
            .initialize(
              settings: InitializationSettings(
                android: const AndroidInitializationSettings(
                  '@mipmap/ic_launcher',
                ),
                iOS: const DarwinInitializationSettings(
                  requestAlertPermission: false,
                  requestBadgePermission: false,
                  requestSoundPermission: false,
                ),
                linux: LinuxInitializationSettings(
                  defaultIcon: AssetsLinuxIcon('assets/icon/app_icon.png'),
                  defaultActionName: 'Open',
                ),
              ),
              onDidReceiveNotificationResponse: (response) {
                final payload = response.payload;
                if (payload != null && payload.isNotEmpty) onTap(payload);
              },
            )
            .timeout(const Duration(seconds: 5));
        _initialized = true;
      }
      final details = await _plugin.getNotificationAppLaunchDetails().timeout(
        const Duration(seconds: 5),
      );
      final payload = details?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) _launchPayload = payload;
      return _launchPayload;
    } catch (_) {
      // Sin notificaciones esta vez; la app arranca igual.
      return null;
    }
  }

  /// Consume (una sola vez) la ruta de lanzamiento, si la hubo.
  String? consumeLaunchPayload() {
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  /// Permiso del sistema (Android 13+ / iOS). Devuelve si quedó concedido.
  Future<bool> requestPermission() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      if (granted != null) return granted;
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final iosGranted = await ios?.requestPermissions(
        alert: true,
        badge: false,
        sound: false,
      );
      return iosGranted ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Si el sistema tiene las notificaciones activadas para la app.
  Future<bool> areEnabledBySystem() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.areNotificationsEnabled() ?? enabled;
    } catch (_) {
      return enabled;
    }
  }

  /// Activa/desactiva y (re)programa. [localeCode] selecciona los textos.
  Future<void> setEnabled(bool value, {required String localeCode}) async {
    await _prefs.setBool(_enabledKey, value);
    if (!value) {
      await cancelAll();
    } else {
      await scheduleAll(localeCode: localeCode);
    }
  }

  Future<void> cancelAll() async {
    for (final id in [..._dailyIds, _rematchId]) {
      await _plugin.cancel(id: id);
    }
  }

  /// Registra una sesión jugada: actualiza la ausencia, reprograma la
  /// ventana diaria y anota la revancha con esa waifu a +5h.
  Future<void> recordPlay({
    required int waifuId,
    required String localeCode,
  }) async {
    try {
      await _prefs.setString(_lastPlayKey, DateTime.now().toIso8601String());
      if (!enabled) return;
      await scheduleAll(localeCode: localeCode);
      await _scheduleRematch(waifuId, localeCode);
    } catch (_) {
      // Las notificaciones nunca deben tumbar el juego.
    }
  }

  DateTime? get _lastPlay {
    final raw = _prefs.getString(_lastPlayKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Map<NotifCategory, List<String>> _linesFor(int waifuId, String localeCode) {
    final byLocale = switch (localeCode) {
      'es' => notificationLinesEs,
      'fr' => notificationLinesFr,
      'it' => notificationLinesIt,
      'zh' => notificationLinesZh,
      _ => notificationLinesEn,
    };
    return byLocale[waifuId] ?? notificationLinesEn[waifuId]!;
  }

  String _pickLine(
    int waifuId,
    NotifCategory category,
    String localeCode,
    int seed,
  ) {
    final lines = _linesFor(waifuId, localeCode)[category];
    if (lines == null || lines.isEmpty) {
      return _linesFor(waifuId, 'en')[category]!.first;
    }
    final waifu = getWaifuById(waifuId);
    return lines[seed % lines.length].replaceAll('{name}', waifu.name);
  }

  NotificationDetails _details(String localeCode) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelNameFor(localeCode),
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  String _channelNameFor(String localeCode) {
    return switch (localeCode) {
      'es' => 'Recordatorios de juego',
      'fr' => 'Rappels de jeu',
      'it' => 'Promemoria di gioco',
      'zh' => '游戏提醒',
      _ => 'Play reminders',
    };
  }

  /// Próximas 7 a las 19:00 locales, una waifu por día en rotación.
  Future<void> scheduleAll({required String localeCode}) async {
    if (!enabled || !_initialized) return;
    try {
      await _scheduleAllInner(localeCode);
    } catch (_) {
      // Sin scheduling esta vez; se reintenta al jugar/abrir.
    }
  }

  Future<void> _scheduleAllInner(String localeCode) async {
    final now = DateTime.now();
    final lastPlay = _lastPlay;

    var day = DateTime(now.year, now.month, now.day, 19);
    if (!day.isAfter(now)) day = day.add(const Duration(days: 1));

    for (var i = 0; i < _dailyIds.length; i++) {
      final target = day.add(Duration(days: i));
      final waifuId = target.difference(DateTime(2024)).inDays % 5;
      final daysAbsent = lastPlay == null
          ? 0
          : target.difference(lastPlay).inDays;
      final category = daysAbsent >= 3
          ? NotifCategory.absentLong
          : daysAbsent >= 1
          ? NotifCategory.absentShort
          : NotifCategory.daily;
      final waifu = getWaifuById(waifuId);
      final seed = target.difference(DateTime(2024)).inDays;
      await _plugin.zonedSchedule(
        id: _dailyIds[i],
        title: '${waifu.emoji} ${waifu.name}',
        body: _pickLine(waifuId, category, localeCode, seed),
        scheduledDate: tz.TZDateTime.from(target.toUtc(), tz.UTC),
        notificationDetails: _details(localeCode),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: '/waifu/$waifuId',
      );
    }
  }

  Future<void> _scheduleRematch(int waifuId, String localeCode) async {
    if (!enabled || !_initialized) return;
    final at = DateTime.now().add(const Duration(hours: 5));
    final waifu = getWaifuById(waifuId);
    await _plugin.zonedSchedule(
      id: _rematchId,
      title: '${waifu.emoji} ${waifu.name}',
      body: _pickLine(
        waifuId,
        NotifCategory.rematch,
        localeCode,
        at.day * 7 + at.hour,
      ),
      scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
      notificationDetails: _details(localeCode),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '/waifu/$waifuId',
    );
  }
}

/// Servicio global de notificaciones.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(ref.read(sharedPrefsProvider));
});
