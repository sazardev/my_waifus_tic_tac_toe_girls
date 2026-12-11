import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/game_session_data.dart';
import 'package:my_waifu_playground/l10n/app_localizations.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/animated_background.dart';

// Provider for game history sessions
final gameHistoryProvider = FutureProvider<List<GameSessionData>>((ref) async {
  final storage = ref.watch(storageProvider);
  return storage.getGameSessions();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(gameHistoryProvider);

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.history,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOnDark,
                          fontSize: 19,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // History list
              Expanded(
                child: historyAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      l10n.errorWith(e.toString()),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  data: (sessions) => sessions.isEmpty
                      ? _EmptyHistory(l10n: l10n)
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: sessions.length,
                          itemBuilder: (context, i) {
                            final session = sessions[i];
                            return _HistoryCard(session: session, l10n: l10n);
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  final AppLocalizations l10n;

  const _EmptyHistory({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              color: AppColors.textLight,
              size: 32,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.noGamesYet,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: AppColors.textOnDark,
              fontSize: 17,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.playToSeeHistory,
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textLight,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  final GameSessionData session;
  final AppLocalizations l10n;

  const _HistoryCard({required this.session, required this.l10n});

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final waifu = getWaifuById(session.waifuId);
    final secondWaifu = session.secondWaifuId != null
        ? getWaifuById(session.secondWaifuId!)
        : null;

    final l10n = widget.l10n;
    final resultLabel = session.playerWon
        ? l10n.history_win
        : session.draw
        ? l10n.drawResult
        : l10n.history_loss;
    final resultColor = session.playerWon
        ? AppColors.gold
        : session.draw
        ? AppColors.secondary
        : AppColors.danger;

    final dateStr = _formatDate(l10n, session.timestamp);

    return Semantics(
      button: true,
      expanded: _expanded,
      child: GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    // Waifu emoji
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: waifu.primaryColor.withAlpha(30),
                      ),
                      child: Center(
                        child: Text(
                          waifu.emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    if (secondWaifu != null)
                      Transform.translate(
                        // Solape visual de −10 sin ancho negativo (rompía
                        // las constraints en debug y a 1.3×).
                        offset: const Offset(-10, 0),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: secondWaifu.primaryColor.withAlpha(30),
                          ),
                          child: Center(
                            child: Text(
                              secondWaifu.emoji,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 12),
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  waifu.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: waifu.primaryColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (secondWaifu != null) ...[
                                Text(
                                  ' & ',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.textLight,
                                    fontSize: 13,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    secondWaifu.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: secondWaifu.primaryColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            '${session.gridSize}×${session.gridSize}  •  ${session.difficulty}  •  $dateStr',
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.textLight,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Result + coins
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          resultLabel,
                          style: GoogleFonts.plusJakartaSans(
                            color: resultColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.monetization_on_rounded,
                              color: AppColors.gold,
                              size: 13,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '+${session.coinsEarned}',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.gold,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.white38,
                      size: 20,
                    ),
                  ],
                ),
              ),
              // Expanded dialogue log
              if (_expanded && session.dialogueLog.isNotEmpty)
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),
                      Text(
                        l10n.gameDialogues,
                        style: GoogleFonts.plusJakartaSans(
                          color: AppColors.textLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...session.dialogueLog.map(
                        (line) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${waifu.emoji}  ',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Expanded(
                                child: Text(
                                  '"$line"',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AppColors.textOnDark.withAlpha(200),
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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

  String _formatDate(AppLocalizations l10n, DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return l10n.history_minutesAgo(diff.inMinutes);
      }
      return l10n.history_hoursAgo(diff.inHours);
    }
    if (diff.inDays == 1) return l10n.history_yesterday;
    if (diff.inDays < 7) return l10n.history_daysAgo(diff.inDays);
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
