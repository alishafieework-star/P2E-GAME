import 'account_menu_data.dart';

/// Supported server presentation, not a local device-expiry policy or timer.
final class AccountInactivityPolicy {
  AccountInactivityPolicy._(this.months, this.allowedMonths, this.writable);
  final int months;
  final List<int> allowedMonths;
  final bool writable;

  static AccountInactivityPolicy? read(AccountMenuData data) {
    final raw = data['inactivitySignOutPolicy'];
    if (raw == null) return null;
    final selected = data['inactivitySignOutMonths'];
    if (raw is! Map ||
        raw.length != 3 ||
        raw['variant'] != 'month_options_v1' ||
        raw['writable'] is! bool ||
        raw['allowedMonths'] is! List ||
        selected is! int ||
        selected <= 0) {
      throw const FormatException('Unsupported inactivity policy');
    }
    final options = raw['allowedMonths'] as List;
    if (options.isEmpty ||
        options.any((value) => value is! int || value <= 0) ||
        options.toSet().length != options.length ||
        !options.contains(selected)) {
      throw const FormatException('Invalid inactivity options');
    }
    return AccountInactivityPolicy._(
      selected,
      List<int>.unmodifiable(options),
      raw['writable'] as bool,
    );
  }
}
