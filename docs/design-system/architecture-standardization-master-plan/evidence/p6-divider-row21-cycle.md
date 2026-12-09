# P6 W2 row 21: Divider family (D-425)

Date: 2026-12-08. Figma access was read-only (`get_metadata`,
`get_design_context`).

## Master

- Divider `20246:140050`: one 1px Outline/Variant line, width Fill. The
  Master description says it is a list divider between list items. Code:
  L1 `AppDivider` (P4).
- Shop Card Coin Pack `20122:156` has its own `Divider` frame `20122:130`
  (a vector line plus two circles). It is not an instance of `20246:140050`.
- Auth Entry "or continue with" `18613:11493` draws two vector lines
  (stroke 1.5, round caps). They are not instances of `20246:140050`.

## Row outcome

| Class | Result |
|---|---|
| `ShopHairline` | Already `AppDivider` (earlier P6 cycle) |
| `ShopPackDivider` | Matches Shop Card divider (line inset 2, stroke 1.5, 14px circles 17 out); stays Local (FIG-102) |
| `_CoinDivider` | Same Master frame `20122:130`; stays Local |
| `_SummaryDivider` | Receipt composite; no Master Receipt set (D-395); stays |
| auth `_DividerStroke` | Matches Master vector (1.5, round caps, gap 10); stays |
| `ShopTicketDivider` | Zero call sites; deleted. No designer request needed |

No rendered pixel changes, so there is no Before/After capture. The registry
now lists `ShopTicketDivider` as `present: false` (implementationsPresent
272 → 271), which is expected for a deleted class.

## Follow-up (not in this row)

Auth Entry `dividerInset` is 32 (generated from snapshot 2026-10-23). In
Master `18613:11493` the lines start 24 from the edge, with an 8px vertical
inset. That is an Auth Entry fidelity item for W1 (snapshot refresh and token
regeneration), not a Divider migration.
