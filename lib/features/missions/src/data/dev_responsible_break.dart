/// Development policy owned by the authenticated mock account. The server
/// clock decides both the deadline and whether it is still effective.
final class DevResponsibleBreak {
  static const _options = [1, 24, 72, 168];
  static final _requestPattern = RegExp(r'^[0-9a-f]{32}$');

  final _receipts = <String, ({int hours, DateTime until})>{};
  DateTime? _until;

  Map<String, Object?> read(DateTime now) => {
    'optionsHours': _options,
    'defaultHours': 24,
    'activeUntil': _active(now)?.toIso8601String(),
  };

  DateTime? _active(DateTime now) =>
      _until?.isAfter(now) == true ? _until : null;

  DateTime startLegacy(int days, DateTime now) =>
      _until = _active(now) ?? now.toUtc().add(Duration(days: days));

  ({int status, Map<String, Object?> body}) start(
    Object? payload,
    DateTime now,
  ) {
    if (payload is! Map ||
        payload.length != 2 ||
        payload['hours'] is! int ||
        !_options.contains(payload['hours']) ||
        payload['requestId'] is! String ||
        !_requestPattern.hasMatch(payload['requestId'] as String)) {
      return (status: 400, body: {'code': 'invalid_break'});
    }
    final hours = payload['hours'] as int;
    final key = payload['requestId'] as String;
    final previous = _receipts[key];
    if (previous != null) {
      return previous.hours == hours
          ? (
              status: 200,
              body: {
                ...read(now),
                'confirmedUntil': previous.until.toIso8601String(),
              },
            )
          : (status: 409, body: {'code': 'request_conflict'});
    }
    if (_active(now) != null) {
      return (status: 409, body: {'code': 'break_active'});
    }

    final until = now.toUtc().add(Duration(hours: hours));
    _until = until;
    _receipts[key] = (hours: hours, until: until);
    return (
      status: 200,
      body: {...read(now), 'confirmedUntil': until.toIso8601String()},
    );
  }
}
