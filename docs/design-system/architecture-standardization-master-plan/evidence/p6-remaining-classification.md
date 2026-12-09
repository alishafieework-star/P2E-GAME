# P6 — remaining rows after the locks were lifted (2026-12-07)

Owner statement: no other agent works on the project, so uncommitted files are editable. The lock was never the only blocker:
most remaining rows are either feature-specific variants or change appearance (OD-03, D-164, D-193), so each needs a decision.
Figma access: none in this step (code and the P4/P5/P6 cycle evidence only).

## Closed in this step
- `ShopHairline` -> `AppDivider` (identical 1px Outline/Variant line; class deleted). Shop tests 111 pass.
- Earlier today: `ShopGradientButton` -> `AppButton tone: gradient` (Before/After, Master heights accepted), Signed-in cards, `tone: accent` for Text buttons.

## A. Already canonical or thin wrapper (close as WRAPPER, no code)
`HomeAppBarContent`, `_ShopAppBar` (compose `AppBarContent`), `ProfileBackBar` (shared L2 back bar; 14 sites in settings, shop, legal),
`_LiveQuestCountdown` (composes `Countdown`), `AppToast` rows in auth (already the L1 component).

## B. Feature-specific, propose SANCTIONED (no migration)
| Group | Rows | Why |
|---|---|---|
| `ShopMoneyIcon` | 17 | coloured currency plate + source artwork; not an AppIcon (D-163/D-164) |
| `ShopFilterChip` | 5 | D-164: explicitly not `chip.filter-chip` |
| `ShopPackDivider`, `_CoinDivider`, `_SummaryDivider` | 5 | notched / dashed ornaments, not the 1px Master line |
| `SettingsChoiceMark` | 9 | shared L2 mark already reused by `ListRow` radio |
| `SettingsRow` (38), `_MenuRow` (11), `ProfilePreferenceRow` (2), `SettingsVolumeRow` (2) | 53 | Settings superset of Master `ListRow` (tone, destructive, uniform gray, intrinsic value layout, source node); geometry already equals Master (56 / 18x16 / 14). Candidate: re-implement on `ListRow` only if the extra features move into it. |
| Onboarding `_Dots`, `_Node`, `_Segment` | 4 | already D-390 |
| `PlayerHubAchievement`, `IdentityFaceCameraSurface`, `AddressMapPreview`, `AccountSwitcherRow`, `PlayerHubInstalledGame` | 5 | Local composites (camera, map, achievement) without a Master twin |

## C. Appearance changes: need a Before/After PR each (Master wins is the proposed default)
- **Games (48):** `GamesItemAction` (10), `_QuietIcon`/`_CircleIconButton`/`GamesSearchIcon` (10, -> `AppIconButton`), `GamesBackBar`/`_GamesBar`/`_GameDetailsBar` (5, -> App Bar/Header),
  `GamesPageIntro` (3, -> `AppPageHeader`), `_AboutFact` (5), `_RankingRows`/`_RaisedRank` (4, -> `LeaderboardRow`), `RewardBadge` (4, -> `PriceTag`), `GameActionRow`, `StudioStat`, `ReelTile`, `_ProgressTrack`, `_ChartChipSlot`, `_Divider`.
- **Missions (50):** `MissionHeading` (10), `MissionRewardRow`/`_RewardPill`/`RewardBadge` (10, -> `PriceTag`), `MissionProgressLine` (3, -> `AppProgressBar`), `MissionReceipt`/`_ReceiptValue` (7), `MissionGameRow`/`_AppRow` (3, -> `GameListRow`), others.
- **Player profile (117 incl. 53 in B):** fields (`IdentityFormField`, `SettingsPasswordField`, `AddressInputField`, `ProfileDisplayNameField`, 9 -> `AppTextField`), `SettingsPasswordOtp`, toasts, `AccountLimitOption`, `LinkedServiceChoice`, progress tracks (4), `AccountSubpageBar`, `IdentityIntroTitle`, `IdentityActionFooter`, `ProfileGameRow`, `_Stat`/`ProfileInviteStats` (-> `StatTile`), `_WalletDots`.
- **Shop (rest):** `_DataProgress`, `ShopInventoryTabs`, `ShopMethodBadge`, `ShopSelectionMark`, cards and receipts (D-163 feature-owned).
- **Auth (14):** `JourneyHeader` (4), `AuthIntro`, `UsernameStatusBadge`, `_DividerStroke`, `_IdeaPill`, `_PointsPill`.
- **Home / Tour / Onboarding:** `_CoinTag` -> `PriceTag`; `HomeSponsoredCard` and onboarding `_GameCard` -> games Sponsored/Compact L2 card (FAM-22); tour `AppTourSpotlight` (CR-06) + Master tour dots.

## Decision (2026-12-07): both approved — D-391 (A WRAPPER, B SANCTIONED) and D-392 (Master wins for C)
1. Register group A as WRAPPER and group B as SANCTIONED (one D-### row, like D-390)?
2. For group C, is "Master wins, feature by feature with Before/After captures and accepted layout shifts" the standing rule (as for Filled D-389 and the Shop button heights)?

## Registry rebuild (2026-12-07)
R-REG-01 had risen to 38 (baseline 28): public L1/L2 classes from P4/P5 and earlier infrastructure were never added to the registry.
38 classes were added to `design/registry/implementations-added.json` with their Master FIG ids where a Master set exists (for example `PriceTag` FIG-029/030,
`ListRow` FIG-044, `GameListRow` FIG-078, `StatTile` FIG-123, `VerifyStatus` FIG-128, `SignedInAccountCard` FIG-157) and an empty list for infrastructure
or provisional pieces (`PressAction`, `ElementIdentity`, `PageScaffold`, `AppSheet`, `AppCheckbox`, ...). `components.json` was rebuilt
(295 implementations, 289 present; the 6 absent ones are legacy classes deleted under Expand-Contract: `ShopGradientButton`, `ShopHairline`,
`_RewardPill`, `_ProgressTrack`, `PasswordAccountCard`, `ContinueAsCard`). R-REG-01 = 0 and its ratchet baseline is lowered 28 -> 0.
