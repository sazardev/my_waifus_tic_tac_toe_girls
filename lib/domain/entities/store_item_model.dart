enum ItemType { background, portrait, theme }

class StoreItemModel {
  final String key;
  final String name;
  final String description;
  final int waifuId;
  final ItemType type;
  final int coinCost;
  final int? requiredWins;
  final String previewPath;
  final bool isFree;

  const StoreItemModel({
    required this.key,
    required this.name,
    required this.description,
    required this.waifuId,
    required this.type,
    required this.coinCost,
    this.requiredWins,
    required this.previewPath,
    this.isFree = false,
  });
}

