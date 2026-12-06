import 'dart:convert';

import '../../shared/backend/json_transport.dart';
import '../../shared/platform/responsible_break.dart';

final class HttpResponsibleBreakGateway implements ResponsibleBreakGateway {
  const HttpResponsibleBreakGateway(this._transport, this._base);

  final JsonHttpTransport _transport;
  final Uri _base;

  @override
  Future<ResponsibleBreakState> read() => _send(JsonMethod.get);

  @override
  Future<ResponsibleBreakState> start({
    required int hours,
    required String requestId,
  }) => _send(JsonMethod.post, {'hours': hours, 'requestId': requestId});

  Future<ResponsibleBreakState> _send(
    JsonMethod method, [
    Map<String, Object?>? body,
  ]) async {
    final reply = await _transport.send(
      uri: _base.resolve('v1/missions/responsible-break'),
      method: method,
      body: body,
      timeout: const Duration(seconds: 8),
    );
    if (reply.status != 200) {
      throw StateError('Break request failed: ${reply.status}');
    }
    final json = jsonDecode(reply.body);
    if (json is! Map || !json.containsKey('activeUntil')) {
      throw const FormatException('Invalid break response');
    }
    final options = json['optionsHours'];
    final selected = json['defaultHours'];
    final active = json['activeUntil'];
    final until = active is String ? DateTime.tryParse(active) : null;
    final receipt = json['confirmedUntil'];
    if (options is! List ||
        options.isEmpty ||
        options.any((item) => item is! int || item <= 0) ||
        options.toSet().length != options.length ||
        selected is! int ||
        !options.contains(selected) ||
        (active != null && (until == null || !until.isUtc)) ||
        (method == JsonMethod.post &&
            (receipt is! String ||
                DateTime.tryParse(receipt)?.isUtc != true))) {
      throw const FormatException('Invalid break response');
    }
    return (
      optionsHours: List<int>.unmodifiable(options),
      defaultHours: selected,
      activeUntil: until,
    );
  }
}
