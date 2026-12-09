# P5 — Game cards (FAM-22) cycle: read-only analysis, no code change

Figma access: read-only (`get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Blocker
`game_compact_card.dart`, `game_expand_card.dart`, `sponsored_game_card.dart`, `games_component_identity.dart` and ~25 other
`lib/features/games/src/presentation/**` files are modified (uncommitted) by another agent. Promotion to L2 edits those files,
so no code was changed. Owner chose "read Figma first".

## Master facts: Game Compact Card `18457:14096` (Type Detailed|Default x Language EN|FA)
- Variant ids: Detailed EN `18451:10177`, Default EN `18530:2907`, Detailed FA `21035:28257`, Default FA `21035:28273`.
- Detailed card 120 wide, column gap 8; cover 120x120 radius 16; info padding 4 horizontal.
- Reward tag on cover, top 5: EN = Price Tag Small Pill (Surface Container/Highest, icon at start, left 39); FA = Price Tag Small Glass
  (blur 5, black 50% fill, white 14% border, icon at end, right 4, amount 14, line 16).
- Name: EN Title-Small 18/24 tracking -0.72; FA KalamehFaNum 18/24 tracking 0, right-aligned.
- Detailed: creator Label-Small 14/18 On Surface/Base with optional "(R)" mark, then Rate badge (Surface Container/Base, r8, padding 6x2, vertical padding 6).
  Default: Rate badge only (Surface Container/High), info gap 4.
- Rate: EN value then star (16); FA star then value (16/18).

## Diff vs code (`GameCompactCard`)
- Geometry (120, gap 8, radius, info padding) already comes from generated Home tokens and matches Master EN.
- Identity: legacy file key `7PGTHT5…`; Master variant ids per language are not mapped (code maps Dark/Light legacy ids).
- Reward uses `RewardBadge` (pill) instead of L2 `PriceTag` (Pill EN / Glass FA); FA glass variant is missing.
- Master EN uses Pill while FA uses Glass for the same card: possible Figma inconsistency, to log as an erratum candidate for the owner.
- Light not captured in Master (Dark only), so Theme axis stays unmapped (E-100).

## Planned change once the lock clears (additive, Expand-Contract)
1. Move `GameCompactCard` to `lib/shared/widgets/game_compact_card.dart` with re-export from the games feature.
2. Map Master identity (file key, set `18457:14096`, per-type/language variant ids).
3. Use `PriceTag` (Pill EN, Glass FA after erratum decision) in place of `RewardBadge` for the overlay.
4. Repeat for `GameExpandCard` `18457:14486` and `SponsoredGameCard`; merge onboarding `_GameCard` (`onboarding_wall.dart:417`).
5. Tests: EN/FA, RTL, identity, geometry 120x(cover+info).

## Not done
Games Expand Card and Sponsored Game Card Master extraction (do when files are free).
