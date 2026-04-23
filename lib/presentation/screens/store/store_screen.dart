import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/app_colors.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/store_items.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/waifus.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/store_item_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/store_provider.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/animated_background.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/coin_display.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/widgets/waifu_portrait.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  int _selectedWaifuFilter = -1; // -1 = all

  @override
  Widget build(BuildContext context) {
    final progressAsync = ref.watch(progressProvider);
    final storeAsync = ref.watch(storeProvider);
    final coins = progressAsync.value?.coins ?? 0;

    final filtered = _selectedWaifuFilter == -1
        ? allStoreItems
        : getStoreItemsForWaifu(_selectedWaifuFilter);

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
                        '🛝  Store',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pacifico(
                          color: AppColors.primary,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    CoinDisplay(coins: coins),
                  ],
                ),
              ),

              // Waifu filter tabs
              SizedBox(
                height: 72,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _FilterChip(
                      label: 'All',
                      emoji: '🌸',
                      selected: _selectedWaifuFilter == -1,
                      color: AppColors.primary,
                      onTap: () => setState(() => _selectedWaifuFilter = -1),
                    ),
                    ...allWaifus.map(
                      (w) => _FilterChip(
                        label: w.name,
                        emoji: w.emoji,
                        selected: _selectedWaifuFilter == w.id,
                        color: w.primaryColor,
                        onTap: () =>
                            setState(() => _selectedWaifuFilter = w.id),
                      ),
                    ),
                  ],
                ),
              ),

              // Store grid
              Expanded(
                child: storeAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text(
                      'Error: $e',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  data: (storeState) => GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final item = filtered[i];
                      final owned = storeState.owns(item.key);
                      final waifuWins =
                          progressAsync
                              .value
                              ?.waifuProgress[item.waifuId]
                              ?.wins ??
                          0;
                      final meetsWins =
                          item.requiredWins == null ||
                          waifuWins >= (item.requiredWins ?? 0);
                      final canAfford = coins >= item.coinCost || item.isFree;

                      return _StoreItemCard(
                            item: item,
                            owned: owned,
                            meetsWins: meetsWins,
                            canAfford: canAfford,
                            onBuy: () async {
                              if (owned || item.isFree) return;
                              _showPurchaseDialog(item, canAfford && meetsWins);
                            },
                          )
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: i * 60),
                            duration: const Duration(milliseconds: 350),
                          )
                          .scale(
                            begin: const Offset(0.9, 0.9),
                            end: const Offset(1, 1),
                          );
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

  void _showPurchaseDialog(StoreItemModel item, bool canBuy) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A1525),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Buy ${item.name}?',
          style: GoogleFonts.pacifico(color: AppColors.primary),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Preview placeholder
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: getWaifuById(item.waifuId).primaryColor.withAlpha(80),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WaifuPortrait(waifu: getWaifuById(item.waifuId), size: 64),
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      style: GoogleFonts.nunito(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 6),
                Text(
                  '${item.coinCost} coins',
                  style: GoogleFonts.nunito(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.nunito(color: Colors.white54),
            ),
          ),
          if (canBuy)
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final success = await ref
                    .read(storeProvider.notifier)
                    .purchaseItem(item);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${item.name} unlocked! 🎉',
                        style: GoogleFonts.nunito(),
                      ),
                      backgroundColor: const Color(0xFF2A1525),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Buy',
                style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Not enough coins',
                style: GoogleFonts.nunito(
                  color: Colors.redAccent,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10, top: 8, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? color.withAlpha(40) : Colors.white.withAlpha(10),
          border: Border.all(
            color: selected ? color : Colors.white.withAlpha(30),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.nunito(
                color: selected ? Colors.white : Colors.white70,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreItemCard extends StatelessWidget {
  final StoreItemModel item;
  final bool owned;
  final bool meetsWins;
  final bool canAfford;
  final VoidCallback onBuy;

  const _StoreItemCard({
    required this.item,
    required this.owned,
    required this.meetsWins,
    required this.canAfford,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final waifu = getWaifuById(item.waifuId);
    final locked = !owned && !item.isFree && !meetsWins;

    return GestureDetector(
      onTap: owned || item.isFree ? null : onBuy,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: owned
              ? waifu.primaryColor.withAlpha(15)
              : Colors.white.withAlpha(8),
          border: Border.all(
            color: owned
                ? waifu.primaryColor.withAlpha(120)
                : Colors.white.withAlpha(20),
            width: owned ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            // Preview area
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background placeholder
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            waifu.primaryColor.withAlpha(40),
                            waifu.secondaryColor.withAlpha(20),
                          ],
                        ),
                      ),
                      child: Center(
                        child: WaifuPortrait(waifu: waifu, size: 72),
                      ),
                    ),
                    // Lock overlay
                    if (locked)
                      Container(
                        color: Colors.black.withAlpha(140),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_outline,
                                color: Colors.white60,
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.requiredWins} wins',
                                style: GoogleFonts.nunito(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Owned checkmark
                    if (owned)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: waifu.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Item info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (item.isFree || owned)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: owned
                                ? waifu.primaryColor.withAlpha(50)
                                : Colors.green.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            owned ? '♡ Owned' : 'Free',
                            style: GoogleFonts.nunito(
                              color: owned ? waifu.primaryColor : Colors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      else ...[
                        const Text('🪙', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 4),
                        Text(
                          '${item.coinCost}',
                          style: GoogleFonts.nunito(
                            color: canAfford
                                ? AppColors.gold
                                : Colors.redAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
