# Settings Persian plan (phased)

Status: **approved by the owner 2026-12-15** (decisions 1-4 answered, D-505). P0 done the same day; P1 is next. Inputs: `01-frame-inventory.md`, `02-routes-and-flows.md`, `03-l10n-gap.md`, `05-frame-tracker.md`.

Goal: the 89 Settings & Menu FA frames (`21061:171287`) are built in the **existing** components, in Persian (RTL) and English (LTR) from one implementation, matched visually to Figma, with correct motion. Frame by frame: Persian → compare with Figma → fix → tick → next.

## 1. Principles and rules already decided

Source: `docs/RTL/01-rulebook.md` (R1–R19), `docs/agents/rules/l10n-rtl.md`, decisions D-497…D-504, owner reviews.

**One implementation (R1–R3, D-497).** One widget tree, no per-language screens or branches, no `languageCode == 'xx'` in widgets. Direction, script, digits, separators, calendar and font set come from `AppLocaleProfile`. A new language is a profile plus an ARB file.

**Direction (R4–R7).** Directional APIs only (`EdgeInsetsDirectional`, `AlignmentDirectional`, …); a physical left/right needs `// PHYSICAL: reason`. Mirrors: rows, start/end padding, text alignment, sliders, directional icons (registry flag `mirrorInRtl`, never flipped at the call site), badges on icons, shadows, horizontal gradients. Never mirrors: numbers, clocks and timers, non-directional icons, media controls, photos, logos, the status bar, KYC face-camera ticks (D-437). Latin-only inputs (email, password, username, OTP, codes, IBAN, phone) keep an LTR value and are aligned to the physical left (owner: phone always left; D-503).

**Text ownership (R8, D-498).** A server text shown exactly as received · B optional server label with an ARB default · C fixed interface copy in ARB only, every key in both ARB files with a `@description`. Persian copy is read from the FA Figma frame, never invented; standard spelling and ZWNJ. Server text is not re-digited (the streak-line case).

**Numbers, dates, mixed text (R9–R12).** Every visible number goes through `lib/shared/formatting` (Persian digits, `٬` grouping, `.` decimals). Inputs accept Persian, Arabic-Indic and ASCII digits and normalize before validation; the wire stays ASCII. Phones group while typing (D-503). Dates are Jalali in `fa`. Latin-digit exceptions: codes, order numbers, IBAN, usernames, device models. Persian typography: Kalameh, line height about 1.5, no negative tracking.

**Backend (R13–R15).** A screen is localized in the same change that connects it to the backend. `Accept-Language` goes out once from the transport; locale-dependent caches include the locale.

**Components (R18, ADR-DS).** FA values come from the Master `Language=EN|FA` variant and are selected inside the component; `Language` is never a widget parameter. Reuse first; no raw visual values, no new colors; a Figma difference that is not explained goes to `errata.md`.

**Flow (R19).** Localization never changes navigation. A difference between the FA arrows and the code flow is reported to the owner, not fixed.

**Owner review lessons (2026-12-14/15), now rules:** compare to the FA frame and its Figma variant before saying done (button fill, icon glyph and pill widths were wrong the first time); backend-supplied text is not changed by the app; text boxes follow the Figma width (e.g. 322); component widths hug content when Master says HUG; a disabled state keeps its own surface and label.

**Tests (R16–R17).** Screen tests run in `fa` RTL and `en` LTR, at 402 and at 320 with 2× text, Dark. `tool/check_architecture.dart` rejects new physical APIs and new `languageCode ==`; ARB key sets stay identical. No golden baselines unless the owner authorizes them.

## 2. Where each piece lives (architecture check)

Layers (ADR-DS-02, Architecture v1.3/1.4): **L1** `packages/design_system` (no product domain) · **L2** `lib/shared/widgets` (presentational, ≥2 users) · **Local** `lib/features/player_profile/src/presentation` (one owner). Settings is `lib/features/player_profile` (about 20k lines; screens in `presentation/`, row and surface widgets in `presentation/widgets/`).

Measured today: no physical-API hits in `player_profile` and no `languageCode ==` comparisons (the baseline is clean there); 95 `AppButton`, 13 `AppPageHeader`, 9 `AppTextField`, 5 `AppPasswordField`, 5 `AppBarAction`, 4 `AppRadioMark`, 3 segmented tabs, 2 `AppSheet`, 2 `AppOtpField` are already used. The Persian work therefore **extends these**, it does not create parallel versions.

| Need in Settings | Existing owner (reuse) | Level |
|---|---|---|
| Buttons, icon buttons, badges, status chips | `AppButton`, `AppIconButton`, `AppBadge`, `AppStatusChip` | L1 |
| Fields: text, password, OTP, search, switch, checkbox, radio | `AppTextField`, `AppPasswordField`, `AppOtpField`, `AppSwitch`, `AppCheckbox`, `AppRadio` | L1 |
| Sheets and dialogs, sheet route transition | `AppSheet` (`AppSheet.routeTransition`), `AppDialog` | L1 |
| App Bar, page header, segmented tabs, progress, dividers | `AppBarScaffoldAdapter`, `AppPageHeader`, `AppSegmentedTabs`, `AppProgressBar`, `AppDivider` | L1 |
| Rows, groups, headings, toast, request feedback | `list_row`, `choice_row`, `settings_page_heading`, `confirmation_toast`, `settings_request_feedback`, `settings_address_card` | L2 |
| Settings artwork and identity of source frames | `settings_source_artwork`, `settings_source_identity` | L2 |
| Settings-only surfaces (menu, profile, storage ring, face guide, address map chrome, password surfaces, theme picker, …) | `presentation/widgets/*` (69 files) | Local |
| Tokens | `lib/shared/tokens/generated/settings_*.g.dart`, `account_menu.g.dart`, `player_profile.g.dart` | generated |
| Digits, numbers, dates, phone | `lib/shared/formatting/*` (`digits`, `numbers`, `dates`, `phone_input`) | L2 |

Rules of placement for this work: (a) a fix to a **shared** behavior (a row, sheet, field, pill) is made once in its owner and all Settings screens inherit it; (b) a Persian-only difference is a Master FA variant inside the component, never a copy; (c) something used by two or more Settings screens that now lives in one screen file is promoted to `presentation/widgets` (or to L2 if another feature also uses it) before the second use is localized; (d) nothing is rebuilt inside a composite (Button, Badge, Progress, Divider, Radio/Switch stay the DS ones).

## 3. Phases

Each phase is one PR-sized unit; the next starts after the previous passes its gates and the owner has seen it. The order puts shared building blocks first, so later phases mostly reuse.

### P0. Foundation for Settings (docs and tooling, no UI change)
- Read-only Master/FA check of the components Settings uses (rows, switch, sheet, segmented tabs, toast, storage ring, field states): record FA variant differences and any `errata.md` items.
- Frame tracker (`05-frame-tracker.md`) and the side-by-side comparison harness: one capture test per phase that renders each route in `fa` at 402×874, Dark, next to the Figma screenshot (extends `p7_fa_figma_capture_test.dart`); fixtures only from fixtures, never fake product data in widgets.
- Convert the 474 missing keys into per-screen lists with the FA copy read from Figma (`figma-fa/settings-*.md`), so ARB entries are not typed from memory.
- The R17 guard (`tool/check_localization.dart`, run by `check_architecture`) already covers `lib/features`, so new physical APIs and `languageCode ==` in Settings fail the check. What is left is legacy: **8 language branches in 5 Account files** (`account_destinations.dart:892`, `account_menu_screen.dart:378`, `account_reference_pages.dart:26,33`, `account_responsible_usage.dart:155`, `account_settings_v2_body.dart:61,231,232`) that violate R1. Each is removed in the phase that owns the file (P1 menu and reference pages, P2 settings body, P4 responsible usage) and the legacy limit in the tool is lowered in the same commit.
- Comparison method (no generic harness): the emulator with the live backend and `adb screencap` at 402x874 Dark next to the Figma `get_screenshot` of the FA frame, as in the Home pass. States the emulator cannot reach (sheets with errors, keyboard, camera, map) use a per-screen capture test that writes to `build/` (never a golden). Evidence images go to `docs/RTL/setting/visual/`.
- Persian copy is extracted from Figma per phase, right before the phase (text nodes of that phase's FA frames, with node ids), into `docs/RTL/setting/figma-fa/<phase>.md`.
- Owner decisions needed (section 5).

### P1. Menu shell and profile pages (16 frames) — mostly verification
Account Menu (+Expand), Switch Account, Help & Support sheet, Sign Out sheet, Profile (+Expand), Edit Profile (+Keyboard, +Expand), Achievements, My Games, Invite Friends (+QR). Copy is already Persian; this phase is the first visual pass against the FA frames and fixes shared pieces (row, group, pills, avatar, sheet surface) that every later phase reuses. Expand frames that are taller in FA (Profile +105, Invite +196) are the wrap checks.

### P2. Settings hub, Appearance, Language, Sound & haptics (6 frames)
Settings list, theme picker, language list (see decision: switching), volume rows, haptic choices. Establishes the switch/segmented/choice-row behavior in RTL. Motion: switch thumb, volume slider fill from the right, choice press.

### P3. Data & storage, Devices, Privacy, Password & security, Two-step (22 frames)
Storage ring and category rows (digits, units, ring sweep direction), retention and size sheets, device cards and sign-out-session sheet, privacy audience sheets, change-password flow (current, reset, email/phone verify, new password, toast), two-step on/off and password sheet. Latin-only inputs follow the field rule; password strength rules already localized.

### P4. Linked accounts, Terms & Privacy, Responsible play (15 frames)
Link/Sign in/Disconnect sheets and the isolated browser hand-off, legal reader (document text is server text, rule A; only chrome is ARB), responsible play charts (week days, Jalali labels, Saturday first), daily limit sheet, limit reached, take-a-break sheet and timers (digit order stays LTR).

### P5. Addresses and Delete account (13 frames)
Address list, map page (controls and attribution placement in RTL, map gestures unchanged, provider text from the server), details and manual forms with keyboard states; deletion reason, confirm, code (empty, filled, error), deleted result. Code fields are Latin/digit inputs (D-498 style).

### P6. Identity verification (17 frames) — largest and last
103 keys. Intro, document type, tips, front/back camera, review, selfie and face camera (KYC ticks do not mirror, D-437), name and ID details forms (+Keyboard), date-of-birth wheel, Checking/Verified/In review/Rejected results. Camera surfaces and the face guide are Local widgets; motion is the highest risk (face check, result pulses).

### P7. Closeout
Full regression (root, DS, viewer), 320@2× pass on all 89 frames, motion audit table, registers (`decisions.md` entries, `errata.md`), docs update, list of items needing owner review (goldens, backend text), then the PR question.

## 4. Motion (what is verified per frame)

Motion values already exist as tokens and `HtmlJourneyTokens` / `button_motion.json`; Persian work must not change them, only their direction. Checked per frame: sheet enter/exit and scrim (reduced motion = instant), page entrance/return (directional slide mirrors with the layout if the app transition does; navigation itself is unchanged, R19), press feedback and hover on every active control, switch/segment/slider/progress/storage-ring animations (fill and sweep start at the start side), toast in/out, confetti/pulse effects under Reduced Motion, keyboard-open scroll (`reveal_focused_field`). Evidence: a short note per frame in the tracker (R-gate) and a widget test where the motion has a testable end state.

**Finding (2026-12-15, P1):** decision 2 needs no new code. Page transitions use `CupertinoPageTransitionsBuilder` (it slides with `Directionality`) and the Auth/Account `PageMotion` (`packages/design_system/lib/src/adaptive/page_motion.dart:141` negates the shift in RTL); sheets and the Account menu move vertically. Owner scope update 2026-12-15: only appearance, RTL and Persian now; animation is implemented but not tested yet; no backend connection; Settings behavior (sound, notifications, language, appearance) must work correctly inside the app, so those screens are checked for correct operation, not for server data.

## 5. Decisions needed from the owner (not guessable)

1. **Language screen.** AGENTS.md says switching comes later from Settings. Should the Language screen only show the current language (fa selected) or actually switch fa/en now? Recommendation: build the real switch behind the existing locale provider, because the frame needs a working selected state and every screen is already bilingual.
2. **Page transitions in RTL.** Keep the current slide direction (navigation unchanged) or mirror it with the layout? Recommendation: mirror, through the one app-level transition (`lib/app`), not per screen.
3. **Units and sizes** on Data & storage (`MB`, `GB`): Persian units copy comes from the FA frame; if Figma shows Latin units inside Persian text, we follow Figma.
4. **Legal documents and device/location text** are server text (rule A). Confirm the backend will provide Persian content; the app will not translate it.
5. Missing FA copy found in a frame (a label that exists in EN but not in FA) is reported to you, not invented.

## 6. Definition of done for one frame

1. Read the FA frame and its EN twin (read-only), list mirrors/non-mirrors and shared components.
2. Copy to ARB (both files, `@description`), numbers/dates through formatters; backend text untouched.
3. Directional layout, icon flags, Latin-only inputs aligned.
4. Run on the emulator/test at 402×874, Dark, Persian; compare side by side with the Figma screenshot; fix until size ±0 px, colors from tokens, text wraps like Figma.
5. Check the motion list in §4 for that frame; reduced motion.
6. Tests (deferred by the owner for now; run in one later pass): fa RTL and en LTR at 402 and 320@2×; `flutter analyze`, `dart format`, `check_architecture`, ARB parity. Then tick the six gates and the Done box in `05-frame-tracker.md`.

A frame that cannot match because Figma contradicts itself is not ticked: it goes to `errata.md` and to you.

## 7. Risks

- ~20k lines in one feature folder and several 1000+ line files (`account_destinations.dart` 2613, `account_reference_pages.dart` 1409): localizing in place is safe, but any extraction needed to avoid duplication follows rule (c) and is done in its own small commit.
- 474 new fa keys: copy accuracy depends on reading each FA frame; a review pass per phase is part of the gates.
- Locked files: `docs/design-system/architecture-standardization-master-plan/evidence/locked-files.md` lists files other agents change (Settings phase-08); check it before each phase.
- Camera, map and browser hand-offs cannot be fully verified on the emulator; they are marked as such in the tracker rather than ticked.
