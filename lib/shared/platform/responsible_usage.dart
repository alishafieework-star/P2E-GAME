enum ResponsibleUsageStatus { ready, accessRequired, unavailable, unsupported }

/// Civil date in the native device timezone. Durations are measured lower bounds.
typedef ResponsibleUsageDay = ({DateTime date, Duration? foreground});

final class ResponsibleUsageWeek {
  ResponsibleUsageWeek(this.status, [List<ResponsibleUsageDay> days = const []])
    : days = List.unmodifiable(days);

  final ResponsibleUsageStatus status;
  final List<ResponsibleUsageDay> days;
}

/// Device-scoped MyGame foreground time for display. Game policies and
/// account-level playtime use their own authoritative sources.
abstract interface class ResponsibleUsagePort {
  Future<ResponsibleUsageWeek> readWeek();

  /// Opens the OS permission screen. A successful launch is not a grant.
  Future<bool> openSettings();
}
