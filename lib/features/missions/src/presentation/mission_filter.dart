import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirmation_toast.dart';
import '../domain/mission_flow.dart';
import 'providers.dart';
import 'widgets/mission_filter_button.dart';

/// One draft/apply policy for the backend-defined Mission filter schema.
Future<MissionFilterResult?> openMissionFilter(
  BuildContext context,
  WidgetRef ref, {
  required String surface,
  required Map<String, List<String>> selection,
}) async {
  final repository = ref.read(missionsRepositoryProvider);
  final schema = await repository.filter(surface);
  if (!context.mounted) return null;
  final strings = AppLocalizations.of(context);
  void failed() => ConfirmationToast.show(
    context,
    message: strings.missionCouldNotLoad,
    onDismiss: () {},
  );
  if (schema is! Success<MissionFilterSchema>) {
    failed();
    return null;
  }
  final next = await AppFilterSheet.show(
    context: context,
    elementId: 'missions.$surface.filter',
    title: surface == 'games' ? strings.missionGamesFilter : strings.shopFilter,
    clearLabel: strings.shopFilterClear,
    applyLabel: surface == 'games' ? strings.shopFilter : strings.shopApply,
    clearIcon: const AssetAppIcon(AppIconId.close),
    applyIcon: const MissionFilterArtwork(),
    initialSelection: selection,
    groups: [
      for (final group in schema.value.groups)
        AppFilterGroup(
          id: group.id,
          title: group.title,
          multiple: group.mode == MissionSelectionMode.multiple,
          defaultOptionIds: group.defaultOptionIds,
          options: [
            for (final option in group.options)
              AppFilterOption(
                id: option.id,
                label: option.title,
                resetsGroup: option.resetsGroup,
                icon: _optionIcon(context, option.iconId),
              ),
          ],
        ),
    ],
  );
  if (next == null || !context.mounted) return null;
  final result = await repository.applyFilter(
    surface: surface,
    selection: next,
  );
  if (!context.mounted) return null;
  if (result case Success(:final value)) return value;
  failed();
  return null;
}

AppIcon? _optionIcon(BuildContext context, String? id) {
  if (id != 'crown') return null;
  return AssetAppIcon(
    AppIconId.crown,
    color: GamesComponentPaints.chartSelectedLabel.resolve(context),
  );
}
