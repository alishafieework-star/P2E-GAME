# P0 staged decision rows (not yet in `decisions.md`)

`decisions.md` is locked (D-376 uncommitted edits by another agent). Append these rows after D-376 is committed, then
update the `Supersedes / source` cells of D-017, D-101, D-164 and D-193 to start with `partially superseded by D-37x`.
Numbers D-377…D-388 are reserved by this plan; renumber if another agent has used them. Date: 2026-12-06. Status: `final`. Source: owner OD-01 (plan), OD-02 (ADR-DS-02), OD-05 (ADR-DS-10).

| Id | Decision | Source |
|---|---|---|
| D-377 | ADR-DS-01: Master `7P9rKyX2Qketzjwwah4peT` is the only appearance source; engineering JSON owns motion/hit areas; HTML owns flow only; older Figma copies are historical; snapshots live in `design/figma/<date>_<scope>/` with manifest. D-164/D-193 appearance divergences are re-measured per family (OD-03 open). | ADR-DS-01; partially supersedes D-164, D-193 (source part) |
| D-378 | ADR-DS-02: L1 / L2 / Local levels and promotion rule. Shared cards (Game cards, Mission card, Leaderboard row, Price Tag, Settings row family, Signed-in Account) move to L2 inside their family cycle. | ADR-DS-02; partially supersedes D-017, D-101 |
| D-379 | ADR-DS-03: three token levels (core, semantic, component), output per layer, Expand-Contract, shared `emit`. P2 changes no value. | ADR-DS-03 |
| D-380 | ADR-DS-04: generated registry, `DesignSource`/`ComponentSource`, `node-map.json`; Literal fileKey/nodeId banned, enforced by Ratchet. | ADR-DS-04 |
| D-381 | ADR-DS-05: contract YAML header and generated registry; `tool/registry/{scan,build,check}.dart`. | ADR-DS-05 |
| D-382 | ADR-DS-06: one enum per Figma axis; free Color/TextStyle/EdgeInsets params removed from L1; feature-only variants leave L1. | ADR-DS-06 |
| D-383 | ADR-DS-07: nine components never rebuilt in composites; extraction needs a Master Set or ≥2 composites. Only AppIconButton, AppDivider, AppThumbnail, AppPageHeader are new. | ADR-DS-07 |
| D-384 | ADR-DS-08: parallel implementations are DUPLICATE / WRAPPER / SANCTIONED / DIFFERENT; target is zero DUPLICATE. | ADR-DS-08 |
| D-385 | ADR-DS-09: horizontal phases P0–P3, then family-by-family cycles; one PR = one family × one feature. | ADR-DS-09 |
| D-386 | ADR-DS-10: gates G-ARCH, G-VIS (T3: size ±0px, ΔE ≤ 2, mismatch ≤ 1% with text mask), G-BEH. Goldens stay regression only. | ADR-DS-10; OD-05 |
| D-387 | ADR-DS-11: ADRs live in `docs/architecture/adr/` with a D-### row; agent rules change only in canonical files then sync; new checker rules start as Ratchet. | ADR-DS-11 |
| D-388 | ADR-DS-12: Wallet, Support and Social are outside execution phases; only their shared parts are standardized (OD-04 still open). | ADR-DS-12 |
