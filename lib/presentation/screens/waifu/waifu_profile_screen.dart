import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifu_playground/core/constants/app_colors.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/domain/entities/waifu_model.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';
import 'package:my_waifu_playground/presentation/providers/store_provider.dart';
import 'package:my_waifu_playground/presentation/providers/waifu_chat_provider.dart';
import 'package:my_waifu_playground/presentation/widgets/waifu_portrait.dart';

// ─── Static biography data ───────────────────────────────────────────────────

class _PersonalDetail {
  final String label;
  final String value;
  final IconData icon;
  const _PersonalDetail(this.label, this.value, this.icon);
}

class _BioData {
  final String story;
  final List<_PersonalDetail> details;
  const _BioData({required this.story, required this.details});
}

const Map<int, _BioData> _waifuBios = {
  0: _BioData(
    story:
        'Sakura grew up surrounded by cherry blossom trees, and her love for art '
        'blossomed just as naturally. She fills sketchbooks with botanical illustrations '
        'and pressed flowers from every season. On the surface she seems like a gentle, '
        'dreamy girl — but sit across from her at a game board and you\'ll discover a '
        'quietly competitive strategist who has been studying patterns in petals for years. '
        'She keeps a heart-shaped eraser on her desk as a lucky charm, and she will absolutely '
        'deny that it has ever worked.',
    details: [
      _PersonalDetail('Birthday', 'April 1st 🌸', Icons.cake_outlined),
      _PersonalDetail('Star Sign', 'Aries ♈', Icons.auto_awesome_outlined),
      _PersonalDetail(
        'Hobbies',
        'Drawing, pressing flowers, stargazing',
        Icons.brush_outlined,
      ),
      _PersonalDetail(
        'Fave Food',
        'Sakura mochi 🍡',
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        'Fave Game',
        'Tic-Tac-Toe (obviously)',
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        'Secret',
        'Her lucky charm is a heart-shaped eraser. She denies it.',
        Icons.favorite_outline,
      ),
    ],
  ),
  1: _BioData(
    story:
        'Yuki was raised on winters so long that she learned to find beauty in stillness. '
        'She memorised every constellation before she was twelve — not from a textbook, but '
        'from novels where characters looked up at the same stars. She presents herself as '
        'cold and logical, but her journal is not "just notes", whatever she tells you. '
        'Somewhere beneath the ice is someone who very much cares about winning — '
        'and even more about playing a perfect game.',
    details: [
      _PersonalDetail('Birthday', 'December 21st ❄️', Icons.cake_outlined),
      _PersonalDetail(
        'Star Sign',
        'Sagittarius ♐',
        Icons.auto_awesome_outlined,
      ),
      _PersonalDetail(
        'Hobbies',
        'Stargazing, reading, strategy puzzles',
        Icons.book_outlined,
      ),
      _PersonalDetail(
        'Fave Food',
        'Matcha everything 🍵',
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        'Fave Game',
        'Chess (she lets you think Tic-Tac-Toe)',
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        'Secret',
        'Her journal is NOT just notes. Do not ask.',
        Icons.lock_outline,
      ),
    ],
  ),
  2: _BioData(
    story:
        'Hana runs a flower shop by day and an anonymous beauty blog by night — '
        'ten thousand followers who have no idea she exists in real life. She learned '
        'flirting as a form of communication so early that she no longer distinguishes it '
        'from regular conversation. She also quietly completed a game-theory course online, '
        'citing "curiosity". Her strawberry tart recipe has never been shared with anyone. '
        'She is waiting for the right moment.',
    details: [
      _PersonalDetail('Birthday', 'June 15th 🌺', Icons.cake_outlined),
      _PersonalDetail('Star Sign', 'Gemini ♊', Icons.auto_awesome_outlined),
      _PersonalDetail(
        'Hobbies',
        'Cooking, beauty, dancing, game theory',
        Icons.local_florist_outlined,
      ),
      _PersonalDetail(
        'Fave Food',
        'Strawberry tart 🍓',
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        'Fave Game',
        'Any game she can win while smiling',
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        'Secret',
        '10 000 anonymous blog followers. She is very calm about it.',
        Icons.favorite_outline,
      ),
    ],
  ),
  3: _BioData(
    story:
        'Miku operates at a frequency most people cannot sustain. She adopted a rabbit '
        'named Daifuku, hikes trails before sunrise, and has an opinion about every piece '
        'of music ever written. She is the kind of person who cries at nature documentaries — '
        'every single time, without exception, including episodes she has already seen twice. '
        'She does not consider this a weakness. She has excellent taste.',
    details: [
      _PersonalDetail('Birthday', 'March 9th 🌿', Icons.cake_outlined),
      _PersonalDetail('Star Sign', 'Pisces ♓', Icons.auto_awesome_outlined),
      _PersonalDetail(
        'Hobbies',
        'Hiking, music, caring for animals',
        Icons.music_note_outlined,
      ),
      _PersonalDetail(
        'Fave Food',
        'All sweets, no exceptions 🍬',
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        'Fave Game',
        'Anything with friends and energy',
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        'Secret',
        'She cries at nature documentaries. Every time. Still.',
        Icons.water_drop_outlined,
      ),
    ],
  ),
  4: _BioData(
    story:
        'Rei has studied astronomy, philosophy, three dead languages, and the complete works '
        'of seventeen poets. She lives alone — except for a black cat she insists is nameless. '
        'It is not nameless. She named it on the first night. She simply decided that revealing '
        'the name would destroy the mystique, and she has been maintaining that boundary for '
        'two years. She is an excellent Tic-Tac-Toe player because she plays the board the same '
        'way she reads the universe: quietly, completely, a move ahead.',
    details: [
      _PersonalDetail('Birthday', 'October 31st 🌙', Icons.cake_outlined),
      _PersonalDetail('Star Sign', 'Scorpio ♏', Icons.auto_awesome_outlined),
      _PersonalDetail(
        'Hobbies',
        'Astronomy, philosophy, enjoying silence',
        Icons.nightlight_outlined,
      ),
      _PersonalDetail(
        'Fave Food',
        'Dark chocolate & black tea 🍫',
        Icons.restaurant_outlined,
      ),
      _PersonalDetail(
        'Fave Game',
        'The one she has already solved in her head',
        Icons.grid_on_outlined,
      ),
      _PersonalDetail(
        'Secret',
        'She HAS named the cat. She told no one. The cat knows.',
        Icons.pets_outlined,
      ),
    ],
  ),
};

// ─── Personality helpers ──────────────────────────────────────────────────────

String _personalityLabel(WaifuPersonality p) => switch (p) {
  WaifuPersonality.shy => 'Shy & Sweet',
  WaifuPersonality.tsundere => 'Tsundere',
  WaifuPersonality.flirty => 'Flirty',
  WaifuPersonality.cheerful => 'Cheerful',
  WaifuPersonality.mysterious => 'Mysterious',
};

IconData _personalityIcon(WaifuPersonality p) => switch (p) {
  WaifuPersonality.shy => Icons.favorite_border,
  WaifuPersonality.tsundere => Icons.bolt,
  WaifuPersonality.flirty => Icons.local_fire_department_outlined,
  WaifuPersonality.cheerful => Icons.star_outline,
  WaifuPersonality.mysterious => Icons.auto_fix_high_outlined,
};

// ─── Screen ───────────────────────────────────────────────────────────────────

class WaifuProfileScreen extends ConsumerWidget {
  final int waifuId;
  const WaifuProfileScreen({super.key, required this.waifuId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waifu = getWaifuById(waifuId);
    final progressAsync = ref.watch(progressProvider);
    final storeAsync = ref.watch(storeProvider);
    final galleryAsync = ref.watch(galleryItemsProvider);
    final chatAsync = ref.watch(waifuChatProvider(waifuId));

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, waifu),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                _buildAboutCard(waifu),
                const SizedBox(height: 12),
                _buildStoryCard(waifu),
                const SizedBox(height: 12),
                _buildDetailsCard(waifu),
                const SizedBox(height: 12),
                progressAsync.when(
                  data: (progress) =>
                      _buildStatsCard(waifu, progress.waifuProgress[waifuId]),
                  loading: () => _buildStatsCardLoading(waifu),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                galleryAsync.when(
                  data: (items) {
                    final waifuItems = items
                        .where((i) => i.waifuId == waifuId)
                        .toList();
                    final ownedKeys = storeAsync.value?.ownedItemKeys ?? [];
                    final owned = waifuItems
                        .where((i) => ownedKeys.contains(i.purchaseKey))
                        .toList();
                    return _buildGalleryCard(context, waifu, waifuItems, owned);
                  },
                  loading: () => _buildGalleryCardLoading(waifu),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                chatAsync.when(
                  data: (chatState) =>
                      _buildChatCard(context, waifu, chatState),
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context, WaifuModel waifu) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.bgDark,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // gradient background
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    waifu.primaryColor,
                    waifu.accentColor,
                    AppColors.bgDark,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
            // content
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  WaifuPortrait(waifu: waifu, size: 110, glowing: true),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(waifu.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        waifu.name,
                        style: GoogleFonts.pacifico(
                          color: Colors.white,
                          fontSize: 28,
                          shadows: [
                            Shadow(
                              color: waifu.primaryColor.withAlpha(200),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _PersonalityBadge(waifu: waifu),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── About card ───────────────────────────────────────────────────────────

  Widget _buildAboutCard(WaifuModel waifu) => _Card(
    waifu: waifu,
    title: 'About',
    icon: Icons.info_outline_rounded,
    child: Text(
      waifu.description,
      style: GoogleFonts.nunito(
        color: AppColors.textOnDark.withAlpha(200),
        fontSize: 14,
        fontStyle: FontStyle.italic,
        height: 1.55,
      ),
    ),
  );

  // ─── Story card ───────────────────────────────────────────────────────────

  Widget _buildStoryCard(WaifuModel waifu) {
    final bio = _waifuBios[waifu.id];
    if (bio == null) return const SizedBox.shrink();
    return _Card(
      waifu: waifu,
      title: 'Her Story',
      icon: Icons.menu_book_rounded,
      child: Text(
        bio.story,
        style: GoogleFonts.nunito(
          color: AppColors.textOnDark.withAlpha(220),
          fontSize: 14,
          height: 1.7,
        ),
      ),
    );
  }

  // ─── Personal details card ────────────────────────────────────────────────

  Widget _buildDetailsCard(WaifuModel waifu) {
    final bio = _waifuBios[waifu.id];
    if (bio == null) return const SizedBox.shrink();
    return _Card(
      waifu: waifu,
      title: 'Personal Details',
      icon: Icons.badge_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: bio.details
            .map((d) => _DetailChip(waifu: waifu, detail: d))
            .toList(),
      ),
    );
  }

  // ─── Stats card ───────────────────────────────────────────────────────────

  Widget _buildStatsCard(WaifuModel waifu, dynamic waifuProg) {
    final wins = (waifuProg?.wins ?? 0) as int;
    final losses = (waifuProg?.losses ?? 0) as int;
    final draws = (waifuProg?.draws ?? 0) as int;
    final total = wins + losses + draws;
    final level = wins ~/ 5 + 1;
    final winRate = total == 0 ? 0.0 : (wins / total * 100);

    return _Card(
      waifu: waifu,
      title: 'Bond & Stats',
      icon: Icons.bar_chart_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bond level
          Row(
            children: [
              Icon(Icons.favorite_rounded, color: waifu.primaryColor, size: 18),
              const SizedBox(width: 6),
              Text(
                'Bond Level $level',
                style: GoogleFonts.nunito(
                  color: waifu.primaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (wins % 5) / 5,
                    backgroundColor: AppColors.bgMedium,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      waifu.primaryColor,
                    ),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${wins % 5}/5 wins',
                style: GoogleFonts.nunito(
                  color: AppColors.textLight,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stat grid
          Row(
            children: [
              _StatChip(
                label: 'Wins',
                value: '$wins',
                color: const Color(0xFF4CAF50),
                icon: Icons.emoji_events_rounded,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: 'Losses',
                value: '$losses',
                color: const Color(0xFFEF5350),
                icon: Icons.close_rounded,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: 'Draws',
                value: '$draws',
                color: const Color(0xFFFFB300),
                icon: Icons.handshake_outlined,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatChip(
                label: 'Win Rate',
                value: '${winRate.toStringAsFixed(1)}%',
                color: waifu.accentColor,
                icon: Icons.percent_rounded,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: 'Total Games',
                value: '$total',
                color: waifu.secondaryColor,
                icon: Icons.sports_esports_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCardLoading(WaifuModel waifu) => _Card(
    waifu: waifu,
    title: 'Bond & Stats',
    icon: Icons.bar_chart_rounded,
    child: const Center(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );

  // ─── Gallery card ─────────────────────────────────────────────────────────

  Widget _buildGalleryCard(
    BuildContext context,
    WaifuModel waifu,
    List<GalleryItem> allItems,
    List<GalleryItem> owned,
  ) {
    return _Card(
      waifu: waifu,
      title: 'Gallery',
      icon: Icons.photo_library_outlined,
      trailing: Text(
        '${owned.length} / ${allItems.length}',
        style: GoogleFonts.nunito(
          color: AppColors.textLight,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: owned.isEmpty
          ? _GalleryEmptyState(waifu: waifu, context: context)
          : GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: owned.length,
              itemBuilder: (ctx, i) =>
                  _GalleryThumbnail(item: owned[i], waifu: waifu),
            ),
    );
  }

  Widget _buildGalleryCardLoading(WaifuModel waifu) => _Card(
    waifu: waifu,
    title: 'Gallery',
    icon: Icons.photo_library_outlined,
    child: const Center(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );

  // ─── Chat card ────────────────────────────────────────────────────────────

  Widget _buildChatCard(
    BuildContext context,
    WaifuModel waifu,
    WaifuChatState chatState,
  ) {
    final hasHistory = chatState.messages.isNotEmpty;
    final lastMsg = hasHistory ? chatState.messages.last : null;

    return GestureDetector(
      onTap: () => context.push('/waifu/$waifuId/chat'),
      child: _Card(
        waifu: waifu,
        title: 'Chat with ${waifu.name}',
        icon: Icons.chat_bubble_outline_rounded,
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: waifu.primaryColor,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!hasHistory)
              ..._buildChatCardEmpty(waifu, chatState)
            else
              ..._buildChatCardPreview(waifu, lastMsg!, chatState),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: waifu.primaryColor.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: waifu.primaryColor.withAlpha(60)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_rounded, color: waifu.primaryColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    hasHistory ? 'Continue Chat' : 'Start Chatting',
                    style: GoogleFonts.nunito(
                      color: waifu.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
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

  List<Widget> _buildChatCardEmpty(WaifuModel waifu, WaifuChatState chatState) {
    return [
      Row(
        children: [
          Text(waifu.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Start a conversation with ${waifu.name}!',
              style: GoogleFonts.nunito(
                color: AppColors.textOnDark.withAlpha(200),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          if (!chatState.isModelInstalled)
            Icon(
              Icons.download_outlined,
              color: AppColors.textLight.withAlpha(140),
              size: 12,
            ),
          if (!chatState.isModelInstalled) const SizedBox(width: 4),
          Expanded(
            child: Text(
              chatState.isModelInstalled
                  ? 'Powered by on-device AI · Qwen3 0.6B'
                  : 'Powered by on-device AI · ~614 MB one-time download',
              style: GoogleFonts.nunito(
                color: AppColors.textLight.withAlpha(120),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildChatCardPreview(
    WaifuModel waifu,
    WaifuChatMessage lastMsg,
    WaifuChatState chatState,
  ) {
    final preview = lastMsg.text.length > 90
        ? '${lastMsg.text.substring(0, 90)}…'
        : lastMsg.text;
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            lastMsg.isUser
                ? Icons.person_outline_rounded
                : Icons.chat_bubble_outline_rounded,
            color: lastMsg.isUser
                ? AppColors.primary.withAlpha(180)
                : waifu.primaryColor.withAlpha(180),
            size: 16,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              preview,
              style: GoogleFonts.nunito(
                color: AppColors.textOnDark.withAlpha(180),
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(
        '${chatState.messages.length} message${chatState.messages.length == 1 ? '' : 's'} · tap to continue',
        style: GoogleFonts.nunito(
          color: AppColors.textLight.withAlpha(100),
          fontSize: 11,
        ),
      ),
    ];
  }
}

// ─── Reusable sub-widgets ─────────────────────────────────────────────────────

class _PersonalityBadge extends StatelessWidget {
  final WaifuModel waifu;
  const _PersonalityBadge({required this.waifu});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(100),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(60), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _personalityIcon(waifu.personality),
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 5),
          Text(
            _personalityLabel(waifu.personality),
            style: GoogleFonts.nunito(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final WaifuModel waifu;
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  const _Card({
    required this.waifu,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xCC1A0A15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: waifu.primaryColor.withAlpha(80), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Icon(icon, color: waifu.primaryColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (trailing != null) ...[const Spacer(), trailing!],
              ],
            ),
          ),
          Divider(
            color: waifu.primaryColor.withAlpha(50),
            height: 16,
            indent: 16,
            endIndent: 16,
          ),
          // body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final WaifuModel waifu;
  final _PersonalDetail detail;

  const _DetailChip({required this.waifu, required this.detail});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: waifu.primaryColor.withAlpha(20),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: waifu.primaryColor.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(detail.icon, color: waifu.primaryColor, size: 13),
              const SizedBox(width: 4),
              Text(
                detail.label,
                style: GoogleFonts.nunito(
                  color: waifu.primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            detail.value,
            style: GoogleFonts.nunito(
              color: AppColors.textOnDark.withAlpha(220),
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(80)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: Colors.white60,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryEmptyState extends StatelessWidget {
  final WaifuModel waifu;
  final BuildContext context;

  const _GalleryEmptyState({required this.waifu, required this.context});

  @override
  Widget build(BuildContext ctx) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Icon(
          Icons.lock_outline_rounded,
          color: waifu.primaryColor.withAlpha(140),
          size: 36,
        ),
        const SizedBox(height: 8),
        Text(
          'No gallery images unlocked yet!',
          style: GoogleFonts.nunito(
            color: AppColors.textLight,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Win games and visit the Store to collect ${waifu.name}\'s images.',
          style: GoogleFonts.nunito(
            color: AppColors.textLight.withAlpha(160),
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          style: TextButton.styleFrom(
            backgroundColor: waifu.primaryColor.withAlpha(30),
            foregroundColor: waifu.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          icon: const Icon(Icons.store_outlined, size: 18),
          label: Text(
            'Visit the Store',
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          onPressed: () => context.push('/store'),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _GalleryThumbnail extends StatelessWidget {
  final GalleryItem item;
  final WaifuModel waifu;

  const _GalleryThumbnail({required this.item, required this.waifu});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFullScreen(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: waifu.primaryColor.withAlpha(60)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Image.asset(
            item.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: waifu.primaryColor.withAlpha(40),
              child: Center(
                child: Text(waifu.emoji, style: const TextStyle(fontSize: 36)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFullScreen(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              item.assetPath,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Container(
                color: waifu.primaryColor.withAlpha(60),
                height: 300,
                child: Center(
                  child: Text(
                    waifu.emoji,
                    style: const TextStyle(fontSize: 64),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
