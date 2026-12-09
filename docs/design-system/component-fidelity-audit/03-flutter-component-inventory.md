<div dir="rtl">

# 03 — فهرست کامپوننت‌های Flutter

فایل Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط‌خواندنی) · تاریخ ممیزی: 2026-12-06 · تولیدشده با `evidence/scripts/reports.js` از `data/`.

## خلاصه

- فایل Dart اسکن‌شده: **866** (lib، packages/design_system/lib، apps/design_system_viewer/lib؛ فایل‌های `.g.dart` برای کلاس‌ها کنار گذاشته شدند).
- کلاس Widget/Painter: **838** (عمومی 574، خصوصی 264).
- روش: `evidence/scripts/scan.dart` (Regex روی اعلان کلاس + شمارش فراخوانی سازنده). شمارش استفاده تقریبی است: tear-off، ارجاع نوع و استفاده در تست شمرده نمی‌شوند.
- «سطح» بر اساس مسیر تعیین شده است (L1 = پکیج DS، L2 = lib/shared/widgets، Local = lib/features)؛ این نگاشت از Home PRD گرفته شده و تصمیم ثبت‌شده نیست (F-006).
- Component ID های `FLT-####` پیشنهادی و فقط برای این ممیزی هستند؛ هیچ ID در کد اعمال نشده است.

| سطح | Widget عمومی | بدون استفاده در محصول | فایل بدون Identity |
|---|---|---|---|
| app | 14 | 1 | 9 |
| Local (screen/other) | 148 | 3 | 20 |
| Local (widget) | 310 | 9 | 75 |
| shared/other | 3 | 1 | 2 |
| Global L2 | 27 | 0 | 15 |
| Global L1 | 42 | 6 | 7 |

> یادداشت: AppIcon در شمارش «بدون استفاده» یک False positive است (از طریق `AssetAppIcon`/Slotها مصرف می‌شود).

## Global L1 (42)

| شناسه | کلاس | مسیر:خط | استفاده | مصرف‌کننده‌ها | Identity در فایل | Set Figma نگاشت‌شده |
|---|---|---|---|---|---|---|
| FLT-0749 | PageMotionScope | packages/design_system/lib/src/adaptive/page_motion.dart:8 | 9 | DS(package), app, feature:player_profile, feature:shop, shared/widgets | خیر |  |
| FLT-0750 | PageBodyMotion | packages/design_system/lib/src/adaptive/page_motion.dart:106 | 6 | DS(package), app, feature:player_profile, feature:shop | خیر |  |
| FLT-0751 | PageBarMotion | packages/design_system/lib/src/adaptive/page_motion.dart:152 | 3 | DS(package), feature:player_profile, feature:shop | خیر |  |
| FLT-0752 | PageScaffold | packages/design_system/lib/src/adaptive/page_scaffold.dart:12 | 35 | app, feature:auth, feature:games, feature:legal, feature:onboarding, feature:player_profile, feature:shop | بله |  |
| FLT-0753 | AppBarContent | packages/design_system/lib/src/components/app_bars/app_bar_content.dart:24 | 16 | app, feature:auth, feature:games, feature:home, feature:player_profile, feature:shop, shared/widgets | بله | 18422:12447 |
| FLT-0756 | AppBarScaffoldAdapter | packages/design_system/lib/src/components/app_bars/app_bar_scaffold_adapter.dart:8 | 5 | feature:auth, feature:player_profile | خیر |  |
| FLT-0757 | AppBadge | packages/design_system/lib/src/components/badges/app_badge.dart:10 | 8 | feature:games, feature:home, feature:missions, feature:player_profile | بله | 16448:1663, 18437:2201, 18437:2275 |
| FLT-0759 | AppStatusChip | packages/design_system/lib/src/components/badges/app_status_chip.dart:95 | 1 | feature:player_profile | بله |  |
| FLT-0760 | AppButton | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 213 | DS(package), app, feature:auth, feature:games, feature:home, feature:legal, feature:missions, feature:onboarding, feature:player_profile, feature:shop, feature:tour, shared/other, shared/widgets | بله | 18436:1611, 18437:1809, 18437:2005, 18436:1673, 18437:1871, 18437:2067 |
| FLT-0761 | ButtonHitRegion | packages/design_system/lib/src/components/buttons/app_button.dart:347 | 13 | feature:auth, feature:games, feature:player_profile | بله |  |
| FLT-0762 | ButtonHitTarget | packages/design_system/lib/src/components/buttons/app_button.dart:412 | 5 | DS(package), feature:player_profile | بله |  |
| FLT-0763 | AppFilterChip | packages/design_system/lib/src/components/chips/app_filter_chip.dart:102 | 3 | DS(package), feature:games, feature:player_profile | بله | 19862:42707 |
| FLT-0764 | AppFilterBar | packages/design_system/lib/src/components/chips/app_filter_chip.dart:485 | 1 | feature:games | بله |  |
| FLT-0766 | AppKeyValueRow | packages/design_system/lib/src/components/collections/app_key_value_row.dart:112 | 0 |  | بله |  |
| FLT-0767 | AppPageIndicator | packages/design_system/lib/src/components/collections/app_page_indicator.dart:8 | 9 | feature:games, feature:home, feature:missions, feature:shop | بله | 20490:43 |
| FLT-0769 | AppSectionHeader | packages/design_system/lib/src/components/collections/app_section_header.dart:14 | 41 | feature:games, feature:home, feature:missions, feature:shop | بله | 21031:373 |
| FLT-0772 | AppShelf | packages/design_system/lib/src/components/collections/app_shelf.dart:19 | 18 | feature:games, feature:home, feature:missions, feature:shop | بله |  |
| FLT-0773 | AppCheckbox | packages/design_system/lib/src/components/fields/app_checkbox.dart:16 | 2 | feature:auth | بله |  |
| FLT-0776 | AppOtpCell | packages/design_system/lib/src/components/fields/app_otp_field.dart:35 | 2 | DS(package), feature:player_profile | بله |  |
| FLT-0777 | AppOtpField | packages/design_system/lib/src/components/fields/app_otp_field.dart:249 | 2 | feature:auth, feature:shop | بله | 18832:8031 |
| FLT-0778 | AppRadioPresentation | packages/design_system/lib/src/components/fields/app_radio.dart:10 | 2 | DS(package), feature:missions | بله | 16481:4815 |
| FLT-0780 | AppRadioGroup | packages/design_system/lib/src/components/fields/app_radio.dart:147 | 0 |  | بله | 16481:4815 |
| FLT-0781 | AppRadio | packages/design_system/lib/src/components/fields/app_radio.dart:166 | 0 |  | بله | 16481:4815, 19875:20 |
| FLT-0782 | AppSearchField | packages/design_system/lib/src/components/fields/app_search_field.dart:10 | 3 | DS(package), feature:games | بله |  |
| FLT-0783 | AppSwitch | packages/design_system/lib/src/components/fields/app_switch.dart:12 | 3 | feature:games, feature:player_profile | بله | 19875:27 |
| FLT-0784 | AppTextField | packages/design_system/lib/src/components/fields/app_text_field.dart:84 | 9 | feature:auth, feature:player_profile, feature:shop | بله | 18562:5887 |
| FLT-0785 | AppPasswordField | packages/design_system/lib/src/components/fields/app_text_field.dart:104 | 4 | feature:auth, feature:player_profile | بله | 18675:14621 |
| FLT-0787 | AppFieldSurface | packages/design_system/lib/src/components/fields/field_surface.dart:9 | 1 | DS(package) | خیر |  |
| FLT-0789 | AppNavigationBar | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:16 | 1 | app | بله | 18422:11475 |
| FLT-0790 | AppNavigationBarHost | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:188 | 1 | app | بله |  |
| FLT-0791 | AppStickyActionBar | packages/design_system/lib/src/components/navigation/app_sticky_action_bar.dart:59 | 0 |  | بله |  |
| FLT-0792 | AppNavigationItem | packages/design_system/lib/src/components/navigation/navigation_item.dart:18 | 0 |  | بله | 18422:11155 |
| FLT-0793 | NavigationItemPresentation | packages/design_system/lib/src/components/navigation/navigation_item.dart:68 | 2 | DS(package) | بله | 18422:11155 |
| FLT-0795 | AppProgressBar | packages/design_system/lib/src/components/progress/app_progress_bar.dart:91 | 7 | app, feature:games, feature:missions, feature:player_profile, feature:shop | بله | 19882:62 |
| FLT-0797 | AppDialog | packages/design_system/lib/src/components/sheets/app_dialog.dart:11 | 1 | DS(package) | بله |  |
| FLT-0798 | AppFilterSheet | packages/design_system/lib/src/components/sheets/app_filter_sheet.dart:47 | 2 | DS(package), feature:missions | بله |  |
| FLT-0799 | AppSheet | packages/design_system/lib/src/components/sheets/app_sheet.dart:13 | 13 | DS(package), app, feature:auth, feature:player_profile, shared/other | بله |  |
| FLT-0802 | AppSegmentedTabs | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:79 | 1 | feature:player_profile | بله | 19875:200 |
| FLT-0803 | AppIcon | packages/design_system/lib/src/icons/app_icon.dart:9 | 0 |  | خیر |  |
| FLT-0804 | UiIdentityScope | packages/design_system/lib/src/identity/element_identity.dart:85 | 121 | DS(package), app, feature:auth, feature:games, feature:missions, feature:player_profile, feature:shop, feature:tour, shared/other, shared/widgets | بله |  |
| FLT-0806 | ElementIdentity | packages/design_system/lib/src/identity/element_identity.dart:171 | 55 | DS(package), feature:auth, feature:games, feature:missions, feature:player_profile, feature:shop, feature:tour, shared/widgets | بله |  |
| FLT-0807 | PressAction | packages/design_system/lib/src/interaction/press_action.dart:7 | 95 | DS(package), feature:auth, feature:games, feature:home, feature:legal, feature:missions, feature:player_profile, feature:shop, shared/widgets | خیر |  |

## Global L2 (27)

| شناسه | کلاس | مسیر:خط | استفاده | مصرف‌کننده‌ها | Identity در فایل | Set Figma نگاشت‌شده |
|---|---|---|---|---|---|---|
| FLT-0711 | AccountAvatar | lib/shared/widgets/account_avatar.dart:22 | 5 | feature:home, feature:player_profile, shared/other, shared/widgets | خیر |  |
| FLT-0712 | AdExplanationContent | lib/shared/widgets/ad_explanation_content.dart:14 | 2 | feature:games, feature:missions | بله |  |
| FLT-0713 | AuthIntro | lib/shared/widgets/auth_intro.dart:4 | 1 | feature:auth | بله |  |
| FLT-0714 | CollectionSection | lib/shared/widgets/collection_section.dart:8 | 26 | feature:games, feature:home, feature:missions, feature:shop | بله |  |
| FLT-0715 | CompleteTapEnvelope | lib/shared/widgets/complete_tap_envelope.dart:8 | 1 | feature:auth | خیر |  |
| FLT-0716 | ConfirmationToast | lib/shared/widgets/confirmation_toast.dart:9 | 14 | feature:games, feature:missions, feature:player_profile, shared/widgets | خیر | 19845:288 |
| FLT-0717 | EventOfferCard | lib/shared/widgets/event_offer_card.dart:7 | 3 | feature:games, feature:missions | بله | 18526:11872 |
| FLT-0718 | GameInfoRow | lib/shared/widgets/game_info_row.dart:13 | 5 | feature:games, feature:missions, feature:player_profile | بله |  |
| FLT-0719 | HtmlCoinMark | lib/shared/widgets/html_coin_mark.dart:5 | 1 | feature:home | خیر | 20078:314 |
| FLT-0721 | HtmlDownArrow | lib/shared/widgets/html_down_arrow.dart:8 | 1 | feature:home | خیر |  |
| FLT-0723 | JourneyConfetti | lib/shared/widgets/journey_confetti.dart:19 | 2 | feature:auth, feature:onboarding | خیر |  |
| FLT-0725 | LeaderboardPointsTag | lib/shared/widgets/leaderboard_board.dart:31 | 2 | shared/widgets | خیر | 20078:366 |
| FLT-0730 | LeaderboardPodiumPlayer | lib/shared/widgets/leaderboard_board.dart:269 | 3 | feature:games, feature:onboarding | خیر |  |
| FLT-0731 | LeaderboardRankRow | lib/shared/widgets/leaderboard_board.dart:383 | 3 | feature:games, feature:onboarding | خیر | 20247:143755 |
| FLT-0732 | MissionConfetti | lib/shared/widgets/mission_confetti.dart:157 | 1 | shared/widgets | خیر |  |
| FLT-0735 | AppParallaxCanvas | lib/shared/widgets/parallax/app_parallax_canvas.dart:14 | 1 | feature:games | خیر |  |
| FLT-0736 | PlayerAvatar | lib/shared/widgets/player_avatar.dart:52 | 19 | feature:auth, feature:games, feature:home, feature:onboarding, feature:player_profile, feature:shop, shared/other, shared/widgets | خیر |  |
| FLT-0737 | PlayerPageFrame | lib/shared/widgets/player_page_frame.dart:5 | 2 | feature:player_profile, shared/other | بله |  |
| FLT-0738 | RatingBadge | lib/shared/widgets/rating_badge.dart:8 | 2 | feature:games, feature:onboarding | خیر |  |
| FLT-0740 | RewardBadge | lib/shared/widgets/reward_badge.dart:9 | 10 | feature:games, feature:missions, feature:onboarding, shared/widgets | بله | 20078:366 |
| FLT-0742 | RewardPill | lib/shared/widgets/reward_pill.dart:5 | 1 | feature:auth | بله | 20078:366 |
| FLT-0743 | SectionError | lib/shared/widgets/section_error.dart:6 | 25 | app, feature:games, feature:home, feature:missions, feature:player_profile, feature:shop | بله |  |
| FLT-0744 | AddressSavedCard | lib/shared/widgets/settings_address_card.dart:13 | 2 | feature:player_profile, feature:shop | بله | 20604:268 |
| FLT-0745 | ProfileBackBar | lib/shared/widgets/settings_back_bar.dart:10 | 12 | feature:legal, feature:player_profile, feature:shop | بله | 18422:12447 |
| FLT-0746 | SettingsChoiceMark | lib/shared/widgets/settings_choice_mark.dart:6 | 9 | feature:player_profile, feature:shop, shared/widgets | خیر | 19875:20 |
| FLT-0747 | ProfilePageHeading | lib/shared/widgets/settings_page_heading.dart:39 | 16 | feature:legal, feature:player_profile, feature:shop | بله | 21056:26 |
| FLT-0748 | SettingsRequestFeedback | lib/shared/widgets/settings_request_feedback.dart:10 | 4 | feature:player_profile | خیر |  |

## shared/other (3)

| شناسه | کلاس | مسیر:خط | استفاده | مصرف‌کننده‌ها | Identity در فایل | Set Figma نگاشت‌شده |
|---|---|---|---|---|---|---|
| FLT-0708 | AuthenticatedPlayerPage | lib/shared/player_chrome/authenticated_player_page.dart:20 | 0 |  | بله |  |
| FLT-0709 | TourLayoutScope | lib/shared/tour/tour_layout_scope.dart:6 | 5 | feature:games, feature:missions, feature:tour | خیر |  |
| FLT-0710 | TourTarget | lib/shared/tour/tour_target.dart:6 | 11 | app, feature:games, feature:home, feature:missions, feature:tour, shared/widgets | خیر |  |

## Local (widget) (310)

| شناسه | کلاس | مسیر:خط | استفاده | مصرف‌کننده‌ها | Identity در فایل | Set Figma نگاشت‌شده |
|---|---|---|---|---|---|---|
| FLT-0048 | LabeledDivider | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:43 | 1 | feature:auth | بله | 20246:140050 |
| FLT-0050 | AuthEntryBodyFrame | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:129 | 1 | feature:auth | بله |  |
| FLT-0051 | LinkText | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:150 | 1 | feature:auth | بله |  |
| FLT-0052 | HeroBanner | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:234 | 2 | feature:auth | بله |  |
| FLT-0053 | SocialAuthTile | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:314 | 1 | feature:auth | بله |  |
| FLT-0054 | AppToast | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:463 | 4 | feature:auth | بله | 19845:288 |
| FLT-0055 | ContinueAsCard | lib/features/auth/src/presentation/entry/widgets/continue_as_card.dart:11 | 1 | feature:auth | خیر | 21056:1607 |
| FLT-0058 | OtpPromptRow | lib/features/auth/src/presentation/otp/widgets/otp_prompt_row.dart:5 | 2 | feature:auth | خیر |  |
| FLT-0059 | PasswordAccountCard | lib/features/auth/src/presentation/password/widgets/password_account_card.dart:7 | 1 | feature:auth | خیر | 21056:1607 |
| FLT-0061 | PasswordActionRow | lib/features/auth/src/presentation/password/widgets/password_action_row.dart:5 | 1 | feature:auth | بله |  |
| FLT-0062 | PasswordStrength | lib/features/auth/src/presentation/password/widgets/password_strength.dart:7 | 1 | feature:auth | خیر |  |
| FLT-0067 | JourneyCircle | lib/features/auth/src/presentation/widgets/journey_layout.dart:12 | 2 | feature:auth | بله |  |
| FLT-0068 | JourneyHeader | lib/features/auth/src/presentation/widgets/journey_layout.dart:30 | 4 | feature:auth | بله |  |
| FLT-0069 | JourneyItem | lib/features/auth/src/presentation/widgets/journey_layout.dart:105 | 6 | feature:auth | بله |  |
| FLT-0070 | JourneyItems | lib/features/auth/src/presentation/widgets/journey_layout.dart:168 | 3 | feature:auth | بله |  |
| FLT-0071 | JourneyPage | lib/features/auth/src/presentation/widgets/journey_layout.dart:193 | 3 | feature:auth | بله |  |
| FLT-0072 | JourneyRise | lib/features/auth/src/presentation/widgets/journey_layout.dart:254 | 2 | feature:auth | بله |  |
| FLT-0102 | GameAboutCard | lib/features/games/src/presentation/details/widgets/game_about_card.dart:8 | 2 | feature:games | بله |  |
| FLT-0103 | GameFactCard | lib/features/games/src/presentation/details/widgets/game_about_card.dart:57 | 2 | feature:games | بله |  |
| FLT-0104 | PlatformGlyph | lib/features/games/src/presentation/details/widgets/game_about_card.dart:132 | 1 | feature:games | بله | 20509:715 |
| FLT-0105 | GameMediaTile | lib/features/games/src/presentation/details/widgets/game_media_tile.dart:6 | 1 | feature:games | بله | 16432:9017 |
| FLT-0106 | GameMediaViewer | lib/features/games/src/presentation/details/widgets/game_media_viewer.dart:9 | 1 | feature:games | خیر |  |
| FLT-0107 | GamePrimaryData | lib/features/games/src/presentation/details/widgets/game_primary_data.dart:6 | 1 | feature:games | بله |  |
| FLT-0111 | StarRating | lib/features/games/src/presentation/details/widgets/game_ratings.dart:8 | 2 | feature:games | بله |  |
| FLT-0112 | RatingSummary | lib/features/games/src/presentation/details/widgets/game_ratings.dart:64 | 1 | feature:games | بله | 21058:44134 |
| FLT-0114 | AiSummaryCard | lib/features/games/src/presentation/details/widgets/game_ratings.dart:220 | 1 | feature:games | بله | 21058:44159 |
| FLT-0115 | ReviewTile | lib/features/games/src/presentation/details/widgets/game_ratings.dart:293 | 1 | feature:games | بله | 18526:11914 |
| FLT-0117 | GameSurface | lib/features/games/src/presentation/details/widgets/game_surface.dart:5 | 22 | feature:games | خیر |  |
| FLT-0118 | StudioCard | lib/features/games/src/presentation/details/widgets/studio_card.dart:18 | 3 | feature:games | بله | 20231:133188 |
| FLT-0119 | StudioListedGame | lib/features/games/src/presentation/details/widgets/studio_card.dart:437 | 1 | feature:games | بله | 21058:44653 |
| FLT-0146 | ComingSoonCard | lib/features/games/src/presentation/widgets/coming_soon_card.dart:9 | 1 | feature:games | بله | 21058:44708 |
| FLT-0147 | DownloadGameRow | lib/features/games/src/presentation/widgets/download_game_row.dart:10 | 1 | feature:games | بله | 21058:43878, 19914:397 |
| FLT-0148 | DownloadPreferenceRow | lib/features/games/src/presentation/widgets/download_preference_row.dart:7 | 1 | feature:games | بله |  |
| FLT-0149 | FollowerPerk | lib/features/games/src/presentation/widgets/follower_perk.dart:29 | 1 | feature:games | بله | 21058:44622 |
| FLT-0160 | GameActionRow | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 1 | feature:games | بله | 21058:43878 |
| FLT-0161 | GameCompactCard | lib/features/games/src/presentation/widgets/game_compact_card.dart:13 | 5 | app, feature:games | بله | 18457:14096 |
| FLT-0162 | GameExpandCard | lib/features/games/src/presentation/widgets/game_expand_card.dart:10 | 2 | feature:games | بله | 18457:14486 |
| FLT-0150 | GamesBackBar | lib/features/games/src/presentation/widgets/games_back_bar.dart:4 | 2 | feature:games | بله | 18422:12447 |
| FLT-0151 | GamesCardArtwork | lib/features/games/src/presentation/widgets/games_card_artwork.dart:4 | 2 | feature:games | خیر |  |
| FLT-0153 | ChartRankMark | lib/features/games/src/presentation/widgets/games_item_parts.dart:7 | 1 | feature:games | خیر |  |
| FLT-0154 | GamesItemText | lib/features/games/src/presentation/widgets/games_item_parts.dart:62 | 10 | feature:games | خیر |  |
| FLT-0155 | GamesRatingMetadata | lib/features/games/src/presentation/widgets/games_item_parts.dart:123 | 4 | feature:games | خیر |  |
| FLT-0156 | GamesItemImage | lib/features/games/src/presentation/widgets/games_item_parts.dart:160 | 14 | feature:games | خیر |  |
| FLT-0157 | GamesItemAction | lib/features/games/src/presentation/widgets/games_item_parts.dart:189 | 10 | feature:games | خیر |  |
| FLT-0158 | GamesPageIntro | lib/features/games/src/presentation/widgets/games_page_intro.dart:8 | 3 | feature:games | بله | 21056:26 |
| FLT-0159 | GamesReelVideo | lib/features/games/src/presentation/widgets/games_reel_video.dart:8 | 1 | feature:games | خیر |  |
| FLT-0164 | HomeHeroBanner | lib/features/games/src/presentation/widgets/home_hero_banner.dart:30 | 2 | feature:games | بله | 21059:333 |
| FLT-0166 | ReelActionRail | lib/features/games/src/presentation/widgets/reel_action_rail.dart:20 | 1 | feature:games | بله |  |
| FLT-0167 | ReelHeader | lib/features/games/src/presentation/widgets/reel_chrome.dart:9 | 1 | feature:games | بله |  |
| FLT-0168 | ReelShades | lib/features/games/src/presentation/widgets/reel_chrome.dart:116 | 1 | feature:games | بله |  |
| FLT-0169 | ReelGameOverlay | lib/features/games/src/presentation/widgets/reel_game_overlay.dart:7 | 1 | feature:games | بله |  |
| FLT-0170 | ReelTile | lib/features/games/src/presentation/widgets/reel_tile.dart:9 | 1 | feature:games | بله | 21032:122459 |
| FLT-0171 | SearchCategoryTile | lib/features/games/src/presentation/widgets/search_category_tile.dart:10 | 1 | feature:games | بله |  |
| FLT-0172 | SearchSuggestionRow | lib/features/games/src/presentation/widgets/search_suggestion_row.dart:7 | 1 | feature:games | بله |  |
| FLT-0173 | SponsoredGameCard | lib/features/games/src/presentation/widgets/sponsored_game_card.dart:8 | 2 | feature:games | بله | 21033:135766 |
| FLT-0174 | StudioEventCard | lib/features/games/src/presentation/widgets/studio_event_card.dart:10 | 1 | feature:games | بله | 21058:44609 |
| FLT-0175 | StudioHero | lib/features/games/src/presentation/widgets/studio_hero.dart:15 | 1 | feature:games | بله | 21058:44519 |
| FLT-0176 | StudioNewsRow | lib/features/games/src/presentation/widgets/studio_news_row.dart:9 | 1 | feature:games | بله | 21058:44664 |
| FLT-0177 | StudioSearchResultRow | lib/features/games/src/presentation/widgets/studio_search_result_row.dart:7 | 1 | feature:games | بله |  |
| FLT-0195 | HomeEventBanner | lib/features/home/src/presentation/widgets/home_event_banner.dart:20 | 1 | feature:home | بله | 21035:21184 |
| FLT-0196 | HomeReelTile | lib/features/home/src/presentation/widgets/home_reel_tile.dart:8 | 1 | feature:home | خیر | 21032:122459 |
| FLT-0197 | HomeSponsoredCard | lib/features/home/src/presentation/widgets/home_sponsored_card.dart:6 | 1 | feature:home | بله | 21033:135766 |
| FLT-0198 | HomeStoryTile | lib/features/home/src/presentation/widgets/home_story_tile.dart:15 | 1 | feature:home | خیر | 20247:142744 |
| FLT-0201 | HomeStreakCard | lib/features/home/src/presentation/widgets/home_streak_card.dart:24 | 1 | feature:home | بله | 21035:21310 |
| FLT-0208 | HomeStreakSheet | lib/features/home/src/presentation/widgets/home_streak_sheet.dart:6 | 1 | feature:home | بله |  |
| FLT-0209 | HomeViewerShade | lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:9 | 4 | feature:home | خیر |  |
| FLT-0210 | HomeViewerProgress | lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:72 | 2 | feature:home | خیر |  |
| FLT-0212 | HomeStoryProgress | lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:148 | 1 | feature:home | خیر |  |
| FLT-0213 | HomeStoryHeader | lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:167 | 1 | feature:home | خیر |  |
| FLT-0215 | HomeReelHeader | lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:284 | 1 | feature:home | خیر |  |
| FLT-0216 | HomeReelRail | lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:363 | 1 | feature:home | خیر |  |
| FLT-0218 | HomeWhyAdSheet | lib/features/home/src/presentation/widgets/home_why_ad_sheet.dart:4 | 1 | feature:home | بله |  |
| FLT-0225 | LegalDocument | lib/features/legal/src/presentation/widgets/legal_document.dart:12 | 1 | feature:legal | خیر |  |
| FLT-0234 | SourceLegalDocument | lib/features/legal/src/presentation/widgets/source_legal_document.dart:12 | 1 | feature:legal | بله |  |
| FLT-0235 | SourceLegalTabs | lib/features/legal/src/presentation/widgets/source_legal_tabs.dart:8 | 1 | feature:legal | بله | 19875:200 |
| FLT-0258 | Countdown | lib/features/missions/src/presentation/widgets/countdown.dart:17 | 2 | feature:missions | خیر | 21032:113452 |
| FLT-0261 | MissionCampaignBanner | lib/features/missions/src/presentation/widgets/mission_campaign_banner.dart:5 | 2 | feature:missions | خیر | 21058:288 |
| FLT-0262 | MissionCardBadge | lib/features/missions/src/presentation/widgets/mission_card_badge.dart:8 | 3 | feature:missions | خیر |  |
| FLT-0263 | MissionCarousel | lib/features/missions/src/presentation/widgets/mission_carousel.dart:5 | 2 | feature:missions | بله |  |
| FLT-0264 | MissionCategoryTile | lib/features/missions/src/presentation/widgets/mission_category_tile.dart:9 | 1 | feature:missions | خیر |  |
| FLT-0265 | MissionFilterButton | lib/features/missions/src/presentation/widgets/mission_filter_button.dart:6 | 5 | feature:missions | بله |  |
| FLT-0267 | MissionGameRow | lib/features/missions/src/presentation/widgets/mission_game_row.dart:5 | 1 | feature:missions | خیر |  |
| FLT-0266 | MissionGamesTabs | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:8 | 1 | feature:missions | خیر | 19875:200 |
| FLT-0268 | MissionHeading | lib/features/missions/src/presentation/widgets/mission_heading.dart:6 | 10 | feature:missions | خیر | 21056:26, 21031:373 |
| FLT-0269 | MissionRewardRow | lib/features/missions/src/presentation/widgets/mission_panel.dart:9 | 4 | feature:missions | خیر | 20078:366 |
| FLT-0271 | MissionProgressLine | lib/features/missions/src/presentation/widgets/mission_panel.dart:89 | 3 | feature:missions | خیر | 19882:62 |
| FLT-0272 | MissionPanel | lib/features/missions/src/presentation/widgets/mission_panel.dart:164 | 2 | feature:missions | خیر |  |
| FLT-0273 | MissionSection | lib/features/missions/src/presentation/widgets/mission_panel.dart:235 | 2 | feature:missions | خیر |  |
| FLT-0274 | MissionProgressPanel | lib/features/missions/src/presentation/widgets/mission_progress_panel.dart:7 | 2 | feature:missions | خیر |  |
| FLT-0275 | MissionQuestSteps | lib/features/missions/src/presentation/widgets/mission_quest_steps.dart:6 | 2 | feature:missions | خیر | 19882:108 |
| FLT-0276 | MissionQuestTerminalActions | lib/features/missions/src/presentation/widgets/mission_quest_terminal_actions.dart:4 | 1 | feature:missions | بله |  |
| FLT-0277 | MissionReadyQuestCard | lib/features/missions/src/presentation/widgets/mission_ready_card.dart:12 | 3 | feature:missions | بله | 19893:55162 |
| FLT-0278 | MissionReceipt | lib/features/missions/src/presentation/widgets/mission_receipt.dart:11 | 4 | feature:missions | خیر | 21058:1757, 20247:140425 |
| FLT-0282 | MissionRewardButton | lib/features/missions/src/presentation/widgets/mission_reward_button.dart:8 | 4 | feature:missions | بله |  |
| FLT-0283 | MissionInactiveAction | lib/features/missions/src/presentation/widgets/mission_reward_button.dart:111 | 4 | feature:missions | بله |  |
| FLT-0284 | MissionSourceTag | lib/features/missions/src/presentation/widgets/mission_source_tag.dart:6 | 2 | feature:missions | خیر |  |
| FLT-0285 | MissionSponsoredQuest | lib/features/missions/src/presentation/widgets/mission_sponsored_quest.dart:22 | 1 | feature:missions | بله | 21058:1216 |
| FLT-0287 | MissionStoryCard | lib/features/missions/src/presentation/widgets/mission_story_card.dart:5 | 0 |  | خیر |  |
| FLT-0288 | MissionPanelCard | lib/features/missions/src/presentation/widgets/mission_story_card.dart:59 | 3 | feature:missions | خیر | 19882:242 |
| FLT-0289 | MissionSurfaceCard | lib/features/missions/src/presentation/widgets/mission_surface_card.dart:11 | 7 | feature:missions | خیر | 19882:242 |
| FLT-0290 | MissionSurveyChoice | lib/features/missions/src/presentation/widgets/mission_survey_choice.dart:6 | 1 | feature:missions | خیر |  |
| FLT-0291 | MissionSurveyInstructions | lib/features/missions/src/presentation/widgets/mission_survey_instructions.dart:6 | 1 | feature:missions | خیر |  |
| FLT-0292 | MissionInstructions | lib/features/missions/src/presentation/widgets/mission_survey_instructions.dart:40 | 2 | feature:missions | خیر |  |
| FLT-0293 | MissionSurveyResult | lib/features/missions/src/presentation/widgets/mission_survey_result.dart:10 | 2 | feature:missions | خیر |  |
| FLT-0294 | MissionSurveyTerminalActions | lib/features/missions/src/presentation/widgets/mission_survey_terminal_actions.dart:6 | 1 | feature:missions | بله |  |
| FLT-0295 | MissionTapSurface | lib/features/missions/src/presentation/widgets/mission_tap_surface.dart:4 | 1 | feature:missions | خیر |  |
| FLT-0296 | MissionTaskCard | lib/features/missions/src/presentation/widgets/mission_task_card.dart:9 | 2 | feature:missions | بله | 19893:55162 |
| FLT-0297 | MissionTaskCarousel | lib/features/missions/src/presentation/widgets/mission_task_carousel.dart:10 | 1 | feature:missions | بله |  |
| FLT-0300 | MissionTaskSheet | lib/features/missions/src/presentation/widgets/mission_task_sheet.dart:16 | 2 | feature:missions | بله |  |
| FLT-0301 | QuestCard | lib/features/missions/src/presentation/widgets/quest_card.dart:35 | 1 | feature:missions | بله | 19893:55162 |
| FLT-0303 | QuestPanel | lib/features/missions/src/presentation/widgets/quest_card.dart:181 | 2 | feature:missions | بله |  |
| FLT-0304 | QuestEntrance | lib/features/missions/src/presentation/widgets/quest_entrance.dart:6 | 1 | feature:missions | خیر |  |
| FLT-0305 | QuestProgress | lib/features/missions/src/presentation/widgets/quest_progress.dart:22 | 1 | feature:missions | بله | 19882:108, 19882:118 |
| FLT-0309 | QuestVisibility | lib/features/missions/src/presentation/widgets/quest_visibility.dart:5 | 2 | feature:missions | خیر |  |
| FLT-0422 | AccountChoiceSheetSurface | lib/features/player_profile/src/presentation/widgets/account_choice_sheet_surface.dart:12 | 1 | feature:player_profile | بله |  |
| FLT-0423 | AccountGlyph | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:8 | 20 | feature:player_profile | بله |  |
| FLT-0424 | AccountSubpageBar | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:33 | 2 | feature:player_profile | بله | 18422:12447 |
| FLT-0425 | AccountControlIdentity | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:97 | 4 | feature:player_profile | بله |  |
| FLT-0426 | AccountAction | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:126 | 2 | feature:player_profile | بله |  |
| FLT-0427 | AccountEditField | lib/features/player_profile/src/presentation/widgets/account_edit_field.dart:13 | 1 | feature:player_profile | بله |  |
| FLT-0428 | AccountMenuAction | lib/features/player_profile/src/presentation/widgets/account_menu_action.dart:9 | 2 | feature:player_profile | بله |  |
| FLT-0429 | AccountMenuAvatar | lib/features/player_profile/src/presentation/widgets/account_menu_avatar.dart:15 | 5 | feature:player_profile | بله |  |
| FLT-0430 | AccountMenuBadge | lib/features/player_profile/src/presentation/widgets/account_menu_badge.dart:7 | 1 | feature:player_profile | بله |  |
| FLT-0431 | AccountMenuClose | lib/features/player_profile/src/presentation/widgets/account_menu_close.dart:9 | 2 | feature:player_profile | بله | 19914:240 |
| FLT-0432 | AccountMenuGroup | lib/features/player_profile/src/presentation/widgets/account_menu_group.dart:8 | 2 | feature:player_profile | بله |  |
| FLT-0433 | AccountMenuIdentityCard | lib/features/player_profile/src/presentation/widgets/account_menu_identity_card.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0434 | AccountMenuItem | lib/features/player_profile/src/presentation/widgets/account_menu_item.dart:26 | 1 | feature:player_profile | بله | 21058:74580 |
| FLT-0435 | AccountMenuLegalLinks | lib/features/player_profile/src/presentation/widgets/account_menu_legal_links.dart:8 | 1 | feature:player_profile | بله |  |
| FLT-0436 | AccountMenuStat | lib/features/player_profile/src/presentation/widgets/account_menu_stat.dart:10 | 1 | feature:player_profile | بله | 21058:74563 |
| FLT-0437 | AccountMenuStatusView | lib/features/player_profile/src/presentation/widgets/account_menu_status_view.dart:8 | 2 | feature:player_profile | بله |  |
| FLT-0438 | AccountMenuView | lib/features/player_profile/src/presentation/widgets/account_menu_view.dart:8 | 1 | feature:player_profile | بله |  |
| FLT-0439 | AccountSheetHost | lib/features/player_profile/src/presentation/widgets/account_sheet_host.dart:6 | 12 | feature:player_profile | خیر |  |
| FLT-0440 | AccountSheetSurface | lib/features/player_profile/src/presentation/widgets/account_sheet_surface.dart:23 | 5 | feature:player_profile | بله |  |
| FLT-0441 | AccountLimitOption | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:4 | 2 | feature:player_profile | بله | 20604:175 |
| FLT-0442 | AccountStatus | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:26 | 1 | feature:player_profile | بله |  |
| FLT-0443 | AccountSwitcherList | lib/features/player_profile/src/presentation/widgets/account_switcher_list.dart:8 | 1 | feature:player_profile | بله |  |
| FLT-0444 | AccountSwitcherRow | lib/features/player_profile/src/presentation/widgets/account_switcher_list.dart:61 | 1 | feature:player_profile | بله | 21056:1607 |
| FLT-0445 | AccountSwitcherAdd | lib/features/player_profile/src/presentation/widgets/account_switcher_list.dart:149 | 1 | feature:player_profile | بله |  |
| FLT-0446 | AddressInputField | lib/features/player_profile/src/presentation/widgets/address_input_field.dart:14 | 1 | feature:player_profile | بله |  |
| FLT-0447 | AddressKindChoices | lib/features/player_profile/src/presentation/widgets/address_kind_choices.dart:10 | 0 |  | بله |  |
| FLT-0448 | AddressMapAttribution | lib/features/player_profile/src/presentation/widgets/address_map_attribution.dart:5 | 2 | feature:player_profile | بله |  |
| FLT-0449 | AddressMapSearch | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0450 | AddressMapIconAction | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:108 | 4 | feature:player_profile | بله | 19914:240 |
| FLT-0451 | AddressMapControls | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:168 | 1 | feature:player_profile | بله | 20607:296 |
| FLT-0452 | AddressMapPin | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:237 | 1 | feature:player_profile | بله | 20607:279 |
| FLT-0453 | AddressMapFooter | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:337 | 1 | feature:player_profile | بله |  |
| FLT-0454 | AddressMapPreview | lib/features/player_profile/src/presentation/widgets/address_map_preview.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0455 | AddressPageLayout | lib/features/player_profile/src/presentation/widgets/address_page_layout.dart:4 | 2 | feature:player_profile | بله |  |
| FLT-0456 | AddressSteps | lib/features/player_profile/src/presentation/widgets/address_steps.dart:7 | 1 | feature:player_profile | بله | 20632:203392 |
| FLT-0457 | DailyLimitStepButton | lib/features/player_profile/src/presentation/widgets/daily_limit_controls.dart:7 | 2 | feature:player_profile | خیر |  |
| FLT-0458 | DailyLimitQuickPick | lib/features/player_profile/src/presentation/widgets/daily_limit_controls.dart:60 | 1 | feature:player_profile | خیر |  |
| FLT-0459 | DeletionCodeMessage | lib/features/player_profile/src/presentation/widgets/deletion_code_message.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0460 | DeletionPageLayout | lib/features/player_profile/src/presentation/widgets/deletion_page_layout.dart:7 | 2 | feature:player_profile | بله |  |
| FLT-0461 | DeletionResultSurface | lib/features/player_profile/src/presentation/widgets/deletion_result_surface.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0462 | HapticStrengthChoices | lib/features/player_profile/src/presentation/widgets/haptic_strength_choices.dart:5 | 0 |  | بله |  |
| FLT-0463 | IdentityBirthDateSheetSurface | lib/features/player_profile/src/presentation/widgets/identity_birth_wheel.dart:12 | 1 | feature:player_profile | بله |  |
| FLT-0465 | IdentityCameraSourceAction | lib/features/player_profile/src/presentation/widgets/identity_camera_source_action.dart:9 | 6 | feature:player_profile | خیر |  |
| FLT-0466 | IdentityFrontTipsHero | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:15 | 1 | feature:player_profile | بله |  |
| FLT-0467 | IdentitySelfieTipsHero | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:52 | 1 | feature:player_profile | بله |  |
| FLT-0468 | IdentityCapturedPhoto | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:73 | 1 | feature:player_profile | بله |  |
| FLT-0469 | IdentityActionFooter | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:138 | 5 | feature:player_profile | بله | 21056:320 |
| FLT-0470 | IdentityDocumentCameraSurface | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:18 | 1 | feature:player_profile | بله | 20605:273 |
| FLT-0473 | IdentityEntryLayout | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:106 | 7 | feature:player_profile | بله |  |
| FLT-0474 | IdentityIntroHero | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:188 | 1 | feature:player_profile | بله |  |
| FLT-0475 | IdentityIntroTitle | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:341 | 3 | feature:player_profile | بله |  |
| FLT-0476 | IdentityChecklist | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:390 | 3 | feature:player_profile | بله |  |
| FLT-0477 | IdentityChecklistContent | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:442 | 2 | feature:player_profile | بله |  |
| FLT-0478 | IdentityTrustNote | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:528 | 3 | feature:player_profile | بله |  |
| FLT-0479 | IdentityDocumentChoices | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:562 | 1 | feature:player_profile | بله | 20604:175 |
| FLT-0481 | IdentityFaceCameraSurface | lib/features/player_profile/src/presentation/widgets/identity_face_camera_surface.dart:22 | 1 | feature:player_profile | بله | 20605:273 |
| FLT-0484 | IdentityFaceGuide | lib/features/player_profile/src/presentation/widgets/identity_face_guide.dart:43 | 1 | feature:player_profile | بله |  |
| FLT-0486 | IdentityFormField | lib/features/player_profile/src/presentation/widgets/identity_form_field.dart:18 | 4 | feature:player_profile | بله |  |
| FLT-0487 | IdentityFormFields | lib/features/player_profile/src/presentation/widgets/identity_form_field.dart:288 | 2 | feature:player_profile | بله |  |
| FLT-0488 | IdentityResultHero | lib/features/player_profile/src/presentation/widgets/identity_result_surfaces.dart:44 | 1 | feature:player_profile | بله | 20604:196 |
| FLT-0489 | PlayerHubAchievement | lib/features/player_profile/src/presentation/widgets/player_hub_achievement.dart:7 | 1 | feature:player_profile | خیر | 20213:90 |
| FLT-0491 | PlayerHubPillAction | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:6 | 2 | feature:player_profile | خیر |  |
| FLT-0492 | PlayerHubInstalledGame | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:55 | 1 | feature:player_profile | خیر | 19914:397, 20213:180 |
| FLT-0494 | PlayerHubPlaytimeHeading | lib/features/player_profile/src/presentation/widgets/player_hub_playtime.dart:7 | 1 | feature:player_profile | خیر |  |
| FLT-0495 | PlayerHubPlaytimeHero | lib/features/player_profile/src/presentation/widgets/player_hub_playtime.dart:28 | 1 | feature:player_profile | خیر |  |
| FLT-0496 | PlayerHubLevelRow | lib/features/player_profile/src/presentation/widgets/player_hub_playtime.dart:83 | 1 | feature:player_profile | خیر |  |
| FLT-0497 | PlayerHubArtwork | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:13 | 2 | feature:player_profile | بله |  |
| FLT-0498 | PlayerHubReviewLink | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:38 | 2 | feature:player_profile | بله |  |
| FLT-0499 | PlayerHubGallery | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:119 | 1 | feature:player_profile | بله |  |
| FLT-0500 | PlayerHubReviewMark | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:153 | 1 | feature:player_profile | بله |  |
| FLT-0501 | PlayerHubTapSurface | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:175 | 2 | feature:player_profile | بله |  |
| FLT-0502 | PlayerHubStatArtwork | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:195 | 1 | feature:player_profile | بله |  |
| FLT-0503 | PlayerHubRatingStar | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:240 | 1 | feature:player_profile | بله |  |
| FLT-0504 | PlayerHubProgress | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:290 | 2 | feature:player_profile | بله | 19882:62 |
| FLT-0505 | PlayerHubBox | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:348 | 7 | feature:player_profile | بله |  |
| FLT-0506 | PlayerHubGame | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:396 | 1 | feature:player_profile | بله |  |
| FLT-0507 | PlayerHubPlaytime | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:558 | 1 | feature:player_profile | بله |  |
| FLT-0508 | ProfileAchievementsList | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:23 | 1 | feature:player_profile | بله |  |
| FLT-0509 | ProfileAchievementOverview | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:108 | 1 | feature:player_profile | بله |  |
| FLT-0510 | ProfileAchievementRow | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:211 | 1 | feature:player_profile | بله | 20213:90 |
| FLT-0511 | ProfileAchievementReward | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:482 | 1 | feature:player_profile | بله |  |
| FLT-0512 | ProfileBioField | lib/features/player_profile/src/presentation/widgets/profile_bio_field.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0513 | ProfileEditAvatar | lib/features/player_profile/src/presentation/widgets/profile_edit_avatar.dart:8 | 1 | feature:player_profile | بله |  |
| FLT-0514 | ProfileDisplayNameField | lib/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart:11 | 1 | feature:player_profile | بله |  |
| FLT-0515 | ProfileUsernameField | lib/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart:90 | 1 | feature:player_profile | بله |  |
| FLT-0518 | ProfileFavouriteGames | lib/features/player_profile/src/presentation/widgets/profile_favourite_games.dart:6 | 1 | feature:player_profile | بله |  |
| FLT-0519 | ProfileGamesList | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:19 | 1 | feature:player_profile | بله |  |
| FLT-0520 | ProfileGameRow | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:147 | 1 | feature:player_profile | بله | 19914:397, 20213:180 |
| FLT-0521 | ProfileIdentityBlock | lib/features/player_profile/src/presentation/widgets/profile_identity_block.dart:7 | 1 | feature:player_profile | بله |  |
| FLT-0522 | ProfileInviteQr | lib/features/player_profile/src/presentation/widgets/profile_invite_card.dart:12 | 2 | feature:player_profile | بله |  |
| FLT-0523 | ProfileInviteCard | lib/features/player_profile/src/presentation/widgets/profile_invite_card.dart:61 | 1 | feature:player_profile | بله |  |
| FLT-0524 | ProfileInviteQrSheet | lib/features/player_profile/src/presentation/widgets/profile_invite_card.dart:210 | 1 | feature:player_profile | بله |  |
| FLT-0525 | ProfileInviteGroup | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:17 | 2 | feature:player_profile | بله |  |
| FLT-0527 | ProfileInviteCaption | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:193 | 5 | feature:player_profile | بله |  |
| FLT-0528 | ProfileInviteStats | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:220 | 1 | feature:player_profile | بله |  |
| FLT-0529 | ProfileInviteInstructions | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:293 | 1 | feature:player_profile | بله |  |
| FLT-0530 | ProfileInviteReward | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:391 | 3 | feature:player_profile | بله |  |
| FLT-0531 | ProfilePhotoSourceOptions | lib/features/player_profile/src/presentation/widgets/profile_photo_source_options.dart:5 | 1 | feature:player_profile | بله |  |
| FLT-0532 | ProfilePlayRings | lib/features/player_profile/src/presentation/widgets/profile_play_rings.dart:51 | 1 | feature:player_profile | خیر |  |
| FLT-0534 | ProfilePlayStats | lib/features/player_profile/src/presentation/widgets/profile_play_stats.dart:43 | 1 | feature:player_profile | بله |  |
| FLT-0538 | ProfilePreferenceRow | lib/features/player_profile/src/presentation/widgets/profile_preference_row.dart:8 | 2 | feature:player_profile | بله | 19866:26 |
| FLT-0539 | ProfileProgressTrack | lib/features/player_profile/src/presentation/widgets/profile_progress_track.dart:10 | 2 | feature:player_profile | بله | 19882:62 |
| FLT-0540 | ProfileRecentGames | lib/features/player_profile/src/presentation/widgets/profile_recent_games.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0541 | ProfileRecentReward | lib/features/player_profile/src/presentation/widgets/profile_recent_games.dart:78 | 1 | feature:player_profile | بله |  |
| FLT-0542 | ProfileStatsCard | lib/features/player_profile/src/presentation/widgets/profile_stats_card.dart:9 | 1 | feature:player_profile | بله | 21058:74563 |
| FLT-0543 | ProfileSummaryGroup | lib/features/player_profile/src/presentation/widgets/profile_summary_group.dart:16 | 2 | feature:player_profile | بله |  |
| FLT-0544 | ProfileSummaryRow | lib/features/player_profile/src/presentation/widgets/profile_summary_group.dart:86 | 1 | feature:player_profile | بله |  |
| FLT-0545 | ResponsibleUsageCharts | lib/features/player_profile/src/presentation/widgets/responsible_usage_charts.dart:39 | 1 | feature:player_profile | بله |  |
| FLT-0549 | SettingsActions | lib/features/player_profile/src/presentation/widgets/settings_actions.dart:6 | 1 | feature:player_profile | بله |  |
| FLT-0550 | SettingsConfirmationSurface | lib/features/player_profile/src/presentation/widgets/settings_confirmation_surface.dart:16 | 1 | feature:player_profile | بله |  |
| FLT-0551 | SettingsDeviceCard | lib/features/player_profile/src/presentation/widgets/settings_device_card.dart:9 | 1 | feature:player_profile | بله | 19864:50301 |
| FLT-0552 | SettingsGroupsLayout | lib/features/player_profile/src/presentation/widgets/settings_group.dart:11 | 14 | feature:player_profile | بله |  |
| FLT-0553 | SettingsGroupNote | lib/features/player_profile/src/presentation/widgets/settings_group.dart:31 | 40 | feature:player_profile | بله |  |
| FLT-0554 | SettingsGroup | lib/features/player_profile/src/presentation/widgets/settings_group.dart:52 | 33 | feature:player_profile | بله |  |
| FLT-0555 | SettingsRow | lib/features/player_profile/src/presentation/widgets/settings_group.dart:126 | 38 | feature:player_profile | بله | 20686:198749 |
| FLT-0556 | SettingsLinkedCard | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:10 | 1 | feature:player_profile | بله | 20213:135 |
| FLT-0557 | LinkedServiceChoice | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:163 | 1 | feature:player_profile | بله | 20213:135 |
| FLT-0558 | SettingsPasswordField | lib/features/player_profile/src/presentation/widgets/settings_password_field.dart:12 | 4 | feature:player_profile | بله |  |
| FLT-0559 | SettingsPasswordOtp | lib/features/player_profile/src/presentation/widgets/settings_password_otp.dart:13 | 3 | feature:player_profile | بله |  |
| FLT-0560 | SettingsPasswordSheetSurface | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:13 | 2 | feature:player_profile | بله |  |
| FLT-0561 | SettingsPasswordActions | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:140 | 2 | feature:player_profile | بله |  |
| FLT-0562 | SettingsRecoveryOption | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:195 | 1 | feature:player_profile | بله |  |
| FLT-0563 | SettingsPasswordStrength | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:297 | 1 | feature:player_profile | بله |  |
| FLT-0564 | SettingsPasswordMessage | lib/features/player_profile/src/presentation/widgets/settings_password_text_link.dart:11 | 5 | feature:player_profile | بله |  |
| FLT-0565 | SettingsPasswordPrompt | lib/features/player_profile/src/presentation/widgets/settings_password_text_link.dart:28 | 4 | feature:player_profile | بله |  |
| FLT-0566 | SettingsPasswordTextLink | lib/features/player_profile/src/presentation/widgets/settings_password_text_link.dart:55 | 6 | feature:player_profile | بله |  |
| FLT-0567 | SettingsPasswordToast | lib/features/player_profile/src/presentation/widgets/settings_password_toast.dart:11 | 2 | feature:player_profile | بله | 19845:288 |
| FLT-0568 | SettingsThemePicker | lib/features/player_profile/src/presentation/widgets/settings_theme_picker.dart:10 | 1 | feature:player_profile | بله | 19875:292, 19875:431 |
| FLT-0570 | SettingsTwoStepPasswordSurface | lib/features/player_profile/src/presentation/widgets/settings_two_step_password_surface.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0571 | SettingsTwoStepStatus | lib/features/player_profile/src/presentation/widgets/settings_two_step_status.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0572 | SettingsVolumeRow | lib/features/player_profile/src/presentation/widgets/settings_volume_row.dart:9 | 2 | feature:player_profile | بله | 20686:198749 |
| FLT-0573 | StorageCategoryRow | lib/features/player_profile/src/presentation/widgets/storage_category_row.dart:11 | 1 | feature:player_profile | بله |  |
| FLT-0574 | StorageSummary | lib/features/player_profile/src/presentation/widgets/storage_summary.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0575 | StorageUsageRing | lib/features/player_profile/src/presentation/widgets/storage_usage_ring.dart:62 | 1 | feature:player_profile | بله |  |
| FLT-0576 | StorageRingPainter | lib/features/player_profile/src/presentation/widgets/storage_usage_ring.dart:209 | 1 | feature:player_profile | بله |  |
| FLT-0598 | ReceiptConfettiPainter | lib/features/shop/src/presentation/widgets/receipt_confetti.dart:102 | 2 | feature:shop | خیر |  |
| FLT-0599 | ReceiptSpinner | lib/features/shop/src/presentation/widgets/receipt_spinner.dart:7 | 1 | feature:shop | خیر |  |
| FLT-0601 | ReceiptStatusSwap | lib/features/shop/src/presentation/widgets/receipt_status_swap.dart:8 | 1 | feature:shop | خیر |  |
| FLT-0602 | ShopArtworkImage | lib/features/shop/src/presentation/widgets/shop_artwork_image.dart:7 | 6 | feature:shop | خیر |  |
| FLT-0603 | ShopBillVerification | lib/features/shop/src/presentation/widgets/shop_bill_verification.dart:44 | 2 | feature:shop | بله |  |
| FLT-0604 | ShopCatalogContent | lib/features/shop/src/presentation/widgets/shop_catalog_content.dart:8 | 4 | feature:shop | بله |  |
| FLT-0605 | ShopCatalogGrid | lib/features/shop/src/presentation/widgets/shop_catalog_grid.dart:5 | 2 | feature:shop | خیر |  |
| FLT-0606 | ShopCategoryCard | lib/features/shop/src/presentation/widgets/shop_category_card.dart:9 | 4 | feature:shop | بله | 20122:322 |
| FLT-0608 | ShopCoinPacksHeader | lib/features/shop/src/presentation/widgets/shop_coin_packs_header.dart:7 | 2 | feature:shop | بله |  |
| FLT-0609 | ShopCatalogHeaderFrame | lib/features/shop/src/presentation/widgets/shop_coin_packs_header.dart:30 | 2 | feature:shop | بله |  |
| FLT-0610 | ShopDeliveryRecipient | lib/features/shop/src/presentation/widgets/shop_delivery_recipient.dart:9 | 2 | feature:shop | بله |  |
| FLT-0611 | ShopDiscountField | lib/features/shop/src/presentation/widgets/shop_discount_field.dart:8 | 1 | feature:shop | بله |  |
| FLT-0612 | ShopFilterChip | lib/features/shop/src/presentation/widgets/shop_filter_chip.dart:9 | 5 | feature:shop | بله | 19862:42707 |
| FLT-0613 | ShopHistoryFilterSheet | lib/features/shop/src/presentation/widgets/shop_history_filter.dart:96 | 2 | feature:shop | بله |  |
| FLT-0615 | ShopHistoryFilters | lib/features/shop/src/presentation/widgets/shop_history_filters.dart:11 | 1 | feature:shop | بله |  |
| FLT-0620 | ShopIdentityAttachment | lib/features/shop/src/presentation/widgets/shop_identity_attachment.dart:5 | 1 | feature:shop | بله |  |
| FLT-0617 | ShopFrame | lib/features/shop/src/presentation/widgets/shop_identity.dart:9 | 28 | feature:shop | بله |  |
| FLT-0618 | ShopHairline | lib/features/shop/src/presentation/widgets/shop_identity.dart:78 | 1 | feature:shop | بله | 20246:140050 |
| FLT-0619 | ShopSizeTransition | lib/features/shop/src/presentation/widgets/shop_identity.dart:103 | 7 | feature:shop | بله |  |
| FLT-0621 | ShopInternetHeader | lib/features/shop/src/presentation/widgets/shop_internet_header.dart:8 | 1 | feature:shop | خیر |  |
| FLT-0622 | ShopInventoryTabs | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:9 | 1 | feature:shop | بله | 19875:200 |
| FLT-0623 | ShopInventoryItems | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:55 | 1 | feature:shop | بله |  |
| FLT-0624 | ShopGradientButton | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | feature:shop | خیر |  |
| FLT-0625 | ShopSurfaceButton | lib/features/shop/src/presentation/widgets/shop_marks.dart:142 | 0 |  | خیر |  |
| FLT-0626 | ShopTicketDivider | lib/features/shop/src/presentation/widgets/shop_marks.dart:181 | 0 |  | خیر |  |
| FLT-0628 | ShopSelectionMark | lib/features/shop/src/presentation/widgets/shop_marks.dart:238 | 1 | feature:shop | خیر | 19875:20 |
| FLT-0629 | ShopMethodBadge | lib/features/shop/src/presentation/widgets/shop_marks.dart:288 | 1 | feature:shop | خیر |  |
| FLT-0630 | ShopMciCategories | lib/features/shop/src/presentation/widgets/shop_mci_categories.dart:6 | 1 | feature:shop | بله |  |
| FLT-0631 | ShopMciHeader | lib/features/shop/src/presentation/widgets/shop_mci_header.dart:7 | 1 | feature:shop | خیر |  |
| FLT-0632 | ShopOwnedCode | lib/features/shop/src/presentation/widgets/shop_owned_code.dart:8 | 1 | feature:shop | خیر |  |
| FLT-0633 | ShopOwnedItemCard | lib/features/shop/src/presentation/widgets/shop_owned_item_card.dart:11 | 1 | feature:shop | خیر | 20366:802 |
| FLT-0635 | ShopPackCard | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:20 | 5 | feature:shop | بله | 20122:322 |
| FLT-0648 | ShopPackDivider | lib/features/shop/src/presentation/widgets/shop_pack_divider.dart:5 | 3 | feature:shop | خیر | 20246:140050 |
| FLT-0649 | ShopPaymentMethodRow | lib/features/shop/src/presentation/widgets/shop_payment_method_row.dart:10 | 4 | feature:shop | بله | 19862:43237 |
| FLT-0650 | ShopPaymentNote | lib/features/shop/src/presentation/widgets/shop_payment_note.dart:7 | 1 | feature:shop | بله |  |
| FLT-0651 | ShopPhysicalMedia | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:10 | 1 | feature:shop | بله |  |
| FLT-0653 | ShopPhysicalContent | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:144 | 1 | feature:shop | بله |  |
| FLT-0654 | ShopPhysicalActions | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:338 | 2 | feature:shop | بله |  |
| FLT-0656 | ShopPhysicalDetails | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:417 | 2 | feature:shop | بله |  |
| FLT-0657 | ShopPhysicalReceipt | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:482 | 2 | feature:shop | بله |  |
| FLT-0659 | ShopPhysicalMessageBubble | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:592 | 1 | feature:shop | بله | 21058:39267, 21058:39257 |
| FLT-0660 | ShopPhysicalNoticeGroup | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:674 | 5 | feature:shop | بله |  |
| FLT-0661 | ShopPhysicalNotice | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:701 | 1 | feature:shop | بله |  |
| FLT-0662 | ShopPhysicalPrizeCard | lib/features/shop/src/presentation/widgets/shop_physical_prize_card.dart:15 | 3 | feature:shop | بله | 20122:322 |
| FLT-0664 | ShopPlusBenefit | lib/features/shop/src/presentation/widgets/shop_plus_benefit.dart:7 | 0 |  | بله |  |
| FLT-0665 | ShopPlusHero | lib/features/shop/src/presentation/widgets/shop_plus_hero.dart:7 | 0 |  | بله |  |
| FLT-0666 | ShopPlusPlan | lib/features/shop/src/presentation/widgets/shop_plus_plan.dart:7 | 0 |  | بله |  |
| FLT-0667 | ShopPointsInventory | lib/features/shop/src/presentation/widgets/shop_points_inventory.dart:7 | 1 | feature:shop | بله | 20366:802 |
| FLT-0668 | ShopPriceLine | lib/features/shop/src/presentation/widgets/shop_price_line.dart:10 | 0 |  | خیر | 20078:366 |
| FLT-0669 | ShopPrizeDetailContent | lib/features/shop/src/presentation/widgets/shop_prize_detail_content.dart:17 | 1 | feature:shop | بله |  |
| FLT-0670 | ShopPrizeMediaSlider | lib/features/shop/src/presentation/widgets/shop_prize_detail_content.dart:392 | 2 | feature:shop | بله |  |
| FLT-0671 | ShopPromoBanner | lib/features/shop/src/presentation/widgets/shop_promo_banner.dart:10 | 1 | feature:shop | بله |  |
| FLT-0676 | ShopReceiptMachine | lib/features/shop/src/presentation/widgets/shop_receipt_machine.dart:30 | 4 | feature:shop | بله |  |
| FLT-0678 | ShopReceiptPaper | lib/features/shop/src/presentation/widgets/shop_receipt_paper.dart:11 | 1 | feature:shop | خیر | 20278:86 |
| FLT-0672 | ShopReceipt | lib/features/shop/src/presentation/widgets/shop_receipt.dart:27 | 1 | feature:shop | بله | 20207:2683, 20278:86 |
| FLT-0680 | ShopRedeemSheet | lib/features/shop/src/presentation/widgets/shop_redeem_sheet.dart:34 | 2 | feature:shop | بله |  |
| FLT-0681 | ShopRewardsPassCard | lib/features/shop/src/presentation/widgets/shop_rewards_pass_card.dart:17 | 1 | feature:shop | بله |  |
| FLT-0688 | ShopSheet | lib/features/shop/src/presentation/widgets/shop_sheet.dart:5 | 3 | feature:shop | بله |  |
| FLT-0689 | ShopTransactionCard | lib/features/shop/src/presentation/widgets/shop_transaction_card.dart:11 | 1 | feature:shop | بله | 18994:23130, 20552:900 |
| FLT-0703 | GamesTourMessage | lib/features/tour/src/presentation/widgets/games_tour_message.dart:7 | 1 | feature:tour | بله |  |
| FLT-0705 | GamesTourSpotlight | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:21 | 1 | feature:tour | بله | 20027:285 |

## Local (screen/other) (148)

| شناسه | کلاس | مسیر:خط | استفاده | مصرف‌کننده‌ها | Identity در فایل | Set Figma نگاشت‌شده |
|---|---|---|---|---|---|---|
| FLT-0026 | NotificationsScreen | lib/features/auth/src/presentation/account_journey_screens.dart:73 | 1 | app | بله |  |
| FLT-0027 | AllSetScreen | lib/features/auth/src/presentation/account_journey_screens.dart:144 | 1 | app | بله |  |
| FLT-0028 | WelcomeBackScreen | lib/features/auth/src/presentation/account_journey_screens.dart:288 | 1 | app | بله |  |
| FLT-0037 | AuthCreatePasswordScreen | lib/features/auth/src/presentation/auth_create_password_screen.dart:274 | 1 | app | بله |  |
| FLT-0038 | AuthEntryScreen | lib/features/auth/src/presentation/auth_entry_screen.dart:23 | 1 | app | بله |  |
| FLT-0040 | AuthOtpScreen | lib/features/auth/src/presentation/auth_otp_screen.dart:27 | 2 | app | بله |  |
| FLT-0041 | AuthPasswordScreen | lib/features/auth/src/presentation/auth_password_screen.dart:17 | 1 | app | بله |  |
| FLT-0042 | AvatarScreen | lib/features/auth/src/presentation/avatar_screen.dart:15 | 1 | app | بله |  |
| FLT-0057 | JourneyStep | lib/features/auth/src/presentation/journey_support.dart:96 | 2 | feature:auth | بله |  |
| FLT-0063 | UsernameScreen | lib/features/auth/src/presentation/username_screen.dart:20 | 1 | app | بله |  |
| FLT-0064 | UsernameIdeas | lib/features/auth/src/presentation/username_screen.dart:213 | 1 | feature:auth | بله |  |
| FLT-0066 | UsernameStatusBadge | lib/features/auth/src/presentation/username_screen.dart:340 | 3 | feature:auth | بله |  |
| FLT-0073 | GameAboutPageContent | lib/features/games/src/presentation/details/game_about_section.dart:12 | 1 | feature:games | بله |  |
| FLT-0077 | GameAboutSection | lib/features/games/src/presentation/details/game_about_section.dart:178 | 1 | feature:games | بله |  |
| FLT-0078 | GameDetailsScreen | lib/features/games/src/presentation/details/game_details_screen.dart:48 | 1 | app | بله |  |
| FLT-0083 | GameFollowUpScreen | lib/features/games/src/presentation/details/game_details_screen.dart:548 | 3 | app | بله |  |
| FLT-0088 | GameEventsSection | lib/features/games/src/presentation/details/game_events_section.dart:20 | 1 | feature:games | بله |  |
| FLT-0089 | GameMissionsSection | lib/features/games/src/presentation/details/game_events_section.dart:34 | 2 | feature:games | بله |  |
| FLT-0090 | GameRoutePlaceholder | lib/features/games/src/presentation/details/game_placeholders.dart:7 | 0 |  | بله |  |
| FLT-0091 | GamePlayProgressSection | lib/features/games/src/presentation/details/game_play_progress_section.dart:18 | 2 | feature:games | بله | 21058:44563 |
| FLT-0098 | GameReviewAction | lib/features/games/src/presentation/details/game_review_composer.dart:14 | 1 | feature:games | بله | 21058:44190 |
| FLT-0120 | FeaturedGameHero | lib/features/games/src/presentation/featured_game_hero.dart:17 | 0 |  | بله |  |
| FLT-0139 | GameLeaderboardScreen | lib/features/games/src/presentation/game_leaderboard_screen.dart:20 | 1 | app | بله |  |
| FLT-0140 | GameLeaderboardPreview | lib/features/games/src/presentation/game_leaderboard_screen.dart:30 | 1 | feature:games | بله |  |
| FLT-0145 | GameShelfSection | lib/features/games/src/presentation/game_shelf_section.dart:23 | 3 | feature:home | بله |  |
| FLT-0121 | GamesTabScreen | lib/features/games/src/presentation/games_catalog_screen.dart:38 | 1 | app | بله |  |
| FLT-0122 | GamesCatalogContent | lib/features/games/src/presentation/games_catalog_screen.dart:76 | 6 | feature:games | بله |  |
| FLT-0126 | GamesChartList | lib/features/games/src/presentation/games_catalog_screen.dart:685 | 2 | feature:games | بله | 21058:43911 |
| FLT-0127 | GamesBookmarksScreen | lib/features/games/src/presentation/games_destinations.dart:58 | 2 | app, feature:games | بله |  |
| FLT-0128 | GamesDownloadsScreen | lib/features/games/src/presentation/games_destinations.dart:220 | 1 | app | بله |  |
| FLT-0131 | GamesChartsScreen | lib/features/games/src/presentation/games_destinations.dart:745 | 1 | app | بله |  |
| FLT-0132 | GamesSearchScreen | lib/features/games/src/presentation/games_destinations.dart:810 | 1 | app | بله |  |
| FLT-0135 | GamesStudioScreen | lib/features/games/src/presentation/games_destinations.dart:1303 | 1 | app | بله |  |
| FLT-0136 | GamesReelScreen | lib/features/games/src/presentation/games_reel_screen.dart:23 | 1 | app | بله |  |
| FLT-0178 | Html5GameStage | lib/features/games/src/stage/html5_game_stage.dart:40 | 3 | app, feature:games | بله |  |
| FLT-0179 | StageHud | lib/features/games/src/stage/stage_hud.dart:14 | 1 | feature:games | خیر |  |
| FLT-0181 | HomeAppBarContent | lib/features/home/src/presentation/home_app_bar.dart:17 | 1 | feature:home | بله | 18422:12447 |
| FLT-0182 | HomeDiscoverSection | lib/features/home/src/presentation/home_discover_section.dart:13 | 1 | feature:home | بله |  |
| FLT-0183 | HomeEventBannerSection | lib/features/home/src/presentation/home_event_banner_section.dart:13 | 1 | feature:home | بله |  |
| FLT-0185 | HomeReelScreen | lib/features/home/src/presentation/home_reel_screen.dart:11 | 1 | app | بله |  |
| FLT-0184 | HomeReelsSection | lib/features/home/src/presentation/home_reels_section.dart:14 | 1 | feature:home | بله |  |
| FLT-0187 | HomeScreen | lib/features/home/src/presentation/home_screen.dart:15 | 1 | app | خیر |  |
| FLT-0189 | HomeStoriesSection | lib/features/home/src/presentation/home_stories_section.dart:14 | 1 | feature:home | بله |  |
| FLT-0190 | HomeStoryScreen | lib/features/home/src/presentation/home_story_screen.dart:11 | 1 | app | بله |  |
| FLT-0194 | HomeStreakSection | lib/features/home/src/presentation/home_streak_section.dart:15 | 1 | feature:home | بله |  |
| FLT-0219 | LegalReaderScreen | lib/features/legal/src/presentation/legal_reader_screen.dart:14 | 1 | app | بله |  |
| FLT-0224 | SourceLegalReader | lib/features/legal/src/presentation/source_legal_reader.dart:14 | 1 | feature:legal | بله |  |
| FLT-0236 | AppsScreen | lib/features/missions/src/presentation/apps_screen.dart:27 | 1 | app | بله |  |
| FLT-0237 | AppDetailScreen | lib/features/missions/src/presentation/apps_screen.dart:167 | 1 | app | بله |  |
| FLT-0239 | CampaignScreen | lib/features/missions/src/presentation/campaign_screen.dart:20 | 1 | app | بله |  |
| FLT-0240 | GamesScreen | lib/features/missions/src/presentation/games_screen.dart:24 | 1 | app | بله |  |
| FLT-0243 | MissionLoadFailure | lib/features/missions/src/presentation/mission_page.dart:39 | 10 | feature:missions | بله |  |
| FLT-0244 | MissionScreen | lib/features/missions/src/presentation/mission_screen.dart:38 | 2 | app | بله |  |
| FLT-0247 | PlatformScreen | lib/features/missions/src/presentation/platform_screen.dart:26 | 1 | app | بله |  |
| FLT-0248 | QaScreen | lib/features/missions/src/presentation/qa_screen.dart:21 | 1 | app | بله |  |
| FLT-0249 | QaDetailScreen | lib/features/missions/src/presentation/qa_screen.dart:168 | 1 | app | بله |  |
| FLT-0250 | QuestHomeSection | lib/features/missions/src/presentation/quest_home_section.dart:22 | 1 | feature:home | بله |  |
| FLT-0251 | QuestBoardEntry | lib/features/missions/src/presentation/quest_home_section.dart:106 | 2 | feature:games, feature:missions | بله |  |
| FLT-0253 | QuestScreen | lib/features/missions/src/presentation/quest_screen.dart:24 | 1 | app | بله |  |
| FLT-0255 | SurveysScreen | lib/features/missions/src/presentation/survey_screen.dart:28 | 1 | app | بله |  |
| FLT-0256 | SurveyIntroScreen | lib/features/missions/src/presentation/survey_screen.dart:168 | 1 | app | بله |  |
| FLT-0257 | SurveyAttemptScreen | lib/features/missions/src/presentation/survey_screen.dart:303 | 1 | app | بله |  |
| FLT-0310 | OnboardingClimb | lib/features/onboarding/src/presentation/onboarding_climb.dart:16 | 1 | feature:onboarding | خیر |  |
| FLT-0311 | OnboardingQuests | lib/features/onboarding/src/presentation/onboarding_quests.dart:16 | 1 | feature:onboarding | بله |  |
| FLT-0312 | QuestRing | lib/features/onboarding/src/presentation/onboarding_ring.dart:11 | 1 | feature:onboarding | خیر |  |
| FLT-0314 | Odometer | lib/features/onboarding/src/presentation/onboarding_ring.dart:193 | 3 | feature:onboarding | خیر |  |
| FLT-0317 | OnboardingScreen | lib/features/onboarding/src/presentation/onboarding_screen.dart:16 | 1 | app | بله |  |
| FLT-0321 | QuestSteps | lib/features/onboarding/src/presentation/onboarding_steps.dart:45 | 1 | feature:onboarding | خیر |  |
| FLT-0331 | OnboardingWall | lib/features/onboarding/src/presentation/onboarding_wall.dart:16 | 1 | feature:onboarding | خیر |  |
| FLT-0337 | AccountAchievementsBody | lib/features/player_profile/src/presentation/account_achievements_body.dart:12 | 1 | feature:player_profile | بله |  |
| FLT-0340 | AccountAddressMapScreen | lib/features/player_profile/src/presentation/account_address_map_screen.dart:25 | 1 | feature:player_profile | بله | 20606:271 |
| FLT-0342 | AccountAddressPreview | lib/features/player_profile/src/presentation/account_address_preview.dart:13 | 1 | feature:player_profile | خیر |  |
| FLT-0338 | AccountAddressesScreen | lib/features/player_profile/src/presentation/account_addresses_screen.dart:48 | 1 | feature:player_profile | بله |  |
| FLT-0344 | AccountAppearanceBody | lib/features/player_profile/src/presentation/account_appearance_body.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0345 | AccountCacheRetentionSheet | lib/features/player_profile/src/presentation/account_cache_retention_sheet.dart:37 | 2 | feature:player_profile | بله |  |
| FLT-0346 | AccountCacheSizeSheet | lib/features/player_profile/src/presentation/account_cache_size_sheet.dart:12 | 1 | feature:player_profile | بله |  |
| FLT-0347 | AccountDailyLimitSheet | lib/features/player_profile/src/presentation/account_daily_limit_sheet.dart:36 | 1 | feature:player_profile | بله |  |
| FLT-0348 | AccountDeletionSheet | lib/features/player_profile/src/presentation/account_deletion_flow.dart:61 | 1 | feature:player_profile | بله |  |
| FLT-0349 | AccountDeletionReasonPage | lib/features/player_profile/src/presentation/account_deletion_flow.dart:113 | 1 | feature:player_profile | بله |  |
| FLT-0350 | AccountDeletionConfirmPage | lib/features/player_profile/src/presentation/account_deletion_flow.dart:168 | 1 | feature:player_profile | بله |  |
| FLT-0351 | AccountDeletionCodePage | lib/features/player_profile/src/presentation/account_deletion_flow.dart:295 | 1 | feature:player_profile | بله |  |
| FLT-0352 | AccountDeletedScreen | lib/features/player_profile/src/presentation/account_deletion_flow.dart:511 | 1 | app | بله |  |
| FLT-0353 | AccountDeletionReasonScreen | lib/features/player_profile/src/presentation/account_deletion_reason_screen.dart:16 | 1 | feature:player_profile | بله |  |
| FLT-0355 | AccountDestinationScreen | lib/features/player_profile/src/presentation/account_destinations.dart:234 | 3 | app, feature:player_profile | بله |  |
| FLT-0357 | AccountToggleRow | lib/features/player_profile/src/presentation/account_destinations.dart:2134 | 7 | feature:player_profile | بله | 19866:26, 20686:198749 |
| FLT-0359 | AccountDevicesBody | lib/features/player_profile/src/presentation/account_devices_body.dart:12 | 1 | feature:player_profile | بله |  |
| FLT-0361 | AccountFollowups | lib/features/player_profile/src/presentation/account_followups.dart:140 | 2 | feature:player_profile | بله |  |
| FLT-0362 | AccountGameAudioSheet | lib/features/player_profile/src/presentation/account_game_audio.dart:20 | 1 | feature:player_profile | بله |  |
| FLT-0363 | AccountHelpSheet | lib/features/player_profile/src/presentation/account_help_sheet.dart:12 | 1 | feature:player_profile | بله |  |
| FLT-0364 | AccountInactivitySheet | lib/features/player_profile/src/presentation/account_inactivity_sheet.dart:14 | 1 | feature:player_profile | بله |  |
| FLT-0365 | AccountInviteV2Body | lib/features/player_profile/src/presentation/account_invite_v2_body.dart:19 | 2 | feature:player_profile | بله |  |
| FLT-0368 | AccountLanguageBody | lib/features/player_profile/src/presentation/account_language_body.dart:10 | 1 | feature:player_profile | بله |  |
| FLT-0369 | AccountLinkedScreen | lib/features/player_profile/src/presentation/account_linked_screen.dart:29 | 1 | feature:player_profile | بله |  |
| FLT-0371 | AccountMenuScreen | lib/features/player_profile/src/presentation/account_menu_screen.dart:20 | 2 | app, feature:player_profile | بله |  |
| FLT-0379 | AccountMenuV2Screen | lib/features/player_profile/src/presentation/account_menu_v2_screen.dart:33 | 1 | feature:player_profile | بله |  |
| FLT-0380 | AccountPasswordSheet | lib/features/player_profile/src/presentation/account_password_flow.dart:82 | 2 | app, feature:player_profile | بله |  |
| FLT-0381 | AccountPasswordPage | lib/features/player_profile/src/presentation/account_password_page.dart:27 | 2 | app | بله |  |
| FLT-0382 | AccountPrivacyBody | lib/features/player_profile/src/presentation/account_privacy_body.dart:33 | 1 | feature:player_profile | بله |  |
| FLT-0383 | AccountPrivacySheet | lib/features/player_profile/src/presentation/account_privacy_sheet.dart:18 | 1 | feature:player_profile | بله |  |
| FLT-0384 | AccountProfileBody | lib/features/player_profile/src/presentation/account_profile_body.dart:26 | 1 | feature:player_profile | بله |  |
| FLT-0385 | AccountProfilePlayStatsBody | lib/features/player_profile/src/presentation/account_profile_play_stats_body.dart:10 | 1 | feature:player_profile | خیر |  |
| FLT-0386 | AccountGamesBody | lib/features/player_profile/src/presentation/account_reference_pages.dart:206 | 1 | feature:player_profile | بله |  |
| FLT-0387 | AccountWalletBody | lib/features/player_profile/src/presentation/account_reference_pages.dart:361 | 1 | feature:player_profile | بله | 19866:54178, 20133:210 |
| FLT-0389 | AccountInviteBody | lib/features/player_profile/src/presentation/account_reference_pages.dart:759 | 1 | feature:player_profile | بله |  |
| FLT-0391 | AccountPlusBody | lib/features/player_profile/src/presentation/account_reference_pages.dart:1152 | 1 | feature:player_profile | بله |  |
| FLT-0392 | AccountResponsibleUsage | lib/features/player_profile/src/presentation/account_responsible_usage.dart:194 | 1 | feature:player_profile | بله |  |
| FLT-0393 | AccountResponsibleGameRows | lib/features/player_profile/src/presentation/account_responsible_usage.dart:354 | 1 | feature:player_profile | بله |  |
| FLT-0394 | AccountSettingsConfirmationSheet | lib/features/player_profile/src/presentation/account_settings_confirmation_sheet.dart:13 | 2 | feature:player_profile | خیر |  |
| FLT-0395 | AccountSettingsV2Body | lib/features/player_profile/src/presentation/account_settings_v2_body.dart:23 | 1 | feature:player_profile | بله |  |
| FLT-0396 | AccountSignoutSheet | lib/features/player_profile/src/presentation/account_signout_sheet.dart:15 | 1 | feature:player_profile | بله |  |
| FLT-0397 | AccountSoundBody | lib/features/player_profile/src/presentation/account_sound_body.dart:20 | 1 | feature:player_profile | بله |  |
| FLT-0398 | AccountStorageScreen | lib/features/player_profile/src/presentation/account_storage_screen.dart:55 | 1 | feature:player_profile | بله |  |
| FLT-0401 | AccountSwitcherSheet | lib/features/player_profile/src/presentation/account_switcher_sheet.dart:16 | 1 | feature:player_profile | بله |  |
| FLT-0402 | AccountTakeBreakEntry | lib/features/player_profile/src/presentation/account_take_break_sheet.dart:29 | 1 | feature:player_profile | بله |  |
| FLT-0403 | AccountTakeBreakSheet | lib/features/player_profile/src/presentation/account_take_break_sheet.dart:63 | 1 | feature:player_profile | بله |  |
| FLT-0405 | AccountTwoStepBody | lib/features/player_profile/src/presentation/account_two_step_body.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0406 | AccountTwoStepPasswordSheet | lib/features/player_profile/src/presentation/account_two_step_password_sheet.dart:9 | 1 | feature:player_profile | خیر |  |
| FLT-0407 | IdentityAssessmentScreen | lib/features/player_profile/src/presentation/identity_assessment_screen.dart:17 | 1 | feature:player_profile | خیر |  |
| FLT-0408 | IdentityBirthDateSheet | lib/features/player_profile/src/presentation/identity_birth_date_sheet.dart:11 | 1 | feature:player_profile | خیر |  |
| FLT-0409 | IdentityCaptureInstructionScreen | lib/features/player_profile/src/presentation/identity_capture_screens.dart:13 | 1 | feature:player_profile | خیر |  |
| FLT-0410 | IdentityFrontReviewScreen | lib/features/player_profile/src/presentation/identity_capture_screens.dart:84 | 1 | feature:player_profile | خیر |  |
| FLT-0411 | IdentityDocumentCameraScreen | lib/features/player_profile/src/presentation/identity_document_camera_screen.dart:7 | 1 | feature:player_profile | خیر |  |
| FLT-0412 | IdentityIntroScreen | lib/features/player_profile/src/presentation/identity_entry_screens.dart:27 | 1 | feature:player_profile | بله |  |
| FLT-0413 | IdentityDocumentScreen | lib/features/player_profile/src/presentation/identity_entry_screens.dart:81 | 1 | feature:player_profile | بله |  |
| FLT-0414 | IdentityFaceCameraScreen | lib/features/player_profile/src/presentation/identity_face_camera_screen.dart:9 | 1 | feature:player_profile | خیر |  |
| FLT-0415 | IdentityFlowForm | lib/features/player_profile/src/presentation/identity_flow_form.dart:15 | 1 | feature:player_profile | خیر |  |
| FLT-0416 | IdentityNameScreen | lib/features/player_profile/src/presentation/identity_form_screens.dart:9 | 1 | feature:player_profile | بله |  |
| FLT-0417 | IdentityDetailsScreen | lib/features/player_profile/src/presentation/identity_form_screens.dart:101 | 1 | feature:player_profile | بله |  |
| FLT-0418 | IdentityResultScreen | lib/features/player_profile/src/presentation/identity_result_screen.dart:14 | 1 | feature:player_profile | بله |  |
| FLT-0419 | IdentityVerificationFlow | lib/features/player_profile/src/presentation/identity_verification_flow.dart:31 | 1 | app | بله |  |
| FLT-0420 | PlayerHubScreen | lib/features/player_profile/src/presentation/player_hub_screen.dart:25 | 0 |  | بله |  |
| FLT-0577 | ShopBrowsePage | lib/features/shop/src/presentation/shop_browse_page.dart:15 | 8 | feature:shop | بله |  |
| FLT-0578 | ShopBuyCoinsScreen | lib/features/shop/src/presentation/shop_buy_coins_screen.dart:29 | 1 | app | بله |  |
| FLT-0579 | ShopCoinPacksScreen | lib/features/shop/src/presentation/shop_coin_packs_screen.dart:20 | 1 | app | بله |  |
| FLT-0580 | ShopDeliveryPage | lib/features/shop/src/presentation/shop_delivery_page.dart:14 | 1 | feature:shop | بله |  |
| FLT-0581 | ShopHistoryScreen | lib/features/shop/src/presentation/shop_history_screen.dart:25 | 1 | app | بله |  |
| FLT-0582 | ShopInternetPackagesScreen | lib/features/shop/src/presentation/shop_internet_packages_screen.dart:18 | 1 | app | بله |  |
| FLT-0583 | ShopMciPackagesScreen | lib/features/shop/src/presentation/shop_mci_packages_screen.dart:26 | 1 | app | بله |  |
| FLT-0584 | ShopPhysicalScreen | lib/features/shop/src/presentation/shop_physical_screen.dart:43 | 1 | app | بله |  |
| FLT-0585 | ShopPrizesScreen | lib/features/shop/src/presentation/shop_prizes_screen.dart:28 | 1 | app | بله |  |
| FLT-0586 | ShopPrizeDetailsScreen | lib/features/shop/src/presentation/shop_prizes_screen.dart:105 | 1 | app | بله |  |
| FLT-0587 | ShopScreen | lib/features/shop/src/presentation/shop_screen.dart:32 | 1 | app | بله |  |
| FLT-0594 | ShopVerifyFirstPage | lib/features/shop/src/presentation/shop_verify_first_page.dart:18 | 1 | feature:shop | بله |  |
| FLT-0692 | GamesTour | lib/features/tour/src/presentation/games_tour.dart:11 | 3 | app | خیر |  |
| FLT-0693 | GuidedPageTour | lib/features/tour/src/presentation/guided_page_tour.dart:31 | 2 | feature:tour | بله | 20027:285 |
| FLT-0695 | HomeTour | lib/features/tour/src/presentation/home_tour.dart:102 | 1 | app | بله |  |
| FLT-0700 | TourSpotlight | lib/features/tour/src/presentation/home_tour.dart:790 | 1 | feature:tour | بله | 20027:285, 20047:302 |
| FLT-0702 | MissionHubTour | lib/features/tour/src/presentation/mission_tour.dart:11 | 1 | app | خیر |  |

## app (14)

| شناسه | کلاس | مسیر:خط | استفاده | مصرف‌کننده‌ها | Identity در فایل | Set Figma نگاشت‌شده |
|---|---|---|---|---|---|---|
| FLT-0001 | P2EApp | lib/app/app.dart:84 | 2 | app | خیر |  |
| FLT-0005 | PartnerWebAppPage | lib/app/platform/partner_web_app_page.dart:10 | 2 | app | بله |  |
| FLT-0006 | AppSystemChrome | lib/app/platform/system_chrome.dart:7 | 1 | app | خیر |  |
| FLT-0012 | GameMissionsDestination | lib/app/router/game_missions_destination.dart:7 | 1 | app | خیر |  |
| FLT-0009 | GamesTourDestination | lib/app/router/games_tour_destination.dart:7 | 5 | app | خیر |  |
| FLT-0013 | MissionTourDestination | lib/app/router/mission_tour_destination.dart:8 | 1 | app | خیر |  |
| FLT-0016 | AppShell | lib/app/shell/app_shell.dart:18 | 1 | app | بله |  |
| FLT-0017 | TabPlaceholder | lib/app/shell/shell_placeholders.dart:8 | 1 | app | بله |  |
| FLT-0018 | DetailPlaceholder | lib/app/shell/shell_placeholders.dart:31 | 0 |  | بله |  |
| FLT-0019 | ShopMissionBranchMotion | lib/app/shell/shop_mission_branch_motion.dart:5 | 1 | app | خیر |  |
| FLT-0020 | AnimatedLogo | lib/app/startup/animated_logo.dart:37 | 1 | app | خیر |  |
| FLT-0023 | RemoteSessionRestore | lib/app/startup/remote_session_probe.dart:15 | 1 | app | خیر |  |
| FLT-0024 | StartupSessionRecoverySurface | lib/app/startup/session_recovery_surface.dart:9 | 1 | app | بله |  |
| FLT-0025 | SplashOverlay | lib/app/startup/splash_overlay.dart:13 | 1 | app | خیر |  |

ویجت‌های خصوصی (264) و Viewer فقط در `data/flutter-component-inventory.csv` آمده‌اند.

</div>
