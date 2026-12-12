import 'dart:convert';

/// What a system notification carries so a tap can open the item and mark it
/// read. Native code keeps it as an opaque string.
class NotificationTapPayload {
  const NotificationTapPayload({required this.id, required this.path});

  final String id;
  final String path;

  String encode() => jsonEncode({'id': id, 'path': path});

  /// Returns null for anything that is not a payload made by [encode], so a
  /// forged or old value is ignored instead of routed.
  static NotificationTapPayload? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      final id = json['id'];
      final path = json['path'];
      if (id is! String || id.isEmpty || path is! String) return null;
      return NotificationTapPayload(id: id, path: path);
    } on FormatException {
      return null;
    }
  }
}
