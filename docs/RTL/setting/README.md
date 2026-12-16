# Settings — Persian program (`docs/RTL/setting`)

Goal: make every Settings & Menu screen Persian (`fa`, RTL) with the same single implementation that already serves English (D-497, `docs/RTL/01-rulebook.md`).

| File | Content |
|---|---|
| `01-frame-inventory.md` | 89 FA frames paired with their EN twins (node ids, sizes, runtime locator, route) by section |
| `02-routes-and-flows.md` | Flow-arrow findings, 78 flow edges by frame name, current router table |
| `03-l10n-gap.md` | Missing `fa` ARB keys by area, taller Expand frames |
| `data/frames.tsv` | Raw pairing (section, FA id, EN id, name, FA height, EN height) |
| `04-persian-plan.md` | Phased plan, rules, component placement, motion, owner decisions |
| `05-frame-tracker.md` | 89 frames with six gates each (tick when done) |
| `06-closeout.md` | P7 closeout: commits, checks, motion table, items for the owner |
| `data/missing_fa_keys.txt` | The 483 ARB keys missing in `app_fa.arb` |
| `data/generate_reports.cjs` | Regenerates 01 and 02 from `data/frames.tsv` and the EN ledgers (run `node generate_reports.cjs` inside `data`; it rewrites 01 and 02) |

Figma: file `bhvCKliwxvkI59IYMt0MpU`; FA section `21061:171287` (url node-id 21061-171287), EN section `20433:222645`. Read-only.
