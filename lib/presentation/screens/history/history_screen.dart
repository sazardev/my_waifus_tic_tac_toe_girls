import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/game_session_data.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/storage_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';

// Provider for game history sessions
final gameHistoryProvider = FutureProvider<List<GameSessionData>>((ref) async {
  final storage = ref.watch(storageProvider);
  return storage.getGameSessions();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                      onPressed: () => context.go('/menu'),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppColors.textOnDark,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '📖  History',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 24,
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
                      'Error: $e',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  data: (sessions) => sessions.isEmpty
                      ? _EmptyHistory()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: sessions.length,
                          itemBuilder: (context, i) {
                            final session = sessions[i];
                            return _HistoryCard(session: session)
                                .animate()
                                .fadeIn(
                                  delay: Duration(milliseconds: i * 50),
                                  duration: const Duration(milliseconds: 350),
                                )
                                .slideX(begin: 0.08, end: 0);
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
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📖', style: TextStyle(fontSize: 64))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: 0,
                end: -8,
                duration: const Duration(seconds: 2),
                curve: Curves.easeInOut,
              ),
          const SizedBox(height: 20),
          Text(
            'No games yet',
            style: GoogleFonts.pacifico(
              color: AppColors.textLight,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Play to see your history here!',
            style: GoogleFonts.nunito(color: AppColors.textLight, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  final GameSessionData session;

  const _HistoryCard({required this.session});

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

    final resultLabel = session.playerWon
        ? 'Win'
        : session.draw
        ? 'Draw'
        : 'Loss';
    final resultColor = session.playerWon
        ? const Color(0xFFFFD700)
        : session.draw
        ? AppColors.secondary
        : Colors.redAccent;

    final dateStr = _formatDate(session.timestamp);

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: waifu.primaryColor.withAlpha(10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: waifu.primaryColor.withAlpha(40)),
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
                  if (secondWaifu != null) ...[
                    const SizedBox(width: -10),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: secondWaifu.primaryColor.withAlpha(30),
                        border: Border.all(
                          color: const Color(0xFF1A0A15),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          secondWaifu.emoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 12),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              waifu.name,
                              style: GoogleFonts.nunito(
                                color: waifu.primaryColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (secondWaifu != null) ...[
                              Text(
                                ' & ',
                                style: GoogleFonts.nunito(
                                  color: AppColors.textLight,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                secondWaifu.name,
                                style: GoogleFonts.nunito(
                                  color: secondWaifu.primaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '${session.gridSize}×${session.gridSize}  •  ${session.difficulty}  •  $dateStr',
                          style: GoogleFonts.nunito(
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
                        style: GoogleFonts.nunito(
                          color: resultColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '🪙 +${session.coinsEarned}',
                        style: GoogleFonts.nunito(
                          color: AppColors.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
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
                    Divider(color: Colors.white.withAlpha(15)),
                    const SizedBox(height: 6),
                    Text(
                      'Game dialogues:',
                      style: GoogleFonts.nunito(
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
                                style: GoogleFonts.nunito(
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
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes} min ago';
      }
      return '${diff.inHours} h ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
