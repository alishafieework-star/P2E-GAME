import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ResponsibleBreakState = ({
  List<int> optionsHours,
  int defaultHours,
  DateTime? activeUntil,
});

abstract interface class ResponsibleBreakGateway {
  Future<ResponsibleBreakState> read();
  Future<ResponsibleBreakState> start({
    required int hours,
    required String requestId,
  });
}

final responsibleBreakGatewayProvider = Provider<ResponsibleBreakGateway?>(
  (_) => null,
);

/// Same-session signal emitted only after a confirmed start. Cross-device
/// launch and resume use the fresh server read.
final responsibleBreakStartedProvider =
    NotifierProvider<ResponsibleBreakStarted, DateTime?>(
      ResponsibleBreakStarted.new,
    );

class ResponsibleBreakStarted extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void publish(DateTime until) => state = until;
}
