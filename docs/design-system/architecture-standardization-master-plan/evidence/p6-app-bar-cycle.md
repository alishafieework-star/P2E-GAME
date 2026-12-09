# P6 W1 player_profile: App Bar (D-409)

Date: 2026-12-08. Figma access was read-only: `get_metadata` and
`get_design_context` on Master `7P9rKyX2Qketzjwwah4peT`, App Bar Container
`18422:12447`, Page=Back `18618:13169` and Page=Game `18517:6274`.

## What Master shows

Page=Back is 402×64 with 16px inline padding.

| Slot | Master |
|---|---|
| Back (`18618:13170`) | 48 hit slot; 32 Surface Container/Base surface, radius 10; Fill arrow 16 at inset 8. |
| Empty Space | Flexible. |
| Trailing (`18618:13178`, "Trailing Icon · Notifications") | 48 slot; Outline bell 24 at inset 12; 8px Unread Dot at (29, 11). |

Page=Game (`18517:6274`) uses the same 16px back arrow.

## Code before

| Widget | Use | Difference from Master |
|---|---|---|
| L1 `BackAppBar` | Auth, Games, Shop, Missions, partner web, account Dark help pages | Back arrow 24 at inset 4 (2026-10-20 development extraction); trailing Help only. |
| L2 `ProfileBackBar` | 10 player_profile sites, Shop 2, Legal 1 | Hand-built bar; matched Master geometry, but Settings used a gray tone and each page carried an older file's node id. |
| Local `AccountSubpageBar` | Player Hub, account Light fallback | 48 high row, 24 arrow, Help; Light fallback for a Back Light variant that has no source (D-175). |

## Changes

1. **L1 `BackAppBar`** gains `BackAppBar.notifications` and `BackAppBar.backOnly`
   (`BackAppBarTrailing`). The default constructor keeps Help for existing callers.
   Tests: `packages/design_system/test/app_bars/back_app_bar_trailing_test.dart`.
2. **L1 `AppBarSpec`** applies the Master Dark back glyph for Back and Game:
   16 inside the 32 surface, inset 8. This is visible on every Back and Game App Bar.
3. **player_profile** uses the new Local `AccountBackAppBar`, a `PreferredSizeWidget`
   over `AppBarContent`. It keeps the content max width on Medium/Expanded and
   renders nothing in Light (D-175).
   - 10 `ProfileBackBar` sites become `AccountBackAppBar.notifications`. The delete
     code step uses `BackAppBar.backOnly`.
   - Player Hub and the account help-trailing pages use `BackAppBar` with Help.
4. **`AccountSubpageBar` deleted** (zero uses). The registry marks it `present: false`.
   `ProfileBackBar` stays for Shop and Legal.

Navigation callbacks, motion, l10n and server data are unchanged. Notifications
stay disabled (D-245).

## Visual effect (severity low)

- Back arrow on every Dark Back/Game App Bar: 24 → 16 (Master).
- Settings page: back arrow and bell move from the gray tone to On Surface/Emphasis.
- Player Hub: bar height 48 → 64 and the arrow is 16.
- Light: account bars no longer render (they had no Light source).

## Evidence

`p6-app-bar-before-after/`, EN and FA, Dark, DPR 1. Rows top to bottom: unread,
read, Settings, back only, Player Hub (Help).

## Goldens (2026-12-08, after D-415)

The App Bar Dark readiness goldens (`appbar-*-dark-*-402`) were rebuilt under
D-047 with the owner's approval. The full DS golden suite passed twice
(70/70).
