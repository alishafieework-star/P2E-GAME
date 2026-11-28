# Pre-Games component baseline

Frozen at the start of Games classification, revision `7035f33`. This file does not include Games proposals. Those are in `01-global-inventory.md`.

The October matrix (`docs/reference/components/global_component_layer_matrix.md`) covered 108 Shop, Leaderboard, and Missions frames. Later decisions moved several of its layer-2 paths:

- D-101: game cards stay in the `games` public API. Home only orders sections. `GameInfoRow` and `RewardBadge` are shared because missions cannot import games.
- D-162: leaderboard podium, rank row, and points tag live in `lib/shared/widgets/leaderboard_board.dart`.
- D-163: shop pack, prize, payment, receipt, history, rewards, and Plus stay in `lib/features/shop` until a second feature needs one.
- D-067: a single-owner widget stays in its feature.

“Implemented” means a widget with that responsibility exists. “Identified” means the matrix named it and the code does not have that family yet.

## Matrix layer 1

| Key | Matrix name | Code now | Status |
|---|---|---|---|
| MX-L1-01 | `AppFilterChips` / `AppFilterBar` | `AppFilterChip`, `AppFilterBar`, `chip.filter-chip`, `chip.filter-bar` | Implemented. Shop also has a separate `shop.filter-chip` (D-164). |
| MX-L1-02 | `AppStatusChip` / `AppStatusBadge` | `AppStatusChip` `badge.status-chip`, plus `AppBadge` `badge.base` | Implemented. |
| MX-L1-03 | `AppKeyValueRow` | `AppKeyValueRow` `collection.key-value-row` | Implemented. |
| MX-L1-04 | `AppProgressBar` | `AppProgressBar` `progress.bar` | Implemented. Missions also has feature-local progress drawings. |
| MX-L1-05 | `AppSelectionTile` / `AppRadioCard` | `AppRadio`, `AppCheckbox`. No `AppSelectionTile`. | Identified, not built as that family. |
| MX-L1-06 | `AppBanner` / `AppCallout` | No `AppBanner`. Shop and missions draw their own notices. | Identified, not built. |
| MX-L1-07 | `AppStickyActionBar` | `AppStickyActionBar` `navigation.sticky-action-bar` | Implemented. |
| MX-L1-08 | `AppSegmentedTabs` | `AppSegmentedTabs` `tabs.segmented` | Implemented. |
| MX-L1-09 | `AppTimeline` | No `AppTimeline`. | Identified, not built. |
| MX-L1-10 | `AppPodium` | Podium is the shared leaderboard widget, not a Design System `AppPodium`. | Moved by D-162. The matrix layer-1 widget was not built. |
| MX-L1-11 | `AppStateHero` / `AppEmptyState` | `SectionError` and screen-level status patterns. No `AppStateHero`. | Identified, not built under that name. |
| MX-L1-12 | `AppCountdownCard` | `Countdown` inside missions. | Identified as Design System, not built there. |
| MX-L1-13 | `AppSkeletonCard` | No skeleton card family found. | Identified, not built. |
| MX-L1-14 | `AppNpsScale` | No NPS widget found. | Identified, not built. |

## Matrix layer 2

| Key | Matrix name | Code now | Status |
|---|---|---|---|
| MX-L2-01 | `AppMissionCard` | Mission cards live in `lib/features/missions` (`QuestCard`, `MissionTaskCard`, `MissionStoryCard`, and related panels). Not `lib/shared/widgets/mission_card.dart`. | Path superseded. Responsibility exists inside the feature. |
| MX-L2-02 | `AppQuestStepRow` / `QuestHero` | `MissionQuestSteps`, `QuestProgress`, `QuestCard` in missions. | Path superseded. Still feature-owned. |
| MX-L2-03 | `LeaderboardRankRow` | `leaderboard_board.dart` | Implemented at the D-162 path. |
| MX-L2-04 | `LeaderboardStickyRankBar` | No separate sticky-bar file. Rank presentation is in `leaderboard_board.dart`. | Partially covered. The separate widget was not built. |
| MX-L2-05 | `CoinPackCard` | `ShopPackCard` `shop.pack-card` in the shop feature. | Kept in shop by D-163. |
| MX-L2-06 | `RewardPackageCard` | Shop data-pack presentation inside `ShopPackCard`. | Kept in shop. |
| MX-L2-07 | `RelatedOrderCard` | `ShopTransactionCard` and receipt widgets. No `related_order_card.dart`. | Responsibility is shop-local. The shared file was not created. |
| MX-L2-08 | `ChatMessageBubble` | `ShopPhysicalMessageBubble` and mission conversation UI. No shared bubble file. | Not promoted. |
| MX-L2-09 | `MissionRewardTiles` | `RewardBadge`, `RewardPill`, mission reward rows. | Shared reward pieces exist. The twin-tile widget named in the matrix does not. |
| MX-L2-10 | `QaDisputeCard` | QA screens in missions. No shared dispute card. | Feature-owned. |
| MX-L2-11 | `ReferralProgressCard` | Account invite body. No shared referral card file. | Feature-owned. |

## Matrix layer 3

| Key | Matrix name | Code now | Status |
|---|---|---|---|
| MX-L3-01 | `DiscountCodeInput` | `ShopDiscountField` `shop.discount-field` | Implemented in shop. |
| MX-L3-02 | `PrizeCard` | Shop prize screens and `ShopPrizeDetailContent` | Implemented in shop, split across the prize flow. |
| MX-L3-03 | `ShopPointsHeaderCard` | `ShopPointsInventory` and coin header widgets | Implemented in shop under later names. |
| MX-L3-04 | `LeaderboardRewardTiers` | Not found as that type. | Identified, not built under that name. |
| MX-L3-05 | `GameBoardTileCard` | Not found as that type. Game compact/expand cards are a different family. | Identified, not built. |
| MX-L3-06 | Leaderboard sheets | Not found as those four sheet types. `AppSheet` is the shared shell. | Shell exists. The four sheets were not found. |
| MX-L3-07 | `MissionCategoryTile` | `MissionCategoryTile` | Implemented in missions. |
| MX-L3-08 | `QaTestCard` | QA screens. No type of that name. | Flow exists. The named widget was not found. |
| MX-L3-09 | `QaBugReportRow` | QA screens. No type of that name. | Flow exists. The named widget was not found. |
| MX-L3-10 | `PartnerAppCard` | Apps screens in missions. | Flow exists inside the feature. |
| MX-L3-11 | `SurveyEngineView` | `SurveysScreen`, `SurveyIntroScreen`, `SurveyAttemptScreen` | Implemented as screens plus `MissionSurveyChoice`, not one engine widget. |

## Families in code that the matrix did not list

These already existed before this Games pass. Private layout helpers inside a parent file are not separate families. They are listed under the parent in the global inventory.

### Layer 1, implemented

| `componentId` | Widget | Path |
|---|---|---|
| `button.base` | `AppButton` | `packages/design_system/lib/src/components/buttons/app_button.dart` |
| `badge.base` | `AppBadge` | `packages/design_system/lib/src/components/badges/app_badge.dart` |
| `text-field.general` | `AppTextField` | `packages/design_system/lib/src/components/fields/app_text_field.dart` |
| `text-field.password` | `AppPasswordField` | same file |
| `text-field.otp` | `AppOtpField` | `packages/design_system/lib/src/components/fields/app_otp_field.dart` |
| `field.checkbox` | `AppCheckbox` | `packages/design_system/lib/src/components/fields/app_checkbox.dart` |
| `radio.base` | `AppRadio` | `packages/design_system/lib/src/components/fields/app_radio.dart` |
| `app-bar.container` | `AppBarContent` | `packages/design_system/lib/src/components/app_bars/app_bar_content.dart` |
| `app-bar.action` | actions inside that bar | same area |
| `navigation.bar` | `AppNavigationBar` | `packages/design_system/lib/src/components/navigation/app_navigation_bar.dart` |
| `navigation.item` | `AppNavigationItem` | `packages/design_system/lib/src/components/navigation/navigation_item.dart` |
| `sheet.app` | `AppSheet` | `packages/design_system/lib/src/components/sheets/app_sheet.dart` |
| `dialog.app` | `AppDialog` | `packages/design_system/lib/src/components/sheets/app_dialog.dart` |
| filter sheet | `AppFilterSheet` | `packages/design_system/lib/src/components/sheets/app_filter_sheet.dart` |
| `collection.section-header` | `AppSectionHeader` | `packages/design_system/lib/src/components/collections/app_section_header.dart` |
| `collection.shelf` | `AppShelf` | `packages/design_system/lib/src/components/collections/app_shelf.dart` |
| `collection.page-indicator` | `AppPageIndicator` | `packages/design_system/lib/src/components/collections/app_page_indicator.dart` |
| `layout.page-scaffold` | `PageScaffold` | `packages/design_system/lib/src/adaptive/page_scaffold.dart` |
| icon artwork | `AppIcon` | `packages/design_system/lib/src/icons/app_icon.dart` |

### Layer 2, implemented

| `componentId` or name | Path | Why it is shared |
|---|---|---|
| `game.info-row` | `lib/shared/widgets/game_info_row.dart` | Games and missions (D-101). |
| `reward.badge` | `lib/shared/widgets/reward_badge.dart` | Games and missions. |
| `reward.pill` | `lib/shared/widgets/reward_pill.dart` | Product reward label. |
| `collection.section` | `lib/shared/widgets/collection_section.dart` | Home sections (D-103). |
| `PlayerAvatar` | `lib/shared/widgets/player_avatar.dart` | Auth, Home, account (D-140). |
| `CoverImage` helper | `lib/shared/widgets/cover_image.dart` | Decode-size helper, not a visual family. |
| `leaderboard_board.dart` | `lib/shared/widgets/leaderboard_board.dart` | D-162. |
| `SectionError` | `lib/shared/widgets/section_error.dart` | Failed section row. |
| `ConfirmationToast` | `lib/shared/widgets/confirmation_toast.dart` | Short confirmation. |
| `AppParallaxCanvas` | `lib/shared/widgets/parallax/` | D-143. Used by the hero. |
| `PlayerPageFrame` | `lib/shared/widgets/player_page_frame.dart` | Account page frame. |

`MissionConfetti` and `JourneyConfetti` are effects, not catalog families. `AuthIntro` is auth copy chrome.

### Layer 3 families already public inside their feature

| Owner | Families | Notes |
|---|---|---|
| `games` | `game.compact-card`, `game.expand-card`, `game.hero-banner`, `game.studio-card`, `game.event-offer-card`, `game.about-card`, `game.fact-card`, `game.media-tile`, `game.primary-data`, `game.rating-summary`, `game.ai-summary`, `game.review`, `FeaturedGameHero`, `GameShelfSection`, `GameDetailsScreen` | Home consumes the cards and the hero. Details widgets stay under `presentation/details/widgets/`. |
| `home` | `HomeAppBarContent` | Composes `HomeAppBar`. It is not a second bar family. |
| `shop` | Pack, prize, receipt, history, Plus, discount, filter, category, promo, payment, inventory, owned-code widgets | D-163. Ids already use the `shop.*` prefix. |
| `missions` | Quest, task, campaign, survey, category, carousel, and panel widgets | Single owner. |
| `auth` | Entry, OTP, password, username, continue-as | D-067. |
| `player_profile` | Hub, account chrome, edit field, follow-up pages | Single owner. |
| `onboarding`, `tour`, `legal` | One screen family each | `HomeTour` and `LegalDocument` stay there. |

Stage HUD and the HTML5 game stage are the play session, not browse components. They stay inside `games` and are out of the Games-tab visual inventory except as the existing play destination’s later step.
