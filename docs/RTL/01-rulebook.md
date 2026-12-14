# Persian and RTL rulebook

Status: **approved by the owner on 2026-12-14 (D-497)**. Choices C1–C5 below are decided.
Rules R1–R19 move into `docs/agents/rules/l10n-rtl.md` in plan step P0 (then `dart run tool/agents/sync_agent_files.dart`).
The owner choices are recorded as D-497. Implementation plan: [03-implementation-plan.md](03-implementation-plan.md).

Sources read for this proposal (all read-only):

- Figma Master `7P9rKyX2Qketzjwwah4peT`, page "RTL Rules · فارسی" `21039:158683`. The owner's link points to
  `bhvCKliwxvkI59IYMt0MpU`; the same node ids and the same text exist in Master, so Master stays the value source (ADR-DS-01).
- FA frames: Onboarding `21061:2236`, Login entry `21061:2444`, Register and login flows `21061:3593`,
  Home `21036:2`, Home overlays and tour `21061:4973` (screenshots only, no values extracted yet).
- Existing decisions D-005, D-006, D-049, D-050, D-065, D-184, D-206, D-207, D-208, D-209, D-437 and the earlier reports
  `docs/reports/persian-rtl-phase1.md` and `docs/reports/persian-auth-home-implementation.md`.

The gap list for the current code is in [02-gap-audit.md](02-gap-audit.md).

## 0. Owner choices (approved, D-497)

| # | Choice | Decision |
|---|---|---|
| C1 | Default language | `fa` for every install and every OS locale. `en` stays supported. Supersedes D-065 (en default) and the English-default clause of D-206. |
| C2 | Language picker | Keep D-206: the user can switch later in Settings; no first-launch picker. Until Settings ships it, the default is fixed. |
| C3 | Kalameh | Activate Kalameh (D-207) now. The owner adds the project licence to `FontLicense.txt` later. |
| C4 | Decimal mark | Follow Figma: ratings and statistics use `.` (۴.۴), not `٫`. Thousands use `٬`. This changes the current formatter. |
| C5 | Digits | Keep D-049: digit conversion stays in the product formatter, not in a "FaNum" font. Figma's "Kalameh FaNum converts digits" is a design-tool shortcut; the code result is the same. |

## 1. One implementation for every language

**R1. One screen, one widget tree.** No `*_fa.dart` screen, no `if (persian) ... else ...` layout branch, no duplicate widget per
language. A screen is correct in every supported locale because it uses directional APIs, ARB copy and locale-aware formatters.

**R2. Language is a profile, not a string comparison.** Widgets and shared widgets never compare `languageCode == 'fa'`.
They read one resolved locale profile (proposed name `AppLocaleProfile`, in `lib/core/l10n` or the DS theme) that carries:
text direction, script (Latin / Arabic), numeral system, decimal and grouping marks, calendar, week start, weekday labels and
the font family set. Adding a language later (for example Arabic or Turkish) means adding one profile and one ARB file, with
no screen changes. Formatters take the profile, not a language code.

**R3. Typography is chosen by the theme.** The DS theme builds its text theme from the profile's script. Components do not
pick a family themselves (today 11 shared widgets do). Latin keeps Outfit; Persian uses Kalameh (C3).

## 2. Directionality

**R4. Mirror by default, through directional APIs only.** `EdgeInsetsDirectional`, `AlignmentDirectional`,
`BorderRadiusDirectional`, `PositionedDirectional`, `TextAlign.start/end`, `Row`/`Wrap`/`ListView` without a forced
`textDirection`. "Start" means right in Persian. A physical value needs `// PHYSICAL: reason` (existing rule) and must be one of
the "does not mirror" items in R5.

**R5. What mirrors and what does not (Figma `21039:158683`).**

| Mirrors in RTL | Never mirrors |
|---|---|
| Order of items in every row, start/end padding | Numbers and digit order, clock and timer `۰۰:۰۶:۴۷:۴۹` |
| Text alignment (to the right) | Non-directional icons: search, bell, crown, controller, lock, check |
| Sliders and carousels: first card on the right, continue left; pagination and progress fill from the right | Play button and media controls (play triangle always points right) |
| Directional icons: back, chevrons, arrows, send-message | Photos, game art, logos |
| Badge position on an icon, shadows, horizontal gradients | The OS status bar |
| Navigator bar order: Home on the right | `®` after the studio name (left of the name in an RTL row) |
| Banner art that has text on it (Figma layer `Art (RTL flip)`) | KYC face-camera ticks (D-437) |
| | Price Tag on game art stays top-right, as in EN |

**R6. Icon mirroring lives in the registry.** `mirrorInRtl` in the icon registry is the only switch (`AppIcon` applies
`matchTextDirection`). Call sites never flip an icon. A new directional icon gets `mirrorInRtl: true` in its registry source.

**R7. Input fields.** The field, its label, hint, helper and error follow the locale (right-aligned in Persian). Only the
*typed value* of a Latin-only field (email, password, username, OTP, discount code, IBAN) is LTR. An empty LTR field still shows
its hint at the start (right) side; alignment changes only once a value is typed. The keyboard type does not change by locale.

## 3. Text, numbers and dates

**R8. Copy ownership: three kinds of text (D-184, D-208, D-498).**

| Kind | Who chooses the language | Client rule |
|---|---|---|
| A. Server-authored text (titles, descriptions, game names, banners, quest titles, server error text the contract marks as user-facing) | The server, from `Accept-Language` (R14) | Shown exactly as received. Never translated, transliterated, re-digited or replaced by ARB. |
| B. Optional server label with a component default (a section title, a CTA or "view all" label, a badge text the server may omit) | The server when it sends a value; otherwise the user's app language | Non-empty server value wins; when the field is absent or empty, show the component's ARB default in the user's language. The codec keeps an omitted label as `null`, never `''`, so the default can apply. |
| C. Fixed interface copy (buttons, hints, errors mapped from codes, units, empty states) | The user's app language | ARB only. Every key exists in every ARB file with a `@description` in the template. A missing Persian key is a defect, not a silent English fallback. |

- Every field of a screen's contract is tagged A, B or C in the screen's API note (`docs/api/<area>/`) before the screen is
  localized. A B field names its ARB default key.
- The backend will add more languages later. The client therefore never assumes server text is Persian; it renders whatever
  the server returns with R11 direction handling.
- Brand and platform names in C follow the Figma vocabulary (پلی‌استیشن، ایکس‌باکس، گوگل; امتیاز for pts, سکه for Coins,
  ریال for IRR, تبلیغ for AD, توکن for T, گیگ for data packs).
- Persian copy style: written colloquial, respectful, with standard spelling and half-spaces (ZWNJ) (D-209).

**R9. Numbers go through the formatter, never through a font or string concatenation.**

- Persian digits ۰–۹ for every user-visible number in `fa` (D-049). Wire values are always ASCII.
- Input: every numeric or code field accepts Persian (U+06F0–06F9), Arabic-Indic (U+0660–0669) and ASCII digits and
  normalizes them to ASCII before validation and before sending, through the one shared `normalizeDigits`
  (today there are three copies: `lib/shared/formatting/digits.dart`, `auth/src/domain/identifier.dart`,
  `auth/src/domain/player_sms_code.dart`).
- OTP (D-498): the cells display the locale's digits (Persian in `fa`); the letter prefix stays Latin; cell order is LTR in
  every locale; the sent code is ASCII.
- Grouping `٬`; decimal `.` for ratings and stats (C4).
- Plus sign: write it logically before the number (`+۲۵۰`). In an RTL paragraph it renders on the right (`۲۵۰+`), as Figma
  shows. Never wrap a plain number in forced LTR, which would move the sign to the left.
- Latin-digit exceptions (stay ASCII and Outfit, forced LTR as one unit): discount code, order number, IBAN, usernames with
  digits, device model, `@username`. (OTP is no longer in this list, D-498.)
- Masked phone numbers start with an LRM (U+200E) so their groups do not reorder.

**R10. Dates and time (D-208).** `fa` uses the Solar Hijri (Jalali) calendar, Persian month names and Persian digits; `en`
uses Gregorian. Order is day, month, year in both. The week starts on Saturday in `fa` and is laid out from the right
(ش ی د س چ پ ج). Durations and timers keep LTR digit order. Raw server timestamps are never changed; only display is.

**R11. Mixed-direction text.** A text run whose direction is unknown (user names, game names, server strings that can be Latin)
uses the first strong character (`contentTextDirection` in `lib/shared/formatting/text_direction.dart`) for its paragraph
direction; its alignment still follows the layout. Interpolated values inside ARB sentences are isolated with
FSI/PDI (U+2068 / U+2069) when they can be Latin.

**R12. Persian typography rules (Figma).** No negative letter spacing on Persian. Multi-line Persian line height ≈ 1.5
(16/24, 14/22, 12/18), smallest size 9. Text boxes never clip descenders or dots (no fixed-height text frames). At least 4 between
stacked text lines; pills keep at least 2 vertical padding, equal top and bottom. The final metrics are reviewed when Kalameh is
activated (D-207); until then the Latin tokens are used and the difference is recorded, not patched with overrides.

## 4. Backend-connected screens

**R13. Localize and mirror a screen in the same change that connects it to the backend.** Done means: ARB keys in both files,
RTL layout checked against the FA Figma frame, formatters used for every number and date, and both-direction tests (R16).

**R14. Language travels once.** The transport adds `Accept-Language: <app locale>` to every request in one place (the
JSON transport), not per repository. Responses keep `Content-Language` for diagnostics.

**R15. Cache is keyed by account and language.** Any cached server content that contains language-specific text includes the
locale in its key (D-184 already requires account scope). A language switch never shows the other language's cached copy.

**R18. FA component variants come from Master.** Master components carry a `Language=EN|FA` variant (for example App Bar
`21035:44`…`21035:150`). The FA variant's values (sizes, paddings, text styles, what is shown or hidden) are read from the
Master snapshot like any other variant and selected from the locale inside the component. `Language` is never a widget
parameter. An FA variant that differs from its EN twin in a way the rules page does not explain is logged in `errata.md`.

**R19. Localization does not change navigation.** Flows follow D-139/D-461 and the backend. When the FA Figma flow arrows
differ from the code flow, the difference is reported to the owner; it is not fixed inside a localization change.

## 5. Tests and checks

**R16. Every screen test runs in both directions.** Minimum for a connected screen: `fa` (RTL) and `en` (LTR) at the reference
width 402 and at 320 with 2× text, Dark theme. Assertions include: start-side position of the first item, mirrored icons,
Persian digits, no overflow. Goldens only when the owner authorizes them (existing rule).

**R17. Automated guards (proposed tool changes, to be built after approval).**

- `tool/check_architecture.dart` rejects physical APIs (`EdgeInsets.only(left|right)`, `EdgeInsets.fromLTRB`,
  `Alignment.*Left/Right`, `TextAlign.left/right`, `Positioned(left|right)`, `BorderRadius.only`) in `lib/features`,
  `lib/shared` and `packages/design_system/lib/src/components` unless the line carries `// PHYSICAL:`. D-005 promised this check;
  it does not exist yet.
- The same tool rejects `languageCode == '<xx>'` outside `lib/core/l10n` and `lib/shared/formatting` (R2).
- An ARB parity check: same key set in every ARB, a description for every template key, placeholders identical.

## 6. Workflow for one screen

1. Read the FA frame and its EN twin in Master (read-only). Note what mirrors and what does not (R5).
2. Move every fixed string to ARB in both files; use the Figma Persian copy as the source for `fa`.
3. Replace each number, date and sign with the formatter (R9, R10).
4. Check directional APIs and icon registry flags (R4, R6).
5. Connect the backend with the locale header and locale-scoped cache (R14, R15).
6. Run the two-direction tests (R16) and log any Figma mismatch in `errata.md` instead of copying it.
