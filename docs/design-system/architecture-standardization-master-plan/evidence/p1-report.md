# P1 report — tooling and baseline (no product code changed)

Date: 2026-12-06. Figma access: read-only (`get_screenshot`, `get_metadata`).

## Delivered
- `tool/registry/{registry_lib,check,build,node_map,classify}.dart` + `test/tool/registry_check_test.dart` (13 tests).
- `design/registry/{components,node-map,classification}.json` (generated; `--check` supported) and `node-map-overrides.json`.
- `tool/architecture_baseline.json`: R-DS-01=18, R-DS-02=17, R-DS-04=0, R-ID-01=451, R-REG-01=28, R-TOK-01=30, R-DOC-01=0 (error), R-CMP-01=75 (static, measured in P4).
- `design/figma/2026-12-06_master-renders/`: 71 set-level PNG renders (all L1/L2 target sets) + `manifest.json`. Partial snapshot: `design/figma/LATEST` intentionally not updated.
- Generator carry-over fix: `tool/tokens/lib/emit.cjs` (`dartExe`, EOL-tolerant `same`/`norm`, `sha256`), `tool/tokens/run_checks.cjs`. 29/29 token generators pass `--check` on the CRLF working tree.

## Not captured (needs owner authorization: Plugin API read-only code)
Variables with modes, 63 text styles, full icon SVG export, per-variant renders.

## Findings
- R-ID-01 counts 451 string literals (audit's 437 used another method): P3 exit criterion must be restated against 451.
- node-map: 62 entries; 22 mapped, 35 no-equivalent, 5 dynamic, 0 ambiguous.
- Master has about 170 icon variants vs 104 in the repo.
- 105 promote candidates, plus hidden families SHEET-HOST and STATE-PATTERN with no Master Set.
- Six `tool/dev/generate_*_strings.cjs` generators fail `--check` independent of EOL: the viewer ARB files are hand-formatted. Pre-existing, not changed.
