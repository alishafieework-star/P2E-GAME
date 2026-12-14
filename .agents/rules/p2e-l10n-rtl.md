---
trigger: glob
description: "Localization and RTL rules for all Dart code and ARB files. Apply when editing any Dart file under lib or anything in l10n."
globs: "lib/**/*.dart, l10n/**, packages/design_system/lib/**/*.dart, apps/design_system_viewer/lib/**/*.dart, apps/design_system_viewer/l10n/**"
---
<!-- GENERATED from docs/agents/rules/l10n-rtl.md by tool/agents/sync_agent_files.dart. Do not edit; edit the source. -->

# Localization and RTL

Persian (`fa`, RTL) is the product default; `en` stays supported (D-497). The full rulebook with examples is
`docs/RTL/01-rulebook.md`; the Figma source is the Master page "RTL Rules · فارسی" `21039:158683`.
Rule ids R1–R19 below match the rulebook.

## One implementation (R1–R3)
- One widget tree for every language. No per-language screen, file or layout branch.
- Never compare `languageCode == '<xx>'` in widgets or shared widgets. Read the resolved locale profile
  (direction, script, digits, decimal and grouping marks, calendar, week start, font set). A new language is a new profile and
  a new ARB file, with no screen changes.
- The theme chooses the font by script: Latin = Outfit; Persian = Kalameh (D-207, D-497). Components do not pick a family.
  Latin inside Persian text falls back to Vazirmatn (same line height); Latin that Figma sets in Outfit (usernames with
  digits, codes) uses an explicit Outfit style.

## Direction (R4–R7)
- Directional APIs only (`EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderRadiusDirectional`, `PositionedDirectional`,
  `TextAlign.start/end`). A physical left/right needs `// PHYSICAL: reason` and must be a "never mirrors" item.
- Mirrors: row order and start/end padding, text alignment, sliders and carousels (first item on the right, pagination and
  progress fill from the right), directional icons (back, chevron, arrow, send), badge position on icons, shadows, horizontal
  gradients, Navigator order (Home on the right), banner art with text on it.
- Never mirrors: numbers and digit order, clocks and timers, non-directional icons, play and media controls, photos, game art,
  logos, the status bar, `®` after a studio name, KYC face-camera ticks (D-437), Price Tag position on game art.
- Icon mirroring lives only in the registry flag `mirrorInRtl`; call sites never flip icons.
- Inputs: label, hint, helper and error follow the locale. Only the typed value of a Latin-only field (email, password,
  username, OTP, codes, IBAN) is LTR; an empty field shows its hint at the start.

## Text ownership (R8, D-498)
- A. Server-authored text: shown exactly as received; never translated, transliterated, re-digited or replaced.
- B. Optional server label with a component default: server value when present and non-empty, otherwise the ARB default in the
  user's language. Codecs keep an omitted label as `null`, never `''`.
- C. Fixed interface copy: ARB only, every key in every ARB file with a `@description` in the template. A missing `fa` key is
  a defect. Vocabulary follows Figma (امتیاز, سکه, ریال, تبلیغ, توکن, گیگ; پلی‌استیشن, ایکس‌باکس, گوگل).
- Persian copy is clear, respectful written colloquial Persian with standard spelling and ZWNJ (D-209).

## Numbers, dates, mixed text (R9–R12)
- Every user-visible number goes through `lib/shared/formatting`: Persian digits in `fa` (D-049), grouping `٬`, decimal `.`
  for ratings and stats (D-497). Wire values are ASCII.
- All numeric and code inputs accept Persian, Arabic-Indic and ASCII digits and normalize with the shared
  `normalizeDigits` before validation and sending. Pure domain code keeps its own copy (D-055 allows no other core import).
- OTP (D-498): Persian digits in the cells in `fa`, Latin letter prefix, LTR cell order, ASCII value sent.
- Plus sign is written before the number; in RTL it renders on the right. Never force a plain number into LTR.
- Latin-digit exceptions (ASCII, Outfit, LTR unit): discount code, order number, IBAN, usernames with digits, device model,
  `@username`. Masked phone numbers start with LRM (U+200E).
- Dates: Jalali with Persian month names in `fa`, Gregorian in `en`, day-month-year in both; week starts Saturday in `fa`.
  Timers keep LTR digit order. Raw server timestamps are never changed.
- Text of unknown direction uses its first strong character (`contentTextDirection`); interpolated Latin values in ARB
  sentences are isolated with FSI/PDI.
- Persian typography: no negative letter spacing, multi-line line height about 1.5, no clipping of descenders.

## Backend and components (R13–R15, R18–R19)
- A screen is localized and mirrored in the same change that connects it to the backend.
- The transport sends `Accept-Language` from the app locale on every request; locale-dependent cache keys include the locale.
- Master components have `Language=EN|FA` variants. FA values come from the Master snapshot and are selected from the locale
  inside the component; `Language` is never a widget parameter.
- Localization never changes navigation; Figma/code flow differences go to the owner.

## Tests (R16–R17)
- Screen tests run in `fa` (RTL) and `en` (LTR), at 402 and at 320 with 2× text, Dark.
- `tool/check_architecture.dart` rejects new physical APIs without `// PHYSICAL:` and new `languageCode ==` comparisons;
  ARB files keep identical key sets and placeholders.

## D-019 / D-020 migration

Apply to both new package/app Dart trees. Viewer ARBs live in apps/design_system_viewer/l10n; no dev strings belong in runtime.

## D-037–D-042 Entry foundation

D-497 makes fa the product default (superseding D-065's en). themeMode stays Dark until the owner restores System. Language switching comes later from Settings. D-044 supports product text through 2.0; App Bar text and Navigator labels alone use chromeTextScaleCap=1.3. PageScaffold inherits scale. Bootstrap exposes neutral wrapper/provider-override hooks, unused by production main. Optional host tools are isolated under removable dev_tools/; no app, package, pubspec, workspace or CI reference is allowed. D-019 retains the independent Viewer. No product main_dev or Inspector is authorized.
