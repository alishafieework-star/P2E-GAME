import 'account_menu_data.dart';

enum AccountDeviceKind { phone, desktop, tablet }

final class AccountDeviceSession {
  const AccountDeviceSession({
    required this.label,
    required this.current,
    this.id,
    this.detail,
    this.kind,
  });

  final String? id, detail;
  final String label;
  final bool current;
  final AccountDeviceKind? kind;

  static List<AccountDeviceSession> read(AccountMenuData data) {
    final raw = data['devices'];
    if (raw == null) return const [];
    if (raw is! List) {
      throw const FormatException('Invalid account devices');
    }
    final ids = <String>{};
    var currentCount = 0;
    return List.unmodifiable(
      raw.map((session) {
        if (session is! Map ||
            session['label'] is! String ||
            (session['label'] as String).trim().isEmpty ||
            (session['current'] != null && session['current'] is! bool) ||
            (session['detail'] != null && session['detail'] is! String)) {
          throw const FormatException('Invalid account device');
        }
        final id = session['id'];
        final current = session['current'] == true;
        if ((id != null && (id is! String || id.isEmpty || !ids.add(id))) ||
            (current && ++currentCount > 1)) {
          throw const FormatException('Invalid account device identity');
        }
        return AccountDeviceSession(
          id: id as String?,
          label: session['label'] as String,
          detail: session['detail'] as String?,
          current: current,
          kind: AccountDeviceKind.values
              .where((kind) => kind.name == session['kind'])
              .firstOrNull,
        );
      }),
    );
  }
}
