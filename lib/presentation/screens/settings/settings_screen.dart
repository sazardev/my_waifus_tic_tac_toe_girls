import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/services/haptics.dart';
import 'package:my_waifu_playground/core/services/notification_service.dart';
import 'package:my_waifu_playground/core/services/sound_service.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';

/// Ajustes: idioma, música de fondo, efectos de sonido y vibración.
/// Música y SFX reutilizan los toggles persistidos de sus servicios;
/// la vibración usa el gate global [AppHaptics].
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _music = true;
  bool _sfx = true;
  bool _vibration = true;
  bool _notifications = false;

  @override
  void initState() {
    super.initState();
    _music = ref.read(musicProvider).enabled;
    _sfx = ref.read(soundProvider).enabled;
    _vibration = AppHaptics.enabled;
    _notifications = ref.read(notificationServiceProvider).enabled;
    // Si el sistema revocó el permiso, el toggle debe reflejarlo.
    _syncNotificationState();
  }

  Future<void> _syncNotificationState() async {
    final svc = ref.read(notificationServiceProvider);
    if (!svc.enabled) return;
    final systemOn = await svc.areEnabledBySystem();
    if (!mounted || systemOn) return;
    await svc.setEnabled(
      false,
      localeCode: ref.read(localeProvider).languageCode,
    );
    if (mounted) setState(() => _notifications = false);
  }

  Future<void> _setNotifications(bool value) async {
    final svc = ref.read(notificationServiceProvider);
    final localeCode = ref.read(localeProvider).languageCode;
    if (value) {
      final granted = await svc.requestPermission();
      if (!mounted) return;
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notifDeniedBody),
          ),
        );
        return;
      }
      setState(() => _notifications = true);
      await svc.setEnabled(true, localeCode: localeCode);
    } else {
      setState(() => _notifications = false);
      await svc.setEnabled(false, localeCode: localeCode);
    }
  }

  Future<void> _setVibration(bool value) async {
    setState(() => _vibration = value);
    AppHaptics.enabled = value;
    await ref.read(sharedPrefsProvider).setBool('haptics_enabled', value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: l10n.settingsTitle,
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/menu'),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                    vertical: 12,
                  ),
                  children: [
                    // Idioma (navega a la pantalla de selección)
                    CleanCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      onTap: () => context.push('/language'),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.language_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.languageTitle,
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textOnDark,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            languageNames[locale.languageCode] ??
                                locale.languageCode,
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textLight,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ToggleCard(
                      icon: Icons.music_note_rounded,
                      label: l10n.settingsMusic,
                      value: _music,
                      onChanged: (v) {
                        setState(() => _music = v);
                        ref.read(musicProvider).setEnabled(v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _ToggleCard(
                      icon: Icons.volume_up_rounded,
                      label: l10n.settingsSoundEffects,
                      value: _sfx,
                      onChanged: (v) {
                        setState(() => _sfx = v);
                        ref.read(soundProvider).setEnabled(v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _ToggleCard(
                      icon: Icons.vibration_rounded,
                      label: l10n.settingsVibration,
                      value: _vibration,
                      onChanged: _setVibration,
                    ),
                    const SizedBox(height: 12),
                    _ToggleCard(
                      icon: Icons.notifications_rounded,
                      label: l10n.settingsNotifications,
                      value: _notifications,
                      onChanged: _setNotifications,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textOnDark,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
