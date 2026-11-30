---
trigger: glob
description: "Localization and RTL rules for all Dart code and ARB files. Apply when editing any Dart file under lib or anything in l10n."
globs: "lib/**/*.dart, l10n/**, packages/design_system/lib/**/*.dart, apps/design_system_viewer/lib/**/*.dart, apps/design_system_viewer/l10n/**"
---
<!-- GENERATED from docs/agents/rules/l10n-rtl.md by tool/agents/sync_agent_files.dart. Do not edit; edit the source. -->

# Localization and RTL

- English ships first, Persian later. Code must already be correct in RTL: directional APIs only
  (`EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderRadiusDirectional`, `PositionedDirectional`, `TextAlign.start/end`).
- Physical left/right only with `// PHYSICAL: reason` (charts, media controls, sliders with a fixed physical meaning).
- Directional icons (arrows, chevrons, back/forward) mirror in RTL. The mirroring flag lives in the icon registry, not at call sites.
- No hard-coded user-visible strings. Fixed interface copy uses ARB keys with descriptions. Dynamic product content
  (titles, descriptions, slider copy, etc.) comes from the backend under its language contract, not duplicated ARB keys
  (D-184). Client-owned number/date formatting and bidi safety still apply.
- Persian interface copy uses clear, respectful written colloquial Persian (D-209).
  Keep short controls concise and use standard Persian spelling, punctuation and half-spaces.
  Preserve the approved meaning of legal copy.
- OTP uses the same Latin code and LTR cell order in both languages (D-209).
  Normalize Persian and Arabic-Indic input digits to ASCII before validation.
- Locale: provisional product default is `en` (D-065) until Persian is ready. `fa` stays supported. No picker yet.
- Dates, numbers and money go through `lib/shared/formatting` and `lib/shared/money` (Jalali and Persian digits for `fa`).
- Fonts: Outfit for Latin; Vazirmatn is bundled now as the provisional Persian fallback so Persian user text renders the same
  on iOS and Android.

## D-019 / D-020 migration

Apply to both new package/app Dart trees. Viewer ARBs live in apps/design_system_viewer/l10n; no dev strings belong in runtime.

## D-037–D-042 Entry foundation

D-065 supersedes D-041's fa default: product locale is en and themeMode is Dark until Persian is ready and the owner restores System. `fa` stays supported. No picker/preferences screen yet. D-044 supports product text through 2.0; App Bar text and Navigator labels alone use chromeTextScaleCap=1.3. PageScaffold inherits scale. Bootstrap exposes neutral wrapper/provider-override hooks, unused by production main. Optional host tools are isolated under removable dev_tools/; no app, package, pubspec, workspace or CI reference is allowed. D-019 retains the independent Viewer. No product main_dev or Inspector is authorized.
