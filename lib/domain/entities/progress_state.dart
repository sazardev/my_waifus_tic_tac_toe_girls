class WaifuProgress {
  final int waifuId;
  final int wins;
  final int losses;
  final int draws;

  const WaifuProgress({
    required this.waifuId,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
  });

  int get level => wins ~/ 5 + 1;
  int get totalGames => wins + losses + draws;

  WaifuProgress copyWith({int? wins, int? losses, int? draws}) => WaifuProgress(
    waifuId: waifuId,
    wins: wins ?? this.wins,
    losses: losses ?? this.losses,
    draws: draws ?? this.draws,
  );
}

class ProgressState {
  final int coins;
  final Map<int, WaifuProgress> waifuProgress;
  final List<String> unlockedItems;
  final List<int> completedLevels;

  const ProgressState({
    this.coins = 0,
    this.waifuProgress = const {},
    this.unlockedItems = const [],
    this.completedLevels = const [],
  });

  ProgressState copyWith({
    int? coins,
    Map<int, WaifuProgress>? waifuProgress,
    List<String>? unlockedItems,
    List<int>? completedLevels,
  }) => ProgressState(
    coins: coins ?? this.coins,
    waifuProgress: waifuProgress ?? this.waifuProgress,
    unlockedItems: unlockedItems ?? this.unlockedItems,
    completedLevels: completedLevels ?? this.completedLevels,
  );

  bool ownsItem(String key) => unlockedItems.contains(key);

  bool isLevelComplete(int levelId) => completedLevels.contains(levelId);

  /// Highest level ID the player may attempt (next after last completed).
  int get highestUnlockedLevel => completedLevels.isEmpty
      ? 1
      : completedLevels.reduce((a, b) => a > b ? a : b) + 1;
}
