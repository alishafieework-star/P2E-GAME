# P6 W2 row 29: My Game Row (D-433)

Owner approval: "بله، ردیف ۲۹". Figma Master `7P9rKyX2Qketzjwwah4peT` was read only (`get_design_context`).

## Master
My Game Row `20213:180`: Installed EN `20213:136`, Failed EN `20213:159`, Installed FA `21058:74661`,
Failed FA `21058:74684`.
- Row: Surface Container/Base, radius 16, padding 12, gap 12; game icon 64, radius 14.
- Title Label-Medium 16 SemiBold; meta genre · rating ★ · size (Body-Small, On Surface/Variant).
- Status: Large Badge Base, Green/500 (Installed) or Rose/500 (Failed) on 10 %.
- Action: Small Button Tonal `18436:1680` (36 tall, radius 10, padding 12, Surface Container/High), Open / Retry.

## Decision
| Item | Action |
|---|---|
| `GameListRow` | not extended: it is Master Game List Row `19914:397`, a different set |
| `ProfileGameRow` | ALIGN-LOCAL: status → `AppBadge(large, tonal, success)`; action → `AppButton(small, quiet)` |
| Tonal fill | generated L1 Tonal is stale (Base #171717, Master High #262626) → E-156; `quiet` gives the Master look until regeneration |
| Failed / Retry | not added: the library payload has no failure state |
| `PlayerHubInstalledGame` | needs status label and genre/size meta that are not in the payload or ARB → R-145 |
| L2 promotion | not done: one consumer (ADR-DS-02) |

## Before / After
`p6-my-game-row-before-after/` holds the My games screen at 402 and 320 wide, 1.0× and 2.0×, EN and FA, plus the
scrolled 2.0× bookmark case (Dark, DPR 1).
- EN 1.0×: 0.08–0.10 % (button label rendering).
- 2.0×: the Open button keeps the 36 Small frame (D-059) instead of growing with padding, so the row is shorter
  and later content moves up (5.8–10.7 % whole-screen diff).
- FA: badge uses the Master Persian line 16 (+2px), 2.4–2.9 % at 1.0×.

## Checks
`flutter test test/features/player_profile test/app/router test/shared` 871 passed; full gates in
`build/p6-row29-gates.log`.
