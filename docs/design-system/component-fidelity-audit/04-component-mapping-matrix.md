<div dir="rtl">

# 04 — ماتریس نگاشت Figma ↔ Flutter ↔ مستندات

فایل Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط‌خواندنی) · تاریخ ممیزی: 2026-12-06 · تولیدشده با `evidence/scripts/reports.js` از `data/`.

## سطح شواهد (مخرج: 157 Main Component)

| شواهد | معنی | تعداد |
|---|---|---|
| NODE_ID_IN_CODE | Node ID همین Set (یا Variant آن) در کد یا Spec تولیدی آمده است | 23 از 157 (14.6٪) |
| CONTRACT | Contract در docs به این مفهوم اشاره می‌کند اما Node فایل دیگری را ذکر کرده | 30 از 157 (19.1٪) |
| NAME_ONLY | نامزد فقط با شباهت نام/نقش انتخاب شده؛ تطابق تأیید **نشده** است | 55 از 157 (35.0٪) |
| NONE | هیچ نامزدی پیدا نشد | 49 از 157 (31.2٪) |

## وضعیت اصلی (هر Set یک وضعیت اصلی؛ مخرج 157)

| وضعیت | تعداد |
|---|---|
| UNVERIFIED | 53 از 157 (33.8٪) |
| MISSING_IN_FLUTTER | 52 از 157 (33.1٪) |
| PARTIAL_MATCH | 26 از 157 (16.6٪) |
| DUPLICATE_IMPLEMENTATION | 16 از 157 (10.2٪) |
| UNUSED_COMPONENT | 4 از 157 (2.5٪) |
| VISUAL_MISMATCH | 3 از 157 (1.9٪) |
| INCORRECT_LEVEL | 2 از 157 (1.3٪) |
| MISSING_STATE | 1 از 157 (0.6٪) |

**FULL_MATCH = 0.** هیچ Setی با شواهد کافی (Node ID + مقایسه همه Variantها و Stateها + رندر) به‌عنوان تطابق کامل تأیید نشد؛ بهترین حالت PARTIAL_MATCH است. UNVERIFIED به هر نگاشتی که Node ID ندارد افزوده شده است.

## ماتریس کامل

| Figma | Set | Var | نامزد Flutter | شواهد | سند | وضعیت‌ها | یافته‌ها |
|---|---|---|---|---|---|---|---|
| - Button System | [Small Fill Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) | 12 | AppButton | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, MISSING_VARIANT, TOKEN_MISMATCH | F-008, F-009, F-010, F-020 |
| - Button System | [Medium Fill Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1809) | 12 | AppButton | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, MISSING_VARIANT, TOKEN_MISMATCH | F-008, F-009, F-010, F-020 |
| - Button System | [Large Fill Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) | 5 | AppButton | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, FIGMA_INCONSISTENCY | F-009, F-020, F-041 |
| - Button System | [Small Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1673) | 12 | AppButton | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, MISSING_VARIANT | F-008, F-009, F-020 |
| - Button System | [Medium Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1871) | 12 | AppButton | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, MISSING_VARIANT | F-008, F-009, F-020 |
| - Button System | [Large Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2067) | 5 | AppButton | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, FIGMA_INCONSISTENCY | F-009, F-020, F-041 |
| - Button System | [Small Icon Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1735) | 5 | AppButton(family: icon) | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, FIGMA_INCONSISTENCY | F-009, F-041 |
| - Button System | [Medium Icon Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1933) | 12 | AppButton(family: icon) | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, MISSING_VARIANT | F-008, F-009 |
| - Button System | [Large Icon Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2129) | 10 | AppButton(family: icon) | NODE_ID_IN_CODE | contracts/app_button.md | PARTIAL_MATCH, FIGMA_INCONSISTENCY | F-009, F-041 |
| - Badge System | [Small Badge Base](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16448-1663) | 10 | AppBadge | NODE_ID_IN_CODE | contracts/app_badge.md | PARTIAL_MATCH, UNVERIFIED | F-009, F-042 |
| - Badge System | [Medium Badge Base](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2201) | 10 | AppBadge | NODE_ID_IN_CODE | contracts/app_badge.md | PARTIAL_MATCH, UNVERIFIED | F-009, F-042 |
| - Badge System | [Large Badge Base](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2275) | 10 | AppBadge | NODE_ID_IN_CODE | contracts/app_badge.md | PARTIAL_MATCH, UNVERIFIED | F-009, F-042 |
| - Text Field System | [Base Text Field](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18562-5887) | 10 | AppTextField | NODE_ID_IN_CODE | contracts/text_field_system.md | PARTIAL_MATCH, UNVERIFIED | F-009 |
| - Text Field System | [Base Label Text Field](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23694) | 12 |  | NONE | - | MISSING_IN_FLUTTER, MISSING_IN_DOCUMENTATION, MISSING_STATE, UNVERIFIED | F-011 |
| - Text Field System | [Base Password Field](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18675-14621) | 20 | AppPasswordField | NODE_ID_IN_CODE | contracts/text_field_system.md | PARTIAL_MATCH, UNVERIFIED | F-009 |
| - Text Field System | [OTP Field](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18832-8031) | 10 | AppOtpField | CONTRACT | contracts/text_field_system.md | PARTIAL_MATCH, UNVERIFIED | F-005 |
| - Text Field System | [Radio Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16481-4815) | 8 | AppRadio, AppRadioGroup, AppRadioPresentation | NODE_ID_IN_CODE | contracts/text_field_system.md | UNUSED_COMPONENT, COMPONENT_NOT_REUSED, UNVERIFIED | F-016 |
| - Text Field System | [Chat Composer](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-4014) | 2 |  | NONE | - | MISSING_IN_FLUTTER, MISSING_IN_DOCUMENTATION, UNVERIFIED | F-012 |
| - Media System | [Media Thumbnail](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16432-9017) | 4 | GameMediaTile | NAME_ONLY | - | INCORRECT_LEVEL, UNVERIFIED | F-012 |
| - Toast & Notification System | [Toast](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) | 16 | ConfirmationToast, AppToast, SettingsPasswordToast | NAME_ONLY | - | DUPLICATE_IMPLEMENTATION, INCORRECT_LEVEL, VISUAL_MISMATCH, MISSING_IN_DOCUMENTATION, UNVERIFIED | F-013 |
| - Toast & Notification System | [Notification](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-289) | 11 |  | NONE | - | MISSING_IN_FLUTTER, MISSING_IN_DOCUMENTATION, UNVERIFIED | F-012 |
| - Tab System | [Tabs](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) | 8 | AppSegmentedTabs, MissionGamesTabs, ShopInventoryTabs, SourceLegalTabs | CONTRACT | contracts/app_segmented_tabs.md (cites wireframe nodes 1:1644) | VISUAL_MISMATCH, DUPLICATE_IMPLEMENTATION, TOKEN_MISMATCH, UNVERIFIED | F-014, F-015 |
| - Tab System | [Tab Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-44) | 4 | AppSegmentedTabs (internal tab) | CONTRACT | contracts/app_segmented_tabs.md | VISUAL_MISMATCH, UNVERIFIED | F-014 |
| - Tab System | [Segmented Control (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-51343) | 1 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Selection Control System | [Chip](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-42707) | 4 | AppFilterChip, ShopFilterChip | CONTRACT | contracts/app_filter_chip.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015, F-017 |
| - Selection Control System | [Radio](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-20) | 3 | AppRadio, SettingsChoiceMark, ShopSelectionMark | NAME_ONLY | - | DUPLICATE_IMPLEMENTATION, UNUSED_COMPONENT, UNVERIFIED | F-016 |
| - Selection Control System | [Switch](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-27) | 8 | AppSwitch | CONTRACT | contracts/app_switch.md | PARTIAL_MATCH, INCORRECT_LOCATION, UNVERIFIED | F-017 |
| - Selection Control System | [Radio Box](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20303-76) | 12 |  | NONE | reference/components/global_component_layer_matrix.md (AppSelectionTile, not implemented) | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Price Tag System | [Price Tag / Points](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-366) | 72 | RewardBadge, RewardPill, LeaderboardPointsTag, MissionRewardRow, ShopPriceLine | NAME_ONLY | contracts/reward_badge.md | DUPLICATE_IMPLEMENTATION, INCORRECT_LEVEL, MISSING_VARIANT, UNVERIFIED | F-015, F-019 |
| - Price Tag System | [Price Tag / Icon](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-314) | 20 | AppIcon artwork (coin/points marks), HtmlCoinMark | NAME_ONLY | - | UNVERIFIED, DUPLICATE_IMPLEMENTATION | F-019 |
| - Progress Bar System | [Progress Bar](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62) | 42 | AppProgressBar, MissionProgressLine, ProfileProgressTrack, PlayerHubProgress | CONTRACT | contracts/app_progress_bar.md | VISUAL_MISMATCH, DUPLICATE_IMPLEMENTATION, INCORRECT_LOCATION, UNVERIFIED | F-015, F-018, F-017 |
| - Icon Button System | [Icon Button](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-240) | 4 | ProfileBackBar (plate), AddressMapIconAction, AccountMenuClose | NAME_ONLY | contracts/settings_back_bar_instance.md | MISSING_IN_FLUTTER, DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-012, F-015 |
| - Tour Guide System | [Tour Step Dot](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20027-285) | 6 | TourSpotlight, GamesTourSpotlight, GuidedPageTour | NAME_ONLY | contracts/games_tour.md, mission_tours.md | UNVERIFIED, MISSING_IN_DOCUMENTATION | F-012 |
| - Tour Guide System | [Tour Focus Ring (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20047-302) | 1 | TourSpotlight | NAME_ONLY | contracts/games_tour.md | UNVERIFIED |  |
| - App Bar | [App Bar Container](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-12447) | 14 | AppBarContent, HomeAppBarContent, ProfileBackBar, GamesBackBar, AccountSubpageBar | NODE_ID_IN_CODE | contracts/app_bar.md | PARTIAL_MATCH, MISSING_VARIANT, DUPLICATE_IMPLEMENTATION | F-021, F-015 |
| - Navigator Bar | [Navigator Bar Container](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11475) | 10 | AppNavigationBar | NODE_ID_IN_CODE | contracts/navigation_bar.md | PARTIAL_MATCH, UNVERIFIED | F-021 |
| - Navigator Bar | [Vertical Navigation Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11155) | 6 | AppNavigationItem, NavigationItemPresentation | NODE_ID_IN_CODE | contracts/navigation_bar.md | PARTIAL_MATCH, MISSING_STATE | F-021 |
| - Common | [Page Header](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-26) | 2 | ProfilePageHeading, GamesPageIntro, MissionHeading | NAME_ONLY | contracts/settings_* | DUPLICATE_IMPLEMENTATION, INCORRECT_LEVEL, UNVERIFIED | F-015 |
| - Common | [Section Header](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21031-373) | 2 | AppSectionHeader, MissionHeading | CONTRACT | contracts/section_header.md | PARTIAL_MATCH, INCORRECT_LEVEL, UNVERIFIED | F-017, F-015 |
| - Common | [Step Wizard](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20632-203392) | 40 | AddressSteps, IdentityFlowForm steps | NAME_ONLY | reports/setting/settings-implementation-prd-v2.md | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Common | [List Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-55) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Common | [List Item / Toggle](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-26) | 4 | AccountToggleRow, ProfilePreferenceRow | NAME_ONLY | contracts/settings_preferences_instances.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Common | [List Item / Radio](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-449) | 2 | SettingsChoiceMark rows | NAME_ONLY | - | UNVERIFIED | F-016 |
| - Common | [Settings Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20686-198749) | 14 | SettingsRow, AccountToggleRow, SettingsVolumeRow | CONTRACT | contracts/settings_menu_item_instance.md | INCORRECT_LEVEL, DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015, F-022 |
| - Common | [Details Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20207-2683) | 4 | AppKeyValueRow (unused), ShopReceipt | NAME_ONLY | contracts/app_key_value_row.md | UNUSED_COMPONENT, COMPONENT_NOT_REUSED, UNVERIFIED | F-016 |
| - Common | [Bottom CTA](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-320) | 2 | AppStickyActionBar (unused), IdentityActionFooter | CONTRACT | contracts/app_sticky_action_bar.md | UNUSED_COMPONENT, COMPONENT_NOT_REUSED, FIGMA_INCONSISTENCY, UNVERIFIED | F-016, F-041 |
| - Common | [Theme Option](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-292) | 12 | SettingsThemePicker | NAME_ONLY | contracts/settings_preferences_instances.md | UNVERIFIED |  |
| - Common | [Theme Picker](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-431) | 6 | SettingsThemePicker | NAME_ONLY | contracts/settings_preferences_instances.md | UNVERIFIED |  |
| - Common | [Map Marker](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-279) | 7 | AddressMapPin, filtered marker PNG | CONTRACT | contracts/settings_filtered_marker_rendering.md | PARTIAL_MATCH, UNVERIFIED |  |
| - Common | [Map Control](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-296) | 3 | AddressMapControls | NAME_ONLY | contracts/settings_address_map_instances.md | UNVERIFIED |  |
| - Common | [Map Callout](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-621) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Common | [Divider (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20246-140050) | 1 | ShopHairline, ShopPackDivider, LabeledDivider | NAME_ONLY | - | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Common | [Map (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20606-271) | 1 | AccountAddressMapScreen | CONTRACT | contracts/settings_address_map_*.md | UNVERIFIED |  |
| - Home | [Story](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-142744) | 6 | HomeStoryTile | CONTRACT | contracts/home.md (file fIJ70...) | UNVERIFIED, MISSING_ID | F-004, F-024 |
| - Home | [Reel Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-122459) | 2 | HomeReelTile, ReelTile | CONTRACT | contracts/home.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Home | [Event Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21184) | 2 | HomeEventBanner | CONTRACT | contracts/home.md | UNVERIFIED | F-004 |
| - Home | [Daily Streak](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21310) | 2 | HomeStreakCard | CONTRACT | contracts/home.md | UNVERIFIED | F-004 |
| - Mission | [Quest Node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-108) | 6 | QuestProgress, MissionQuestSteps | CONTRACT | contracts/quest_progress.md | UNVERIFIED | F-004 |
| - Mission | [Quest Segment](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-118) | 4 | QuestProgress | CONTRACT | contracts/quest_progress.md | UNVERIFIED | F-004 |
| - Mission | [Mission Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19893-55162) | 2 | MissionTaskCard, QuestCard, MissionReadyQuestCard | CONTRACT | contracts/quest_card.md, mission_feature_cards.md | UNVERIFIED | F-004 |
| - Mission | [Mission Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-242) | 4 | MissionPanelCard, MissionSurfaceCard | NAME_ONLY | contracts/mission_feature_cards.md | UNVERIFIED, MISSING_ID | F-024 |
| - Mission | [Thumbnail](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20119-661) | 4 |  | NONE | - | UNVERIFIED |  |
| - Mission | [Timer](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-113452) | 2 | Countdown | CONTRACT | contracts/countdown.md | UNVERIFIED, MISSING_ID | F-024 |
| - Mission | [Requirements Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-297) | 4 | MissionInstructions? | NAME_ONLY | - | UNVERIFIED |  |
| - Mission | [Requirement Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-190) | 8 |  | NONE | - | UNVERIFIED |  |
| - Mission | [Report Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1757) | 2 | MissionReceipt | NAME_ONLY | - | UNVERIFIED, MISSING_ID | F-024 |
| - Mission | [Mission History Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-140425) | 6 | MissionReceipt | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Game Compact Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14096) | 4 | GameCompactCard | NODE_ID_IN_CODE | contracts/game_compact_card.md | PARTIAL_MATCH, UNVERIFIED | F-004 |
| - Games | [Games Expand Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14486) | 2 | GameExpandCard | NODE_ID_IN_CODE | contracts/game_expand_card.md | PARTIAL_MATCH, FIGMA_INCONSISTENCY, UNVERIFIED | F-043 |
| - Games | [Game Studio Block](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44519) | 2 | StudioHero | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Live Event Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44609) | 2 | StudioEventCard | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Coming Soon Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44708) | 2 | ComingSoonCard | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Perk Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44622) | 2 | FollowerPerk | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Game Hero Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-333) | 2 | HomeHeroBanner, FeaturedGameHero (unused) | NAME_ONLY | contracts/home_hero_banner.md | UNUSED_COMPONENT, UNVERIFIED | F-016 |
| - Games | [Game Level Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44563) | 2 | GamePlayProgressSection | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Studio Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20231-133188) | 6 | StudioCard | NODE_ID_IN_CODE | - | PARTIAL_MATCH, UNVERIFIED |  |
| - Games | [Game Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43878) | 2 | DownloadGameRow, GameActionRow | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Game List Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-397) | 10 | DownloadGameRow, ProfileGameRow, PlayerHubInstalledGame | NAME_ONLY | - | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Games | [Studio News Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44664) | 2 | StudioNewsRow | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Studio Game Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44653) | 2 | StudioListedGame | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Top Chart Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43911) | 2 | GamesChartList | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Bookmark Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44080) | 2 | GamesBookmarksScreen rows | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Comment](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11914) | 4 | ReviewTile | NODE_ID_IN_CODE | - | PARTIAL_MATCH, FIGMA_INCONSISTENCY, UNVERIFIED | F-043 |
| - Games | [Rating Summary](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44134) | 2 | RatingSummary | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [AI Review Summary](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44159) | 2 | AiSummaryCard | NAME_ONLY | - | UNVERIFIED |  |
| - Games | [Rate This Game](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44190) | 2 | GameReviewAction | NAME_ONLY | - | UNVERIFIED |  |
| - Ads | [Ad Section Header](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135736) | 2 | AppSectionHeader (Why this ad action) | NAME_ONLY | contracts/home.md | UNVERIFIED |  |
| - Ads | [Sponsored Game Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135766) | 2 | SponsoredGameCard, HomeSponsoredCard | NAME_ONLY | contracts/home.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Ads | [Sponsored Studio Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1280) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED |  |
| - Ads | [Sponsored Quest](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1216) | 2 | MissionSponsoredQuest | NAME_ONLY | contracts/mission_feature_cards.md | UNVERIFIED |  |
| - Campaign | [Mission Campaign Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-288) | 2 | MissionCampaignBanner | NAME_ONLY | - | UNVERIFIED, MISSING_ID | F-024 |
| - Campaign | [Campaign List Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-414) | 2 | CampaignScreen cards | NAME_ONLY | - | UNVERIFIED |  |
| - Campaign | [Event and Offer Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11872) | 4 | EventOfferCard | NODE_ID_IN_CODE | - | PARTIAL_MATCH, UNVERIFIED |  |
| - Social | [Clan Chat Message](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-265) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Post Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-171) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Channel Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-134) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Server Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-141851) | 4 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Friend Avatar](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-274) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Clan Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-236) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Member Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-251) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Social | [Leaderboard Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-143755) | 4 | LeaderboardRankRow | NAME_ONLY | reference/components/global_component_layer_matrix.md | MISSING_STATE, MISSING_ID, UNVERIFIED | F-024 |
| - Store | [Shop Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20122-322) | 8 | ShopPackCard, ShopPhysicalPrizeCard, ShopCategoryCard | CONTRACT | contracts/shop_fidelity.md (file 6j6P4...) | UNVERIFIED | F-004 |
| - Store | [Inventory Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20366-802) | 48 | ShopOwnedItemCard, ShopPointsInventory | CONTRACT | contracts/shop_fidelity.md | UNVERIFIED, MISSING_ID | F-004, F-024 |
| - Store | [Payment Method](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-43237) | 6 | ShopPaymentMethodRow | CONTRACT | contracts/shop_fidelity.md | UNVERIFIED | F-004 |
| - Store | [Transaction Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23130) | 4 | ShopTransactionCard | CONTRACT | contracts/shop_fidelity.md | UNVERIFIED | F-004 |
| - Store | [Receipt Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20278-86) | 4 | ShopReceipt, ShopReceiptPaper | CONTRACT | contracts/shop_fidelity.md | UNVERIFIED, MISSING_ID | F-004, F-024 |
| - Support | [Help Tab](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-31) | 4 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Help Island](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-138) | 6 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Help Search Bar](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39353) | 2 | AppSearchField (generic) | NAME_ONLY | contracts/search_field.md | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Help Quick Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-215) | 8 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Help Message Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-208) | 16 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Help Step](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-270) | 6 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Help Contact Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39709) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [FAQ Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39590) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Answer Step](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39600) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Helpful Prompt](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-339) | 6 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Ticket Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-388) | 6 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Department Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20125-146373) | 48 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Topic Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-40135) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Chat Message / Short](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39267) | 2 | ShopPhysicalMessageBubble | NAME_ONLY | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Support | [Chat Message / Long](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39257) | 2 | ShopPhysicalMessageBubble | NAME_ONLY | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Profile | [Menu Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74580) | 2 | AccountMenuItem | CONTRACT | contracts/settings_menu_item_instance.md (file fIJ70...) | UNVERIFIED | F-004 |
| - Profile | [Stat Tile](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74563) | 2 | AccountMenuStat, ProfileStatsCard | NAME_ONLY | contracts/settings_profile_instances.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Profile | [Achievement Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-90) | 4 | ProfileAchievementRow, PlayerHubAchievement | CONTRACT | contracts/settings_achievements_instances.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Profile | [My Game Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-180) | 4 | ProfileGameRow, PlayerHubInstalledGame | CONTRACT | contracts/settings_my_games_instances.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |
| - Profile | [Linked Account Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-135) | 4 | SettingsLinkedCard, LinkedServiceChoice | CONTRACT | contracts/settings_linked_instances.md | UNVERIFIED |  |
| - Profile | [Choice Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-175) | 4 | IdentityDocumentChoices, AccountLimitOption | NAME_ONLY | contracts/settings_identity_verification_flow.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-016 |
| - Profile | [Verify Status](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-196) | 8 | AppStatusChip?, IdentityResultHero | NAME_ONLY | - | UNVERIFIED |  |
| - Profile | [Address Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-268) | 6 | AddressSavedCard | CONTRACT | contracts/settings_address_instances.md | UNVERIFIED |  |
| - Profile | [Camera View](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20605-273) | 6 | IdentityDocumentCameraSurface, IdentityFaceCameraSurface | CONTRACT | contracts/settings_identity_verification_flow.md | UNVERIFIED |  |
| - Profile | [ID Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20756-203189) | 2 |  | NONE | - | UNVERIFIED |  |
| - Profile | [Device Row (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19864-50301) | 1 | SettingsDeviceCard | NAME_ONLY | contracts/settings_security_instances.md | UNVERIFIED |  |
| - Profile | [Wallet Card (standalone component, Legacy Wallet section)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-54178) | 1 | AccountWalletBody | NAME_ONLY | - | UNVERIFIED, FIGMA_INCONSISTENCY | F-044 |
| - Profile | [Wallet Row (standalone component, Legacy Wallet section)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20133-210) | 1 | AccountWalletBody | NAME_ONLY | - | UNVERIFIED, FIGMA_INCONSISTENCY | F-044 |
| - Wallet | [Wallet Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-113) | 6 |  | NONE | - | MISSING_IN_FLUTTER, FIGMA_INCONSISTENCY, UNVERIFIED | F-012, F-044 |
| - Wallet | [Bill Card](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-335) | 6 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Card Option](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-778) | 12 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Design Tile](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-779) | 20 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Card Editor](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-780) | 6 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Method Option](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1135) | 8 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Chip Swatch](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20573-197734) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Wallet Action](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-849) | 8 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Wallet Transaction](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20552-900) | 6 | ShopTransactionCard | NAME_ONLY | - | MISSING_IN_FLUTTER, FIGMA_INCONSISTENCY, UNVERIFIED | F-012, F-044 |
| - Wallet | [Feature Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-851) | 8 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Detail Row](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-855) | 4 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Balance Split](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-76300) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Wallet Insight](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20558-1013) | 4 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Wallet Promo](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-75900) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Card Wordmark](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20495-275) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Logo Tile](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-459) | 3 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Pager Dots](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20490-43) | 6 | AppPageIndicator | NAME_ONLY | contracts/page_indicator.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED, FIGMA_INCONSISTENCY | F-045 |
| - Wallet | [Tier Badge](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1063) | 10 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Catalog Header](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-1766) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Colour Swatch](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1082) | 2 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Wallet | [Platform Mark (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20509-715) | 1 | PlatformGlyph | NAME_ONLY | - | UNVERIFIED |  |
| - Wallet | [Shetab Tile (standalone component)](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1025) | 1 |  | NONE | - | MISSING_IN_FLUTTER, UNVERIFIED | F-012 |
| - Auth | [Signed-in Account](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-1607) | 2 | AccountSwitcherRow, ContinueAsCard, PasswordAccountCard | NAME_ONLY | contracts/auth_entry_primitives.md | DUPLICATE_IMPLEMENTATION, UNVERIFIED | F-015 |

## جهت معکوس: Flutter بدون معادل Figma

کامپوننت‌های L1 و L2 که به هیچ Set فایل فعلی نگاشت نشدند (MISSING_IN_FIGMA یا مرجع در فایل دیگر):

| کلاس | سطح | مسیر | استفاده |
|---|---|---|---|
| AccountAvatar | Global L2 | lib/shared/widgets/account_avatar.dart:22 | 5 |
| AdExplanationContent | Global L2 | lib/shared/widgets/ad_explanation_content.dart:14 | 2 |
| AuthIntro | Global L2 | lib/shared/widgets/auth_intro.dart:4 | 1 |
| CollectionSection | Global L2 | lib/shared/widgets/collection_section.dart:8 | 26 |
| CompleteTapEnvelope | Global L2 | lib/shared/widgets/complete_tap_envelope.dart:8 | 1 |
| GameInfoRow | Global L2 | lib/shared/widgets/game_info_row.dart:13 | 5 |
| HtmlDownArrow | Global L2 | lib/shared/widgets/html_down_arrow.dart:8 | 1 |
| JourneyConfetti | Global L2 | lib/shared/widgets/journey_confetti.dart:19 | 2 |
| LeaderboardPodiumPlayer | Global L2 | lib/shared/widgets/leaderboard_board.dart:269 | 3 |
| MissionConfetti | Global L2 | lib/shared/widgets/mission_confetti.dart:157 | 1 |
| AppParallaxCanvas | Global L2 | lib/shared/widgets/parallax/app_parallax_canvas.dart:14 | 1 |
| PlayerAvatar | Global L2 | lib/shared/widgets/player_avatar.dart:52 | 19 |
| PlayerPageFrame | Global L2 | lib/shared/widgets/player_page_frame.dart:5 | 2 |
| RatingBadge | Global L2 | lib/shared/widgets/rating_badge.dart:8 | 2 |
| SectionError | Global L2 | lib/shared/widgets/section_error.dart:6 | 25 |
| SettingsRequestFeedback | Global L2 | lib/shared/widgets/settings_request_feedback.dart:10 | 4 |
| PageMotionScope | Global L1 | packages/design_system/lib/src/adaptive/page_motion.dart:8 | 9 |
| PageBodyMotion | Global L1 | packages/design_system/lib/src/adaptive/page_motion.dart:106 | 6 |
| PageBarMotion | Global L1 | packages/design_system/lib/src/adaptive/page_motion.dart:152 | 3 |
| PageScaffold | Global L1 | packages/design_system/lib/src/adaptive/page_scaffold.dart:12 | 35 |
| AppBarScaffoldAdapter | Global L1 | packages/design_system/lib/src/components/app_bars/app_bar_scaffold_adapter.dart:8 | 5 |
| AppStatusChip | Global L1 | packages/design_system/lib/src/components/badges/app_status_chip.dart:95 | 1 |
| ButtonHitRegion | Global L1 | packages/design_system/lib/src/components/buttons/app_button.dart:347 | 13 |
| ButtonHitTarget | Global L1 | packages/design_system/lib/src/components/buttons/app_button.dart:412 | 5 |
| AppFilterBar | Global L1 | packages/design_system/lib/src/components/chips/app_filter_chip.dart:485 | 1 |
| AppKeyValueRow | Global L1 | packages/design_system/lib/src/components/collections/app_key_value_row.dart:112 | 0 |
| AppShelf | Global L1 | packages/design_system/lib/src/components/collections/app_shelf.dart:19 | 18 |
| AppCheckbox | Global L1 | packages/design_system/lib/src/components/fields/app_checkbox.dart:16 | 2 |
| AppOtpCell | Global L1 | packages/design_system/lib/src/components/fields/app_otp_field.dart:35 | 2 |
| AppSearchField | Global L1 | packages/design_system/lib/src/components/fields/app_search_field.dart:10 | 3 |
| AppFieldSurface | Global L1 | packages/design_system/lib/src/components/fields/field_surface.dart:9 | 1 |
| AppNavigationBarHost | Global L1 | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:188 | 1 |
| AppStickyActionBar | Global L1 | packages/design_system/lib/src/components/navigation/app_sticky_action_bar.dart:59 | 0 |
| AppDialog | Global L1 | packages/design_system/lib/src/components/sheets/app_dialog.dart:11 | 1 |
| AppFilterSheet | Global L1 | packages/design_system/lib/src/components/sheets/app_filter_sheet.dart:47 | 2 |
| AppSheet | Global L1 | packages/design_system/lib/src/components/sheets/app_sheet.dart:13 | 13 |
| AppIcon | Global L1 | packages/design_system/lib/src/icons/app_icon.dart:9 | 0 |
| UiIdentityScope | Global L1 | packages/design_system/lib/src/identity/element_identity.dart:85 | 121 |
| ElementIdentity | Global L1 | packages/design_system/lib/src/identity/element_identity.dart:171 | 55 |
| PressAction | Global L1 | packages/design_system/lib/src/interaction/press_action.dart:7 | 95 |

40 کلاس. بخشی از این‌ها جزء داخلی یا Primitive هستند (PressAction، UiIdentityScope، AppIcon) و نیاز به Set ندارند؛ بقیه یا در فایل‌های دیگر Figma طراحی شده‌اند یا Provisional هستند. تفکیک قطعی بدون فایل‌های دیگر Figma ممکن نیست (UNVERIFIED).

</div>
