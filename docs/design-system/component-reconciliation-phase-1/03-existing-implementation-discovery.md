# 03 — کشف پیاده‌سازی‌های موجود

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## روش (مسیرهای A تا D)

| مسیر | شرح | ابزار |
|---|---|---|
| A — از Figma به کد | نام، Node ID، متن نمونه و آناتومی هر کامپوننت Figma در کد جست‌وجو شد | `discover.js` (S1–S6)، `doc-hits.js` (S7–S8) |
| B — از کد به Figma | تمام کلاس‌ها، Private Widgetها، Helperها (`_buildX`) و Painterها با AST فهرست و به نقش Figma نسبت داده شدند | `astscan.dart` (analyzer 14.7) |
| C — مراجع تاریخی | Node IDهای غایب از طریق Snapshotها و Contractها | `path-c-bridge.js` |
| D — مصرف و ساختار | Call siteها، پارامترها و آرگومان‌های خام؛ ساختار Inline | `build.js` |

سیگنال‌ها: S1 توکن نام کلاس و Helper، S2 متن Figma → کلید ARB → محل مصرف، S3 رشته‌های Fixture، S4 elementId، S5 Node ID در Dart، S6 ردیف ممیزی قبلی، S7 Doc comment، S8 Contract. سیگنال‌ها فقط نامزد تولید می‌کنند؛ تصمیم نهایی دستی است (`adjudication.js`).

## پوشش AST

| شاخص | مقدار |
|---|---|
| فایل Dart (غیر Generated) | 867 |
| کلاس | 2204 |
| کلاس Widget/State/Painter/Clipper | 977 |
|   عمومی | 574 |
|   خصوصی | 403 |
|   State | 207 |
| متد Helper | 237 |
| فراخوانی | 27293 |

| ریشه | فایل |
|---|---|
| lib/app | 87 |
| lib/core | 12 |
| lib/features | 541 |
| lib/l10n | 3 |
| lib/main.dart | 1 |
| lib/shared | 102 |
| packages/design_system | 88 |
| apps/design_system_viewer | 33 |

## سیگنال‌های خودکار

| سیگنال | کامپوننت با حداقل یک نتیجه |
|---|---|
| classes | 83 از ۱۵۷ |
| helpers | 24 از ۱۵۷ |
| arb | 73 از ۱۵۷ |
| literals | 74 از ۱۵۷ |
| elementIds | 76 از ۱۵۷ |
| nodeIds | 4 از ۱۵۷ |

Doc comment (S7): 13 کامپوننت · Contract (S8): 29 کامپوننت.

## پیاده‌سازی‌های ثبت‌شده

253 پیاده‌سازی (IMP) به یک یا چند FIG نسبت داده شد.

| سطح فیزیکی | IMP |
|---|---|
| Local | 135 |
| Private | 61 |
| L1 | 26 |
| Screen-local | 15 |
| L2 | 15 |
| L2-private | 1 |

| نوع | IMP |
|---|---|
| class | 189 |
| private-class | 57 |
| helper | 6 |
| inline | 1 |

| IMP | نام | نوع | سطح | فایل:خط | FIG و نقش | مصرف |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | class | L1 (DS package) | packages/design_system/lib/src/components/buttons/app_button.dart:27 | FIG-001:primary FIG-002:primary FIG-003:primary FIG-004:primary FIG-005:primary FIG-006:primary FIG-007:primary FIG-008:primary FIG-009:primary | 223 |
| IMP-002 | ShopGradientButton | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | FIG-001:parallel FIG-002:parallel FIG-004:parallel FIG-005:parallel | 5 |
| IMP-003 | AppBadge | class | L1 (DS package) | packages/design_system/lib/src/components/badges/app_badge.dart:9 | FIG-010:primary FIG-011:primary FIG-012:primary | 10 |
| IMP-004 | AppStatusChip | class | L1 (DS package) | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | FIG-010:parallel FIG-011:parallel FIG-128:candidate | 17 |
| IMP-005 | MissionCardBadge | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_card_badge.dart:8 | FIG-010:parallel | 3 |
| IMP-006 | ShopMethodBadge | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:288 | FIG-010:parallel | 1 |
| IMP-007 | AccountMenuBadge | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_badge.dart:6 | FIG-010:parallel | 1 |
| IMP-008 | MissionSourceTag | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_source_tag.dart:4 | FIG-010:parallel | 2 |
| IMP-009 | UsernameStatusBadge | class | Screen-local (auth) | lib/features/auth/src/presentation/username_screen.dart:339 | FIG-012:parallel | 3 |
| IMP-010 | AppTextField | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_text_field.dart:84 | FIG-013:primary FIG-014:part | 11 |
| IMP-011 | AppFieldSurface | class | L1 (DS package) | packages/design_system/lib/src/components/fields/field_surface.dart:8 | FIG-013:part | 2 |
| IMP-012 | IdentityFormField | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_form_field.dart:15 | FIG-014:parallel | 4 |
| IMP-013 | AddressInputField | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_input_field.dart:14 | FIG-014:parallel | 1 |
| IMP-014 | ProfileDisplayNameField | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart:11 | FIG-014:parallel | 1 |
| IMP-015 | ShopDiscountField | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_discount_field.dart:7 | FIG-014:parallel | 1 |
| IMP-016 | AppPasswordField | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_text_field.dart:104 | FIG-015:primary | 5 |
| IMP-017 | SettingsPasswordField | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_field.dart:11 | FIG-015:parallel | 4 |
| IMP-018 | AppOtpField | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_otp_field.dart:249 | FIG-016:primary | 3 |
| IMP-019 | AppOtpCell | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_otp_field.dart:35 | FIG-016:part | 3 |
| IMP-020 | SettingsPasswordOtp | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_otp.dart:11 | FIG-016:parallel | 2 |
| IMP-021 | AppRadio | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_radio.dart:166 | FIG-017:primary FIG-043:part | 4 |
| IMP-022 | AppRadioGroup | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_radio.dart:147 | FIG-017:part | 4 |
| IMP-023 | AppRadioPresentation | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_radio.dart:10 | FIG-017:part FIG-026:primary | 3 |
| IMP-024 | _AccountFollowupsState._support | helper | Private (player_profile) | lib/features/player_profile/src/presentation/account_followups.dart:830 | FIG-018:candidate | - |
| IMP-025 | GameMediaTile | class | Local (games) | lib/features/games/src/presentation/details/widgets/game_media_tile.dart:5 | FIG-019:primary | 1 |
| IMP-026 | GameMediaViewer | class | Local (games) | lib/features/games/src/presentation/details/widgets/game_media_viewer.dart:4 | FIG-019:part | 1 |
| IMP-027 | ShopPhysicalMedia | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:8 | FIG-019:parallel | 1 |
| IMP-028 | ShopPrizeMediaSlider | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_prize_detail_content.dart:392 | FIG-019:parallel | 2 |
| IMP-029 | ConfirmationToast | class | L2 (shared/widgets) | lib/shared/widgets/confirmation_toast.dart:6 | FIG-020:primary | 13 |
| IMP-030 | AppToast | class | Local (auth) | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:461 | FIG-020:parallel | 4 |
| IMP-031 | SettingsPasswordToast | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_toast.dart:11 | FIG-020:parallel | 2 |
| IMP-032 | ShopPhysicalNotice | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:701 | FIG-021:candidate | 1 |
| IMP-033 | AppSegmentedTabs | class | L1 (DS package) | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:75 | FIG-022:primary FIG-023:primary FIG-024:candidate | 4 |
| IMP-034 | MissionGamesTabs | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:7 | FIG-022:parallel | 1 |
| IMP-035 | ShopInventoryTabs | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:8 | FIG-022:parallel | 1 |
| IMP-036 | SourceLegalTabs | class | Local (legal) | lib/features/legal/src/presentation/widgets/source_legal_tabs.dart:7 | FIG-022:parallel | 1 |
| IMP-037 | _Tabs | private-class | Private (legal) | lib/features/legal/src/presentation/legal_reader_screen.dart:270 | FIG-022:parallel | 1 |
| IMP-038 | _Tab | private-class | Private (legal) | lib/features/legal/src/presentation/legal_reader_screen.dart:360 | FIG-023:parallel | 2 |
| IMP-039 | MissionGamesTabs._tab | helper | Local (missions) | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:32 | FIG-023:parallel | - |
| IMP-040 | AppFilterChip | class | L1 (DS package) | packages/design_system/lib/src/components/chips/app_filter_chip.dart:98 | FIG-025:primary | 13 |
| IMP-041 | ShopFilterChip | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_filter_chip.dart:9 | FIG-025:parallel | 5 |
| IMP-042 | _ChartChipSlot | private-class | Private (games) | lib/features/games/src/presentation/widgets/games_filter_options.dart:50 | FIG-025:parallel | 1 |
| IMP-043 | _IdeaPill | private-class | Private (auth) | lib/features/auth/src/presentation/username_screen.dart:273 | FIG-025:parallel | 1 |
| IMP-044 | SettingsChoiceMark | class | L2 (shared/widgets) | lib/shared/widgets/settings_choice_mark.dart:6 | FIG-026:parallel | 9 |
| IMP-045 | ShopSelectionMark | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:237 | FIG-026:parallel FIG-104:part | 1 |
| IMP-046 | AppSwitch | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_switch.dart:11 | FIG-027:primary | 4 |
| IMP-047 | SettingsRecoveryOption | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:195 | FIG-028:primary | 1 |
| IMP-048 | AccountLimitOption | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:4 | FIG-028:parallel | 2 |
| IMP-049 | LinkedServiceChoice | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:163 | FIG-028:parallel FIG-126:parallel | 1 |
| IMP-050 | RewardPill | class | L2 (shared/widgets) | lib/shared/widgets/reward_pill.dart:4 | FIG-029:primary | 1 |
| IMP-051 | RewardBadge | class | L2 (shared/widgets) | lib/shared/widgets/reward_badge.dart:8 | FIG-029:parallel | 10 |
| IMP-052 | LeaderboardPointsTag | class | L2 (shared/widgets) | lib/shared/widgets/leaderboard_board.dart:30 | FIG-029:parallel | 2 |
| IMP-053 | MissionRewardRow | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:7 | FIG-029:parallel | 4 |
| IMP-054 | _RewardPill | private-class | Private (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:29 | FIG-029:parallel | 2 |
| IMP-055 | ShopPriceLine | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_price_line.dart:9 | FIG-029:parallel | 0 |
| IMP-056 | _CoinTag | private-class | Private (home) | lib/features/home/src/presentation/widgets/home_streak_card.dart:159 | FIG-029:parallel | 1 |
| IMP-057 | _PointsPill | private-class | Private (auth) | lib/features/auth/src/presentation/account_journey_screens.dart:629 | FIG-029:parallel | 1 |
| IMP-058 | HtmlCoinMark | class | L2 (shared/widgets) | lib/shared/widgets/html_coin_mark.dart:4 | FIG-030:primary | 1 |
| IMP-059 | ShopMoneyIcon | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_money_icon.dart:11 | FIG-030:parallel | 17 |
| IMP-060 | AppIcon | class | L1 (DS package) | packages/design_system/lib/src/icons/app_icon.dart:7 | FIG-030:part | 0 |
| IMP-061 | AppProgressBar | class | L1 (DS package) | packages/design_system/lib/src/components/progress/app_progress_bar.dart:87 | FIG-031:primary | 12 |
| IMP-062 | MissionProgressLine | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:88 | FIG-031:parallel | 3 |
| IMP-063 | ProfileProgressTrack | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_progress_track.dart:9 | FIG-031:parallel | 2 |
| IMP-064 | PlayerHubProgress | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:290 | FIG-031:parallel | 2 |
| IMP-065 | _ProgressTrack | private-class | Private (games) | lib/features/games/src/presentation/details/game_play_progress_section.dart:588 | FIG-031:parallel | 1 |
| IMP-066 | _DataProgress | private-class | Private (shop) | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:888 | FIG-031:parallel | 1 |
| IMP-067 | AddressMapIconAction | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:108 | FIG-032:primary FIG-050:part | 4 |
| IMP-068 | AccountMenuClose | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_close.dart:7 | FIG-032:parallel | 2 |
| IMP-069 | _QuietIcon | private-class | Private (games) | lib/features/games/src/presentation/details/widgets/game_ratings.dart:414 | FIG-032:parallel | 4 |
| IMP-070 | _CircleIconButton | private-class | Private (games) | lib/features/games/src/stage/stage_hud.dart:126 | FIG-032:parallel | 3 |
| IMP-071 | GamesSearchIcon | class | Local (games) | lib/features/games/src/presentation/widgets/games_search_icon.dart:5 | FIG-032:parallel | 3 |
| IMP-072 | GamesItemAction | class | Local (games) | lib/features/games/src/presentation/widgets/games_item_parts.dart:188 | FIG-032:parallel | 10 |
| IMP-073 | TourSpotlight | class | Screen-local (tour) | lib/features/tour/src/presentation/home_tour.dart:789 | FIG-034:primary | 1 |
| IMP-074 | GamesTourSpotlight | class | Local (tour) | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:21 | FIG-034:parallel | 1 |
| IMP-075 | _FocusPainter | private-class | Private (tour) | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:82 | FIG-034:part | 1 |
| IMP-076 | _HolePainter | private-class | Private (tour) | lib/features/tour/src/presentation/home_tour.dart:818 | FIG-034:part | 1 |
| IMP-077 | _Progress | private-class | Private (tour) | lib/features/tour/src/presentation/home_tour.dart:671 | FIG-033:primary | 1 |
| IMP-078 | GamesTourMessage | class | Local (tour) | lib/features/tour/src/presentation/widgets/games_tour_message.dart:6 | FIG-033:parallel | 1 |
| IMP-079 | AppBarContent | class | L1 (DS package) | packages/design_system/lib/src/components/app_bars/app_bar_content.dart:24 | FIG-035:primary | 19 |
| IMP-080 | HomeAppBarContent | class | Screen-local (home) | lib/features/home/src/presentation/home_app_bar.dart:16 | FIG-035:parallel | 1 |
| IMP-081 | _ShopAppBar | private-class | Private (shop) | lib/features/shop/src/presentation/shop_screen.dart:71 | FIG-035:parallel | 1 |
| IMP-082 | ProfileBackBar | class | L2 (shared/widgets) | lib/shared/widgets/settings_back_bar.dart:10 | FIG-035:parallel | 12 |
| IMP-083 | GamesBackBar | class | Local (games) | lib/features/games/src/presentation/widgets/games_back_bar.dart:4 | FIG-035:parallel | 2 |
| IMP-084 | AccountSubpageBar | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:33 | FIG-035:parallel | 2 |
| IMP-085 | _GameDetailsBar | private-class | Private (games) | lib/features/games/src/presentation/details/game_details_screen.dart:237 | FIG-035:parallel | 1 |
| IMP-086 | _GamesBar | private-class | Private (games) | lib/features/games/src/presentation/games_catalog_screen.dart:298 | FIG-035:parallel | 2 |
| IMP-087 | _Bar | private-class | Private (legal) | lib/features/legal/src/presentation/legal_reader_screen.dart:218 | FIG-035:parallel | 1 |
| IMP-088 | AppNavigationBar | class | L1 (DS package) | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:15 | FIG-036:primary | 2 |
| IMP-089 | AppNavigationBarHost | class | L1 (DS package) | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:186 | FIG-036:part | 2 |
| IMP-090 | AppNavigationItem | class | L1 (DS package) | packages/design_system/lib/src/components/navigation/navigation_item.dart:17 | FIG-037:primary | 1 |
| IMP-091 | NavigationItemPresentation | class | L1 (DS package) | packages/design_system/lib/src/components/navigation/navigation_item.dart:67 | FIG-037:part | 2 |
| IMP-092 | ProfilePageHeading | class | L2 (shared/widgets) | lib/shared/widgets/settings_page_heading.dart:40 | FIG-038:primary | 16 |
| IMP-093 | GamesPageIntro | class | Local (games) | lib/features/games/src/presentation/widgets/games_page_intro.dart:8 | FIG-038:parallel | 5 |
| IMP-094 | MissionHeading | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_heading.dart:6 | FIG-038:parallel FIG-039:parallel | 10 |
| IMP-095 | JourneyHeader | class | Local (auth) | lib/features/auth/src/presentation/widgets/journey_layout.dart:29 | FIG-038:parallel | 4 |
| IMP-096 | AuthIntro | class | L2 (shared/widgets) | lib/shared/widgets/auth_intro.dart:4 | FIG-038:parallel | 1 |
| IMP-097 | IdentityIntroTitle | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:355 | FIG-038:parallel | 3 |
| IMP-098 | AppSectionHeader | class | L1 (DS package) | packages/design_system/lib/src/components/collections/app_section_header.dart:11 | FIG-039:primary FIG-087:part | 56 |
| IMP-099 | CollectionSection | class | L2 (shared/widgets) | lib/shared/widgets/collection_section.dart:4 | FIG-039:part | 26 |
| IMP-100 | AddressSteps | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_steps.dart:7 | FIG-040:primary | 1 |
| IMP-101 | IdentityFlowForm | class | Screen-local (player_profile) | lib/features/player_profile/src/presentation/identity_flow_form.dart:15 | FIG-040:candidate | 1 |
| IMP-102 | SettingsRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | FIG-041:candidate FIG-042:parallel FIG-044:primary | 38 |
| IMP-103 | ProfileSummaryRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_summary_group.dart:86 | FIG-041:candidate | 1 |
| IMP-104 | _AccountFollowupsState._row | helper | Private (player_profile) | lib/features/player_profile/src/presentation/account_followups.dart:900 | FIG-041:candidate | - |
| IMP-105 | AccountToggleRow | class | Screen-local (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:2141 | FIG-042:primary | 6 |
| IMP-106 | ProfilePreferenceRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_preference_row.dart:8 | FIG-042:parallel | 2 |
| IMP-107 | AccountLanguageBody | class | Screen-local (player_profile) | lib/features/player_profile/src/presentation/account_language_body.dart:10 | FIG-043:candidate | 1 |
| IMP-108 | ShopHairline | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_identity.dart:78 | FIG-052:parallel | 1 |
| IMP-109 | ShopPackDivider | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_pack_divider.dart:5 | FIG-052:parallel | 3 |
| IMP-110 | ShopTicketDivider | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:180 | FIG-052:parallel | 0 |
| IMP-111 | _CoinDivider | private-class | Private (shop) | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:626 | FIG-052:parallel | 1 |
| IMP-112 | _SummaryDivider | private-class | Private (shop) | lib/features/shop/src/presentation/widgets/shop_receipt.dart:341 | FIG-052:parallel | 1 |
| IMP-113 | LabeledDivider | class | Local (auth) | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:43 | FIG-052:parallel | 1 |
| IMP-114 | _Divider | private-class | Private (games) | lib/features/games/src/presentation/details/widgets/game_primary_data.dart:371 | FIG-052:parallel | 2 |
| IMP-115 | _DividerStroke | private-class | Private (auth) | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:102 | FIG-052:parallel | 2 |
| IMP-116 | _DestinationState._divider | helper | Private (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:1875 | FIG-052:parallel | - |
| IMP-117 | _DestinationState._settingsRow | helper | Private (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:1996 | FIG-044:parallel | - |
| IMP-118 | SettingsVolumeRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_volume_row.dart:9 | FIG-044:parallel | 2 |
| IMP-119 | _MenuRow | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/account_menu_screen.dart:637 | FIG-044:parallel FIG-122:parallel | 11 |
| IMP-120 | AppKeyValueRow | class | L1 (DS package) | packages/design_system/lib/src/components/collections/app_key_value_row.dart:108 | FIG-045:candidate | 9 |
| IMP-121 | _SummaryValue | private-class | Private (shop) | lib/features/shop/src/presentation/widgets/shop_receipt.dart:254 | FIG-045:parallel | 1 |
| IMP-122 | _ReceiptValue | private-class | Private (missions) | lib/features/missions/src/presentation/widgets/mission_receipt.dart:192 | FIG-045:parallel | 3 |
| IMP-123 | _AboutFact | private-class | Private (games) | lib/features/games/src/presentation/details/game_about_section.dart:156 | FIG-045:parallel | 5 |
| IMP-124 | AppStickyActionBar | class | L1 (DS package) | packages/design_system/lib/src/components/navigation/app_sticky_action_bar.dart:55 | FIG-046:candidate | 3 |
| IMP-125 | IdentityActionFooter | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:138 | FIG-046:parallel | 5 |
| IMP-126 | SettingsActions | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_actions.dart:6 | FIG-046:parallel | 1 |
| IMP-127 | _DestinationState._sheetActions | helper | Private (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:1913 | FIG-046:parallel | - |
| IMP-128 | SettingsThemePicker | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_theme_picker.dart:10 | FIG-047:primary FIG-048:primary | 1 |
| IMP-129 | _ThemePreview | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_theme_picker.dart:146 | FIG-047:part | 1 |
| IMP-130 | AccountAddressMapScreen | class | Screen-local (player_profile) | lib/features/player_profile/src/presentation/account_address_map_screen.dart:24 | FIG-053:primary | 1 |
| IMP-131 | _MapPage | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/account_address_map_screen.dart:52 | FIG-053:part | 1 |
| IMP-132 | AddressMapPreview | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_preview.dart:8 | FIG-053:parallel | 1 |
| IMP-133 | AddressMapPin | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:237 | FIG-049:primary | 1 |
| IMP-134 | AddressMapControls | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:168 | FIG-050:primary | 1 |
| IMP-135 | AddressMapFooter | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:337 | FIG-051:candidate | 1 |
| IMP-136 | HomeStoryTile | class | Local (home) | lib/features/home/src/presentation/widgets/home_story_tile.dart:15 | FIG-054:primary | 1 |
| IMP-137 | _StoryRingPainter | private-class | Private (home) | lib/features/home/src/presentation/widgets/home_story_tile.dart:136 | FIG-054:part | 1 |
| IMP-138 | HomeReelTile | class | Local (home) | lib/features/home/src/presentation/widgets/home_reel_tile.dart:8 | FIG-055:primary | 1 |
| IMP-139 | ReelTile | class | Local (games) | lib/features/games/src/presentation/widgets/reel_tile.dart:9 | FIG-055:parallel | 2 |
| IMP-140 | HomeEventBanner | class | Local (home) | lib/features/home/src/presentation/widgets/home_event_banner.dart:19 | FIG-056:primary | 1 |
| IMP-141 | HomeEventSlideView | class | Local (home) | lib/features/home/src/presentation/widgets/home_event_banner.dart:6 | FIG-056:candidate | 1 |
| IMP-142 | HomeStreakCard | class | Local (home) | lib/features/home/src/presentation/widgets/home_streak_card.dart:24 | FIG-057:primary | 1 |
| IMP-143 | _Week | private-class | Private (home) | lib/features/home/src/presentation/widgets/home_streak_card.dart:210 | FIG-057:part | 1 |
| IMP-144 | _Day | private-class | Private (home) | lib/features/home/src/presentation/widgets/home_streak_card.dart:353 | FIG-057:part | 1 |
| IMP-145 | _ClaimBar | private-class | Private (home) | lib/features/home/src/presentation/widgets/home_streak_card.dart:465 | FIG-057:part | 1 |
| IMP-146 | QuestProgress | class | Local (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:17 | FIG-058:primary FIG-059:primary | 1 |
| IMP-147 | _Marker | private-class | Private (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:316 | FIG-058:part | 2 |
| IMP-148 | MissionQuestSteps | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_quest_steps.dart:5 | FIG-058:parallel | 2 |
| IMP-149 | _Node | private-class | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_steps.dart:429 | FIG-058:parallel | 1 |
| IMP-150 | _SegmentPaint | private-class | Private (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:378 | FIG-059:part | 1 |
| IMP-151 | _Segment | private-class | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_steps.dart:534 | FIG-059:parallel | 2 |
| IMP-152 | QuestCard | class | Local (missions) | lib/features/missions/src/presentation/widgets/quest_card.dart:33 | FIG-060:primary | 1 |
| IMP-153 | MissionTaskCard | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_task_card.dart:8 | FIG-060:parallel FIG-061:candidate | 2 |
| IMP-154 | MissionReadyQuestCard | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_ready_card.dart:11 | FIG-060:parallel | 3 |
| IMP-155 | MissionPanel | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:164 | FIG-060:parallel | 2 |
| IMP-156 | MissionStoryCard | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_story_card.dart:4 | FIG-060:parallel | 0 |
| IMP-157 | MissionSurfaceCard | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_surface_card.dart:10 | FIG-060:part FIG-061:candidate | 7 |
| IMP-158 | MissionPanelCard | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_story_card.dart:59 | FIG-061:candidate | 3 |
| IMP-159 | GamesItemImage | class | Local (games) | lib/features/games/src/presentation/widgets/games_item_parts.dart:160 | FIG-062:candidate | 14 |
| IMP-160 | Countdown | class | Local (missions) | lib/features/missions/src/presentation/widgets/countdown.dart:14 | FIG-063:primary | 2 |
| IMP-161 | _FlipDigit | private-class | Private (missions) | lib/features/missions/src/presentation/widgets/countdown.dart:157 | FIG-063:part | 1 |
| IMP-162 | _LiveQuestCountdown | private-class | Private (missions) | lib/features/missions/src/presentation/quest_home_section.dart:236 | FIG-063:parallel | 1 |
| IMP-163 | inline@shop_prizes_screen.dart:142 | inline | Screen-local (shop) | lib/features/shop/src/presentation/shop_prizes_screen.dart:142 | FIG-064:candidate | - |
| IMP-164 | GameCompactCard | class | Local (games) | lib/features/games/src/presentation/widgets/game_compact_card.dart:12 | FIG-068:primary | 5 |
| IMP-165 | _GameCard | private-class | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_wall.dart:417 | FIG-068:parallel | 1 |
| IMP-166 | GameExpandCard | class | Local (games) | lib/features/games/src/presentation/widgets/game_expand_card.dart:8 | FIG-069:primary | 2 |
| IMP-167 | StudioCard | class | Local (games) | lib/features/games/src/presentation/details/widgets/studio_card.dart:17 | FIG-070:candidate FIG-076:primary FIG-089:primary | 9 |
| IMP-168 | _GamesSection | private-class | Private (games) | lib/features/games/src/presentation/games_catalog_screen.dart:433 | FIG-070:candidate | 1 |
| IMP-169 | StudioEventCard | class | Local (games) | lib/features/games/src/presentation/widgets/studio_event_card.dart:10 | FIG-071:primary | 2 |
| IMP-170 | ComingSoonCard | class | Local (games) | lib/features/games/src/presentation/widgets/coming_soon_card.dart:9 | FIG-072:primary | 2 |
| IMP-171 | FollowerPerk | class | Local (games) | lib/features/games/src/presentation/widgets/follower_perk.dart:29 | FIG-073:primary | 3 |
| IMP-172 | StudioPerkLockIcon | class | Local (games) | lib/features/games/src/presentation/widgets/follower_perk.dart:10 | FIG-073:part | 1 |
| IMP-173 | HomeHeroBanner | class | Local (games) | lib/features/games/src/presentation/widgets/home_hero_banner.dart:22 | FIG-074:primary | 2 |
| IMP-174 | FeaturedGameHero | class | Screen-local (games) | lib/features/games/src/presentation/featured_game_hero.dart:15 | FIG-074:parallel | 0 |
| IMP-175 | GamePlayProgressSection | class | Screen-local (games) | lib/features/games/src/presentation/details/game_play_progress_section.dart:18 | FIG-075:primary | 2 |
| IMP-176 | _ProgressCard | private-class | Private (games) | lib/features/games/src/presentation/details/game_play_progress_section.dart:136 | FIG-075:part | 2 |
| IMP-177 | _ProgressRing | private-class | Private (games) | lib/features/games/src/presentation/details/game_play_progress_section.dart:498 | FIG-075:part | 1 |
| IMP-178 | StudioListedGame | class | Local (games) | lib/features/games/src/presentation/details/widgets/studio_card.dart:437 | FIG-076:part FIG-080:primary | 1 |
| IMP-179 | GameActionRow | class | Local (games) | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | FIG-077:primary FIG-080:parallel FIG-081:primary FIG-082:primary | 7 |
| IMP-180 | GameInfoRow | class | L2 (shared/widgets) | lib/shared/widgets/game_info_row.dart:12 | FIG-077:parallel | 5 |
| IMP-181 | MissionGameRow | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_game_row.dart:4 | FIG-077:parallel | 1 |
| IMP-182 | DownloadGameRow | class | Local (games) | lib/features/games/src/presentation/widgets/download_game_row.dart:10 | FIG-078:primary | 1 |
| IMP-183 | ProfileGameRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:147 | FIG-078:parallel FIG-125:primary | 1 |
| IMP-184 | PlayerHubInstalledGame | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:54 | FIG-078:parallel FIG-125:parallel | 1 |
| IMP-185 | _AppRow | private-class | Private (missions) | lib/features/missions/src/presentation/apps_screen.dart:309 | FIG-078:parallel | 2 |
| IMP-186 | StudioNewsRow | class | Local (games) | lib/features/games/src/presentation/widgets/studio_news_row.dart:9 | FIG-079:primary | 2 |
| IMP-187 | ChartRankMark | class | Local (games) | lib/features/games/src/presentation/widgets/games_item_parts.dart:6 | FIG-081:part | 1 |
| IMP-188 | GamesChartList | class | Screen-local (games) | lib/features/games/src/presentation/games_catalog_screen.dart:685 | FIG-081:part | 2 |
| IMP-189 | ReviewTile | class | Local (games) | lib/features/games/src/presentation/details/widgets/game_ratings.dart:293 | FIG-083:primary | 1 |
| IMP-190 | RatingSummary | class | Local (games) | lib/features/games/src/presentation/details/widgets/game_ratings.dart:64 | FIG-084:primary | 1 |
| IMP-191 | _HistogramRow | private-class | Private (games) | lib/features/games/src/presentation/details/widgets/game_ratings.dart:166 | FIG-084:part | 1 |
| IMP-192 | AiSummaryCard | class | Local (games) | lib/features/games/src/presentation/details/widgets/game_ratings.dart:220 | FIG-085:primary | 1 |
| IMP-193 | GameReviewAction | class | Screen-local (games) | lib/features/games/src/presentation/details/game_review_composer.dart:14 | FIG-086:primary | 1 |
| IMP-194 | _ReviewStars | private-class | Private (games) | lib/features/games/src/presentation/details/game_review_composer.dart:235 | FIG-086:part | 2 |
| IMP-195 | HomeDiscoverSection | class | Screen-local (home) | lib/features/home/src/presentation/home_discover_section.dart:13 | FIG-087:primary | 1 |
| IMP-196 | SponsoredGameCard | class | Local (games) | lib/features/games/src/presentation/widgets/sponsored_game_card.dart:8 | FIG-088:primary | 3 |
| IMP-197 | HomeSponsoredCard | class | Local (home) | lib/features/home/src/presentation/widgets/home_sponsored_card.dart:6 | FIG-088:parallel | 1 |
| IMP-198 | MissionSponsoredQuest | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_sponsored_quest.dart:21 | FIG-090:primary | 1 |
| IMP-199 | SponsoredQuestReward | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_sponsored_quest.dart:9 | FIG-090:part | 1 |
| IMP-200 | MissionCampaignBanner | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_campaign_banner.dart:4 | FIG-091:primary | 2 |
| IMP-201 | CampaignScreen | class | Screen-local (missions) | lib/features/missions/src/presentation/campaign_screen.dart:19 | FIG-092:candidate | 1 |
| IMP-202 | EventOfferCard | class | L2 (shared/widgets) | lib/shared/widgets/event_offer_card.dart:6 | FIG-093:primary | 3 |
| IMP-203 | PlayerAvatar | class | L2 (shared/widgets) | lib/shared/widgets/player_avatar.dart:52 | FIG-098:part | 19 |
| IMP-204 | LeaderboardRankRow | class | L2 (shared/widgets) | lib/shared/widgets/leaderboard_board.dart:382 | FIG-101:primary | 3 |
| IMP-205 | _NameSkeleton | private-class | L2-private | lib/shared/widgets/leaderboard_board.dart:239 | FIG-101:part | 2 |
| IMP-206 | _RankingRows | private-class | Private (games) | lib/features/games/src/presentation/game_leaderboard_screen.dart:405 | FIG-101:parallel | 3 |
| IMP-207 | _RaisedRank | private-class | Private (games) | lib/features/games/src/presentation/game_leaderboard_screen.dart:492 | FIG-101:parallel | 1 |
| IMP-208 | ShopPackCard | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:19 | FIG-102:primary | 5 |
| IMP-209 | ShopPhysicalPrizeCard | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_prize_card.dart:14 | FIG-102:parallel | 3 |
| IMP-210 | ShopCategoryCard | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_category_card.dart:8 | FIG-102:candidate | 4 |
| IMP-211 | ShopOwnedItemCard | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_owned_item_card.dart:11 | FIG-103:primary | 1 |
| IMP-212 | ShopInventoryItems | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:54 | FIG-103:part | 1 |
| IMP-213 | ShopPointsInventory | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_points_inventory.dart:6 | FIG-103:parallel | 1 |
| IMP-214 | ShopPaymentMethodRow | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_payment_method_row.dart:10 | FIG-104:primary | 4 |
| IMP-215 | ShopTransactionCard | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_transaction_card.dart:11 | FIG-105:primary FIG-143:candidate | 1 |
| IMP-216 | _TransactionStatus | private-class | Private (shop) | lib/features/shop/src/presentation/widgets/shop_transaction_card.dart:256 | FIG-105:part | 1 |
| IMP-217 | ShopReceipt | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_receipt.dart:26 | FIG-106:primary | 1 |
| IMP-218 | ShopReceiptPaper | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_receipt_paper.dart:9 | FIG-106:parallel | 1 |
| IMP-219 | ShopPhysicalReceipt | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:482 | FIG-106:parallel | 2 |
| IMP-220 | MissionReceipt | class | Local (missions) | lib/features/missions/src/presentation/widgets/mission_receipt.dart:11 | FIG-106:parallel | 4 |
| IMP-221 | AppSearchField | class | L1 (DS package) | packages/design_system/lib/src/components/fields/app_search_field.dart:9 | FIG-109:candidate | 3 |
| IMP-222 | ShopPhysicalMessageBubble | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:592 | FIG-120:candidate FIG-121:primary | 1 |
| IMP-223 | AccountMenuItem | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_item.dart:21 | FIG-122:primary | 1 |
| IMP-224 | AccountMenuStat | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_stat.dart:8 | FIG-123:primary | 1 |
| IMP-225 | _Stat | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/account_menu_screen.dart:545 | FIG-123:parallel | 3 |
| IMP-226 | _Stat | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:138 | FIG-123:parallel | 2 |
| IMP-227 | StudioStat | class | Local (games) | lib/features/games/src/presentation/widgets/studio_hero.dart:7 | FIG-123:parallel | 7 |
| IMP-228 | ProfileInviteStats | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:220 | FIG-123:parallel | 1 |
| IMP-229 | PlayerHubStatArtwork | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:195 | FIG-123:part | 1 |
| IMP-230 | ProfileAchievementRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:211 | FIG-124:primary | 1 |
| IMP-231 | PlayerHubAchievement | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_achievement.dart:6 | FIG-124:parallel | 1 |
| IMP-232 | SettingsDeviceCard | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_device_card.dart:9 | FIG-132:primary | 1 |
| IMP-233 | SettingsLinkedCard | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:9 | FIG-126:primary | 1 |
| IMP-234 | AccountWalletBody | class | Screen-local (player_profile) | lib/features/player_profile/src/presentation/account_reference_pages.dart:361 | FIG-133:primary FIG-134:candidate FIG-146:candidate | 1 |
| IMP-235 | IdentityDocumentChoices | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:576 | FIG-127:primary | 1 |
| IMP-236 | _IdentityChoice | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:752 | FIG-127:part | 2 |
| IMP-237 | ShopDeliveryRecipient | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_delivery_recipient.dart:8 | FIG-127:parallel | 2 |
| IMP-238 | _VerificationStatus | private-class | Private (shop) | lib/features/shop/src/presentation/shop_verify_first_page.dart:138 | FIG-128:candidate | 1 |
| IMP-239 | AccountStatus | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:26 | FIG-128:candidate | 1 |
| IMP-240 | AccountMenuStatusView | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_status_view.dart:4 | FIG-128:candidate | 2 |
| IMP-241 | AddressSavedCard | class | L2 (shared/widgets) | lib/shared/widgets/settings_address_card.dart:13 | FIG-129:primary | 2 |
| IMP-242 | IdentityDocumentCameraSurface | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:16 | FIG-130:primary | 1 |
| IMP-243 | IdentityFaceCameraSurface | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_face_camera_surface.dart:22 | FIG-130:parallel | 1 |
| IMP-244 | _DocumentGuide | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:344 | FIG-131:candidate | 1 |
| IMP-245 | PlatformGlyph | class | Local (games) | lib/features/games/src/presentation/details/widgets/game_about_card.dart:130 | FIG-155:primary | 1 |
| IMP-246 | AppPageIndicator | class | L1 (DS package) | packages/design_system/lib/src/components/collections/app_page_indicator.dart:6 | FIG-151:primary | 10 |
| IMP-247 | _Dots | private-class | Private (missions) | lib/features/missions/src/presentation/widgets/countdown.dart:131 | FIG-151:parallel | 1 |
| IMP-248 | _Dots | private-class | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_screen.dart:332 | FIG-151:parallel | 1 |
| IMP-249 | _WalletDots | private-class | Private (player_profile) | lib/features/player_profile/src/presentation/account_reference_pages.dart:743 | FIG-151:parallel | 1 |
| IMP-250 | ShopCatalogHeaderFrame | class | Local (shop) | lib/features/shop/src/presentation/widgets/shop_coin_packs_header.dart:29 | FIG-153:candidate | 2 |
| IMP-251 | PasswordAccountCard | class | Local (auth) | lib/features/auth/src/presentation/password/widgets/password_account_card.dart:6 | FIG-157:primary | 1 |
| IMP-252 | ContinueAsCard | class | Local (auth) | lib/features/auth/src/presentation/entry/widgets/continue_as_card.dart:5 | FIG-157:parallel | 1 |
| IMP-253 | AccountSwitcherRow | class | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_switcher_list.dart:61 | FIG-157:parallel | 1 |

