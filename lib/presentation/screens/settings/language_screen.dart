import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';
import 'package:my_waifu_playground/presentation/widgets/app_surface.dart';

/// Selector de idioma: lista de idiomas disponibles con marca en el actual.
/// Al elegir, se persiste y la app entera cambia de idioma al momento.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(localeProvider);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: l10n.languageTitle,
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/menu'),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 20),
                child: Text(
                  l10n.languageSubtitle,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.page,
                  ),
                  itemCount: supportedLocales.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final locale = supportedLocales[i];
                    final selected =
                        locale.languageCode == current.languageCode;
                    return CleanCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      color: selected
                          ? AppColors.primary.withValues(alpha: 0.16)
                          : AppColors.surface,
                      onTap: () async {
                        await ref
                            .read(localeProvider.notifier)
                            .setLocale(locale);
                        if (context.mounted && context.canPop()) {
                          context.pop();
                        }
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.language_rounded,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textLight,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              languageNames[locale.languageCode] ??
                                  locale.languageCode,
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textOnDark,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
