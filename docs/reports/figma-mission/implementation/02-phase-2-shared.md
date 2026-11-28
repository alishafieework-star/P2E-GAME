# Phase 2 — shared motion, dialog, filter, toast and confetti

## خلاصه برای مالک

شدت: medium. اجزای مشترک فاز ۲ ساخته شدند و تست‌شان سبز است. صفحه‌های Mission هنوز ساخته نشده‌اند.

Confetti جدید ۲۰۰ ذره و سه ناحیهٔ پرتاب دارد و نسخهٔ Auth و Receipt را عوض نمی‌کند. Toast پایین صفحه، Dialog و Filter sheet هم اضافه شدند. بستن Dialog با لمس پس‌زمینه هنوز کامل نیست؛ دکمهٔ داخل Dialog کار می‌کند.

## What landed

- `design/engineering/mission_motion.json` and generated `MissionMotion` (D-198). Durations are not written as feature literals.
- `MissionConfetti` uses the line-7029 field: 200 particles, side and top launch zones, drag, gravity and the 900ms fade inside 4600ms. `JourneyConfetti` and the receipt burst were not edited.
- `ConfirmationToast` rises, holds 2400ms, fades 300ms, and a newer message replaces the previous one.
- `AppDialog` (`dialog.app`) is the provisional `.w-dlg` container. Its entrance fades over 320ms and the route reverse duration is 280ms.
- `AppFilterSheet` (`filter.sheet`) keeps a draft. Clear restores defaults. Apply is the only path that returns the selection.
- Viewer category “Mission overlays” opens both.
- Contracts: `docs/design-system/contracts/app_dialog.md` and `app_filter_sheet.md`.

## Tests

| Command | Result |
|---|---|
| `flutter test test/shared/widgets/mission_confetti_test.dart test/shared/widgets/confirmation_toast_test.dart` | passed |
| `flutter test test/sheets/mission_overlays_test.dart` in the design system package | passed |
| `dart run tool/check_architecture.dart` | the same eight baseline findings, no new one |

No new golden baseline was created.

## Still open in this phase

- Tapping the dialog scrim does not dismiss it. A full-screen listener stole taps from the action button, so the scrim is visual and the action button remains tappable. Page content underneath stayed blocked in the widget test.
- The dialog scale 0.92 is recorded in the token source. The running transition is a fade, because the spring curve drove opacity above 1.
- Mission category, task and quest cards are not built yet.
- Light remains deferred (E-134).
