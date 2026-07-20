/// Parsed HomeVault internal deep link (homevault://item/{id} or
/// homevault://room/{id}).
enum DeepLinkType { item, room }

class HomeVaultDeepLink {
  const HomeVaultDeepLink(this.type, this.id);

  final DeepLinkType type;
  final String id;

  static const _itemPrefix = 'homevault://item/';
  static const _roomPrefix = 'homevault://room/';

  /// Returns null if [value] is not a recognized HomeVault deep link.
  static HomeVaultDeepLink? tryParse(String? value) {
    if (value == null) return null;
    final v = value.trim();
    if (v.startsWith(_itemPrefix)) {
      final id = v.substring(_itemPrefix.length);
      return id.isEmpty ? null : HomeVaultDeepLink(DeepLinkType.item, id);
    }
    if (v.startsWith(_roomPrefix)) {
      final id = v.substring(_roomPrefix.length);
      return id.isEmpty ? null : HomeVaultDeepLink(DeepLinkType.room, id);
    }
    return null;
  }
}
