# Persian and RTL gap audit (Login, Register, Home first)

Date: 2026-12-14. Read-only audit of the working tree on `feat/games-settings-and-survey-followups` (uncommitted
changes included). No code was changed. Rule ids refer to [01-rulebook.md](01-rulebook.md).

## Summary

The base is in good shape: Flutter gen-l10n with `en` and `fa` already works, layouts mostly use directional APIs, the icon
registry already carries `mirrorInRtl`, digit normalization and Persian-digit formatters exist, and many tests already run
in `fa`. What is missing is the switch to Persian as default, a single locale profile instead of scattered `'fa'` checks,
the Jalali calendar, the active Persian font, the locale header on Home/Auth requests, and automated guards.

| # | Gap | Rule | Severity | Where |
|---|---|---|---|---|
| G1 | App locale is hard-coded to `en` | C1 | high | `lib/app/app.dart:34-38` (`appLocale` returns `Locale('en')`, D-065) |
| G2 | 40 `languageCode == 'fa'` checks; 11 shared widgets pick their own font with it | R2, R3 | high (scalability) | `lib/shared/widgets/{bottom_cta,choice_row,countdown,details_card,game_list_row,leaderboard_row,list_row,price_tag,signed_in_account_card,stat_tile,verify_status}.dart`, `lib/shared/formatting/{digits,numbers,rewards}.dart`, `lib/features/player_profile/...` |
| G3 | Dates show English month names with Persian digits; Jalali is "out of scope" in code | R10 | high | `lib/shared/formatting/dates.dart:18-37`. `shamsi_date` is already a dependency (only `solar_birth_date.dart` uses it). Conflicts with D-208. |
| G4 | Home and Auth requests carry no `Accept-Language`; only Games repositories add it, each by hand | R14 | high (server sends Persian only today) | `lib/app/platform/json_http_transport.dart`, `lib/features/home/src/data/remote/*`, `lib/features/auth/src/data/remote/users_api_client.dart` |
| G5 | Home cache keys are not locale-scoped | R15 | medium | `lib/features/home/src/data/remote/api_home_repository.dart:49,87` |
| G6 | Kalameh is staged but not registered; licence field is empty | C3, R12 | medium (visual) | `packages/design_system/assets/fonts/kalameh/`, `packages/design_system/pubspec.yaml` (only Outfit, Vazirmatn, JetBrains Mono) |
| G7 | Rating/compact decimals use `٫`; Figma uses `.` | C4, R9 | low | `lib/shared/formatting/numbers.dart:21,34` |
| G8 | 485 ARB keys missing in `fa` (472 Account, 7 Shop, 2 Home, 2 Legal, 2 Session); 400 template keys without description | R8 | medium (Home: `homeBalanceMasked`, `homeBalanceHidden`) | `l10n/app_en.arb` 2001 keys, `l10n/app_fa.arb` 1516 keys |
| G9 | Persian values that stay Latin against the Figma vocabulary | R8 | low | `authPlayStation`, `authXbox`, `authGoogle` (Figma FA: پلی‌استیشن، ایکس‌باکس، گوگل), onboarding game names `onboardingGameSifu`, `onboardingGameKings` (Figma: سیفو، ۹ پادشاه). 39 such values in total; most are placeholders only and are fine. |
| G10 | No automated directional-API check, although D-005 promised one | R17 | medium | `tool/check_architecture.dart` has no physical-API or `'fa'` rule |
| G11 | Identifier field is left-aligned in every state | R7 | low, to confirm | `lib/features/auth/src/presentation/auth_entry_screen.dart:353-355`. Figma FA `21061:2444` shows the hint on the right. |
| G12 | Diagonal story-ring and viewer gradients use physical `topLeft → bottomRight` | R5 | low, to confirm | `lib/features/home/src/presentation/widgets/home_story_tile.dart:165`, `home_viewer_chrome.dart:268`. Figma: horizontal gradients mirror. |
| G13 | Missing directional icon for "send message" | R5, R6 | low (Help Center, not in first scope) | Registry has 8 mirrored icons (arrow/chevron/arrow-drop left and right); no send icon exists in the 104-icon set. |
| G14 | Home codec turns omitted optional labels into `''`, so no ARB default can apply (kind B, D-498) | R8 | medium | `lib/features/home/src/data/remote/home_codec.dart`: reel `button` (line 235) becomes an empty Reel CTA (`server_viewer_items.dart:19`); story `title`/`text`, reel `caption`, streak `title`/`line` (157-158, 226, 252-253). Section titles already follow the B pattern (`server_home_body.dart:370-382`). |
| G15 | Contract fields not yet tagged A/B/C | R8 | medium | `docs/api/home/`, `docs/reports/Backend/auth/`: no field says who owns its language. |
| G16 | Three copies of digit normalization | R9 | low | `lib/shared/formatting/digits.dart`, `lib/features/auth/src/domain/identifier.dart:30-37`, `lib/features/auth/src/domain/player_sms_code.dart:100-105` (all handle Persian and Arabic-Indic; the duplication is the risk). |
| G17 | OTP cells show ASCII digits in `fa`; Figma FA shows Persian (D-498) | R9 | low | OTP cell rendering in `lib/features/auth/src/presentation/otp/` and the DS OTP cell. |
| G18 | DS components do not read the Figma `Language=FA` variant values | R18 | medium | Only Badge, Field, App Bar, Navigator and Price Tag switch on Persian, and only for the font. The FA variant list is in `04-second-audit.md`. |

## What already complies

- gen-l10n setup: `l10n.yaml`, template `app_en.arb`, output `lib/l10n/generated`, `nullable-getter: false`.
- Directional APIs: zero `EdgeInsets.only(left/right)`, `EdgeInsets.fromLTRB` and `BorderRadius.only` in `lib/features`,
  `lib/shared`, `lib/app`. One `TextAlign.left` and the physical alignments found carry `// PHYSICAL:` or are geometry
  (perspective turn in `home_event_banner.dart`, tour anchors). 42 `// PHYSICAL:` annotations in total.
- Icon mirroring: `AppIcon` uses `matchTextDirection: definition.mirrorInRtl`.
- Digits: `normalizeDigits` and `localizedDigits` in `lib/shared/formatting/digits.dart`; mixed-script direction helper
  `contentTextDirection`.
- Tests: 49 test files already pump `Locale('fa')`; Login, OTP, password, username, All Set and Home have Persian cases
  (see `docs/reports/persian-auth-home-implementation.md`).

## Figma notes to confirm with the designer (errata candidates)

1. The rules say "mobile numbers without spaces", but the FA Login frame `21061:2444` shows `+۹۸ ۹۱۲ ۸۲۷ ۹۵۰۳` with spaces.
2. The FA OTP cells were seen only at thumbnail size. D-209 keeps the code Latin and LTR; check the FA OTP frame before the
   Register work and log an erratum if it differs.
3. E-162 is still open (FA Price Tag hides the unit, start-edge clipping without ellipsis, wrapped rank).

## Order of work

Superseded by the detailed [03-implementation-plan.md](03-implementation-plan.md). Short form:

1. Foundation, no visual change: locale profile (G2), Jalali and decimal formatters (G3, G7), locale header and cache key
   (G4, G5), guards (G10). One PR.
2. Switch the default to `fa` (G1) together with Kalameh if the licence is ready (G6).
3. Login and Register against `21061:2444` and `21061:3593` (G9, G11, Figma notes 1–2).
4. Home against `21036:2` and `21061:4973` (G8 Home keys, G12).

Note: another thread is editing Home and Welcome on this branch. Steps 3 and 4 should start after that work lands.
