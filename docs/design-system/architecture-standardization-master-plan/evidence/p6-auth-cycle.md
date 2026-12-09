# P6 — auth feature cycle: classification only, no code change

Code and register analysis only; Figma stayed read-only and was not queried.
Only `password_strength.dart` (+ its test) is modified by another agent in auth; no auth file was edited here.

## auth rows (20) and decisions
| Rows | From -> To | Finding | Decision |
|---|---|---|---|
| MIG-049..052 | `AppToast` -> `ConfirmationToast` | `AppToast` is already the L1 canonical (P4 Toast). `ConfirmationToast` documents itself as "not the Auth toast" (Mission rewards, D-195/D-198), so the audit direction is wrong | No change; correct the migration row (AppToast stays) |
| MIG-030..032 | `UsernameStatusBadge` -> `AppBadge` | HTML journey badge with spinner and pop animation (`HtmlJourneyTokens.badgePop`, D-139/D-161) | Keep (SANCTIONED, HTML prototype + motion) |
| MIG-067 | `_IdeaPill` -> `AppFilterChip` | HTML pill with 0.95 press scale and pop timing | Keep (HTML prototype, motion) |
| MIG-100, MIG-357 | `_PointsPill` -> `RewardPill`/`PriceTag` + `HtmlCoinMark` | HTML `.chip` on Welcome Back (Surface Container/Base, crown disc, 12/18 sizes from HTML tokens) | Appearance change; candidate for OD-03 Before/After with the new L2 `PriceTag` |
| MIG-186..190 | `JourneyHeader`/`AuthIntro` -> `ProfilePageHeading` | `ProfilePageHeading` is a Settings component (`settings_page_heading.dart`, locked); journey header has HTML lead/body layout and tokens | Blocked (lock) and appearance change |
| MIG-252, 253 | `_DividerStroke` -> `LabeledDivider` | The "or" divider is the canonical already; its stroke is 1.5 round per Auth Entry Figma `18613:11493`, while `AppDivider` is 1 px. `AppDivider` documents that the labeled divider stays a feature wrapper (D-067) | No change |
| MIG-345, 436, 437 | `ContinueAsCard`/`PasswordAccountCard` -> `SignedInAccountCard` | New L2 exists (P5/FAM-32); migrating changes surface (High + stroke -> Base), avatar colours and Change button | Appearance change; OD-03 Before/After |

## Result
0 of 20 rows can be migrated without changing approved appearance or motion. 4 rows (Toast) are mis-targeted in the audit data; 2 more (divider) are already canonical wrappers.
Auth Entry is pixel-checked (`test/features/auth/figma_conformance_test.dart`, goldens), so any appearance change needs updated baselines the owner reviews.

## Proposal
1. Fix the migration data: Toast and Divider rows become "no migration" (mark RESOLVED).
2. If the owner wants Master look for the Auth signed-in card and Welcome Back points chip, run one OD-03 Before/After PR for `SignedInAccountCard` and `PriceTag` (auth only), with golden updates.
