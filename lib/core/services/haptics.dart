import 'package:flutter/services.dart';

/// Gate global de vibración/háptica.
///
/// Los juegos llaman a [AppHaptics] en vez de [HapticFeedback] directamente:
/// si el usuario desactiva la vibración en Ajustes, todas las respuestas
/// táctiles se apagan sin tocar cada pantalla. El valor se carga en
/// `main()` desde SharedPreferences (`haptics_enabled`, por defecto true)
/// y lo actualiza la pantalla de ajustes.
class AppHaptics {
  AppHaptics._();

  static bool enabled = true;

  static Future<void> light() =>
      enabled ? HapticFeedback.lightImpact() : Future.value();

  static Future<void> medium() =>
      enabled ? HapticFeedback.mediumImpact() : Future.value();

  static Future<void> heavy() =>
      enabled ? HapticFeedback.heavyImpact() : Future.value();

  static Future<void> selection() =>
      enabled ? HapticFeedback.selectionClick() : Future.value();
}
