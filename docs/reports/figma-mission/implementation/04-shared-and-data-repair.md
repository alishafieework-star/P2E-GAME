# Shared and data repair — 2026-11-21

Read `03-repair-baseline.md`, the manifest and D-193–D-198 before this phase.
This work corrects the existing implementation; it is not a replacement app.

## Implemented

- Page requests are sequenced per placement. Loading Games and Apps concurrently no longer rejects one as stale. Same-placement supersession and account-clear checks remain.
- Repository detail reads map transport failures to `Result` and reject responses crossing an account clear. Mutation single-flight releases after a failed transport.
- A shared claim orchestration owns confirmed-only feedback, stable retry ids, wallet/quest invalidation, and Try Again/Close. Root, Games, Apps, Quest and Platform use that policy.
- The launch adapter resolves an authenticated server target before opening the existing HTML5 stage or installed-app adapter. Missing native apps produce an error confirmation. Production does not select the temporary resolver.
- Optional presentation DTOs now carry the source copy, original image URL, step panels, rewards and detail sections. The mock owns these values and supplies campaign modules to category pages.
- Category badge counts and reward amounts are independent. Server order and the wide Platform presentation are preserved.
- Manual banner paging uses payload length; no autoplay is added. Ready/claimed quests retain the milestone anatomy and use a separate full-width action instead of the Home countdown footer.
- Original category SVGs, source app/game icons and campaign artwork were read-only exported from Figma. Shared wallet Back/History/reward artwork is reused.
- Mission headers use the existing DS wallet chrome; History opens `/shop/history`. Campaign uses Back/Help chrome. Child pages respect bottom insets.
- Mission progress uses the source gradient, and decorative quest motion is isolated behind the existing visibility/lifecycle gate.
- AppDialog is explicitly rooted above nested navigation; Reduced Motion uses zero route duration. No Figma file was edited.

## Verification at this checkpoint

`flutter test --no-pub test/features/missions test/shared/widgets/mission_confetti_test.dart test/shared/widgets/confirmation_toast_test.dart` passed all46 tests before the final source CTA/copy edits. That run includes new concurrent-placement, stale-response and failed-single-flight regression tests. The final edits require another run; the result is recorded separately rather than implied by this checkpoint.

The Android live test now uses `integration_test/mission_live_test.dart` and the actual loopback API/auth/media stack. The driver writes screenshots and frame timing evidence under `implementation/live`. Its result is pending at this checkpoint.

## Acceptance still open

These changes are not a pixel-accuracy sign-off. Remaining work includes reviewing the live captures against each source frame, finishing incomplete list/detail anatomy and supported action/filter states, RTL/2.0x measurement coverage, then root/package/viewer checks. The deferred controls in the manifest remain deferred. New Mission Light has no source and is not claimed as a match.
