import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifu_playground/core/constants/store_items.dart';
import 'package:my_waifu_playground/domain/entities/store_item_model.dart';
import 'package:my_waifu_playground/presentation/providers/progress_provider.dart';

class StoreState {
  final List<String> ownedItemKeys;

  const StoreState({this.ownedItemKeys = const []});

  StoreState copyWith({List<String>? ownedItemKeys}) =>
      StoreState(ownedItemKeys: ownedItemKeys ?? this.ownedItemKeys);

  bool owns(String key) => ownedItemKeys.contains(key);
}

final storeProvider = AsyncNotifierProvider<StoreNotifier, StoreState>(
  StoreNotifier.new,
);

class StoreNotifier extends AsyncNotifier<StoreState> {
  @override
  Future<StoreState> build() async {
    final progress = await ref.watch(progressProvider.future);
    return StoreState(ownedItemKeys: progress.unlockedItems);
  }

  Future<bool> purchaseItem(StoreItemModel item) async {
    final current = state.value;
    if (current == null) return false;
    if (current.owns(item.key)) return true;

    final progressNotifier = ref.read(progressProvider.notifier);
    final spent = await progressNotifier.spendCoins(item.coinCost);
    if (!spent) return false;

    await progressNotifier.unlockItem(item.key);
    state = AsyncValue.data(
      current.copyWith(ownedItemKeys: [...current.ownedItemKeys, item.key]),
    );
    return true;
  }

  bool canAfford(int coinCost) {
    final progress = ref.read(progressProvider).value;
    return (progress?.coins ?? 0) >= coinCost;
  }

  bool meetsWinRequirement(StoreItemModel item) {
    if (item.requiredWins == null || item.requiredWins == 0) return true;
    final progress = ref.read(progressProvider).value;
    if (progress == null) return false;
    final waifuProg = progress.waifuProgress[item.waifuId];
    return (waifuProg?.wins ?? 0) >= (item.requiredWins ?? 0);
  }

  List<StoreItemModel> getAvailableItems(int waifuId) =>
      getStoreItemsForWaifu(waifuId);

  Future<bool> purchaseGalleryItem(GalleryItem item) async {
    final current = state.value;
    if (current == null) return false;
    if (current.owns(item.purchaseKey)) return true;

    final progressNotifier = ref.read(progressProvider.notifier);
    final spent = await progressNotifier.spendCoins(GalleryItem.price);
    if (!spent) return false;

    await progressNotifier.unlockItem(item.purchaseKey);
    state = AsyncValue.data(
      current.copyWith(
        ownedItemKeys: [...current.ownedItemKeys, item.purchaseKey],
      ),
    );
    return true;
  }

  /// Unlocks a gallery item for free (level-win reward). No coins spent.
  Future<void> unlockGalleryItemFree(GalleryItem item) async {
    final current = state.value;
    if (current == null) return;
    if (current.owns(item.purchaseKey)) return;

    await ref.read(progressProvider.notifier).unlockItem(item.purchaseKey);
    state = AsyncValue.data(
      current.copyWith(
        ownedItemKeys: [...current.ownedItemKeys, item.purchaseKey],
      ),
    );
  }
}

/// Dynamically discovers all waifu gallery images from the asset bundle.
/// Only returns items whose waifu folder is registered in [_waifuFolderIds].
final galleryItemsProvider = FutureProvider<List<GalleryItem>>((ref) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final allKeys = manifest.listAssets();
  final items = <GalleryItem>[];
  for (final key in allKeys) {
    if (!key.startsWith('assets/images/waifus/')) continue;
    final lower = key.toLowerCase();
    if (!lower.endsWith('.jpg') &&
        !lower.endsWith('.jpeg') &&
        !lower.endsWith('.png')) {
      continue;
    }
    final item = GalleryItem.fromAssetPath(key);
    if (item != null) items.add(item);
  }
  items.sort((a, b) => a.assetPath.compareTo(b.assetPath));
  return items;
});
