# Phase 0 — Mission handoff and baseline

## خلاصه برای مالک

شدت: medium. فاز ۰ ثبت شد و هیچ صفحهٔ Mission ساخته نشد.

تصمیم‌های D-193 تا D-198، خطاهای Figma با شمارهٔ E-133 تا E-135، و درخواست‌های R-113 و R-114 در رجیستر رسمی نوشته شدند. ظاهر ریشه، فریم Expand است. Light جدید ساخته نمی‌شود. History همان صفحهٔ موجود فروشگاه است. Claim All، تیکت، ادامهٔ QA، و مقصدهای معوق ساخته نمی‌شوند و کنترل معوق disabled می‌ماند.

هش HTML دوباره برابر همان مقدار قبلی بود. دسترسی Figma در این نوبت فقط خواندنی بود و فقط دو فریم History و Campaign را که تصویر محلی نداشتند گرفت. هشت خطای قدیمی معماری همچنان برقرارند و پنهان نشدند. تست محصول، Live و Performance در این فاز اجرا نشد.

## Outcome

Phase 0 passes its own exit bar: every M01–M62 row has a status, every active page has a visual authority, and no unresolved destination was turned into a route. Phases 1–8 are not started. No product Dart file was edited.

## What this turn verified

| Check | Result |
|---|---|
| HTML SHA256 of `docs/Sample/P2E - v2.0.html` | `EC44978BC1EE768610D90DE58C33EB1642215D19FF6EA0968104C8A9F1EF3009` |
| `P2E - v1.0.html` | different hash; not the Mission reference |
| `Mission Card.html` | different hash; not the Mission flow reference |
| Worktree | 385 short-status entries on `feat/html5-game-stage`, ahead 1. None were reverted |
| `dart run tool/check_architecture.dart` | exit 1, eight findings, listed below |
| Figma | read-only `get_screenshot` for `19004:19090` and `19191:23569` after `create_session`. No write tool was called |
| HTML execution | not done |
| `flutter analyze` / `flutter test` | not run |

## Architecture baseline

These eight findings were already present. They are not Mission regressions and were not edited:

1. `lib/app/startup/splash_overlay.dart` — `dart:io` outside core/app/platform
2. `lib/features/auth/src/data/remote/users_api_client.dart` — features import `app/platform/agent_debug_log.dart`
3. same file — data layer dependency outside domain/backend/core
4. `lib/features/auth/src/presentation/auth_entry_controller.dart` — features import `agent_debug_log.dart`
5. `lib/features/auth/src/presentation/auth_otp_controller.dart` — features import `agent_debug_log.dart`
6. `lib/features/auth/src/presentation/auth_otp_screen.dart` — features import `agent_debug_log.dart`
7. `lib/features/auth/src/presentation/otp/player_otp_input.dart` — features import `agent_debug_log.dart`
8. `lib/shared/widgets/scroll_debug_log.dart` — `dart:io` outside core/app/platform

A later cleanup must be separate from Mission feature changes. The checker and its tests stay as they are.

## Code baseline that phase 1 inherits

- Missions tab index still builds `TabPlaceholder`. `AppLocations.missions` is `/missions`.
- `lib/features/missions` exposes quest board reads used by Home. `QuestsRepository.board()` stays. No parallel `mission` module.
- `/quest/:id` still builds `DetailPlaceholder`.
- `/shop/history` already exists. Mission History is reuse of that route and frame `19004:19090`.
- `tool/fake_backend/server.dart` already dispatches games, shop and auth. Mission handlers are not added yet.
- Codebase-memory has no index for this repository. Structural checks used the files above.

## Visual snapshot

Limited snapshot: `snapshot/2026-11-21_mission-scope/manifest.json`.

This is not `design/figma/LATEST`. That canonical design-system pointer is still absent. Do not point token generators at this Mission folder.

This turn downloaded two read-only PNGs:

| Node | Rendered size | SHA256 | Reading |
|---|---|---|---|
| `19004:19090` | 402×874 | `3B75537B6FA6AD505C7513A2C2345F2C5B7017F807B3C12BEF3D83480C6AA433` | Existing shop History. Confirms reuse. The status-bar chrome is not app content. |
| `19191:23569` | 402×1180 | `6C50E9B47BF5E235F6CF5EABC1E590AAC48E459271272937DB2D99281A123AF0` | Campaign in the Join state. Continue is a later state of this page, not a second route. |

The help control on the Campaign frame has no approved destination. It stays disabled (D-194). It does not open M10.

Other active frames use the discovery PNGs already in `figma-live/`. Their hashes are in the snapshot manifest. They were not re-downloaded in this turn.

## Owner conflicts locked here

- Compact versus Expand: Expand wins (E-133).
- Claim failure frame is a full-screen Back / Try Again page. The product is a modal with Try Again / Close (E-135). Content copy and the reward row remain the frame reference. Contact support is not added.
- Continue uses the content width of `19191:23569`. Pixel measurement is phase 4. This report does not claim the button is screen-edge bleed.
- System status bar and home indicator in the new screenshots are device chrome.

## Registers

D-193 scope, D-194 deferrals, D-195 feedback and actions, D-196 routes, D-197 temporary HTTP, D-198 motion. E-133, E-134, E-135. R-113, R-114. `docs/agents/rules/features-screens.md` points at the manifest.

## Phase 0 item status

| Item | Status |
|---|---|
| M01–M62 each have a status | pass — `coverage-m01-m62.md` |
| Active page visual authority | pass — `manifest.md` |
| Probable edges left undecided | pass — deferred rows stay deferred |
| HTML hash | pass |
| Architecture baseline recorded | pass |
| Limited versioned snapshot | pass |
| Canonical DS `LATEST` | still absent; not invented |
| Motion tokens generated | not started; phase 2 |
| Product implementation | not started |

## Next phase

Phase 1 may add models, the repository, providers, one shared fake handler and account-isolation tests. It may not build screens, and it may not connect production to `/v1/missions/*`.
