# Shared Settings account patterns

These are product Layer2 compositions, not new Design System masters. Figma remains read-only. D-365–D-369 implement the owner's runtime feedback while preserving EN/Dark source tokens. New Light remains deferred.

`shared/widgets/account_avatar.dart` owns the account image/initial circle. Callers pass display-ready initial, optional ImageProvider and typed usage; the wrapper keeps each consuming source identity. Usage selects existing source metrics, never a free size/style argument. Uppercase Unicode initials use the same centered fallback for loading/error. `PlayerAvatar` delegates its initial branch to this renderer; original character SVGs retain their separate artwork path. The composition root projects the active username and confirmed image into shared headers without a cross-feature import.

`shared/widgets/page_entrance_aware.dart` coordinates the lifetime of ProfileProgressTrack, ProfilePlayRings and StorageUsageRing. Navigator initially exposes a completed proxy while mounting; read actual status after that frame. Pending reveal starts after route completion. A child-route return cannot restart a settled chart. Same-account refresh retains existing successful chart bodies. Account changes remove that data. Linear and ring value changes continue from the current frame; all existing durations/easing and Reduced Motion remain.

StorageSummary receives selected measured bytes. Unknown categories keep unavailable labels and disabled selection. Unselected categories contribute zero to the ring; remaining measured selections sum to one, and an empty selection paints no sectors. Row byte sizes remain actual category measurements. Center and clear amount use selected bytes.

`shared/widgets/settings_request_feedback.dart` composes the existing password-sheet scrim, themed CircularProgressIndicator and ConfirmationToast without its success glyph. `page` layout leaves system inset plus existing Back-bar height uncovered. `body` layout overlays only the caller's region. Failure notification belongs to the owning page and is removed with it. Existing inline Retry remains actionable after failure. Linked sheets keep Cancel/Back available while their primary operation waits. A dismissed view does not claim that a submitted server mutation was rolled back; account-scoped confirmed completion refreshes the roster. Account replacement rejects stale results.

The loading/failure composition is provisional pending R-135. Existing deletion, logout and credential teardown flows retain their own confirmed-operation and cleanup guards. This repair does not silently relax those flows.

Regression coverage: `settings_chart_route_lifecycle_test.dart`, `settings_phase03_routes_test.dart`, `account_storage_screen_test.dart`, `account_responsible_break_test.dart`, `settings_avatar_plus_feedback_test.dart`. No new golden baseline or public DS variant is introduced.
