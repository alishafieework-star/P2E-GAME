# Second audit: Figma depth, flows and component variants

Date: 2026-12-14. Read-only. Figma Master `7P9rKyX2Qketzjwwah4peT` (the owner's links to `bhvCKliwxvkI59IYMt0MpU` carry the same
node ids). The Figma MCP View seat reached its call limit during this audit, so part of the component inventory is still
open (§3).

## 1. How deeply Figma was read

| Item | Read | Not read yet |
|---|---|---|
| RTL Rules page `21039:158683` | Full text and screenshot | — |
| Frame inventory of the 5 linked sections | Every frame name and id (75 FA frames, see plan §1) | — |
| Flow arrows | All arrows in Authentication and Home (§2) | — |
| Screenshots | Onboarding, Login entry, Home, Home overlays, Auth overview, OTP error `21061:3807` | The other ~65 frames one by one |
| Values (sizes, paddings, text styles, copy) | None yet | Every frame. This is done per phase with a Master snapshot before code (plan P1 step 0). |
| Component `Language=FA` variants | 7 of 21 component pages (§3) | 14 pages, blocked by the seat limit |

## 2. Flows from the Figma flow arrows, compared with the code

Figma arrows (FA, same as EN):

- **Phone, registered:** Login with Phone → Password → Welcome Back. Password → Forgot Password (code) → Welcome Back.
- **Phone, new:** Login with Phone → Verify Phone Number → Create Username → Create Password → Pick Avatar →
  Allow Notifications → All Set.
- **Email, registered:** Login with Email → Password → Welcome Back. Password → Forgot Password (code) → Welcome Back.
- **Email, new:** Login with Email → Create Username → Create Password → Pick Avatar → Verify Email Address →
  Allow Notifications → All Set.
- **Home:** Home (expanded) → Story, Event Reel, Why This Ad, Streak Details. The Tour (13 steps) and Need Help have no arrows.
- **Onboarding:** 1/3 → 2/3 → 3/3.

Differences from the code (D-139, D-461, D-464). Under R19 these are reported, not changed by the localization work:

| # | Figma | Code today | Effect on localization |
|---|---|---|---|
| F1 | New email verifies **after** Pick Avatar | New email verifies first (`EmailFlowResult.step` → `AuthStep.verify`), then Username | None for copy; the FA Verify Email frames are still the visual source. Owner decides the order. |
| F2 | Forgot Password (code) goes straight to Welcome Back | Reset code → Set a New Password → Welcome Back | "Set a New Password" has no FA frame; it uses the FA Create Password frames `3896/3950/4004` as its visual twin. |
| F3 | No frame for code sign-in of a registered account (D-464 `codeSignIn`) | OTP login screen exists | Uses the FA Verify frames `3755/3781/3807` as its visual twin. |
| F4 | Need Help `21061:4885` has no arrow | Help is reached from the entry and OTP screens | Localized from its frame; entry points unchanged. |

## 3. Component `Language=FA` variants (partial: 7 of 21 pages)

Every set below has one FA symbol per EN symbol (no missing twin). FA symbols are often taller than EN: Small/Medium/Large
Badge +2px, several text fields, toasts and the chat composer +4px, Toast Error/Off 64 vs 44px, Medium Button Gradient FA
126px wide versus 138px for the other FA buttons (erratum candidate).

| Page | Sets with an FA twin (EN = FA count) |
|---|---|
| Button System | Small Fill Button 6, Medium Fill Button 6, Small Button 6, Medium Button 6, Medium Icon Button 6, Large Icon Button 5 |
| Badge System | Small 5, Medium 5, Large Badge Base 5 |
| Text Field System | Base Text Field 5, Base Label Text Field 6, Base Password Field 10, OTP Field 5, Radio Button 4, Chat Composer 1 |
| Media System | Media Thumbnail 2 |
| Toast & Notification | Toast 8 |
| Tab System | Tabs 4, Tab Item 2 |
| Selection Control | Chip 2, Switch 4, Radio Box 6 |

Sets with no Language property: Large Fill Button, Large Button, Small Icon Button, Notification, Segmented Control, Radio.
App Bar has FA twins for all 7 pages (`21035:44`…`21035:150`), read earlier.

Still to inventory when the Figma limit resets: Price Tag, Progress Bar, Icon Button, Tour Guide, Navigator Bar, Common,
Home, Mission, Games, Ads, Store, Auth, iOS Components. Home, Auth, Common, Price Tag, Navigator Bar, Progress Bar and Tour
Guide are needed for the first scope.

The local snapshots in `design/figma/` contain no FA variant, and `design/figma/LATEST` does not exist. A new read-only
Master snapshot that includes the FA variants is therefore the first step of P1.

## 4. Text ownership in the scope (D-498)

- Auth shows no server-authored text; server errors are mapped from codes to ARB (kind C).
- Home mixes all three kinds. Section titles already follow kind B (`server_home_body.dart:370-382`). The codec breaks kind B
  for other optional labels by turning them into `''` (G14); the Reel CTA is the visible case.
- No contract note yet says which fields are A, B or C (G15).

## 5. New items found in this audit

G14–G18 in [02-gap-audit.md](02-gap-audit.md), rules R18–R19 in [01-rulebook.md](01-rulebook.md), and the plan changes in
[03-implementation-plan.md](03-implementation-plan.md) ("Revision 2").

## 6. Third check (2026-12-14, after the owner narrowed the scope)

Scope now: Onboarding `21061:2236`, Login entry `21061:2444`, Login and Register flows `21061:3593`, Home with its tour and
overlays `21061:4973` (which contains Home `21036:2`). Nothing else.

**Figma access.** The account reads the Master through a **View** seat on the "HUB Product Workspace" Professional plan.
Figma limits View and Collab seats to a small **monthly** number of MCP calls (Figma's page says 20 a month; forum answers say
6). Figma does not publish the exact reset moment. A Full or Dev seat on a Professional plan allows about 200 calls a day.
Sources: <https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/>,
<https://forum.figma.com/report-a-problem-6/figma-mcp-tool-call-limit-not-resetting-on-starter-plan-with-full-seat-57439>.

**Call budget for the full check of the scope.** Frame structure is already saved locally from this session's reads; what is
missing is the Persian copy and the exact values of each frame:

| Section | Frames | Calls (one design-context read per frame, plus screenshots where needed) |
|---|---|---|
| Onboarding | 3 | about 4 |
| Login entry | 4 | about 5 |
| Login and Register flows | 49 (+ Need Help, Login with Phone/Email) | about 55 |
| Home, tour and overlays | 2 + 13 + 4 | about 22 |
| FA component variants still to list | 14 pages | about 14 |
| Total | | **about 100** |

A monthly View-seat quota cannot cover this; waiting for its reset alone is not enough. One of these is needed:
(a) a Full or Dev seat on HUB Product Workspace, or (b) the file in a team where this account already has a Full seat
(the account has one on its own team), checked first for identical node ids.

**Code check done without Figma.** (Corrected later: the code has 13 stops; the 13th, `navigator`, was missed by this count.) The Home tour in code has 12 stops (`lib/features/tour/src/presentation/home_tour.dart`:
account, wallet, help, stories, events, sponsored, score, reels, featured, competition, streak, quests); Figma FA has 13 tour
frames (`21061:5124`…`21061:6372`). Which stop is new is read in the Figma check before Home starts.
