import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_waifu_playground/core/constants/waifus.dart';
import 'package:my_waifu_playground/core/services/notification_service.dart';
import 'package:my_waifu_playground/domain/entities/progress_state.dart';
import 'package:my_waifu_playground/presentation/providers/locale_provider.dart';
import 'package:my_waifu_playground/presentation/providers/storage_provider.dart';

final progressProvider = AsyncNotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);

class ProgressNotifier extends AsyncNotifier<ProgressState> {
  @override
  Future<ProgressState> build() async {
    final storage = ref.read(storageProvider);
    return storage.loadProgressState(waifuCount: allWaifus.length);
  }

  /// Anota la sesión para las notificaciones (última partida + revancha).
  void _notePlay(int waifuId) {
    unawaited(
      ref
          .read(notificationServiceProvider)
          .recordPlay(
            waifuId: waifuId,
            localeCode: ref.read(localeProvider).languageCode,
          ),
    );
  }

  Future<void> recordWin(int waifuId) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null) return;

    final prog =
        current.waifuProgress[waifuId] ?? WaifuProgress(waifuId: waifuId);
    final updated = prog.copyWith(wins: prog.wins + 1);
    await storage.setWaifuWins(waifuId, updated.wins);

    final newProgress = Map<int, WaifuProgress>.from(current.waifuProgress)
      ..[waifuId] = updated;
    state = AsyncValue.data(current.copyWith(waifuProgress: newProgress));
    _notePlay(waifuId);
  }

  Future<void> recordLoss(int waifuId) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null) return;

    final prog =
        current.waifuProgress[waifuId] ?? WaifuProgress(waifuId: waifuId);
    final updated = prog.copyWith(losses: prog.losses + 1);
    await storage.setWaifuLosses(waifuId, updated.losses);

    final newProgress = Map<int, WaifuProgress>.from(current.waifuProgress)
      ..[waifuId] = updated;
    state = AsyncValue.data(current.copyWith(waifuProgress: newProgress));
    _notePlay(waifuId);
  }

  Future<void> recordDraw(int waifuId) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null) return;

    final prog =
        current.waifuProgress[waifuId] ?? WaifuProgress(waifuId: waifuId);
    final updated = prog.copyWith(draws: prog.draws + 1);
    await storage.setWaifuDraws(waifuId, updated.draws);

    final newProgress = Map<int, WaifuProgress>.from(current.waifuProgress)
      ..[waifuId] = updated;
    state = AsyncValue.data(current.copyWith(waifuProgress: newProgress));
    _notePlay(waifuId);
  }

  Future<void> awardCoins(int amount) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null) return;

    final newCoins = current.coins + amount;
    await storage.setCoins(newCoins);
    state = AsyncValue.data(current.copyWith(coins: newCoins));
  }

  Future<bool> spendCoins(int amount) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null || current.coins < amount) return false;

    final newCoins = current.coins - amount;
    await storage.setCoins(newCoins);
    state = AsyncValue.data(current.copyWith(coins: newCoins));
    return true;
  }

  Future<void> unlockItem(String key) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null || current.ownsItem(key)) return;

    await storage.addUnlockedItem(key);
    state = AsyncValue.data(
      current.copyWith(unlockedItems: [...current.unlockedItems, key]),
    );
  }

  Future<void> completeLevel(int levelId) async {
    final storage = ref.read(storageProvider);
    final current = state.value;
    if (current == null || current.isLevelComplete(levelId)) return;

    await storage.addCompletedLevel(levelId);
    state = AsyncValue.data(
      current.copyWith(completedLevels: [...current.completedLevels, levelId]),
    );
  }
}
