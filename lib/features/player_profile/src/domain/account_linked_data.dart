enum LinkedAccountArtwork { link, xbox, controller }

/// Server-owned service descriptors and confirmed connection state.
final class LinkedAccountService {
  const LinkedAccountService({
    required this.id,
    required this.name,
    required this.connected,
    required this.detail,
    required this.accountLabel,
    required this.artwork,
  });
  final String id, name, detail, accountLabel;
  final bool connected;
  final LinkedAccountArtwork artwork;

  static List<LinkedAccountService> read(Object? raw) {
    if (raw is! List) throw const FormatException('Linked accounts missing');
    final ids = <String>{};
    return List.unmodifiable(
      raw.map((item) {
        if (item is! Map ||
            item['id'] is! String ||
            !RegExp(r'^[a-z][a-z0-9_-]{0,63}$')
                .hasMatch(item['id'] as String) ||
            !ids.add(item['id'] as String) ||
            item['name'] is! String ||
            (item['name'] as String).trim().isEmpty ||
            item['connected'] is! bool ||
            item['detail'] is! String ||
            item['accountLabel'] is! String ||
            (item['connected'] == true &&
                (item['accountLabel'] as String).trim().isEmpty)) {
          throw const FormatException('Invalid linked account');
        }
        final artwork = LinkedAccountArtwork.values.where(
          (v) => v.name == item['artwork'],
        );
        if (artwork.length != 1) {
          throw const FormatException('Unsupported linked artwork');
        }
        return LinkedAccountService(
          id: item['id'] as String,
          name: item['name'] as String,
          connected: item['connected'] as bool,
          detail: item['detail'] as String,
          accountLabel: item['accountLabel'] as String,
          artwork: artwork.single,
        );
      }),
    );
  }
}
