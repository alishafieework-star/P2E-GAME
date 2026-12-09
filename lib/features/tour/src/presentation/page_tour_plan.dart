import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tour/tour_replay.dart';
import 'package:mygame_p2e/features/tour/src/presentation/tokens/generated/mission_tours.g.dart';

typedef PageTourStop = (String target, String title, String body);

/// Client interaction metadata; never supplies or reorders product modules.
class PageTourPlan {
  const PageTourPlan({
    required this.id,
    required this.preferenceNamespace,
    required this.elementPrefix,
    required this.replayPage,
    required this.stops,
    this.routePath,
    this.wide = false,
    this.compactProgress = false,
    this.compactFocusStep,
    this.sources = const [],
  });

  final String id, preferenceNamespace, elementPrefix;
  final ReplayTourPage replayPage;
  final String? routePath;
  final bool wide, compactProgress;
  final int? compactFocusStep;
  final List<PageTourStop> Function(AppLocalizations) stops;
  final List<SourceTourStepGeometry> sources;

  SourceTourStepGeometry? sourceAt(int index) =>
      index >= 0 && index < sources.length ? sources[index] : null;
}
