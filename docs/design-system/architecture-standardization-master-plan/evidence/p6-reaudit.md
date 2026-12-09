# P6 re-audit (W0): open rows mapped to Master

Date: 2026-12-07. Figma access was **read-only**: `get_screenshot` only, on Master `7P9rKyX2Qketzjwwah4peT`.
Mapping source: `design/registry/components.json` (`figma[].figId` ↔ `implementations[]`). Each FIG below was
screenshotted on its Master set and compared with the current widget API/appearance.

Scope: every open P6 row. That covers group C (no canonical used yet), group B, and the reopened SANCTIONED
(D-164 / D-390 / D-391) and DIFFERENT rows, as the owner decided on 2026-12-07.

## Actions

- **MIGRATE**: the canonical exists and covers the Master variants. Swap the call site.
- **EXTEND**: the canonical exists but lacks a Master variant or state. Add it first, then migrate.
- **PROMOTE**: there is no canonical yet. Upgrade the best existing implementation to L2 (ADR-DS-02/07: upgrade or
  merge, no new family), then migrate the others.
- **ALIGN-LOCAL**: the row has a single owner and stays Local. Match its appearance to the Master set.
- **DESIGNER-REQUEST**: Master has no twin, or Master conflicts with an approved behavior rule. Record it as R-###
  and do not guess.

## Mapping

| # | Open row (file) | Master set (FIG, node) | What Master shows | Action | Wave |
|---|---|---|---|---|---|
| 1 | `GamesPageIntro` (games) | Page Header FIG-038 `21056:26` | Title + supporting line | MIGRATE → `AppPageHeader` | W1 |
| 2 | `GameInfoRow` (L2, featured/card) | Game Row FIG-077 `21058:43878` | Icon, name, studio ®, Play Now button, "Free to Play" caption | **Corrected 2026-12-07 (D-401):** the existing L2 `GameInfoRow` is the Game Row; aligned. `GameActionRow` is Top Chart / Studio Game Row (FIG-081/080, D-399). `_AppRow` is a Mission Item card (FIG-061), not a row. `MissionGameRow` (icon + title + chevron, no studio/action data) has no Master twin: DIFFERENT, stays | W1 done |
| 3 | `StudioStat` (games studio hero) | Stat Tile FIG-123 `21058:74563` | Icon + value + label tile | MIGRATE → `StatTile` | W1 |
| 4 | `StudioCard` (games) | Game Studio Block FIG-070 `21058:44519` | 3 game tiles with reward pill, studio row, "See All" button | ALIGN (already the owner) | W1 |
| 5 | `ReelTile` (games), `HomeReelTile` (home) | Reel Card FIG-055 `21032:122459` | Poster, view count, 2-line title, studio chip | PROMOTE one → L2 `ReelCard`, merge the other | W1 |
| 6 | `HomeSponsoredCard` (home) | Sponsored Game Card FIG-088 `21033:135766` | Icon, Sponsored badge, name, domain · rating | MIGRATE → games `SponsoredGameCard` | W1 |
| 7 | onboarding `_GameCard` | Game Compact Card FIG-068 `18457:14096` | Compact game card | MIGRATE → `GameCompactCard` (check the onboarding→games import rule first) | W1 |
| 8 | home `_CoinTag` | Price Tag FIG-029/030 | Pill with coin plate | MIGRATE → `PriceTag(type: coins)` | W1 |
| 9 | onboarding `_Dots` (profile `_WalletDots` reclassified, D-414: decorative dot texture on the Wallet hero, not a pager; W2 Wallet card review) | Pager Dots FIG-151 `20490:43` | Active pill + inactive dots, 3 positions × 2 directions | MIGRATE → `AppPageIndicator` | W2 ✓ DONE (D-439): `AppPageIndicator(pager)` with Master colours; L1 `animationStyle` keeps the onboarding timing |
| 10 | tour `_Progress` dots, `GamesTourSpotlight` | Tour Step Dot FIG-033 `20027:285`, Focus Ring FIG-034 `20047:302` | Step dots; focus ring | MIGRATE dots → `AppPageIndicator`; merge `GamesTourSpotlight` into shared `TourSpotlight` (motion unchanged) | W1 |
| 11 | shop `_DataProgress` | Progress Bar `19882:62` | Brand gradient track | ALIGN-LOCAL with Shop Card MCI `20122:224` (local strip, not a Progress Bar instance) | W2 ✓ DONE (D-405, pill Overlay/Black-50 in D-419) |
| 12 | `ShopInventoryTabs` | Tabs FIG-022 `19875:200` | Segmented tabs | DONE → `AppSegmentedTabs(master)` | W1 (D-405) |
| 13 | `ShopMethodBadge` | Badge (Tonal) + Container roles | Tonal badge (e.g. "Popular") | DONE → `AppBadge(large, tonal, cyan/emerald)`; Primary-Container colour waits for W3 | W1 (D-405) |
| 14 | `ShopSelectionMark`, `SettingsChoiceMark` | Radio FIG-026 `19875:20` | Ring / filled white square-in-ring | DONE: Shop → L1 `AppRadioMark` (D-405); `SettingsChoiceMark` → `AppRadioMark`, deleted; Master inset ring added (D-408) | W1 ✓ |
| 15 | `ShopPackCard`, `ShopPhysicalPrizeCard`, `ShopCategoryCard` | Shop Card FIG-102 `20122:322` | Image, title/subtitle, PriceTag rows, gradient View Pack, % progress strip | ALIGN-LOCAL to Master (**high** visual change; supersedes the D-164 wireframe geometry) | W2 ✓ DONE: `ShopPackCard` (D-419), `ShopPhysicalPrizeCard` (D-420), CTA E-154; `ShopCategoryCard` DESIGNER-REQUEST R-140 |
| 16 | `ShopOwnedItemCard`, `ShopInventoryItems` | Inventory Item FIG-103 `20366:802` | Tinted icon plate, title, meta, status badge (In Review/Active/Expiring/Used/Failed/Activated) | ALIGN-LOCAL; status → `AppBadge` tones | W2 ✓ DONE (D-421) |
| 17 | `ShopPaymentMethodRow` | Payment Method FIG-104 `19862:43237` | Icon, title + Popular badge, gateway line, balance, radio, monthly-limit gradient bar | ALIGN-LOCAL + `AppRadio` + `AppProgressBar` | W2 ✓ DONE (D-422; dashed cut line pending export) |
| 18 | `ShopTransactionCard` | Transaction Card FIG-105 `18994:23130` | Transaction row with status | ALIGN-LOCAL | W2 ✓ DONE (D-423, E-155) |
| 19 | `ShopMoneyIcon` (18 uses), `HtmlCoinMark` | Price Tag / Icon FIG-030 `20078:314` | Circular plate: Points pink crown, Coins emerald, Token cyan, Level purple medal, Rial cyan bill; 16/20/24/48 | DONE D-407: L2 `PriceTagIcon`; `PriceTag` and Shop migrated; `ShopMoneyIcon`, `HtmlCoinMark` deleted | W2 ✓ |
| 20 | `ShopFilterChip` | Chip FIG-025 `19862:42707` | Check icon + label + count, selected = brand fill | MIGRATE → `AppFilterChip(presentation: master)`; supersede D-164 chip clause | W2 ✓ DONE: filter sheet (D-424); applied-filter dismiss chips DESIGNER-REQUEST R-141 |
| 21 | `ShopPackDivider`, `ShopHairline`, `ShopTicketDivider`, `_CoinDivider`, `_SummaryDivider`, auth `_DividerStroke` | Divider FIG-052 `20246:140050` | 1px hairline, single variant | MIGRATE plain hairlines → `AppDivider`. `ShopTicketDivider` (notched) has no twin: DESIGNER-REQUEST | W2 ✓ DONE (D-425): no plain hairline left (`ShopHairline` already `AppDivider`); pack/coin/receipt/auth lines are local vectors of Master composites and already match; `ShopTicketDivider` unused, deleted |
| 22 | `Countdown` (+ `_FlipDigit`, `_LiveQuestCountdown`) | Timer FIG-063 `21032:113452` | Digit plates with separator dots | PROMOTE → L2 `Countdown` (FAM-21, Expand-Contract via the feature export) | W2 ✓ DONE (D-426): L2 `lib/shared/widgets/countdown.dart` with Master Timer identity; FA unit order fixed to Master LTR |
| 23 | `QuestProgress`, `MissionQuestSteps`, onboarding `_Node`/`_Segment` | Quest Node FIG-058 `19882:108`, Quest Segment FIG-059 `19882:118` | Reward label above node; Start / Done / Upcoming; segment fill | PROMOTE `QuestProgress` → L2 built from Node+Segment; migrate onboarding and `MissionQuestSteps` | W2 ✓ DONE (D-427): L2 `QuestProgress`, node glyph 14 and pending segment aligned; onboarding stepper and `MissionQuestSteps` DESIGNER-REQUEST R-142 |
| 24 | `MissionQuestSteps` (alternative) | Requirements Card FIG-064 `20208:297` / Row FIG-065 `20208:190` | Rows with icon, label/value, progress bar, check | Not a match: requirements ≠ ordered steps. Keep row 23. FIG-064's only consumer is `shop_prizes_screen.dart:142` (inline): PROMOTE that to L2 `RequirementsCard` | W2 ✓ CLOSED (D-428): corrected — line 142 is a plain-text detail value, not a card; FIG-064/065 have no consumer, so no L2 is built (ADR-DS-12 B, BL-079); `MissionQuestSteps` → R-142 |
| 25 | `SettingsRow` (39), `ProfilePreferenceRow`, `AccountToggleRow` | Settings Row FIG-044 `20686:198749`, List Item Toggle FIG-042 `19866:26` | Icon + title + supporting; trailing value+chevron / value / switch / radio / reward | EXTEND `ListRow` with `tone` (destructive / muted) and the Settings value layouts, then MIGRATE | W2 ✓ DONE (D-429; `ListRow` extended, three rows re-based; `p6-settings-row-cycle.md`) |
| 26 | `_MenuRow` (account menu), `AccountMenuItem` | Menu Item FIG-122 `21058:74580` | Icon + label + "N new" tonal badge | EXTEND `ListRow` with a trailing badge slot (`AppBadge`), then MIGRATE | W2 ✓ DONE (D-430; `AccountMenuItem` re-based, `AccountMenuBadge` deleted; legacy Light `_MenuRow` stays under D-231; `p6-menu-item-cycle.md`) |
| 27 | `SettingsVolumeRow` | none (FIG-044 has no slider) | — | DESIGNER-REQUEST (volume slider row) | W2 ✓ DONE (D-431; R-143 filed, no Master Slider set; no code change) |
| 28 | `PlayerHubAchievement`, `ProfileAchievementRow` | Achievement Row FIG-124 `20213:90` | Trophy/lock plate, title, Unlocked badge + date or progress, PriceTag reward | PROMOTE `ProfileAchievementRow` → L2 `AchievementRow`; migrate the HTML-derived hub tile | W2 ✓ DONE (D-432): ALIGN-LOCAL, row now composes `AppBadge` + `PriceTag`; hub tile has no Master twin → R-144, so no second consumer and no L2 promotion; `p6-achievement-row-cycle.md` |
| 29 | `PlayerHubInstalledGame`, `ProfileGameRow` | My Game Row FIG-125 `20213:180` | Icon, name, genre · rating · size, Installed/Failed badge, Open/Retry button | EXTEND `GameListRow` (add `failed` state + Open/Retry) or PROMOTE `ProfileGameRow`; decide in W2 by the variant diff | W2 ✓ DONE (D-433): neither; `GameListRow` is another set. `ProfileGameRow` ALIGN-LOCAL with `AppBadge` + `AppButton`; hub card → R-145; stale Tonal fill → E-156; `p6-my-game-row-cycle.md` |
| 30 | `LinkedServiceChoice`, `SettingsLinkedCard` | Linked Account Row FIG-126 `20213:135` | Link plate, service + Connected badge, masked email, Connect (fill) / Disconnect (destructive) | PROMOTE → L2 `LinkedAccountRow` (`AppButton` + `AppBadge`) | W2 ✓ DONE (D-434): ALIGN-LOCAL card with `AppBadge` (Disconnect is a Master local frame); `LinkedServiceChoice` is the picker → `ListRow` radio; one consumer, no L2; `p6-linked-account-cycle.md` |
| 31 | `_IdentityChoice`, `IdentityDocumentChoices`, `ShopDeliveryRecipient`, `AccountLimitOption` | Choice Row FIG-127 `20604:175` | Icon plate, title + Recommended badge, supporting, radio; selected = brand outline | PROMOTE `_IdentityChoice` → L2 `ChoiceRow`; migrate the other three | W2 ✓ DONE (D-435): L2 `ChoiceRow` (`AppBadge` + `AppRadioMark`) for KYC documents and Shop recipient; country row stays local (chevron row); `AccountLimitOption` is already `AppFilterChip` |
| 32 | `IdentityFaceCameraSurface`, `IdentityDocumentCameraSurface` | Camera View FIG-130 `20605:273` | Full-screen capture frame: top bar, guide (card / face oval), hint, shutter | ALIGN-LOCAL (single owner, KYC) | W2 ✓ DONE (D-436): already matches Master, no code change; FA wizard → row 46, FA tick ring stays physical (D-437) |
| 33 | `AddressMapPreview`, `AccountAddressMapScreen` | Map FIG-053 `20606:271`; Marker FIG-049; Control FIG-050; Callout FIG-051 | Static illustrated city map | Map body: DESIGNER-REQUEST/owner decision, because the code deliberately refuses a fake map image. Marker, Control and Callout: ALIGN-LOCAL (`AddressMapPin`) | W2 |
| 34 | `AccountSwitcherRow`, `PasswordAccountCard`, `ContinueAsCard` | Signed-in Account FIG-157 `21056:1607` | Avatar, name, contact, selected mark | Auth DONE: `PasswordAccountCard`, `ContinueAsCard` → L2 `SignedInAccountCard`. Profile `AccountSwitcherRow`: **DESIGNER-REQUEST R-139** (2026-12-08). FIG-157 is the sign-in card with Change, and Choice Row FIG-127 is a standalone Radio card; Master has no switcher set. Keeps the D-229 source | W1 (profile) / W1 (auth) |
| 35 | `JourneyHeader`, `AuthIntro`, `IdentityIntroTitle`, `ProfilePageHeading`, `MissionHeading` | Page Header FIG-038 `21056:26` | Title + supporting | Auth DONE for Password, OTP, Create Password, Username, Avatar (D-406). `AuthIntro` waits for an entry-screen decision (Master has no hero). `JourneyHeader` is a local frame in Master: no migration. player_profile DONE: 13 `ProfilePageHeading` sites → `AppPageHeader` (D-410); `IdentityIntroTitle` is a local Master frame (Title Container), no migration. Open: `ProfilePageHeading` in Shop and Legal, `MissionHeading` | W2 ✓ DONE (D-440): Shop and Legal → `AppPageHeader`, `ProfilePageHeading` deleted; `MissionHeading` already an `AppPageHeader` adapter. `AuthIntro` → `AppPageHeader` and deleted with the Auth Entry Master redesign (D-441). Row closed |
| 36 | `UsernameStatusBadge` | Badge (Tonal) | Text Field Trailing Status (not a Badge) | DONE → L1 `AppFieldStatus` (D-406) | W1 (D-406) |
| 37 | auth `_IdeaPill` | Chip FIG-025 | Small Fill Button, Tonal (not a Chip) | DONE → `AppButton(small, tonal, tone: primary)` (D-406) | W1 (D-406) |
| 38 | auth `_PointsPill` | Price Tag FIG-029 | Points pill | DONE → `PriceTag(points, small, pill)` (D-406) | W1 (D-406) |
| 39 | auth-local `AppToast` (name clash), `SettingsPasswordToast` | Toast FIG-020 `19845:288` | Toast | No Auth frame in Master has a toast; Master Toast `19845:288` (Status × Action × Language) has no canonical yet. Needs its own cycle | W2 |
| 40 | `AccountSubpageBar`, `ProfileBackBar`, `GamesBackBar`, `_ShopAppBar`, `_GameDetailsBar` | App Bar Container FIG-035 `18422:12447` | App Bar | PARTIAL: player_profile → `AccountBackAppBar` (`AppBarContent` + `BackAppBar`), `AccountSubpageBar` deleted, L1 Back/Game glyph 16 and Notifications trailing (D-409). Shop and Legal DONE (D-418): `AccountBackAppBar` promoted to L2 `PageBackAppBar`; the last `ProfileBackBar` sites (Shop delivery, Shop verify-first, Legal reader) migrated and `ProfileBackBar` deleted. `_ShopAppBar`, `_GameDetailsBar` and `GamesBackBar` already compose L1 `AppBarContent` (WRAPPER, D-391/D-393) | W1 ✓ |
| 41 | `IdentityActionFooter`, `SettingsActions` | Bottom CTA FIG-046 `21056:320` | Sticky CTA | DONE (D-411): `SettingsActions` → `BottomCta`, deleted. `IdentityActionFooter` is a local vertical Master CTA frame, no migration | W1 (D-411) |
| 42 | `AccountMenuStat`, `_Stat` ×2, `ProfileInviteStats`, `PlayerHubStatArtwork` | Stat Tile FIG-123 | Stat tile | DONE (D-412): `AccountMenuStat` → `StatTile` (tones), deleted. Local by Master: Light `_Stat` (D-231/D-175), `ProfileInviteStats`, `PlayerHubStatArtwork`, installed-game `_Stat` are frames, not Stat Tile instances | W1 (D-412) |
| 43 | `SettingsPasswordOtp` | OTP Field FIG-016 `18832:8031` | OTP cells | DONE (D-415): `AppOtpField` corrected to Master (370×62, flex cells, support box); 2 sites migrated, `SettingsPasswordOtp` and `DeletionCodeMessage` deleted | W1 |
| 44 | profile text inputs (9) | **Corrected 2026-12-08:** passwords are Base Password Field FIG-015 `18675:14621`; the other inputs are Base Label Text Field FIG-014 `18994:23694` | Text field | 44a DONE (D-416): `SettingsPasswordField` → `AppPasswordField`. 44b DONE (D-417): L1 `FieldInputPresentation.labeled`; `AddressInputField`, `IdentityFormField`, `ProfileBioField`, `ProfileDisplayNameField`, `ProfileUsernameField` compose it. `AccountEditField` stays (Light path, D-175/D-231) | W1 |
| 45 | profile progress tracks (`ProfileProgressTrack`, responsible today, `PlayerHubProgress`, storage bar) | Progress Bar FIG-031 `19882:62` | Brand 6px track | DONE (D-413): `ProfileProgressTrack` paints with `AppProgressBar` Brand. Local by Master: responsible (8px flat frame), Player Hub and storage (no Master counterpart) | W1 (D-413) |
| 46 | `kycCameraWizard`, `kycFaceWizard`, `kycFormWizard` artwork, `AddressSteps` (added 2026-12-08, D-436) | Step Wizard FIG-040 `20632:203392` | Steps 2..6 × Current × EN/FA; stretched Tour Step Dot segments, gap 6, FA fills from the right | PROMOTE → L2 `StepWizard` composing L1 Tour Step Dot (`AppPageIndicator`), replacing the fixed SVG exports | W2 ✓ DONE (D-438): L1 `AppPageIndicator.stepWizard` (EXTEND) + L2 `StepWizard`; 8 SVG call sites migrated, FA fills from the right |

## Tally

| Action | Rows |
|---|---|
| MIGRATE | 26 (1, 3, 6–14, 20, 21 part, 34–44) |
| EXTEND | 4 (19, 25, 26, 29) |
| PROMOTE to L2 | 7 (2, 5, 22, 23, 28, 30, 31); row 24 closed without a build (D-428) |
| ALIGN-LOCAL | 7 (4, 15, 16, 17, 18, 32, 33 part) |
| DESIGNER-REQUEST | 2 (`SettingsVolumeRow`, Map body); `ShopTicketDivider` was unused and deleted (D-425) |

## Notes and risks

- **Shop cards (15–18)** are the largest visible change. Master's Shop Card differs from the measured D-164
  wireframe: View Pack is a gradient button, and a % progress strip and PriceTag rows are new. Severity **high**.
  This needs Before/After and the owner's sign-off before the merge.
- **Superseded decisions.** W2 will record one new D-### that partially supersedes D-164 (shop geometry and chip
  clause), D-390 and D-391.
- **Layering checks before W1.** Row 7 (onboarding→games) and row 6 (home→games) must respect the feature-import
  rules in `tool/check_architecture.dart`. If the import is blocked, the card is promoted to L2 first.
- **Mapping status.** Rows 24 and 29 are hypotheses from screenshots only. Their final choice waits for a
  `get_metadata` variant diff in W2.
- **Counts.** Counts are call-site greps from 2026-12-07 and include the declaration line, so the real use count is
  one lower.
