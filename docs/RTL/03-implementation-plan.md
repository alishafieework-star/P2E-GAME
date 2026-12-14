# Persian and RTL implementation plan: Onboarding, Login, Register, Home

Status: **plan revision 2, approved in principle by the owner (2026-12-14); implementation starts on the owner's go**.
Decisions: D-497 (C1–C5), D-498 (OTP display, text ownership). Rules: [01-rulebook.md](01-rulebook.md).
Second audit: [04-second-audit.md](04-second-audit.md). Figma FA check: [05-figma-fa-check.md](05-figma-fa-check.md).

Revision 2 adds: the Master FA snapshot as P1 step 0 (R18), the A/B/C text-ownership tagging and codec fix (D-498, G14, G15),
one shared digit normalizer (G16), Persian OTP display (G17), the flow differences F1–F4 as owner questions (R19), and the
visual twins for screens with no FA frame.
Gaps: [02-gap-audit.md](02-gap-audit.md). Figma was read only (Master `7P9rKyX2Qketzjwwah4peT`; the owner's links to
`bhvCKliwxvkI59IYMt0MpU` carry the same node ids).

Scope is only the five frames the owner linked. Everything else (Games, Missions, Shop, Account, Help Center) stays as it is
and is localized later when it is connected to the backend (R13).

## 1. Figma frames in scope

| Area | Figma section | FA frames | Current code |
|---|---|---|---|
| Onboarding | `21061:2236` | 1/3 `21061:2237`, 2/3 `21061:2273`, 3/3 `21061:2336` | `/entry/onboarding`, `lib/features/onboarding` |
| Login entry | `21061:2444` | Empty `21061:2445`, Remembered email `21061:2500`, Remembered phone `21061:2556`, Active field `21061:2612` | `/entry`, `auth_entry_screen.dart` |
| Phone login | `21061:3594` | Password Empty/Filled/Error `3595`/`3615`/`3635`, Forgot password Empty/Filled/Error `3676`/`3702`/`3728`, Welcome Back `3655` | `/entry/password`, `/entry/forgot-password`, `/entry/welcome-back` |
| Phone register | `21061:3754` | Verify Empty/Filled/Error `3755`/`3781`/`3807`, Username + Error/Not available/Available `3833`/`3847`/`3861`/`3882`, Create password Empty/In progress/Filled `3896`/`3950`/`4004`, Avatar `4058`, Notifications `4109`, All Set `4160` | `/entry/otp`, `/entry/username`, `/entry/create-password`, `/entry/avatar`, `/entry/notifications`, `/entry/all-set` |
| Email login | `21061:4215` | Password ×3 `4216`/`4236`/`4256`, Welcome Back `4276`, Forgot password ×3 `4297`/`4323`/`4349` | same routes as phone |
| Email register | `21061:4375` | Username ×4 `4376`/`4390`/`4404`/`4425`, Create password ×3 `4446`/`4500`/`4554`, Avatar `4608`, Verify email ×3 `4659`/`4685`/`4711`, Notifications `4737`, All Set `4785` | `/entry/verify` and the routes above |
| Auth extras | `21061:4840`, `4862`, `4884` | Login with Phone `4841`, Login with Email `4863`, Need Help `4885` | entry states, Help sheet |
| Home | `21036:2` | Home `21036:3`, Home expanded `21036:77` | `/home`, `lib/features/home` |
| Home overlays | `21061:4973` | Tour 1–13 `21061:5124`…`6372`, Story `6477`, Event Reel `6523`, Why This Ad `6570`, Streak Details `6674` | `lib/features/tour/.../home_tour.dart`, `home_story_screen.dart`, `home_reel_screen.dart`, `home_why_ad_sheet.dart`, `home_streak_sheet.dart` |

That is 69 FA frames in total (exact count from the Figma check, `05-figma-fa-check.md`). Per-frame Persian copy: `figma-fa/`.

## 2. Phases

Each phase is one PR, merged before the next starts. Phases P0–P2 change no screen layout; P3–P6 change one area each.

### P0. Rules into the canonical files (docs only, about half a day)

- Move R1–R19 into `docs/agents/rules/l10n-rtl.md`; run `dart run tool/agents/sync_agent_files.dart`.
- Update the "Languages" line in `AGENTS.md` (fa default, D-497) and the build-screen skill's "EN page" wording so agents read
  the FA frame together with the EN twin.
- Log the Figma questions in `errata.md` (§4 below).
- Tag every field of the Home and Auth contracts as A, B or C (D-498, G15) in `docs/api/home/` and
  `docs/reports/Backend/auth/`; each B field names its ARB default key.

### P1. Foundation (no visual change in `en`, about 3 days)

0. **Master FA snapshot (R18).** With the `p2e-figma-snapshot` skill, read-only: finish the FA component inventory
   (14 pages left, see `04-second-audit.md` §3), export FA variant values and FA text styles for the components used in scope,
   and set `design/figma/LATEST`. Generated tokens/specs gain the FA values; components select them from the locale.
   The frame copy is already extracted (`figma-fa/`); the remaining component pages are read from the owner's draft.
1. **Locale profile (R2).** Add `AppLocaleProfile` in `lib/core/l10n/`: direction, script, digit system, decimal and
   grouping marks, calendar, week start, weekday labels. Resolved once from the app locale and exposed through a context
   extension and a provider. Tests for `en` and `fa`.
2. **Formatters.** Move `lib/shared/formatting/{digits,numbers,rewards,dates}.dart` onto the profile:
   Jalali dates with Persian month names through the existing `shamsi_date` dependency (G3), `.` decimal for ratings and
   compact counts (G7, C4), Saturday week start. Wire values and parsing stay ASCII.
3. **Typography by script (R3, C3).** Register Kalameh 400/500/600/700 in `packages/design_system/pubspec.yaml`. The DS
   theme picks the family set from the locale: Latin = Outfit; Persian = Kalameh with Outfit as fallback (Kalameh "Non English"
   has no Latin glyphs, so Latin runs and code digits fall to Outfit, as Figma wants). Replace the `persian` flag inside the
   11 shared widgets and the DS specs (`app_bar_spec`, `badge_spec`, `field_spec`, `navigation_spec`, Price Tag) with the theme
   value. Persian metrics follow the FA text styles read from Master (line height ≈ 1.5, no negative tracking, R12); only
   Persian pixels may change.
4. **Language on the wire (R14, R15).** `JsonHttpTransport` sends `Accept-Language` from the app locale on every request;
   remove the per-repository headers in Games. Add the locale to Home cache keys.
   Home codec keeps omitted optional labels as `null` (G14); presentation applies the ARB default for B fields
   (Reel CTA, story title/text, streak title/line, quest title).
   One shared `normalizeDigits` replaces the two Auth copies (G16).
5. **Guards (R17).** Extend `tool/check_architecture.dart` with the physical-API rule and the `languageCode == '…'` rule
   (existing hits go into `tool/architecture_baseline.json`, so only new code is blocked), and add an ARB parity check.

### P2. Switch the default to Persian (about 1 day)

- `appLocale` returns `fa` (G1, C1); remove the D-065 comment. `en` stays in `supportedLocales`.
- Tests that pump the full app without a locale (6 files) get an explicit locale; add a shared `pumpInBothDirections`
  test helper (fa RTL and en LTR, 402 and 320 at 2×, Dark).
- From here on, the app opens in Persian. Screens outside the scope already have partial Persian copy; their 485 missing keys
  show English until each screen is connected (R13). This is visible in Account (472 keys).

### P3. Onboarding `21061:2236` (about 1 day)

- Copy: the three titles, bodies, Skip, Next and Start from the FA frames into `app_fa.arb`. Transliterated game names in the
  art follow the Figma vocabulary (سیفو، ۹ پادشاه).
- Mirroring checks: Skip at the end (top-left); pagination active dot on the right and filling from the right; quest step
  node on the right and reward pill on the left; podium 2nd place on the right and 3rd on the left; timer `۰۶:۴۷` keeps LTR
  digit order; game art not flipped.

### P4. Login entry `21061:2444` and Need Help (about 1 day)

- Social buttons in RTL order (PlayStation at the start) with Persian labels (پلی‌استیشن، ایکس‌باکس، گوگل) (G9).
- Welcome-bonus pill: crown at the start, `+۳٬۵۰۰ امتیاز`, label (R9 plus-sign rule).
- Identifier field: label and hint at the start; typed email or phone stays LTR (R7, G11).
- Remembered account card: avatar at the start, "تغییر" at the end; phone shown with Persian digits.
- Legal line with both links in Persian.

### P5. Register and login flows `21061:3593` (about 3 days)

- All 49 frames: copy, error and helper text from FA frames; password rules list; username availability states.
- Back arrow at the start, pointing right (registry `mirrorInRtl`).
- Phone number in the OTP subtitle with Persian digits and no spaces.
- OTP cells (D-498): Persian digits in `fa`, Latin letter prefix, LTR order; typed Persian or Arabic-Indic digits are
  normalized; the sent code is ASCII. All numeric inputs use the one shared `normalizeDigits` (G16).
- Screens with no FA frame use a visual twin (F2, F3 in `04-second-audit.md`): Set a New Password → FA Create Password
  frames; code sign-in → FA Verify frames.
- Navigation stays as in the code (R19); F1–F4 go to the owner as questions.
- Avatar grid, notification permission and All Set / Welcome Back pages, including the bonus amounts.

### P6. Home `21036:2` and overlays `21061:4973` (about 3 days, after the other Home thread lands)

- App bar: avatar at the start (right), bell and balances toward the end; balances with Persian digits and `٬`.
- Stories, event slider, sponsored, recommended, reels, multiplayer, competition and missions sliders all start on the right;
  pagination and slider timer fill from the right (R5).
- Price Tag on game art stays top-right with crown and number only (`۲۵۰+`).
- Daily streak: Saturday on the right, Persian weekday letters (ش ی د س چ پ ج).
- Mission card countdown `۰۰:۰۶:۴۷:۴۹` keeps LTR order.
- Navigator bar: Home on the right.
- Home tour: all 13 stops exist in code (EN and FA Figma also have 13). Align the Persian tour copy with Figma, for example step 13 `بقیهٔ بخش‌ها اینجاست` (G19).
- Tour 1–13, Story, Event Reel, Why This Ad and Streak Details sheets in Persian and mirrored; story/viewer gradients
  checked (G12). Home missing keys `homeBalanceMasked`, `homeBalanceHidden` added.
- Text ownership (R8, D-498): A fields rendered as received; B fields use the server value or the ARB default in the
  user language; C fields ARB only.

### P7. Verification and report (about 1 day)

- `dart format`, `flutter analyze`, `flutter test` in the root, `packages/design_system` and `apps/design_system_viewer`;
  `dart run tool/check_architecture.dart`; agent-file sync check.
- Paired fa/en captures of every in-scope screen (not goldens unless the owner authorizes them), compared with the FA frames.
- A report in `docs/RTL/07-implementation-report.md` with what passed, what differs from Figma and why.

Rough total: about 13 working days, Home last. P1 step 0 depends on the Figma call limit.

## 3. Rules every phase follows

- One widget tree for every language (R1); no `languageCode == 'fa'` in new code (R2).
- Figma FA frame decides appearance; where it contradicts itself, log an erratum and ask (AGENTS.md).
- Design System components read the locale like they read the theme; `Language` is never a widget parameter.
- No backend change; Home and Auth contracts stay as documented in `docs/api/`.
- At most two helper agents at a time.

## 4. Questions for the owner and designer

- **Q1 (answered, D-498).** OTP cells show Persian digits in `fa`; the sent code is always ASCII.
- **Q2 (designer, erratum).** The rules page says mobile numbers have no spaces, but the remembered-phone card
  `21061:2556` shows `+۹۸ ۹۱۲ ۸۲۷ ۹۵۰۳` with spaces. The OTP subtitle `21061:3807` has none.
- **Q3 (designer, erratum, open as E-162).** FA Price Tag hides the unit; FA text clips at the start edge without an ellipsis.
- **Q4 (owner, flows, R19).** F1–F4 in `04-second-audit.md` §2: the Figma flow arrows differ from the code in the order of
  email verification, the forgot-password end, code sign-in and Need Help. The localization keeps the code flow until you decide.
- **Q5 (designer, erratum).** Medium Button Gradient FA is 126px wide while the other FA buttons are 138px.
