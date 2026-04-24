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

// ─────────────────────────────────────────────────────────────────────────────
// Gallery image item — auto-detected from assets/images/waifus/{name}/
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, int> _waifuFolderIds = {
  'sakura': 0,
  'yuki': 1,
  'hana': 2,
  'miku': 3,
  'rei': 4,
};

class GalleryItem {
  final String assetPath;
  final int waifuId;
  final String purchaseKey;

  static const int price = 5;

  const GalleryItem({
    required this.assetPath,
    required this.waifuId,
    required this.purchaseKey,
  });

  /// Build a [GalleryItem] from an asset manifest path such as
  /// `assets/images/waifus/sakura/sakura_1.jpeg`.
  /// Returns null if the path doesn't match the expected structure.
  static GalleryItem? fromAssetPath(String path) {
    final parts = path.split('/');
    // Expected: assets / images / waifus / <folder> / <file>
    if (parts.length < 5) return null;
    final folder = parts[3];
    final waifuId = _waifuFolderIds[folder];
    if (waifuId == null) return null;
    final safeName = parts.last.replaceAll('.', '_').replaceAll(' ', '_');
    final key = 'gallery_${folder}_$safeName';
    return GalleryItem(assetPath: path, waifuId: waifuId, purchaseKey: key);
  }
}
