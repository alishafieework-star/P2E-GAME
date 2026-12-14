# Figma FA check: Onboarding, Login, Register, Home and tour

Date: 2026-12-14. Read-only (`get_design_context`, `get_metadata`, `get_screenshot` only). Source: the owner's draft
`bhvCKliwxvkI59IYMt0MpU`, which has the same node ids and the same RTL rules text as Master `7P9rKyX2Qketzjwwah4peT`.
Reading the draft uses the owner's own Full-seat quota; no rate limit was hit.

Per-frame text inventories (every visible string, node id, font, alignment, component props) are in
[figma-fa/](figma-fa/): `01-onboarding.md`, `02-login-entry.md`, `03-auth-flows.md`, `04-home.md`, `05-home-tour.md`,
`06-home-overlays.md`. Frame list: `figma-fa/frames.txt`.

## 1. Coverage

| Section | FA frames | Read |
|---|---|---|
| Onboarding `21061:2236` | 3 | all |
| Login entry `21061:2444` | 4 | all |
| Login and Register flows `21061:3593` | 43 (incl. Login with Phone/Email, Need Help) | all |
| Home `21036:2` | 2 | all (by child layers, too large in one read) |
| Home tour (in `21061:4973`) | 13 | the tour overlay of each; the Home body behind it is the same as Home |
| Home overlays (in `21061:4973`) | 4 (Story, Event Reel, Why This Ad, Streak Details) | all; the Home body behind Streak Details not re-read |
| Total | **69** | 69 |

Earlier documents said 75 frames; the exact count is 69.

## 2. What the frames confirm

- Every component instance in these frames uses `Language=FA`; none uses EN. Components with an FA variant here:
  Medium Fill Button, Page Header, Base Text Field, Base Password Field, Radio Button, OTP Field, Story, Quest Segment,
  Navigator Bar Container, Vertical Navigation Item.
- Text is right-aligned (titles, body) or centered (inside components). No left alignment anywhere. Persian text runs carry
  `dir="auto"`.
- Font: Kalameh FaNum Regular, Medium and SemiBold for all text. Outfit only for username suggestions such as
  `ardeshir_1080` (Create Username Not Available / Available) — matches rule R9 (usernames with digits stay Latin).
- Numbers: the frames type ASCII digits and let the FaNum font draw Persian glyphs. In code this is the formatter's job
  (C5, D-049); result on screen is the same. Thousands `٬`, decimals `.` (`۴.۴`, `۱۲.۴ هزار`) — matches C4.
- Home tour has **13** steps, in order: حساب تو، کیف پول تو، راهنما در هر صفحه، استوری‌ها، رویدادهای زنده،
  بازی‌های اسپانسری، امتیاز هر بازی، ویدیوهای رویداد، بازی ویژه، بازی‌های رقابتی، ورود روزانه، ماموریت‌ها و چالش‌ها،
  بقیهٔ بخش‌ها اینجاست. Highlighted targets (inferred from the focus ring): avatar, wallet, help, Stories, Event Banner,
  Sponsored card, Game Compact card, Reel, Multiplayer card, Competition card, Daily Streak, Mission and Quest, Navigator Bar.

## 3. Comparison with the code and ARB

Rough match of the 460 Persian strings against `app_fa.arb` (normalized digits and ZWNJ; placeholder matches are loose):
most fixed interface copy already has a Persian key. The real differences:

| # | Finding | Where | Kind (D-498) |
|---|---|---|---|
| G19 | Correction (2026-12-14): the code already has all 13 stops (`home_tour.dart`, the 13th is `navigator`); an earlier count stopped at 12. Only the Persian wording differs: code `بقیه چیزها اینجاست` vs Figma `بقیهٔ بخش‌ها اینجاست`, and the body text. The EN Figma tour (`20433:180123`) also has 13 steps, matching the code. | `tourNavTitle`, `tourNavBody` | C |
| G20 | Social labels stay English (`Google`, `Xbox`, `Playstation`); Figma: گوگل، ایکس‌باکس، پلی‌استیشن. (Was G9.) | `authGoogle`, `authXbox`, `authPlayStation` | C |
| G21 | Wording differs from Figma: sponsored badge `حمایت‌شده` vs Figma `اسپانسر`; tour step 6 `بازی‌های اسپانسر` vs `بازی‌های اسپانسری`. Each fixed string is compared one by one in its phase. | `homeSponsoredBadge`, `homeTourSponsoredTitle` | C |
| G22 | Onboarding art shows Persian game and studio names (سیفو، پوکر، شطرنج، پلی‌دیجیوس…) and "شما" on the podium; the code's local art data uses Latin names. | `onboardingGame*` keys and onboarding art data | C (local art, not server) |
| — | Home game, studio and story names (سیفو، مونوپولی، سوپرسل، برندگان، زنده، تورنمنت…) are server data in the code. | Home server sections | A: shown as the server sends them |

## 4. Errata candidates (Figma, ask the designer)

1. **English left in FA frames:** the confirm-password placeholder `Re-enter your password` in both Create Password · Empty
   frames (phone and email). The code keeps its Persian ARB text.
2. **Phone number format differs:** `+98 912 827 9503` (international, spaces) in the profile card and login field;
   `۰۹۱۲۸۲۷۹۵۰۳` (local, no spaces) in the OTP subtitle. The rules page says no spaces.
3. **Plus sign position:** standalone `250+` / `3٬500+` (plus visually at the right) versus `+۵۲۰` inside sentences. This
   matches the rules page; recorded only so the formatter covers both.
4. Story label `2× Points` mixes Latin and a digit; it is server content, so no client action.
5. Sample data uses a real-looking email and handle; not copied into fixtures.
6. Hidden English overrides remain on instances (for example a Base Text Field `supportingText`); not visible, no action.

## 5. Result for the plan

No new phase is needed. P3–P6 take their copy from these inventories, P6 aligns the Persian tour copy (G19), and P4/P5 fix the
social labels (G20). Errata 1–2 go to `errata.md` in P0.
