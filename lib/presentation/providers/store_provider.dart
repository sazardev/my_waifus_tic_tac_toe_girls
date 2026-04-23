import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifus_tic_tac_toe_girls/core/constants/store_items.dart';
import 'package:my_waifus_tic_tac_toe_girls/domain/entities/store_item_model.dart';
import 'package:my_waifus_tic_tac_toe_girls/presentation/providers/progress_provider.dart';

class StoreState {
  final List<String> ownedItemKeys;

  const StoreState({this.ownedItemKeys = const []});

  StoreState copyWith({List<String>? ownedItemKeys}) =>
      StoreState(ownedItemKeys: ownedItemKeys ?? this.ownedItemKeys);

  bool owns(String key) => ownedItemKeys.contains(key);
}

final storeProvider =
    AsyncNotifierProvider<StoreNotifier, StoreState>(StoreNotifier.new);

class StoreNotifier extends AsyncNotifier<StoreState> {
  @override
  Future<StoreState> build() async {
    final progress = await ref.watch(progressProvider.future);
    return StoreState(ownedItemKeys: progress.unlockedItems);
  }

  Future<bool> purchaseItem(StoreItemModel item) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    if (current.owns(item.key)) return true;

    final progressNotifier = ref.read(progressProvider.notifier);
    final spent = await progressNotifier.spendCoins(item.coinCost);
    if (!spent) return false;

    await progressNotifier.unlockItem(item.key);
    state = AsyncValue.data(current.copyWith(
      ownedItemKeys: [...current.ownedItemKeys, item.key],
    ));
    return true;
  }

  bool canAfford(int coinCost) {
    final progress = ref.read(progressProvider).valueOrNull;
    return (progress?.coins ?? 0) >= coinCost;
  }

  bool meetsWinRequirement(StoreItemModel item) {
    if (item.requiredWins == null || item.requiredWins == 0) return true;
    final progress = ref.read(progressProvider).valueOrNull;
    if (progress == null) return false;
    final waifuProg = progress.waifuProgress[item.waifuId];
    return (waifuProg?.wins ?? 0) >= (item.requiredWins ?? 0);
  }

  List<StoreItemModel> getAvailableItems(int waifuId) =>
      getStoreItemsForWaifu(waifuId);
}
