import 'package:mygame_p2e/core/errors/app_failure.dart';

import 'home_layout.dart';

/// The real backend's Home (D-495). `cached*` answers are the last good copy
/// of this account, for a first paint and for offline use.
abstract interface class HomeFeedRepository {
  Future<HomeLayout?> cachedLayout();

  Future<Result<HomeLayout>> layout();

  Future<HomeSectionData?> cachedSection(HomeSection section);

  Future<Result<HomeSectionData>> section(HomeSection section);

  /// One claim per Tehran day; resending is safe (audit 5, B2).
  Future<Result<HomeClaimResult>> claimStreak();

  Future<void> streakPopupShown();

  Future<void> storyOpened(int storyId);

  Future<void> storyTapped(int storyId);
}
