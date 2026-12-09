# P7 / W6: Legacy cleanup and hardening

Owner approval: "بله، شروع کن" (after W5). Decision: D-451. Commit: none (owner has not asked).

## Done

| Item | Result |
|---|---|
| Feature-path shims re-exporting L2 widgets | 6 files deleted; 81 importers point at `lib/shared/widgets/*` |
| Temporary Missions re-exports | 3 removed (`player_header_artwork`, `QuestStepReward`, `CountdownUnit`); 7 users import L2 directly |
| `@Deprecated` symbols in `lib`, DS, viewer | 0 found; nothing to remove |
| Registry rules | R-DS-01/02/04, R-ID-01, R-REG-01/02, R-TOK-01, R-DOC-01: mode `error`, count 0 |
| `docs/agents/_misplaced-generated-rules/` | Removed (8 stale generated copies, no reference) |
| APK size (release, arm64, `--analyze-size`) | 47.8 MB (50,151,539 bytes; Dart AOT 14 MB; summary in evidence/p7-w6/apk-code-size-analysis.json): first recorded baseline |

## Not done (needs the owner or a later task)

| Item | Why |
|---|---|
| R-CMP-01 = 0 and `error` | Needs a resolved-AST scanner; baseline stays the static audit count 75 |
| Close D-047 pending-review goldens | Visual approval is the owner's; all 70 golden tests pass |
| Archive `docs/snapshots` | 45 generators/tests read these folders; moving them breaks regeneration |
| APK +1% criterion | No pre-standardization measurement exists; this run is the baseline |
| FA parity judgement | Waits on D-207 (Kalameh activation) |
| E-158, E-160, E-161, E-162 | Waiting for the designer |
