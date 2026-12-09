# 11 — شناسه‌ها و قابلیت ردیابی

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه

- سازوکار شناسه از متن هر کلاس استخراج شد (`identityMechanism`): ElementIdentity، UiIdentityScope، پارامتر elementId، آرگومان elementId، componentId، designRef.
- **75 کلاس عمومی نگاشت‌شده هیچ سازوکار شناسه‌ای ندارند** (RF-022). بسیاری از ویجت‌ها elementId را به‌صورت پارامتر به فرزند DS می‌دهند؛ آن‌ها «دارای سازوکار» شمرده شدند.
- هیچ رجیستری componentId ↔ Figma Set وجود ندارد (F-036 تأیید شد). designRefهای موجود عمدتاً به فایل‌های غیر اصلی اشاره می‌کنند.

| سازوکار | IMP |
|---|---|
| none-in-class | 129 |
| elementId-param+elementId-arg+componentId | 31 |
| ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 26 |
| elementId-arg | 18 |
| elementId-arg+componentId | 17 |
| elementId-param | 16 |
| elementId-param+elementId-arg | 10 |
| ElementIdentity+UiIdentityScope+elementId-arg+componentId | 4 |
| UiIdentityScope+elementId-param+elementId-arg+componentId | 2 |

### فایل Figma در designRefها

| فایل | IMP |
|---|---|
| node-only/other | 55 |
| 7PGTHT5CQzbTsWZQnPIQce | 16 |
| fIJ70UuEUkL93YMFsNeket | 7 |

## کلاس‌های عمومی بدون سازوکار شناسه

| IMP | نام | سطح | FIG | مصرف |
|---|---|---|---|---|
| IMP-002 | ShopGradientButton | Local (shop) | FIG-001 FIG-002 FIG-004 FIG-005 | 5 |
| IMP-005 | MissionCardBadge | Local (missions) | FIG-010 | 3 |
| IMP-006 | ShopMethodBadge | Local (shop) | FIG-010 | 1 |
| IMP-008 | MissionSourceTag | Local (missions) | FIG-010 | 2 |
| IMP-009 | UsernameStatusBadge | Screen-local (auth) | FIG-012 | 3 |
| IMP-011 | AppFieldSurface | L1 (DS package) | FIG-013 | 2 |
| IMP-012 | IdentityFormField | Local (player_profile) | FIG-014 | 4 |
| IMP-013 | AddressInputField | Local (player_profile) | FIG-014 | 1 |
| IMP-019 | AppOtpCell | L1 (DS package) | FIG-016 | 3 |
| IMP-022 | AppRadioGroup | L1 (DS package) | FIG-017 | 4 |
| IMP-023 | AppRadioPresentation | L1 (DS package) | FIG-017 FIG-026 | 3 |
| IMP-026 | GameMediaViewer | Local (games) | FIG-019 | 1 |
| IMP-027 | ShopPhysicalMedia | Local (shop) | FIG-019 | 1 |
| IMP-028 | ShopPrizeMediaSlider | Local (shop) | FIG-019 | 2 |
| IMP-029 | ConfirmationToast | L2 (shared/widgets) | FIG-020 | 13 |
| IMP-031 | SettingsPasswordToast | Local (player_profile) | FIG-020 | 2 |
| IMP-032 | ShopPhysicalNotice | Local (shop) | FIG-021 | 1 |
| IMP-034 | MissionGamesTabs | Local (missions) | FIG-022 | 1 |
| IMP-044 | SettingsChoiceMark | L2 (shared/widgets) | FIG-026 | 9 |
| IMP-045 | ShopSelectionMark | Local (shop) | FIG-026 FIG-104 | 1 |
| IMP-049 | LinkedServiceChoice | Local (player_profile) | FIG-028 FIG-126 | 1 |
| IMP-052 | LeaderboardPointsTag | L2 (shared/widgets) | FIG-029 | 2 |
| IMP-053 | MissionRewardRow | Local (missions) | FIG-029 | 4 |
| IMP-055 | ShopPriceLine | Local (shop) | FIG-029 | 0 |
| IMP-058 | HtmlCoinMark | L2 (shared/widgets) | FIG-030 | 1 |
| IMP-059 | ShopMoneyIcon | Local (shop) | FIG-030 | 17 |
| IMP-060 | AppIcon | L1 (DS package) | FIG-030 | 0 |
| IMP-062 | MissionProgressLine | Local (missions) | FIG-031 | 3 |
| IMP-064 | PlayerHubProgress | Local (player_profile) | FIG-031 | 2 |
| IMP-071 | GamesSearchIcon | Local (games) | FIG-032 | 3 |
| IMP-072 | GamesItemAction | Local (games) | FIG-032 | 10 |
| IMP-073 | TourSpotlight | Screen-local (tour) | FIG-034 | 1 |
| IMP-084 | AccountSubpageBar | Local (player_profile) | FIG-035 | 2 |
| IMP-089 | AppNavigationBarHost | L1 (DS package) | FIG-036 | 2 |
| IMP-094 | MissionHeading | Local (missions) | FIG-038 FIG-039 | 10 |
| IMP-095 | JourneyHeader | Local (auth) | FIG-038 | 4 |
| IMP-101 | IdentityFlowForm | Screen-local (player_profile) | FIG-040 | 1 |
| IMP-105 | AccountToggleRow | Screen-local (player_profile) | FIG-042 | 6 |
| IMP-108 | ShopHairline | Local (shop) | FIG-052 | 1 |
| IMP-109 | ShopPackDivider | Local (shop) | FIG-052 | 3 |
| IMP-110 | ShopTicketDivider | Local (shop) | FIG-052 | 0 |
| IMP-130 | AccountAddressMapScreen | Screen-local (player_profile) | FIG-053 | 1 |
| IMP-133 | AddressMapPin | Local (player_profile) | FIG-049 | 1 |
| IMP-134 | AddressMapControls | Local (player_profile) | FIG-050 | 1 |
| IMP-138 | HomeReelTile | Local (home) | FIG-055 | 1 |
| IMP-141 | HomeEventSlideView | Local (home) | FIG-056 | 1 |
| IMP-148 | MissionQuestSteps | Local (missions) | FIG-058 | 2 |
| IMP-155 | MissionPanel | Local (missions) | FIG-060 | 2 |
| IMP-156 | MissionStoryCard | Local (missions) | FIG-060 | 0 |
| IMP-157 | MissionSurfaceCard | Local (missions) | FIG-060 FIG-061 | 7 |
| IMP-158 | MissionPanelCard | Local (missions) | FIG-061 | 3 |
| IMP-159 | GamesItemImage | Local (games) | FIG-062 | 14 |
| IMP-160 | Countdown | Local (missions) | FIG-063 | 2 |
| IMP-172 | StudioPerkLockIcon | Local (games) | FIG-073 | 1 |
| IMP-178 | StudioListedGame | Local (games) | FIG-076 FIG-080 | 1 |
| IMP-181 | MissionGameRow | Local (missions) | FIG-077 | 1 |
| IMP-184 | PlayerHubInstalledGame | Local (player_profile) | FIG-078 FIG-125 | 1 |
| IMP-187 | ChartRankMark | Local (games) | FIG-081 | 1 |
| IMP-188 | GamesChartList | Screen-local (games) | FIG-081 | 2 |
| IMP-199 | SponsoredQuestReward | Local (missions) | FIG-090 | 1 |
| IMP-201 | CampaignScreen | Screen-local (missions) | FIG-092 | 1 |
| IMP-203 | PlayerAvatar | L2 (shared/widgets) | FIG-098 | 19 |
| IMP-204 | LeaderboardRankRow | L2 (shared/widgets) | FIG-101 | 3 |
| IMP-211 | ShopOwnedItemCard | Local (shop) | FIG-103 | 1 |
| IMP-212 | ShopInventoryItems | Local (shop) | FIG-103 | 1 |
| IMP-218 | ShopReceiptPaper | Local (shop) | FIG-106 | 1 |
| IMP-219 | ShopPhysicalReceipt | Local (shop) | FIG-106 | 2 |
| IMP-220 | MissionReceipt | Local (missions) | FIG-106 | 4 |
| IMP-222 | ShopPhysicalMessageBubble | Local (shop) | FIG-120 FIG-121 | 1 |
| IMP-227 | StudioStat | Local (games) | FIG-123 | 7 |
| IMP-229 | PlayerHubStatArtwork | Local (player_profile) | FIG-123 | 1 |
| IMP-231 | PlayerHubAchievement | Local (player_profile) | FIG-124 | 1 |
| IMP-245 | PlatformGlyph | Local (games) | FIG-155 | 1 |
| IMP-251 | PasswordAccountCard | Local (auth) | FIG-157 | 1 |
| IMP-252 | ContinueAsCard | Local (auth) | FIG-157 | 1 |

## جدول کامل

| IMP | نام | سطح | سازوکار | componentId | elementId نمونه | designRef |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'button.base' | elementId |  |
| IMP-002 | ShopGradientButton | Local | none-in-class |  |  |  |
| IMP-003 | AppBadge | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'badge.base' | elementId |  |
| IMP-004 | AppStatusChip | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'badge.status-chip' | elementId | 1:2263 ; 1:2296 ; 1:2273 ; 1:2308 ; 1:2951 ; 1:2741 |
| IMP-005 | MissionCardBadge | Local | none-in-class |  |  |  |
| IMP-006 | ShopMethodBadge | Local | none-in-class |  |  |  |
| IMP-007 | AccountMenuBadge | Local | elementId-param+elementId-arg+componentId |  |  | 23168:224148 |
| IMP-008 | MissionSourceTag | Local | none-in-class |  |  |  |
| IMP-009 | UsernameStatusBadge | Screen-local | none-in-class |  |  |  |
| IMP-010 | AppTextField | L1 | elementId-param+elementId-arg |  | elementId |  |
| IMP-011 | AppFieldSurface | L1 | none-in-class |  |  |  |
| IMP-012 | IdentityFormField | Local | none-in-class |  |  |  |
| IMP-013 | AddressInputField | Local | none-in-class |  |  |  |
| IMP-014 | ProfileDisplayNameField | Local | elementId-arg+componentId |  |  | 23168:224778 |
| IMP-015 | ShopDiscountField | Local | elementId-param+elementId-arg+componentId | 'shop.discount-field' | elementId ; '$elementId.input' | 106:48411 |
| IMP-016 | AppPasswordField | L1 | elementId-param+elementId-arg |  | elementId |  |
| IMP-017 | SettingsPasswordField | Local | elementId-param |  |  |  |
| IMP-018 | AppOtpField | L1 | elementId-param |  |  |  |
| IMP-019 | AppOtpCell | L1 | none-in-class |  |  |  |
| IMP-020 | SettingsPasswordOtp | Local | elementId-param |  |  |  |
| IMP-021 | AppRadio | L1 | elementId-param |  |  |  |
| IMP-022 | AppRadioGroup | L1 | none-in-class |  |  |  |
| IMP-023 | AppRadioPresentation | L1 | none-in-class |  |  |  |
| IMP-025 | GameMediaTile | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.media-tile' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18526:12049 ; 18526:12053 ; 18526:13773 |
| IMP-026 | GameMediaViewer | Local | none-in-class |  |  |  |
| IMP-027 | ShopPhysicalMedia | Local | none-in-class |  |  |  |
| IMP-028 | ShopPrizeMediaSlider | Local | none-in-class |  |  |  |
| IMP-029 | ConfirmationToast | L2 | none-in-class |  |  |  |
| IMP-030 | AppToast | Local | elementId-param |  |  |  |
| IMP-031 | SettingsPasswordToast | Local | none-in-class |  |  |  |
| IMP-032 | ShopPhysicalNotice | Local | none-in-class |  |  |  |
| IMP-033 | AppSegmentedTabs | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'tabs.segmented' | elementId | FILEKEY:7BurKbCwclcabEGJ7cLcKz ; 1:1644 |
| IMP-034 | MissionGamesTabs | Local | none-in-class |  |  |  |
| IMP-035 | ShopInventoryTabs | Local | elementId-arg |  | 'shop.physical.active' ; 'shop.physical.used' |  |
| IMP-036 | SourceLegalTabs | Local | elementId-arg+componentId |  |  | 23168:226606 |
| IMP-040 | AppFilterChip | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'chip.filter-chip' | elementId | 23115:70291 ; 23115:71639 ; 23115:71640 ; 19191:22241 ; 1:4364 ; 1:4366 |
| IMP-041 | ShopFilterChip | Local | elementId-param+elementId-arg+componentId | 'shop.filter-chip' | elementId | 19180:20000 ; 106:25898 |
| IMP-044 | SettingsChoiceMark | L2 | none-in-class |  |  |  |
| IMP-045 | ShopSelectionMark | Local | none-in-class |  |  |  |
| IMP-046 | AppSwitch | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'control.switch' | elementId | FILEKEY:fIJ70UuEUkL93YMFsNeket ; 23115:71541 |
| IMP-047 | SettingsRecoveryOption | Local | elementId-param+elementId-arg+componentId |  |  | 23168:229653 ; 23168:229654 |
| IMP-048 | AccountLimitOption | Local | elementId-param+elementId-arg |  | elementId |  |
| IMP-049 | LinkedServiceChoice | Local | none-in-class |  |  |  |
| IMP-050 | RewardPill | L2 | ElementIdentity+UiIdentityScope+elementId-arg+componentId | 'reward.pill' | 'auth.entry.reward' | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18618:11749 |
| IMP-051 | RewardBadge | L2 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'reward.badge' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18451:10177 ; 18457:13272 |
| IMP-052 | LeaderboardPointsTag | L2 | none-in-class |  |  |  |
| IMP-053 | MissionRewardRow | Local | none-in-class |  |  |  |
| IMP-055 | ShopPriceLine | Local | none-in-class |  |  |  |
| IMP-058 | HtmlCoinMark | L2 | none-in-class |  |  |  |
| IMP-059 | ShopMoneyIcon | Local | none-in-class |  |  |  |
| IMP-060 | AppIcon | L1 | none-in-class |  |  |  |
| IMP-061 | AppProgressBar | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'progress.bar' | elementId | FILEKEY:fIJ70UuEUkL93YMFsNeket ; FILEKEY:7BurKbCwclcabEGJ7cLcKz ; 19347:23898 ;  |
| IMP-062 | MissionProgressLine | Local | none-in-class |  |  |  |
| IMP-063 | ProfileProgressTrack | Local | elementId-param |  |  |  |
| IMP-064 | PlayerHubProgress | Local | none-in-class |  |  |  |
| IMP-067 | AddressMapIconAction | Local | elementId-arg+componentId |  |  | 23168:227334 ; 23168:227344 ; 23168:227343 |
| IMP-068 | AccountMenuClose | Local | elementId-param+elementId-arg+componentId |  |  | 23168:224116 |
| IMP-071 | GamesSearchIcon | Local | none-in-class |  |  |  |
| IMP-072 | GamesItemAction | Local | none-in-class |  |  |  |
| IMP-073 | TourSpotlight | Screen-local | none-in-class |  |  |  |
| IMP-074 | GamesTourSpotlight | Local | ElementIdentity+UiIdentityScope+elementId-arg+componentId | 'tour.focus-ring' | '$elementPrefix.focus' | FILEKEY:fIJ70UuEUkL93YMFsNeket ; 23115:78162 ; 23115:85076 |
| IMP-078 | GamesTourMessage | Local | ElementIdentity+UiIdentityScope+elementId-arg+componentId | 'tour.message' | '$elementPrefix.message' ; '$elementPrefix.skip' | FILEKEY:fIJ70UuEUkL93YMFsNeket ; 23115:80785 ; 23115:85077 |
| IMP-079 | AppBarContent | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'app-bar.container' | elementId | FILEKEY:fIJ70UuEUkL93YMFsNeket ; 23115:58752 ; 19191:20303 |
| IMP-080 | HomeAppBarContent | Screen-local | elementId-arg |  | 'home.app-bar' |  |
| IMP-082 | ProfileBackBar | L2 | elementId-param+elementId-arg+componentId |  |  | 23168:224890 |
| IMP-083 | GamesBackBar | Local | elementId-param+elementId-arg |  | elementId |  |
| IMP-084 | AccountSubpageBar | Local | none-in-class |  |  |  |
| IMP-088 | AppNavigationBar | L1 | elementId-param |  |  |  |
| IMP-089 | AppNavigationBarHost | L1 | none-in-class |  |  |  |
| IMP-090 | AppNavigationItem | L1 | elementId-param+elementId-arg |  | elementId |  |
| IMP-091 | NavigationItemPresentation | L1 | elementId-param |  |  |  |
| IMP-092 | ProfilePageHeading | L2 | elementId-param+elementId-arg+componentId |  |  | 23168:176380 ; 23168:229199 ; 23168:228016 ; 23168:229231 ; 23168:229252 ; 23168 |
| IMP-093 | GamesPageIntro | Local | elementId-param+elementId-arg+componentId |  |  | 19391:24241 ; 19347:23617 ; 23115:71518 |
| IMP-094 | MissionHeading | Local | none-in-class |  |  |  |
| IMP-095 | JourneyHeader | Local | none-in-class |  |  |  |
| IMP-096 | AuthIntro | L2 | ElementIdentity+UiIdentityScope+elementId-arg+componentId | 'text.auth-intro' | 'auth.entry.$slot' | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18613:11489 ; 18613:11491 |
| IMP-097 | IdentityIntroTitle | Local | elementId-arg+componentId |  |  |  |
| IMP-098 | AppSectionHeader | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'collection.section-header' | elementId | 19218:25168 ; 106:25201 ; 18526:12060 ; 18533:4266 ; FILEKEY:fIJ70UuEUkL93YMFsNe |
| IMP-099 | CollectionSection | L2 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'collection.section' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18533:4266 |
| IMP-100 | AddressSteps | Local | elementId-arg+componentId |  |  | 23168:227361 ; 23168:227393 |
| IMP-101 | IdentityFlowForm | Screen-local | none-in-class |  |  |  |
| IMP-102 | SettingsRow | Local | elementId-param+elementId-arg+componentId |  | '$elementId.switch' |  |
| IMP-103 | ProfileSummaryRow | Local | elementId-param+elementId-arg+componentId |  |  | 23168:224457 ; 23168:224458 ; 23168:224469 ; 23168:224470 ; 23168:224471 ; 23168 |
| IMP-105 | AccountToggleRow | Screen-local | none-in-class |  |  |  |
| IMP-106 | ProfilePreferenceRow | Local | elementId-param+elementId-arg+componentId |  | '$elementId.switch' | 23168:224807 ; 23168:224808 |
| IMP-107 | AccountLanguageBody | Screen-local | elementId-arg |  | 'account.language.group' ; 'account.language.$code' | 23168:229462 ; 23168:229463 ; 23168:229465 ; 23168:229467 |
| IMP-108 | ShopHairline | Local | none-in-class |  |  |  |
| IMP-109 | ShopPackDivider | Local | none-in-class |  |  |  |
| IMP-110 | ShopTicketDivider | Local | none-in-class |  |  |  |
| IMP-113 | LabeledDivider | Local | elementId-param |  |  | 18613:11493 |
| IMP-118 | SettingsVolumeRow | Local | elementId-param |  |  |  |
| IMP-120 | AppKeyValueRow | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'collection.key-value-row' | elementId | FILEKEY:7BurKbCwclcabEGJ7cLcKz ; 1:2001 ; 1:1981 |
| IMP-124 | AppStickyActionBar | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'navigation.sticky-action-bar' | elementId | FILEKEY:7BurKbCwclcabEGJ7cLcKz ; 1:3740 |
| IMP-125 | IdentityActionFooter | Local | elementId-arg |  | 'account.identity.${stage.id}.primary' ; 'account.identity.${stage.id}.secondary' |  |
| IMP-126 | SettingsActions | Local | elementId-arg+componentId |  | 'account.settings.delete' ; 'account.settings.signout' | 23168:227722 |
| IMP-128 | SettingsThemePicker | Local | elementId-arg+componentId |  |  | 23168:229434 |
| IMP-130 | AccountAddressMapScreen | Screen-local | none-in-class |  |  |  |
| IMP-132 | AddressMapPreview | Local | elementId-arg+componentId |  | 'account.address.preview.retry' ; 'account.address.details.attribution' | 23168:227366 ; 23168:227369 |
| IMP-133 | AddressMapPin | Local | none-in-class |  |  |  |
| IMP-134 | AddressMapControls | Local | none-in-class |  |  |  |
| IMP-135 | AddressMapFooter | Local | elementId-arg+componentId |  | 'account.address-map.confirm' ; 'account.address-map.manual' | 23168:227345 |
| IMP-136 | HomeStoryTile | Local | elementId-param |  |  |  |
| IMP-138 | HomeReelTile | Local | none-in-class |  |  |  |
| IMP-139 | ReelTile | Local | elementId-param+elementId-arg+componentId |  |  | 19346:23884 |
| IMP-140 | HomeEventBanner | Local | elementId-param |  |  |  |
| IMP-141 | HomeEventSlideView | Local | none-in-class |  |  |  |
| IMP-142 | HomeStreakCard | Local | elementId-arg |  | 'home.streak.details' ; 'home.streak.claim' |  |
| IMP-146 | QuestProgress | Local | elementId-param |  |  |  |
| IMP-148 | MissionQuestSteps | Local | none-in-class |  |  |  |
| IMP-152 | QuestCard | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'quest.card' | elementId ; '$elementId.info' | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18457:13272 ; 18457:15685 |
| IMP-153 | MissionTaskCard | Local | elementId-param+elementId-arg |  | '$elementId.action' |  |
| IMP-154 | MissionReadyQuestCard | Local | elementId-param+elementId-arg |  | elementId ; '$elementId.action' |  |
| IMP-155 | MissionPanel | Local | none-in-class |  |  |  |
| IMP-156 | MissionStoryCard | Local | none-in-class |  |  |  |
| IMP-157 | MissionSurfaceCard | Local | none-in-class |  |  |  |
| IMP-158 | MissionPanelCard | Local | none-in-class |  |  |  |
| IMP-159 | GamesItemImage | Local | none-in-class |  |  |  |
| IMP-160 | Countdown | Local | none-in-class |  |  |  |
| IMP-164 | GameCompactCard | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.compact-card' | '$elementId.reward' ; elementId | 18451:10177 ; 18457:14097 ; 18530:2907 ; 18530:2929 ; FILEKEY:7PGTHT5CQzbTsWZQnP |
| IMP-166 | GameExpandCard | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.expand-card' | elementId ; '$elementId.reward' | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18457:12229 ; 18457:14487 ; 18457:14486 |
| IMP-167 | StudioCard | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.studio-card' | elementId ; '$elementId.action' | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18530:1911 ; 18526:12504 ; 19249:24727 ; 19295: |
| IMP-169 | StudioEventCard | Local | UiIdentityScope+elementId-param+elementId-arg+componentId |  | '$elementId.reward' ; '$elementId.action' | 19397:24327 |
| IMP-170 | ComingSoonCard | Local | UiIdentityScope+elementId-param+elementId-arg+componentId |  | '$elementId.reward' ; '$elementId.action' | 19397:24451 |
| IMP-171 | FollowerPerk | Local | elementId-param+elementId-arg+componentId |  | '$elementId.follow' | 19397:24399 ; 19400:24478 |
| IMP-172 | StudioPerkLockIcon | Local | none-in-class |  |  |  |
| IMP-173 | HomeHeroBanner | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.hero-banner' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18533:4246 |
| IMP-174 | FeaturedGameHero | Screen-local | elementId-arg |  | 'home.hero.error' ; 'home.hero.banner' |  |
| IMP-175 | GamePlayProgressSection | Screen-local | elementId-arg |  | 'game.progress.heading' ; 'game.progress.error' | 23115:72757 ; 23115:72767 |
| IMP-178 | StudioListedGame | Local | none-in-class |  |  |  |
| IMP-179 | GameActionRow | Local | elementId-param+elementId-arg+componentId |  | '$elementId.ad' ; '$elementId.action' | 19295:23479 ; 19391:24253 ; 19469:26459 ; 19218:25085 ; 19295:23452 |
| IMP-180 | GameInfoRow | L2 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.info-row' | '$elementId.action' ; elementId | 18533:4252 ; 18457:12229 ; 18457:13272 ; FILEKEY:7PGTHT5CQzbTsWZQnPIQce |
| IMP-181 | MissionGameRow | Local | none-in-class |  |  |  |
| IMP-182 | DownloadGameRow | Local | elementId-param+elementId-arg+componentId |  | '$elementId.progress' ; '$elementId.action' | 23115:51199 ; 23115:51224 ; 23115:51235 |
| IMP-183 | ProfileGameRow | Local | elementId-param+elementId-arg+componentId |  |  | 23168:224973 |
| IMP-184 | PlayerHubInstalledGame | Local | none-in-class |  |  |  |
| IMP-186 | StudioNewsRow | Local | elementId-param+elementId-arg+componentId |  |  | 19397:24416 |
| IMP-187 | ChartRankMark | Local | none-in-class |  |  |  |
| IMP-188 | GamesChartList | Screen-local | none-in-class |  |  |  |
| IMP-189 | ReviewTile | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.review' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18526:11913 ; 18526:11914 |
| IMP-190 | RatingSummary | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.rating-summary' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18526:12106 ; 18526:12105 |
| IMP-192 | AiSummaryCard | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.ai-summary' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18526:12149 |
| IMP-193 | GameReviewAction | Screen-local | elementId-arg |  | 'game.reviews.composer' ; 'game.reviews.write' |  |
| IMP-195 | HomeDiscoverSection | Screen-local | elementId-arg |  | 'home.discover.header' ; 'home.discover.ad' |  |
| IMP-196 | SponsoredGameCard | Local | elementId-param+elementId-arg+componentId |  | '$elementId.ad' | 19288:24260 |
| IMP-197 | HomeSponsoredCard | Local | elementId-param+elementId-arg |  | '$elementId.badge' |  |
| IMP-198 | MissionSponsoredQuest | Local | elementId-param+elementId-arg |  | '$elementId.header' ; '$elementId.ad' |  |
| IMP-199 | SponsoredQuestReward | Local | none-in-class |  |  |  |
| IMP-200 | MissionCampaignBanner | Local | elementId-param |  |  |  |
| IMP-201 | CampaignScreen | Screen-local | none-in-class |  |  |  |
| IMP-202 | EventOfferCard | L2 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'game.event-offer-card' | elementId ; '$elementId.reward' | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18526:11871 ; 18526:11872 |
| IMP-203 | PlayerAvatar | L2 | none-in-class |  |  |  |
| IMP-204 | LeaderboardRankRow | L2 | none-in-class |  |  |  |
| IMP-208 | ShopPackCard | Local | elementId-param+elementId-arg+componentId | 'shop.pack-card' | elementId | 19200:25547 ; 106:25208 ; 106:25222 |
| IMP-209 | ShopPhysicalPrizeCard | Local | elementId-param+elementId-arg+componentId | pointsOnly ? 'shop.voucher-card' : 'shop.physical-prize' | elementId ; '$elementId.progress' | 106:25290 ; 106:25246 |
| IMP-210 | ShopCategoryCard | Local | elementId-param+elementId-arg+componentId | 'shop.category-card' | elementId | 106:29813 ; 106:29822 ; 106:29835 ; 106:29847 |
| IMP-211 | ShopOwnedItemCard | Local | none-in-class |  |  |  |
| IMP-212 | ShopInventoryItems | Local | none-in-class |  |  |  |
| IMP-213 | ShopPointsInventory | Local | elementId-param+elementId-arg+componentId | 'shop.points-inventory' | elementId | 106:29799 |
| IMP-214 | ShopPaymentMethodRow | Local | elementId-param+elementId-arg+componentId | 'shop.payment-method' | elementId | 106:48433 |
| IMP-215 | ShopTransactionCard | Local | elementId-param+elementId-arg+componentId | 'shop.transaction-card' | elementId | 106:25374 |
| IMP-217 | ShopReceipt | Local | elementId-param+elementId-arg+componentId | 'shop.receipt' | elementId | 106:48355 |
| IMP-218 | ShopReceiptPaper | Local | none-in-class |  |  |  |
| IMP-219 | ShopPhysicalReceipt | Local | none-in-class |  |  |  |
| IMP-220 | MissionReceipt | Local | none-in-class |  |  |  |
| IMP-221 | AppSearchField | L1 | elementId-param |  |  |  |
| IMP-222 | ShopPhysicalMessageBubble | Local | none-in-class |  |  |  |
| IMP-223 | AccountMenuItem | Local | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'account.menu-item' | elementId | FILEKEY:fIJ70UuEUkL93YMFsNeket |
| IMP-224 | AccountMenuStat | Local | elementId-param+elementId-arg+componentId |  |  | 23168:224134 ; 23168:224135 ; 23168:224136 |
| IMP-227 | StudioStat | Local | none-in-class |  |  |  |
| IMP-228 | ProfileInviteStats | Local | elementId-arg+componentId |  |  | 23168:225243 |
| IMP-229 | PlayerHubStatArtwork | Local | none-in-class |  |  |  |
| IMP-230 | ProfileAchievementRow | Local | elementId-param+elementId-arg+componentId |  | '$elementId.reward' ; '$elementId.progress' | 23168:224933 ; 23168:224947 |
| IMP-231 | PlayerHubAchievement | Local | none-in-class |  |  |  |
| IMP-232 | SettingsDeviceCard | Local | elementId-arg+componentId |  | 'account.devices.link.scan' | 23168:228267 |
| IMP-233 | SettingsLinkedCard | Local | elementId-arg+componentId |  |  | 23168:226231 |
| IMP-234 | AccountWalletBody | Screen-local | elementId-arg |  | 'account.wallet.top-up' ; 'account.wallet.history' |  |
| IMP-235 | IdentityDocumentChoices | Local | elementId-arg |  | 'country' ; _documentIdentity(option.kind) | 23168:227063 ; 23168:227071 ; 23168:227072 ; 23168:227073 |
| IMP-237 | ShopDeliveryRecipient | Local | elementId-arg+componentId |  |  | 23168:218201 ; 23168:218202 |
| IMP-239 | AccountStatus | Local | elementId-param+elementId-arg |  | elementId |  |
| IMP-240 | AccountMenuStatusView | Local | elementId-arg |  | 'account.menu.status' ; 'account.menu.status.retry' |  |
| IMP-241 | AddressSavedCard | L2 | elementId-param+elementId-arg+componentId |  |  | 23168:227323 ; 23168:218206 ; 23168:218207 |
| IMP-242 | IdentityDocumentCameraSurface | Local | elementId-arg+componentId |  |  | 23168:227129 ; 23168:227179 |
| IMP-243 | IdentityFaceCameraSurface | Local | elementId-arg+componentId |  |  | 23168:227240 |
| IMP-245 | PlatformGlyph | Local | none-in-class |  |  |  |
| IMP-246 | AppPageIndicator | L1 | ElementIdentity+UiIdentityScope+elementId-param+elementId-arg+componentId | 'collection.page-indicator' | elementId | FILEKEY:7PGTHT5CQzbTsWZQnPIQce ; 18457:13149 |
| IMP-250 | ShopCatalogHeaderFrame | Local | elementId-arg+componentId | 'shop.catalog-header' | switch (kind) {ShopCatalogHeaderKind.coins => 'shop.coins.header', ShopCatalogHeaderKind.mci => 'shop.packages.header', ShopCatalogHeaderKind.prizes => 'shop.prizes.header'} | 106:27617 ; 106:29793 ; 19177:19499 |
| IMP-251 | PasswordAccountCard | Local | none-in-class |  |  |  |
| IMP-252 | ContinueAsCard | Local | none-in-class |  |  |  |
| IMP-253 | AccountSwitcherRow | Local | elementId-param+elementId-arg+componentId |  | '$elementId.avatar' | 23168:224250 |

