# P0 carry-over to P1 (owner decision, 2026-12-06)

Generator `--check` fails for 17 of 29 scripts in `tool/tokens/` on this Windows checkout. No product code or Figma value is involved.

## Cause (verified)
1. **Line endings.** Git stores LF (`i/lf`); the working tree is CRLF (`core.autocrlf=true`). Generators emit LF and compare byte for byte, so output reads as stale.
   Proof: a throwaway worktree with `core.autocrlf=false` passed `--check` for all 29 generators (worktree removed afterwards).
2. **`dart` spawn on Windows.** Nine `.cjs` generators call `spawnSync('dart')` and fail with `ENOENT`/"Set DART"; `DART=...dart.bat` gives `EINVAL`.
   Seen failing only in the main tree; they passed in the LF worktree, so cause 2 may follow from cause 1 (a spawn happens only when output differs). Re-check after fixing cause 1.

## Decision
Owner: solve both inside P1, not now. Fix in the shared `tool/tokens/lib/emit.cjs` (ADR-DS-03):
- normalize `\r\n` to `\n` on both sides before comparing in `--check`;
- resolve and spawn `dart` through one helper (`shell: true` or `dart.bat` lookup).
Then migrate the 17 generators to `emit`. Do not add `.gitattributes` or renormalize while Settings phase-08 files are uncommitted.

Exit check for this item: `--check` passes for all 29 generators on the CRLF working tree.
