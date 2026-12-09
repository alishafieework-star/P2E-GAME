# P5 — Leaderboard (FAM-27) cycle

Figma access: read-only (`get_design_context`). Master `7P9rKyX2Qketzjwwah4peT`, Dark only.

## Master facts: Leaderboard Row `20247:143755` (State Default|Skeleton x Language EN|FA)
- Variant ids EN/FA: Default `19864:42716`/`21058:2`, Skeleton `20247:143742`/`21058:15`.
- Row 64 tall, Surface Container/High, radius 20, padding 16, gap 12. Rank cell 38x32: two laurel branches (14x32, overhang 2) and a 18px label
  (EN Medium 16/20, FA 18/20, On Surface/Base). Avatar 32 circle (Container/Teal). Name SemiBold 16 (EN line 20 tracking -0.64, FA line 24).
  Skeleton: 102x12 bar radius 6, Surface Container/Highest. Points = Price Tag Small Pill (FA unit first, amount after).
- FA mirrors the whole row (rank at the start/right).

## Diff vs code
- `LeaderboardRankRow` (L2) is the HTML onboarding row (D-135/D-162): Surface Container/High card but its points chip uses Surface Container/Base,
  HTML tokens, no Master identity. Changing it would change the onboarding appearance, so it was kept.
- `_RankingRows` / `_RaisedRank` in `game_leaderboard_screen.dart` are local rebuilds; the games feature is modified by another agent.

## Change (additive, L2)
- `lib/shared/tokens/leaderboard_row_tokens.dart`, `lib/shared/widgets/leaderboard_row.dart`: `LeaderboardRow` with Default and Skeleton,
  Master identity, `PlayerAvatar` compact, `PriceTag` small pill, laurel from the existing onboarding asset.
- `test/shared/widgets/leaderboard_row_test.dart`: 4 cases (state x EN/FA: height 64, identity, rank inset, skeleton).

## Not changed / open
- Laurel uses the onboarding SVG (14x32 branches, not the Master branch SVGs; assets not downloaded).
- Avatar letter colour comes from `PlayerAvatar`; Master uses On-container Teal (no skin role).
- Migration of `LeaderboardRankRow`, `_RankingRows`, `_RaisedRank` to `LeaderboardRow` needs an OD-03-style Before/After for onboarding and games unlock.
- Podium (`LeaderboardPodiumPlayer`) has no Master component in this family; unchanged.
- FA typography is the Vazirmatn fallback (R-003). Light not captured.
