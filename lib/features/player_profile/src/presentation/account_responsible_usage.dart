import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/time/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/numbers.dart';
import '../../../../shared/platform/game_play_history.dart';
import '../../../../shared/platform/responsible_usage.dart';
import '../../../../shared/session/session.dart';
import 'widgets/responsible_usage_charts.dart';
import 'widgets/settings_group.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

final accountResponsibleUsagePortProvider = Provider<ResponsibleUsagePort?>(
  (_) => null,
);

final accountResponsibleGameNamesProvider = FutureProvider.autoDispose
    .family<Map<String, String>, String>((_, _) async => const {});

final _usageProvider = FutureProvider.autoDispose<ResponsibleUsageWeek>((
  ref,
) async {
  ref.watch(sessionScopeProvider);
  final port = ref.watch(accountResponsibleUsagePortProvider);
  return port == null
      ? ResponsibleUsageWeek(ResponsibleUsageStatus.unsupported)
      : port.readWeek();
});

final _recordedPlayProvider = FutureProvider.autoDispose<List<GamePlayDay>?>((
  ref,
) {
  ref.watch(sessionScopeProvider);
  return ref.watch(gamePlayHistoryProvider)?.readRecent();
});

DateTime _today(Clock clock) {
  final local = clock.now().toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

List<GamePlayDay> _currentWeek(DateTime today, List<GamePlayDay>? history) {
  // The EN/Dark Figma chart labels the week Saturday through Friday.
  final first = today.subtract(
    Duration(days: (today.weekday - DateTime.saturday) % DateTime.daysPerWeek),
  );
  final byDate = {
    for (final day in history ?? const <GamePlayDay>[])
      if (!day.date.isAfter(today)) day.date: day.games,
  };
  return [
    for (var index = 0; index < DateTime.daysPerWeek; index++)
      (
        date: first.add(Duration(days: index)),
        games: byDate[first.add(Duration(days: index))] ?? const {},
      ),
  ];
}

Duration? _gameTime(GamePlayDay day) => day.games.isEmpty
    ? null
    : day.games.values.fold<Duration>(Duration.zero, (sum, time) => sum + time);

int? _weekChangePercent(
  DateTime today,
  List<ResponsibleUsageDay> currentWeek,
  List<GamePlayDay>? history,
) {
  const week = Duration(days: DateTime.daysPerWeek);
  final recorded = {
    for (final day in history ?? const <GamePlayDay>[])
      day.date: _gameTime(day),
  };
  var current = 0;
  var previous = 0;
  // The current day is still in progress. Match wholly elapsed weekdays and
  // skip pairs with unknown readings so missing history never means zero.
  for (final day in currentWeek) {
    if (!day.date.isBefore(today)) break;
    final earlier = recorded[day.date.subtract(week)];
    if ((day.foreground, earlier) case (final time?, final baseline?)) {
      current += time.inMicroseconds;
      previous += baseline.inMicroseconds;
    }
  }
  return previous > 0 ? ((current - previous) * 100 / previous).round() : null;
}

String _formatDuration(BuildContext context, Duration value) {
  final s = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context);
  String digits(int value) =>
      formatCount(value, languageCode: locale.languageCode);
  final minutes = value.inMinutes.remainder(Duration.minutesPerHour);
  if (value > Duration.zero && value.inMinutes == 0) {
    return s.accountResponsibleUnderMinute;
  }
  if (value.inHours == 0) return s.accountResponsibleMinutes(digits(minutes));
  if (minutes == 0) return s.accountResponsibleHours(digits(value.inHours));
  return s.accountResponsibleHoursMinutes(
    digits(value.inHours),
    digits(minutes),
  );
}

ResponsibleChartData responsibleChartData(
  BuildContext context,
  List<ResponsibleUsageDay> days,
  Duration? confirmedLimit, {
  required DateTime todayDate,
  int? weekChangePercent,
}) {
  final s = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context);
  String duration(Duration value) => _formatDuration(context, value);

  final shortDay = DateFormat.E(locale.toString());
  final longDay = DateFormat.EEEE(locale.toString());
  final observed = days.map((day) => day.foreground).nonNulls.toList();
  final average = observed.isEmpty
      ? null
      : Duration(
          milliseconds:
              observed.fold(0, (sum, day) => sum + day.inMilliseconds) ~/
              observed.length,
        );
  final today = days
      .where((day) => day.date == todayDate)
      .firstOrNull
      ?.foreground;
  final limit = confirmedLimit == Duration.zero ? null : confirmedLimit;
  final trend = switch (weekChangePercent) {
    null => null,
    0 => (label: s.accountResponsibleTrendSteady, decreased: false),
    final percent => (
      label:
          (percent < 0
          ? s.accountResponsibleTrendLess
          : s.accountResponsibleTrendMore)(
            formatCount(percent.abs(), languageCode: locale.languageCode),
          ),
      decreased: percent < 0,
    ),
  };
  return (
    days: [
      for (final day in days)
        (
          date: day.date,
          foreground: day.foreground,
          label: locale.languageCode == 'en'
              ? shortDay.format(day.date).substring(0, 2)
              : shortDay.format(day.date),
          spokenLabel: longDay.format(day.date),
          spokenValue: day.foreground == null
              ? s.homeValueUnknown
              : duration(day.foreground!),
        ),
    ],
    todayDate: todayDate,
    limit: limit,
    average: average,
    averageTitle: s.accountResponsibleAverage,
    averageValue: average == null ? s.homeValueUnknown : duration(average),
    trend: trend,
    averageGuide: s.accountResponsibleAverageLine,
    limitGuide: limit == null
        ? null
        : s.accountResponsibleLimitGuide(duration(limit)),
    weekTitle: s.accountResponsibleWeek,
    todayTitle: s.accountResponsibleToday,
    todayValue: switch ((today, limit)) {
      (final time?, final goal?) => s.accountResponsibleTodayOf(
        duration(time),
        duration(goal),
      ),
      (final time?, null) => duration(time),
      _ => s.homeValueUnknown,
    },
    todayNote: switch ((today, confirmedLimit)) {
      (_, Duration.zero) => s.accountResponsibleNoLimit,
      (final time?, final goal?) when time >= goal =>
        s.accountResponsibleReached,
      (final time?, final goal?) => s.accountResponsibleRemaining(
        duration(goal - time),
      ),
      _ => null,
    },
  );
}

class AccountResponsibleUsage extends ConsumerStatefulWidget {
  const AccountResponsibleUsage({super.key, required this.limit});

  final Duration? limit;

  @override
  ConsumerState<AccountResponsibleUsage> createState() =>
      _AccountResponsibleUsageState();
}

class _AccountResponsibleUsageState
    extends ConsumerState<AccountResponsibleUsage> {
  late final AppLifecycleListener _lifecycle;
  bool _opening = false;
  bool _openFailed = false;
  bool? _routeCurrent;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    if (_routeCurrent == false && current) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refresh();
      });
    }
    _routeCurrent = current;
  }

  void _refresh() {
    if (ModalRoute.of(context)?.isActive != false) {
      ref.invalidate(_usageProvider);
      ref.invalidate(_recordedPlayProvider);
    }
  }

  Future<void> _open(ResponsibleUsagePort port) async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _openFailed = false;
    });
    final opened = await port.openSettings();
    if (!mounted) return;
    setState(() {
      _opening = false;
      _openFailed = !opened;
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final scope = ref.watch(sessionScopeProvider);
    final state = ref.watch(_usageProvider);
    final port = ref.watch(accountResponsibleUsagePortProvider);
    final usage = state.isLoading ? null : state.asData?.value;
    final days = usage?.days ?? const <ResponsibleUsageDay>[];
    final notice = switch (usage?.status) {
      ResponsibleUsageStatus.accessRequired =>
        _openFailed
            ? s.accountResponsibleUsageUnavailable
            : s.accountResponsibleRequiresAccess,
      ResponsibleUsageStatus.ready =>
        days.any((day) => day.foreground != null)
            ? s.accountResponsibleMeasuredActivity
            : s.accountResponsibleUsageEmpty,
      ResponsibleUsageStatus.unsupported =>
        s.accountResponsibleUsageUnsupported,
      ResponsibleUsageStatus.unavailable =>
        s.accountResponsibleUsageUnavailable,
      null => state.hasError ? s.accountResponsibleUsageUnavailable : null,
    };
    final deviceAction = switch (usage?.status) {
      ResponsibleUsageStatus.accessRequired when port != null => AppButton(
        elementId: 'account.responsible-play.usage-access',
        label: s.accountResponsibleUsageAccess,
        onPressed: _opening ? null : () => _open(port),
      ),
      ResponsibleUsageStatus.unavailable => AppButton(
        elementId: 'account.responsible-play.usage-retry',
        label: s.accountDetailRetry,
        onPressed: _refresh,
      ),
      _ =>
        state.hasError
            ? AppButton(
                elementId: 'account.responsible-play.usage-retry',
                label: s.accountDetailRetry,
                onPressed: _refresh,
              )
            : null,
    };
    final supported = ref.watch(gamePlayHistoryProvider) != null;
    final recorded = ref.watch(_recordedPlayProvider);
    // Keep confirmed bars painted during a same-account refresh. A dependency
    // reload, such as a changed session, must not reuse the previous history.
    final recent = recorded.isRefreshing
        ? recorded.value
        : recorded.asData?.value;
    final today = _today(ref.watch(clockProvider));
    final week = _currentWeek(today, recent);
    final gameplay = <ResponsibleUsageDay>[
      for (final day in week) (date: day.date, foreground: _gameTime(day)),
    ];
    final deviceToday = days.lastOrNull?.foreground;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SettingsProfileInstanceMetrics.bioGap,
      children: [
        ResponsibleUsageCharts(
          key: ValueKey((scope, 'gameplay')),
          data: responsibleChartData(
            context,
            gameplay,
            widget.limit,
            todayDate: today,
            weekChangePercent: _weekChangePercent(today, gameplay, recent),
          ),
          notice: !supported || recorded.hasError
              ? s.accountResponsibleGameplayUnavailable
              : gameplay.any((day) => day.foreground != null)
              ? s.accountResponsibleMeasuredGameplay
              : recent == null
              ? null
              : s.accountResponsibleNoGameplay,
          action: recorded.hasError
              ? AppButton(
                  elementId: 'account.responsible-play.gameplay-retry',
                  label: s.accountDetailRetry,
                  onPressed: () => ref.invalidate(_recordedPlayProvider),
                )
              : null,
        ),
        if (deviceToday != null)
          SettingsGroupNote(
            s.accountResponsibleDeviceToday(
              _formatDuration(context, deviceToday),
            ),
          )
        else if (notice != null)
          SettingsGroupNote(notice),
        ?deviceAction,
      ],
    );
  }
}

class AccountResponsibleGameRows extends ConsumerWidget {
  const AccountResponsibleGameRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(_recordedPlayProvider);
    final days = history.isRefreshing ? history.value : history.asData?.value;
    final today = _today(ref.watch(clockProvider));
    final totals = <String, Duration>{};
    for (final day in _currentWeek(today, days)) {
      for (final game in day.games.entries) {
        totals.update(
          game.key,
          (total) => total + game.value,
          ifAbsent: () => game.value,
        );
      }
    }
    if (totals.isEmpty) return const SizedBox.shrink();
    final names = ref.watch(
      accountResponsibleGameNamesProvider(
        Localizations.localeOf(context).languageCode,
      ),
    );
    if (names.isLoading || names.hasError) return const SizedBox.shrink();
    final catalog = names.asData?.value ?? const <String, String>{};
    final ranked =
        totals.entries.where((game) => catalog.containsKey(game.key)).toList()
          ..sort((a, b) {
            final byTime = b.value.compareTo(a.value);
            return byTime == 0 ? a.key.compareTo(b.key) : byTime;
          });
    if (ranked.isEmpty) return const SizedBox.shrink();
    final s = AppLocalizations.of(context);
    return SettingsGroup(
      elementId: 'account.responsible-play.most-played',
      sourceNode: '23168:228785',
      title: s.accountResponsibleMostPlayed,
      rows: [
        for (final (index, game) in ranked.take(3).indexed)
          SettingsRow(
            elementId: 'account.responsible-play.game:${game.key}',
            sourceNode: const [
              '23168:228786',
              '23168:228788',
              '23168:228790',
            ][index],
            label: catalog[game.key]!,
            value: _formatDuration(context, game.value),
            valueLayout: SettingsValueLayout.sourceIntrinsic,
            showChevron: false,
            icon: const AssetAppIcon(
              AppIconId.stadiaController,
              decorative: true,
            ),
          ),
      ],
    );
  }
}
