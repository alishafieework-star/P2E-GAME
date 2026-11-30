import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tour/tour_target.dart';
import 'package:mygame_p2e/shared/widgets/collection_section.dart';
import 'package:mygame_p2e/shared/widgets/section_error.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/home_extras.dart';
import 'home_extras_providers.dart';
import 'widgets/home_streak_card.dart';
import 'widgets/home_streak_sheet.dart';

class HomeStreakSection extends ConsumerWidget {
  const HomeStreakSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final feed = ref.watch(homeExtrasProvider);
    final streak = feed.value?.streak;
    final header = AppSectionHeader(
      elementId: 'home.streak.header',
      title: strings.homeStreakTitle,
    );
    if (streak == null) {
      if (!feed.hasError) return const SizedBox.shrink();
      return CollectionSection(
        elementId: 'home.streak',
        header: header,
        content: SectionError(
          elementId: 'home.streak.error',
          message: strings.homeSectionError,
          retryLabel: strings.homeRetry,
          retrying: feed.isLoading,
          onRetry: () => ref.invalidate(homeExtrasProvider),
        ),
      );
    }
    final days = [
      for (final day in streak.days)
        HomeStreakDayView(
          label: day.label,
          dateNumber: day.dateNumber,
          dateSuffix: day.dateSuffix,
          rewardLabel: day.rewardLabel,
          kind: switch (day.status) {
            HomeStreakDayStatus.missed => HomeStreakDayKind.missed,
            HomeStreakDayStatus.done => HomeStreakDayKind.done,
            HomeStreakDayStatus.today => HomeStreakDayKind.today,
            HomeStreakDayStatus.upcoming => HomeStreakDayKind.upcoming,
          },
        ),
    ];
    return TourTarget(
      id: 'streak',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: CollectionTokens.sectionPadding,
        ),
        child: HomeStreakCard(
          title: strings.homeStreakTitle,
          description: streak.description,
          rewardLabel: streak.rewardLabel,
          rewardUnit: strings.homeStreakCoinUnit,
          days: days,
          detailsLabel: strings.homeStreakDetails,
          claimLabel: strings.homeClaimReward,
          onDetails: () =>
              _details(context, strings, streak.sheetExplanation, days),
          // Press stays local. No balance is changed here.
          onClaim: streak.claimAvailable ? () {} : null,
        ),
      ),
    );
  }

  Future<void> _details(
    BuildContext context,
    AppLocalizations strings,
    String explanation,
    List<HomeStreakDayView> days,
  ) {
    return AppSheet.show<void>(
      context: context,
      elementId: 'home.streak.sheet',
      child: HomeStreakSheet(
        title: strings.homeStreakTitle,
        explanation: explanation,
        days: days,
        confirmLabel: strings.tourGotIt,
        onConfirm: () => Navigator.of(context).pop(),
      ),
    );
  }
}
