# 06 — پیاده‌سازی‌های موازی و تکراری

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه (شدت بالا)

60 کامپوننت Figma بیش از یک پیاده‌سازی مستقل دارند. بزرگ‌ترین خانواده‌ها: Divider (۹)، App Bar Container (۹)، Price Tag / Points (۸)، Progress Bar (۶)، Icon Button (۶)، Badge (۶)، Page Header (۶)، Stat Tile (۶). هیچ ادغام یا حذفی انجام نشده است؛ پیشنهادها در گزارش ۱۵.

نقش‌ها: primary = نزدیک‌ترین پیاده‌سازی به Figma یا پرمصرف‌ترین؛ parallel = پیاده‌سازی مستقل همان نقش؛ part = بخشی از ساختار؛ candidate = تأییدنشده.

### FIG-001 Button System / Small Fill Button (12 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 (DS package) | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 223 | app auth games home legal missions onboarding player_profile shop tour shared/other shared/widgets DS |
| IMP-002 | ShopGradientButton | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | shop |

AppButton(family: fill, size: small). Gradient فقط در ShopGradientButton (Shop). Light twin قدیمی (18436:1642) در فایل اصلی حذف و با Theme mode ادغام شده است.

### FIG-002 Button System / Medium Fill Button (12 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 (DS package) | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 223 | app auth games home legal missions onboarding player_profile shop tour shared/other shared/widgets DS |
| IMP-002 | ShopGradientButton | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | shop |

AppButton(family: fill, size: medium).

### FIG-004 Button System / Small Button (12 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 (DS package) | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 223 | app auth games home legal missions onboarding player_profile shop tour shared/other shared/widgets DS |
| IMP-002 | ShopGradientButton | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | shop |

AppButton(family: hug, size: small).

### FIG-005 Button System / Medium Button (12 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 (DS package) | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 223 | app auth games home legal missions onboarding player_profile shop tour shared/other shared/widgets DS |
| IMP-002 | ShopGradientButton | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | shop |

AppButton(family: hug, size: medium).

### FIG-010 Badge System / Small Badge Base (10 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-003 | AppBadge | primary | L1 (DS package) | packages/design_system/lib/src/components/badges/app_badge.dart:9 | 10 | games home missions player_profile |
| IMP-004 | AppStatusChip | parallel | L1 (DS package) | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | 17 | player_profile |
| IMP-005 | MissionCardBadge | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_card_badge.dart:8 | 3 | missions |
| IMP-006 | ShopMethodBadge | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:288 | 1 | shop |
| IMP-007 | AccountMenuBadge | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_badge.dart:6 | 1 | player_profile |
| IMP-008 | MissionSourceTag | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_source_tag.dart:4 | 2 | missions |

AppBadge(size: small) با BadgeAppearance. AppStatusChip از یک فایل wireframe دیگر (Node 1:xxxx) آمده است.

### FIG-011 Badge System / Medium Badge Base (10 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-003 | AppBadge | primary | L1 (DS package) | packages/design_system/lib/src/components/badges/app_badge.dart:9 | 10 | games home missions player_profile |
| IMP-004 | AppStatusChip | parallel | L1 (DS package) | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | 17 | player_profile |

AppBadge(size: medium).

### FIG-012 Badge System / Large Badge Base (10 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-003 | AppBadge | primary | L1 (DS package) | packages/design_system/lib/src/components/badges/app_badge.dart:9 | 10 | games home missions player_profile |
| IMP-009 | UsernameStatusBadge | parallel | Screen-local (auth) | lib/features/auth/src/presentation/username_screen.dart:339 | 3 | auth |

AppBadge(size: large). D-170 History status از همین Large badge استفاده می‌کند.

### FIG-014 Text Field System / Base Label Text Field (12 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-010 | AppTextField | part | L1 (DS package) | packages/design_system/lib/src/components/fields/app_text_field.dart:84 | 11 | auth player_profile shop |
| IMP-012 | IdentityFormField | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_form_field.dart:15 | 4 | player_profile |
| IMP-013 | AddressInputField | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_input_field.dart:14 | 1 | player_profile |
| IMP-014 | ProfileDisplayNameField | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart:11 | 1 | player_profile |
| IMP-015 | ShopDiscountField | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_discount_field.dart:7 | 1 | shop |

نسخه قبل MISSING می‌گفت. AppTextField لیبل و Placeholder دارد ولی حالت Warning و Verified trailing ندارد. چند Field محلی هم وجود دارد.

### FIG-015 Text Field System / Base Password Field (20 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-016 | AppPasswordField | primary | L1 (DS package) | packages/design_system/lib/src/components/fields/app_text_field.dart:104 | 5 | auth player_profile |
| IMP-017 | SettingsPasswordField | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_field.dart:11 | 4 | player_profile |

Visibility On/Off در AppPasswordField. SettingsPasswordField یک Wrapper/پیاده‌سازی Settings است.

### FIG-016 Text Field System / OTP Field (10 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-018 | AppOtpField | primary | L1 (DS package) | packages/design_system/lib/src/components/fields/app_otp_field.dart:249 | 3 | auth shop |
| IMP-019 | AppOtpCell | part | L1 (DS package) | packages/design_system/lib/src/components/fields/app_otp_field.dart:35 | 3 | player_profile DS |
| IMP-020 | SettingsPasswordOtp | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_otp.dart:11 | 2 | player_profile |

متن خطای Figma در ARB (accountDeletionWrongCode) و در Deletion flow استفاده شده است.

### FIG-019 Media System / Media Thumbnail (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-025 | GameMediaTile | primary | Local (games) | lib/features/games/src/presentation/details/widgets/game_media_tile.dart:5 | 1 | games |
| IMP-026 | GameMediaViewer | part | Local (games) | lib/features/games/src/presentation/details/widgets/game_media_viewer.dart:4 | 1 | games |
| IMP-027 | ShopPhysicalMedia | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:8 | 1 | shop |
| IMP-028 | ShopPrizeMediaSlider | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_prize_detail_content.dart:392 | 2 | shop |

GameMediaKind image/video. پخش ویدئو طبق D-186 به تعویق افتاده است.

### FIG-020 Toast & Notification System / Toast (16 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-029 | ConfirmationToast | primary | L2 (shared/widgets) | lib/shared/widgets/confirmation_toast.dart:6 | 13 | games missions player_profile shared/widgets |
| IMP-030 | AppToast | parallel | Local (auth) | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:461 | 4 | auth |
| IMP-031 | SettingsPasswordToast | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_toast.dart:11 | 2 | player_profile |

AppToast با پیشوند App ولی در feature auth است (نه DS).

### FIG-022 Tab System / Tabs (8 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | primary | L1 (DS package) | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:75 | 4 | player_profile |
| IMP-034 | MissionGamesTabs | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:7 | 1 | missions |
| IMP-035 | ShopInventoryTabs | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:8 | 1 | shop |
| IMP-036 | SourceLegalTabs | parallel | Local (legal) | lib/features/legal/src/presentation/widgets/source_legal_tabs.dart:7 | 1 | legal |
| IMP-037 | _Tabs | parallel | Private (legal) | lib/features/legal/src/presentation/legal_reader_screen.dart:270 | 1 | legal |

تعداد آیتم از داده می‌آید. چهار پیاده‌سازی موازی Feature-level.

### FIG-023 Tab System / Tab Item (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | primary | L1 (DS package) | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:75 | 4 | player_profile |
| IMP-038 | _Tab | parallel | Private (legal) | lib/features/legal/src/presentation/legal_reader_screen.dart:360 | 2 | legal |
| IMP-039 | MissionGamesTabs._tab | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:32 | - |  |

AppSegmentedTabItem مدل داده است؛ رندر Tab درون AppSegmentedTabs است.

### FIG-025 Selection Control System / Chip (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-040 | AppFilterChip | primary | L1 (DS package) | packages/design_system/lib/src/components/chips/app_filter_chip.dart:98 | 13 | games player_profile DS |
| IMP-041 | ShopFilterChip | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_filter_chip.dart:9 | 5 | shop |
| IMP-042 | _ChartChipSlot | parallel | Private (games) | lib/features/games/src/presentation/widgets/games_filter_options.dart:50 | 1 | games |
| IMP-043 | _IdeaPill | parallel | Private (auth) | lib/features/auth/src/presentation/username_screen.dart:273 | 1 | auth |

D-164: ShopFilterChip عمداً Restyle از chip.filter-chip نیست.

### FIG-026 Selection Control System / Radio (3 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-023 | AppRadioPresentation | primary | L1 (DS package) | packages/design_system/lib/src/components/fields/app_radio.dart:10 | 3 | missions DS |
| IMP-044 | SettingsChoiceMark | parallel | L2 (shared/widgets) | lib/shared/widgets/settings_choice_mark.dart:6 | 9 | player_profile shop shared/widgets |
| IMP-045 | ShopSelectionMark | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:237 | 1 | shop |

سه نشانگر Radio مستقل.

### FIG-028 Selection Control System / Radio Box (12 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-047 | SettingsRecoveryOption | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:195 | 1 | player_profile |
| IMP-048 | AccountLimitOption | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:4 | 2 | player_profile |
| IMP-049 | LinkedServiceChoice | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:163 | 1 | player_profile |

نسخه قبل MISSING می‌گفت. متن Email در accountPasswordEmailOption و Recovery option password flow پیدا شد.

### FIG-029 Price Tag System / Price Tag / Points (72 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-050 | RewardPill | primary | L2 (shared/widgets) | lib/shared/widgets/reward_pill.dart:4 | 1 | auth |
| IMP-051 | RewardBadge | parallel | L2 (shared/widgets) | lib/shared/widgets/reward_badge.dart:8 | 10 | games missions onboarding shared/widgets |
| IMP-052 | LeaderboardPointsTag | parallel | L2 (shared/widgets) | lib/shared/widgets/leaderboard_board.dart:30 | 2 | shared/widgets |
| IMP-053 | MissionRewardRow | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:7 | 4 | missions |
| IMP-054 | _RewardPill | parallel | Private (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:29 | 2 | missions |
| IMP-055 | ShopPriceLine | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_price_line.dart:9 | 0 |  |
| IMP-056 | _CoinTag | parallel | Private (home) | lib/features/home/src/presentation/widgets/home_streak_card.dart:159 | 1 | home |
| IMP-057 | _PointsPill | parallel | Private (auth) | lib/features/auth/src/presentation/account_journey_screens.dart:629 | 1 | auth |

هیچ API تایپ‌دار Type×Size×Style وجود ندارد. 72 Variant بین 8 پیاده‌سازی پخش است.

### FIG-030 Price Tag System / Price Tag / Icon (20 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-058 | HtmlCoinMark | primary | L2 (shared/widgets) | lib/shared/widgets/html_coin_mark.dart:4 | 1 | home |
| IMP-059 | ShopMoneyIcon | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_money_icon.dart:11 | 17 | shop |
| IMP-060 | AppIcon | part | L1 (DS package) | packages/design_system/lib/src/icons/app_icon.dart:7 | 0 |  |

نشانه سکه و امتیاز به‌صورت Painter و Artwork جداگانه.

### FIG-031 Progress Bar System / Progress Bar (42 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-061 | AppProgressBar | primary | L1 (DS package) | packages/design_system/lib/src/components/progress/app_progress_bar.dart:87 | 12 | app games missions player_profile shop |
| IMP-062 | MissionProgressLine | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:88 | 3 | missions |
| IMP-063 | ProfileProgressTrack | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_progress_track.dart:9 | 2 | player_profile |
| IMP-064 | PlayerHubProgress | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:290 | 2 | player_profile |
| IMP-065 | _ProgressTrack | parallel | Private (games) | lib/features/games/src/presentation/details/game_play_progress_section.dart:588 | 1 | games |
| IMP-066 | _DataProgress | parallel | Private (shop) | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:888 | 1 | shop |

Value پیوسته است؛ 21 مقدار Figma همه پوشش دارند.

### FIG-032 Icon Button System / Icon Button (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-067 | AddressMapIconAction | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:108 | 4 | player_profile |
| IMP-068 | AccountMenuClose | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_close.dart:7 | 2 | player_profile |
| IMP-069 | _QuietIcon | parallel | Private (games) | lib/features/games/src/presentation/details/widgets/game_ratings.dart:414 | 4 | games |
| IMP-070 | _CircleIconButton | parallel | Private (games) | lib/features/games/src/stage/stage_hud.dart:126 | 3 | games |
| IMP-071 | GamesSearchIcon | parallel | Local (games) | lib/features/games/src/presentation/widgets/games_search_icon.dart:5 | 3 | games |
| IMP-072 | GamesItemAction | parallel | Local (games) | lib/features/games/src/presentation/widgets/games_item_parts.dart:188 | 10 | games |

نسخه قبل MISSING می‌گفت. Icon Button فشرده 32px در DS نیست؛ AppButton(family: icon) فقط 36/46/56 است.

### FIG-034 Tour Guide System / Tour Focus Ring (1 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-073 | TourSpotlight | primary | Screen-local (tour) | lib/features/tour/src/presentation/home_tour.dart:789 | 1 | tour |
| IMP-074 | GamesTourSpotlight | parallel | Local (tour) | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:21 | 1 | tour |
| IMP-075 | _FocusPainter | part | Private (tour) | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:82 | 1 | tour |
| IMP-076 | _HolePainter | part | Private (tour) | lib/features/tour/src/presentation/home_tour.dart:818 | 1 | tour |

elementId «tour.focus-ring» در کد وجود دارد.

### FIG-033 Tour Guide System / Tour Step Dot (6 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-077 | _Progress | primary | Private (tour) | lib/features/tour/src/presentation/home_tour.dart:671 | 1 | tour |
| IMP-078 | GamesTourMessage | parallel | Local (tour) | lib/features/tour/src/presentation/widgets/games_tour_message.dart:6 | 1 | tour |

GamesTourProgressSize compact/regular و نقطه پهن «current» در _Progress.

### FIG-035 App Bar / App Bar Container (14 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-079 | AppBarContent | primary | L1 (DS package) | packages/design_system/lib/src/components/app_bars/app_bar_content.dart:24 | 19 | app auth games home player_profile shop shared/widgets |
| IMP-080 | HomeAppBarContent | parallel | Screen-local (home) | lib/features/home/src/presentation/home_app_bar.dart:16 | 1 | home |
| IMP-081 | _ShopAppBar | parallel | Private (shop) | lib/features/shop/src/presentation/shop_screen.dart:71 | 1 | shop |
| IMP-082 | ProfileBackBar | parallel | L2 (shared/widgets) | lib/shared/widgets/settings_back_bar.dart:10 | 12 | legal player_profile shop |
| IMP-083 | GamesBackBar | parallel | Local (games) | lib/features/games/src/presentation/widgets/games_back_bar.dart:4 | 2 | games |
| IMP-084 | AccountSubpageBar | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:33 | 2 | player_profile |
| IMP-085 | _GameDetailsBar | parallel | Private (games) | lib/features/games/src/presentation/details/game_details_screen.dart:237 | 1 | games |
| IMP-086 | _GamesBar | parallel | Private (games) | lib/features/games/src/presentation/games_catalog_screen.dart:298 | 2 | games |
| IMP-087 | _Bar | parallel | Private (legal) | lib/features/legal/src/presentation/legal_reader_screen.dart:218 | 1 | legal |

AppBarCategory: home, downloadableGame, back, games, mission. Store فقط در _ShopAppBar.

### FIG-038 Common / Page Header (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-092 | ProfilePageHeading | primary | L2 (shared/widgets) | lib/shared/widgets/settings_page_heading.dart:40 | 16 | legal player_profile shop |
| IMP-093 | GamesPageIntro | parallel | Local (games) | lib/features/games/src/presentation/widgets/games_page_intro.dart:8 | 5 | games |
| IMP-094 | MissionHeading | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_heading.dart:6 | 10 | missions |
| IMP-095 | JourneyHeader | parallel | Local (auth) | lib/features/auth/src/presentation/widgets/journey_layout.dart:29 | 4 | auth |
| IMP-096 | AuthIntro | parallel | L2 (shared/widgets) | lib/shared/widgets/auth_intro.dart:4 | 1 | auth |
| IMP-097 | IdentityIntroTitle | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:355 | 3 | player_profile |

متن Enter Your Password در auth_password_screen. Contract settings_identity_verification_flow به Page Header ارجاع می‌دهد.

### FIG-039 Common / Section Header (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-098 | AppSectionHeader | primary | L1 (DS package) | packages/design_system/lib/src/components/collections/app_section_header.dart:11 | 56 | games home missions shop |
| IMP-094 | MissionHeading | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_heading.dart:6 | 10 | missions |
| IMP-099 | CollectionSection | part | L2 (shared/widgets) | lib/shared/widgets/collection_section.dart:4 | 26 | games home missions shop |

AppSectionHeader با 56 فراخوانی.

### FIG-040 Common / Step Wizard (40 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-100 | AddressSteps | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_steps.dart:7 | 1 | player_profile |
| IMP-101 | IdentityFlowForm | candidate | Screen-local (player_profile) | lib/features/player_profile/src/presentation/identity_flow_form.dart:15 | 1 | player_profile |

نسخه قبل MISSING می‌گفت. Contractهای settings_address و settings_delivery نمونه Step Wizard را به AddressSteps متصل می‌کنند.

### FIG-041 Common / List Item (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-102 | SettingsRow | candidate | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | 38 | player_profile |
| IMP-103 | ProfileSummaryRow | candidate | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_summary_group.dart:86 | 1 | player_profile |
| IMP-104 | _AccountFollowupsState._row | candidate | Private (player_profile) | lib/features/player_profile/src/presentation/account_followups.dart:900 | - |  |

متن Change password در account_destinations و account_followups پیدا شد، ولی ردیف دقیق رندرشده تأیید نشد.

### FIG-042 Common / List Item / Toggle (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-105 | AccountToggleRow | primary | Screen-local (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:2141 | 6 | player_profile |
| IMP-106 | ProfilePreferenceRow | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_preference_row.dart:8 | 2 | player_profile |
| IMP-102 | SettingsRow | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | 38 | player_profile |

Break reminders در account_followups.

### FIG-052 Common / Divider (1 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-108 | ShopHairline | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_identity.dart:78 | 1 | shop |
| IMP-109 | ShopPackDivider | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_pack_divider.dart:5 | 3 | shop |
| IMP-110 | ShopTicketDivider | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_marks.dart:180 | 0 |  |
| IMP-111 | _CoinDivider | parallel | Private (shop) | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:626 | 1 | shop |
| IMP-112 | _SummaryDivider | parallel | Private (shop) | lib/features/shop/src/presentation/widgets/shop_receipt.dart:341 | 1 | shop |
| IMP-113 | LabeledDivider | parallel | Local (auth) | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:43 | 1 | auth |
| IMP-114 | _Divider | parallel | Private (games) | lib/features/games/src/presentation/details/widgets/game_primary_data.dart:371 | 2 | games |
| IMP-115 | _DividerStroke | parallel | Private (auth) | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:102 | 2 | auth |
| IMP-116 | _DestinationState._divider | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:1875 | - |  |

هیچ Divider در DS نیست. 9 پیاده‌سازی؛ ShopTicketDivider استفاده نمی‌شود.

### FIG-044 Common / Settings Row (14 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-102 | SettingsRow | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | 38 | player_profile |
| IMP-117 | _DestinationState._settingsRow | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:1996 | - |  |
| IMP-118 | SettingsVolumeRow | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_volume_row.dart:9 | 2 | player_profile |
| IMP-119 | _MenuRow | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_menu_screen.dart:637 | 11 | player_profile |

SettingsRow با 38 فراخوانی فقط در player_profile.

### FIG-045 Common / Details Card (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-120 | AppKeyValueRow | candidate | L1 (DS package) | packages/design_system/lib/src/components/collections/app_key_value_row.dart:108 | 9 |  |
| IMP-121 | _SummaryValue | parallel | Private (shop) | lib/features/shop/src/presentation/widgets/shop_receipt.dart:254 | 1 | shop |
| IMP-122 | _ReceiptValue | parallel | Private (missions) | lib/features/missions/src/presentation/widgets/mission_receipt.dart:192 | 3 | missions |
| IMP-123 | _AboutFact | parallel | Private (games) | lib/features/games/src/presentation/details/game_about_section.dart:156 | 5 | games |

AppKeyValueRow از wireframe (Node 1:xxxx) آمده است، نه از Details Card.

### FIG-046 Common / Bottom CTA (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-124 | AppStickyActionBar | candidate | L1 (DS package) | packages/design_system/lib/src/components/navigation/app_sticky_action_bar.dart:55 | 3 |  |
| IMP-125 | IdentityActionFooter | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:138 | 5 | player_profile |
| IMP-126 | SettingsActions | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_actions.dart:6 | 1 | player_profile |
| IMP-127 | _DestinationState._sheetActions | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_destinations.dart:1913 | - |  |

AppStickyActionBar از wireframe (Node 1:3740) آمده است.

### FIG-053 Common / Map (1 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-130 | AccountAddressMapScreen | primary | Screen-local (player_profile) | lib/features/player_profile/src/presentation/account_address_map_screen.dart:24 | 1 | player_profile |
| IMP-131 | _MapPage | part | Private (player_profile) | lib/features/player_profile/src/presentation/account_address_map_screen.dart:52 | 1 | player_profile |
| IMP-132 | AddressMapPreview | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/address_map_preview.dart:8 | 1 | player_profile |

Map به‌صورت Raster renderer و صفحه است، نه کامپوننت.

### FIG-055 Home / Reel Card (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-138 | HomeReelTile | primary | Local (home) | lib/features/home/src/presentation/widgets/home_reel_tile.dart:8 | 1 | home |
| IMP-139 | ReelTile | parallel | Local (games) | lib/features/games/src/presentation/widgets/reel_tile.dart:9 | 2 | games |

دو Reel tile جدا در home و games.

### FIG-058 Mission / Quest Node (6 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-146 | QuestProgress | primary | Local (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:17 | 1 | missions |
| IMP-147 | _Marker | part | Private (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:316 | 2 | missions |
| IMP-148 | MissionQuestSteps | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_quest_steps.dart:5 | 2 | missions |
| IMP-149 | _Node | parallel | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_steps.dart:429 | 1 | onboarding |

_Node در onboarding یک پیاده‌سازی موازی است.

### FIG-059 Mission / Quest Segment (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-146 | QuestProgress | primary | Local (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:17 | 1 | missions |
| IMP-150 | _SegmentPaint | part | Private (missions) | lib/features/missions/src/presentation/widgets/quest_progress.dart:378 | 1 | missions |
| IMP-151 | _Segment | parallel | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_steps.dart:534 | 2 | onboarding |

### FIG-060 Mission / Mission Card (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-152 | QuestCard | primary | Local (missions) | lib/features/missions/src/presentation/widgets/quest_card.dart:33 | 1 | missions |
| IMP-153 | MissionTaskCard | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_task_card.dart:8 | 2 | missions |
| IMP-154 | MissionReadyQuestCard | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_ready_card.dart:11 | 3 | missions |
| IMP-155 | MissionPanel | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_panel.dart:164 | 2 | missions |
| IMP-156 | MissionStoryCard | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_story_card.dart:4 | 0 |  |
| IMP-157 | MissionSurfaceCard | part | Local (missions) | lib/features/missions/src/presentation/widgets/mission_surface_card.dart:10 | 7 | missions |

QuestCard مستقیماً به Node 18457:13272 (فایل کپی) ارجاع می‌دهد. Mission v2 از فایل fIJ70 (D-221) آمده است.

### FIG-061 Mission / Mission Item (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-158 | MissionPanelCard | candidate | Local (missions) | lib/features/missions/src/presentation/widgets/mission_story_card.dart:59 | 3 | missions |
| IMP-157 | MissionSurfaceCard | candidate | Local (missions) | lib/features/missions/src/presentation/widgets/mission_surface_card.dart:10 | 7 | missions |
| IMP-153 | MissionTaskCard | candidate | Local (missions) | lib/features/missions/src/presentation/widgets/mission_task_card.dart:8 | 2 | missions |

متن Log in today و Ready to claim در fixture و ARB هست.

### FIG-063 Mission / Timer (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-160 | Countdown | primary | Local (missions) | lib/features/missions/src/presentation/widgets/countdown.dart:14 | 2 | missions |
| IMP-161 | _FlipDigit | part | Private (missions) | lib/features/missions/src/presentation/widgets/countdown.dart:157 | 1 | missions |
| IMP-162 | _LiveQuestCountdown | parallel | Private (missions) | lib/features/missions/src/presentation/quest_home_section.dart:236 | 1 | missions |

Contract countdown.md.

### FIG-068 Games / Game Compact Card (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-164 | GameCompactCard | primary | Local (games) | lib/features/games/src/presentation/widgets/game_compact_card.dart:12 | 5 | app games |
| IMP-165 | _GameCard | parallel | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_wall.dart:417 | 1 | onboarding |

_GameCard در onboarding wall.

### FIG-074 Games / Game Hero Card (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-173 | HomeHeroBanner | primary | Local (games) | lib/features/games/src/presentation/widgets/home_hero_banner.dart:22 | 2 | games |
| IMP-174 | FeaturedGameHero | parallel | Screen-local (games) | lib/features/games/src/presentation/featured_game_hero.dart:15 | 0 |  |

FeaturedGameHero در زمان Scan هیچ فراخوانی نداشت.

### FIG-077 Games / Game Row (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-179 | GameActionRow | primary | Local (games) | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 7 | games |
| IMP-180 | GameInfoRow | parallel | L2 (shared/widgets) | lib/shared/widgets/game_info_row.dart:12 | 5 | games missions player_profile |
| IMP-181 | MissionGameRow | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_game_row.dart:4 | 1 | missions |

GameActionRow با GameActionRowPresentation (chart, bookmark, studioCatalog, ...) چند Figma Row را پوشش می‌دهد.

### FIG-078 Games / Game List Row (10 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-182 | DownloadGameRow | primary | Local (games) | lib/features/games/src/presentation/widgets/download_game_row.dart:10 | 1 | games |
| IMP-183 | ProfileGameRow | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:147 | 1 | player_profile |
| IMP-184 | PlayerHubInstalledGame | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:54 | 1 | player_profile |
| IMP-185 | _AppRow | parallel | Private (missions) | lib/features/missions/src/presentation/apps_screen.dart:309 | 2 | missions |

DownloadGameRowState: downloading, update, installed.

### FIG-080 Games / Studio Game Row (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-178 | StudioListedGame | primary | Local (games) | lib/features/games/src/presentation/details/widgets/studio_card.dart:437 | 1 | games |
| IMP-179 | GameActionRow | parallel | Local (games) | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 7 | games |

GameActionRowPresentation.studioCatalog هم وجود دارد.

### FIG-088 Ads / Sponsored Game Card (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-196 | SponsoredGameCard | primary | Local (games) | lib/features/games/src/presentation/widgets/sponsored_game_card.dart:8 | 3 | games |
| IMP-197 | HomeSponsoredCard | parallel | Local (home) | lib/features/home/src/presentation/widgets/home_sponsored_card.dart:6 | 1 | home |

### FIG-101 Social / Leaderboard Row (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-204 | LeaderboardRankRow | primary | L2 (shared/widgets) | lib/shared/widgets/leaderboard_board.dart:382 | 3 | games onboarding |
| IMP-205 | _NameSkeleton | part | L2-private | lib/shared/widgets/leaderboard_board.dart:239 | 2 | shared/widgets |
| IMP-206 | _RankingRows | parallel | Private (games) | lib/features/games/src/presentation/game_leaderboard_screen.dart:405 | 3 | games |
| IMP-207 | _RaisedRank | parallel | Private (games) | lib/features/games/src/presentation/game_leaderboard_screen.dart:492 | 1 | games |

نسخه قبل MISSING_STATE می‌گفت. Skeleton با _NameSkeleton وجود دارد (leaderboard_board.dart:240). این یافته رد شد.

### FIG-102 Store / Shop Card (8 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-208 | ShopPackCard | primary | Local (shop) | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:19 | 5 | shop |
| IMP-209 | ShopPhysicalPrizeCard | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_prize_card.dart:14 | 3 | shop |
| IMP-210 | ShopCategoryCard | candidate | Local (shop) | lib/features/shop/src/presentation/widgets/shop_category_card.dart:8 | 4 | shop |

مقصد Voucher طبق E-130 مشخص نیست.

### FIG-103 Store / Inventory Item (48 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-211 | ShopOwnedItemCard | primary | Local (shop) | lib/features/shop/src/presentation/widgets/shop_owned_item_card.dart:11 | 1 | shop |
| IMP-212 | ShopInventoryItems | part | Local (shop) | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:54 | 1 | shop |
| IMP-213 | ShopPointsInventory | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_points_inventory.dart:6 | 1 | shop |

ShopOwnedItemTone: onway, active, expiring, expired.

### FIG-106 Store / Receipt Card (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-217 | ShopReceipt | primary | Local (shop) | lib/features/shop/src/presentation/widgets/shop_receipt.dart:26 | 1 | shop |
| IMP-218 | ShopReceiptPaper | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_receipt_paper.dart:9 | 1 | shop |
| IMP-219 | ShopPhysicalReceipt | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:482 | 2 | shop |
| IMP-220 | MissionReceipt | parallel | Local (missions) | lib/features/missions/src/presentation/widgets/mission_receipt.dart:11 | 4 | missions |

MissionReceiptSurface base/high با Surface Base/Bright قابل قیاس است.

### FIG-122 Profile / Menu Item (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-223 | AccountMenuItem | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_item.dart:21 | 1 | player_profile |
| IMP-119 | _MenuRow | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_menu_screen.dart:637 | 11 | player_profile |

Contract settings_menu_item_instance. _MenuRow متعلق به _LegacyAccountMenuScreen است.

### FIG-123 Profile / Stat Tile (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-224 | AccountMenuStat | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_stat.dart:8 | 1 | player_profile |
| IMP-225 | _Stat | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_menu_screen.dart:545 | 3 | player_profile |
| IMP-226 | _Stat | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:138 | 2 | player_profile |
| IMP-227 | StudioStat | parallel | Local (games) | lib/features/games/src/presentation/widgets/studio_hero.dart:7 | 7 | games |
| IMP-228 | ProfileInviteStats | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:220 | 1 | player_profile |
| IMP-229 | PlayerHubStatArtwork | part | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:195 | 1 | player_profile |

Contract settings_account_instances (Stat Tile 23168:224134). دو کلاس خصوصی _Stat هم‌نام.

### FIG-124 Profile / Achievement Row (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-230 | ProfileAchievementRow | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:211 | 1 | player_profile |
| IMP-231 | PlayerHubAchievement | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_achievement.dart:6 | 1 | player_profile |

### FIG-125 Profile / My Game Row (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-183 | ProfileGameRow | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:147 | 1 | player_profile |
| IMP-184 | PlayerHubInstalledGame | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:54 | 1 | player_profile |

Contract settings_my_games_instances.

### FIG-126 Profile / Linked Account Row (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-233 | SettingsLinkedCard | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:9 | 1 | player_profile |
| IMP-049 | LinkedServiceChoice | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:163 | 1 | player_profile |

### FIG-127 Profile / Choice Row (4 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-235 | IdentityDocumentChoices | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:576 | 1 | player_profile |
| IMP-236 | _IdentityChoice | part | Private (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:752 | 2 | player_profile |
| IMP-237 | ShopDeliveryRecipient | parallel | Local (shop) | lib/features/shop/src/presentation/widgets/shop_delivery_recipient.dart:8 | 2 | shop |

Doc comment در shop_delivery_recipient.dart:8 به Choice Row اشاره می‌کند.

### FIG-128 Profile / Verify Status (8 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-238 | _VerificationStatus | candidate | Private (shop) | lib/features/shop/src/presentation/shop_verify_first_page.dart:138 | 1 | shop |
| IMP-239 | AccountStatus | candidate | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:26 | 1 | player_profile |
| IMP-240 | AccountMenuStatusView | candidate | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_menu_status_view.dart:4 | 2 | player_profile |
| IMP-004 | AppStatusChip | candidate | L1 (DS package) | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | 17 | player_profile |

### FIG-130 Profile / Camera View (6 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-242 | IdentityDocumentCameraSurface | primary | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:16 | 1 | player_profile |
| IMP-243 | IdentityFaceCameraSurface | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/identity_face_camera_surface.dart:22 | 1 | player_profile |

### FIG-151 Wallet / Pager Dots (6 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-246 | AppPageIndicator | primary | L1 (DS package) | packages/design_system/lib/src/components/collections/app_page_indicator.dart:6 | 10 | games home missions shop |
| IMP-247 | _Dots | parallel | Private (missions) | lib/features/missions/src/presentation/widgets/countdown.dart:131 | 1 | missions |
| IMP-248 | _Dots | parallel | Private (onboarding) | lib/features/onboarding/src/presentation/onboarding_screen.dart:332 | 1 | onboarding |
| IMP-249 | _WalletDots | parallel | Private (player_profile) | lib/features/player_profile/src/presentation/account_reference_pages.dart:743 | 1 | player_profile |

دو کلاس خصوصی هم‌نام _Dots (countdown و onboarding).

### FIG-157 Auth / Signed-in Account (2 Variant)

| IMP | نام | نقش | سطح | محل | مصرف | Featureها |
|---|---|---|---|---|---|---|
| IMP-251 | PasswordAccountCard | primary | Local (auth) | lib/features/auth/src/presentation/password/widgets/password_account_card.dart:6 | 1 | auth |
| IMP-252 | ContinueAsCard | parallel | Local (auth) | lib/features/auth/src/presentation/entry/widgets/continue_as_card.dart:5 | 1 | auth |
| IMP-253 | AccountSwitcherRow | parallel | Local (player_profile) | lib/features/player_profile/src/presentation/widgets/account_switcher_list.dart:61 | 1 | player_profile |

PasswordAccountCard به Node 18618:12990 ارجاع می‌دهد.

