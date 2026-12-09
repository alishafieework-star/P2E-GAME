# 10 — سطح و موقعیت معماری

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه

- سطح فیزیکی هر پیاده‌سازی از مسیر فایل تعیین شد.
- «سطح مستند» از قواعد ثبت‌شده (D-019، v1.3 §15، D-067) گرفته شد. **تعریف دقیق سه سطح L1/L2/Local هنوز تصمیم ثبت‌شده ندارد (F-006، RF-028)**؛ بنابراین ستون «پیشنهادی» صرفاً پیشنهاد است و هیچ تصمیمی اعمال نشده است.
- 7 پیاده‌سازی بین سطح فعلی و الگوی مصرف تعارض دارند.

| سطح فیزیکی | IMP |
|---|---|
| Local | 135 |
| Private | 61 |
| L1 | 26 |
| Screen-local | 15 |
| L2 | 15 |
| L2-private | 1 |

## تعارض‌ها

| IMP | نام | سطح فیزیکی | سطح مستند | پیشنهادی | دلیل | FIG |
|---|---|---|---|---|---|---|
| IMP-050 | RewardPill | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | Local نامزد | فقط auth (F-038) | FIG-029 |
| IMP-058 | HtmlCoinMark | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | Local نامزد | فقط home (F-038) | FIG-030 |
| IMP-090 | AppNavigationItem | L1 (DS package) | L1 — Design System package (D-019) | L1 (فقط Viewer) | مصرف محصول ندارد | FIG-037 |
| IMP-096 | AuthIntro | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | Local نامزد | فقط auth (F-038) | FIG-038 |
| IMP-120 | AppKeyValueRow | L1 (DS package) | L1 — Design System package (D-019) | L1 (فقط Viewer) | مصرف محصول ندارد | FIG-045 |
| IMP-124 | AppStickyActionBar | L1 (DS package) | L1 — Design System package (D-019) | L1 (فقط Viewer) | مصرف محصول ندارد | FIG-046 |
| IMP-164 | GameCompactCard | Local (games) | Local — feature presentation/**/widgets (D-067) | L2 نامزد | مصرف در 2 Feature | FIG-068 |

## Common در Figma و سطح در کد

| FIG | کامپوننت Common | وضعیت | سطح‌های فیزیکی |
|---|---|---|---|
| FIG-038 | Page Header | EXISTS_AS_SHARED_COMPONENT | L2 (shared/widgets) ; Local (games) ; Local (missions) ; Local (auth) ; Local (player_profile) |
| FIG-039 | Section Header | EXISTS_AS_DS_COMPONENT | L1 (DS package) ; Local (missions) ; L2 (shared/widgets) |
| FIG-040 | Step Wizard | EXISTS_AS_LOCAL_COMPONENT | Local (player_profile) ; Screen-local (player_profile) |
| FIG-041 | List Item | CANDIDATE_UNVERIFIED | Local (player_profile) ; Private (player_profile) |
| FIG-042 | List Item / Toggle | EXISTS_AS_LOCAL_COMPONENT | Screen-local (player_profile) ; Local (player_profile) |
| FIG-043 | List Item / Radio | EXISTS_INLINE | Screen-local (player_profile) ; L1 (DS package) |
| FIG-052 | Divider | EXISTS_AS_LOCAL_COMPONENT | Local (shop) ; Private (shop) ; Local (auth) ; Private (games) ; Private (auth) ; Private (player_profile) |
| FIG-044 | Settings Row | EXISTS_AS_LOCAL_COMPONENT | Local (player_profile) ; Private (player_profile) |
| FIG-045 | Details Card | EXISTS_AS_DS_COMPONENT | L1 (DS package) ; Private (shop) ; Private (missions) ; Private (games) |
| FIG-046 | Bottom CTA | EXISTS_AS_DS_COMPONENT | L1 (DS package) ; Local (player_profile) ; Private (player_profile) |
| FIG-047 | Theme Option | EXISTS_EMBEDDED | Local (player_profile) ; Private (player_profile) |
| FIG-048 | Theme Picker | EXISTS_AS_LOCAL_COMPONENT | Local (player_profile) |
| FIG-053 | Map | EXISTS_AS_LOCAL_COMPONENT | Screen-local (player_profile) ; Private (player_profile) ; Local (player_profile) |
| FIG-049 | Map Marker | EXISTS_AS_LOCAL_COMPONENT | Local (player_profile) |
| FIG-050 | Map Control | EXISTS_AS_LOCAL_COMPONENT | Local (player_profile) |
| FIG-051 | Map Callout | CANDIDATE_UNVERIFIED | Local (player_profile) |

## همه پیاده‌سازی‌های کلاسی

| IMP | نام | سطح فیزیکی | سطح مستند | پیشنهادی | دلیل | FIG |
|---|---|---|---|---|---|---|
| IMP-001 | AppButton | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-001 FIG-002 FIG-003 FIG-004 FIG-005 FIG-006 FIG-007 FIG-008 FIG-009 |
| IMP-002 | ShopGradientButton | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-001 FIG-002 FIG-004 FIG-005 |
| IMP-003 | AppBadge | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-010 FIG-011 FIG-012 |
| IMP-004 | AppStatusChip | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-010 FIG-011 FIG-128 |
| IMP-005 | MissionCardBadge | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-010 |
| IMP-006 | ShopMethodBadge | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-010 |
| IMP-007 | AccountMenuBadge | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-010 |
| IMP-008 | MissionSourceTag | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-010 |
| IMP-009 | UsernameStatusBadge | Screen-local (auth) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-012 |
| IMP-010 | AppTextField | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-013 FIG-014 |
| IMP-011 | AppFieldSurface | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-013 |
| IMP-012 | IdentityFormField | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-014 |
| IMP-013 | AddressInputField | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-014 |
| IMP-014 | ProfileDisplayNameField | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-014 |
| IMP-015 | ShopDiscountField | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-014 |
| IMP-016 | AppPasswordField | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-015 |
| IMP-017 | SettingsPasswordField | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-015 |
| IMP-018 | AppOtpField | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-016 |
| IMP-019 | AppOtpCell | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-016 |
| IMP-020 | SettingsPasswordOtp | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-016 |
| IMP-021 | AppRadio | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-017 FIG-043 |
| IMP-022 | AppRadioGroup | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-017 |
| IMP-023 | AppRadioPresentation | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-017 FIG-026 |
| IMP-025 | GameMediaTile | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-019 |
| IMP-026 | GameMediaViewer | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-019 |
| IMP-027 | ShopPhysicalMedia | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-019 |
| IMP-028 | ShopPrizeMediaSlider | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-019 |
| IMP-029 | ConfirmationToast | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-020 |
| IMP-030 | AppToast | Local (auth) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-020 |
| IMP-031 | SettingsPasswordToast | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-020 |
| IMP-032 | ShopPhysicalNotice | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-021 |
| IMP-033 | AppSegmentedTabs | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-022 FIG-023 FIG-024 |
| IMP-034 | MissionGamesTabs | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-022 |
| IMP-035 | ShopInventoryTabs | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-022 |
| IMP-036 | SourceLegalTabs | Local (legal) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-022 |
| IMP-040 | AppFilterChip | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-025 |
| IMP-041 | ShopFilterChip | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-025 |
| IMP-044 | SettingsChoiceMark | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-026 |
| IMP-045 | ShopSelectionMark | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-026 FIG-104 |
| IMP-046 | AppSwitch | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-027 |
| IMP-047 | SettingsRecoveryOption | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-028 |
| IMP-048 | AccountLimitOption | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-028 |
| IMP-049 | LinkedServiceChoice | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-028 FIG-126 |
| IMP-050 | RewardPill | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | Local نامزد | فقط auth (F-038) | FIG-029 |
| IMP-051 | RewardBadge | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-029 |
| IMP-052 | LeaderboardPointsTag | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-029 |
| IMP-053 | MissionRewardRow | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-029 |
| IMP-055 | ShopPriceLine | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-029 |
| IMP-058 | HtmlCoinMark | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | Local نامزد | فقط home (F-038) | FIG-030 |
| IMP-059 | ShopMoneyIcon | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-030 |
| IMP-060 | AppIcon | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-030 |
| IMP-061 | AppProgressBar | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-031 |
| IMP-062 | MissionProgressLine | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-031 |
| IMP-063 | ProfileProgressTrack | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-031 |
| IMP-064 | PlayerHubProgress | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-031 |
| IMP-067 | AddressMapIconAction | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-032 FIG-050 |
| IMP-068 | AccountMenuClose | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-032 |
| IMP-071 | GamesSearchIcon | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-032 |
| IMP-072 | GamesItemAction | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-032 |
| IMP-073 | TourSpotlight | Screen-local (tour) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-034 |
| IMP-074 | GamesTourSpotlight | Local (tour) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-034 |
| IMP-078 | GamesTourMessage | Local (tour) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-033 |
| IMP-079 | AppBarContent | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-035 |
| IMP-080 | HomeAppBarContent | Screen-local (home) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-035 |
| IMP-082 | ProfileBackBar | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-035 |
| IMP-083 | GamesBackBar | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-035 |
| IMP-084 | AccountSubpageBar | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-035 |
| IMP-088 | AppNavigationBar | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-036 |
| IMP-089 | AppNavigationBarHost | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-036 |
| IMP-090 | AppNavigationItem | L1 (DS package) | L1 — Design System package (D-019) | L1 (فقط Viewer) | مصرف محصول ندارد | FIG-037 |
| IMP-091 | NavigationItemPresentation | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-037 |
| IMP-092 | ProfilePageHeading | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-038 |
| IMP-093 | GamesPageIntro | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-038 |
| IMP-094 | MissionHeading | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-038 FIG-039 |
| IMP-095 | JourneyHeader | Local (auth) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-038 |
| IMP-096 | AuthIntro | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | Local نامزد | فقط auth (F-038) | FIG-038 |
| IMP-097 | IdentityIntroTitle | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-038 |
| IMP-098 | AppSectionHeader | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-039 FIG-087 |
| IMP-099 | CollectionSection | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-039 |
| IMP-100 | AddressSteps | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-040 |
| IMP-101 | IdentityFlowForm | Screen-local (player_profile) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-040 |
| IMP-102 | SettingsRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-041 FIG-042 FIG-044 |
| IMP-103 | ProfileSummaryRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-041 |
| IMP-105 | AccountToggleRow | Screen-local (player_profile) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-042 |
| IMP-106 | ProfilePreferenceRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-042 |
| IMP-107 | AccountLanguageBody | Screen-local (player_profile) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-043 |
| IMP-108 | ShopHairline | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-052 |
| IMP-109 | ShopPackDivider | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-052 |
| IMP-110 | ShopTicketDivider | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-052 |
| IMP-113 | LabeledDivider | Local (auth) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-052 |
| IMP-118 | SettingsVolumeRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-044 |
| IMP-120 | AppKeyValueRow | L1 (DS package) | L1 — Design System package (D-019) | L1 (فقط Viewer) | مصرف محصول ندارد | FIG-045 |
| IMP-124 | AppStickyActionBar | L1 (DS package) | L1 — Design System package (D-019) | L1 (فقط Viewer) | مصرف محصول ندارد | FIG-046 |
| IMP-125 | IdentityActionFooter | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-046 |
| IMP-126 | SettingsActions | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-046 |
| IMP-128 | SettingsThemePicker | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-047 FIG-048 |
| IMP-130 | AccountAddressMapScreen | Screen-local (player_profile) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-053 |
| IMP-132 | AddressMapPreview | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-053 |
| IMP-133 | AddressMapPin | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-049 |
| IMP-134 | AddressMapControls | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-050 |
| IMP-135 | AddressMapFooter | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-051 |
| IMP-136 | HomeStoryTile | Local (home) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-054 |
| IMP-138 | HomeReelTile | Local (home) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-055 |
| IMP-139 | ReelTile | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-055 |
| IMP-140 | HomeEventBanner | Local (home) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-056 |
| IMP-141 | HomeEventSlideView | Local (home) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-056 |
| IMP-142 | HomeStreakCard | Local (home) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-057 |
| IMP-146 | QuestProgress | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-058 FIG-059 |
| IMP-148 | MissionQuestSteps | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-058 |
| IMP-152 | QuestCard | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-060 |
| IMP-153 | MissionTaskCard | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-060 FIG-061 |
| IMP-154 | MissionReadyQuestCard | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-060 |
| IMP-155 | MissionPanel | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-060 |
| IMP-156 | MissionStoryCard | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-060 |
| IMP-157 | MissionSurfaceCard | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-060 FIG-061 |
| IMP-158 | MissionPanelCard | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-061 |
| IMP-159 | GamesItemImage | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-062 |
| IMP-160 | Countdown | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-063 |
| IMP-164 | GameCompactCard | Local (games) | Local — feature presentation/**/widgets (D-067) | L2 نامزد | مصرف در 2 Feature | FIG-068 |
| IMP-166 | GameExpandCard | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-069 |
| IMP-167 | StudioCard | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-070 FIG-076 FIG-089 |
| IMP-169 | StudioEventCard | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-071 |
| IMP-170 | ComingSoonCard | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-072 |
| IMP-171 | FollowerPerk | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-073 |
| IMP-172 | StudioPerkLockIcon | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-073 |
| IMP-173 | HomeHeroBanner | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-074 |
| IMP-174 | FeaturedGameHero | Screen-local (games) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-074 |
| IMP-175 | GamePlayProgressSection | Screen-local (games) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-075 |
| IMP-178 | StudioListedGame | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-076 FIG-080 |
| IMP-179 | GameActionRow | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-077 FIG-080 FIG-081 FIG-082 |
| IMP-180 | GameInfoRow | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-077 |
| IMP-181 | MissionGameRow | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-077 |
| IMP-182 | DownloadGameRow | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-078 |
| IMP-183 | ProfileGameRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-078 FIG-125 |
| IMP-184 | PlayerHubInstalledGame | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-078 FIG-125 |
| IMP-186 | StudioNewsRow | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-079 |
| IMP-187 | ChartRankMark | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-081 |
| IMP-188 | GamesChartList | Screen-local (games) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-081 |
| IMP-189 | ReviewTile | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-083 |
| IMP-190 | RatingSummary | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-084 |
| IMP-192 | AiSummaryCard | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-085 |
| IMP-193 | GameReviewAction | Screen-local (games) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-086 |
| IMP-195 | HomeDiscoverSection | Screen-local (home) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-087 |
| IMP-196 | SponsoredGameCard | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-088 |
| IMP-197 | HomeSponsoredCard | Local (home) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-088 |
| IMP-198 | MissionSponsoredQuest | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-090 |
| IMP-199 | SponsoredQuestReward | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-090 |
| IMP-200 | MissionCampaignBanner | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-091 |
| IMP-201 | CampaignScreen | Screen-local (missions) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-092 |
| IMP-202 | EventOfferCard | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-093 |
| IMP-203 | PlayerAvatar | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-098 |
| IMP-204 | LeaderboardRankRow | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-101 |
| IMP-208 | ShopPackCard | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-102 |
| IMP-209 | ShopPhysicalPrizeCard | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-102 |
| IMP-210 | ShopCategoryCard | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-102 |
| IMP-211 | ShopOwnedItemCard | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-103 |
| IMP-212 | ShopInventoryItems | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-103 |
| IMP-213 | ShopPointsInventory | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-103 |
| IMP-214 | ShopPaymentMethodRow | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-104 |
| IMP-215 | ShopTransactionCard | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-105 FIG-143 |
| IMP-217 | ShopReceipt | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-106 |
| IMP-218 | ShopReceiptPaper | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-106 |
| IMP-219 | ShopPhysicalReceipt | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-106 |
| IMP-220 | MissionReceipt | Local (missions) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-106 |
| IMP-221 | AppSearchField | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-109 |
| IMP-222 | ShopPhysicalMessageBubble | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-120 FIG-121 |
| IMP-223 | AccountMenuItem | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-122 |
| IMP-224 | AccountMenuStat | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-123 |
| IMP-227 | StudioStat | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-123 |
| IMP-228 | ProfileInviteStats | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-123 |
| IMP-229 | PlayerHubStatArtwork | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-123 |
| IMP-230 | ProfileAchievementRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-124 |
| IMP-231 | PlayerHubAchievement | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-124 |
| IMP-232 | SettingsDeviceCard | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-132 |
| IMP-233 | SettingsLinkedCard | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-126 |
| IMP-234 | AccountWalletBody | Screen-local (player_profile) | Local — درون فایل Screen (D-067) | Screen-local | - | FIG-133 FIG-134 FIG-146 |
| IMP-235 | IdentityDocumentChoices | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-127 |
| IMP-237 | ShopDeliveryRecipient | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-127 |
| IMP-239 | AccountStatus | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-128 |
| IMP-240 | AccountMenuStatusView | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-128 |
| IMP-241 | AddressSavedCard | L2 (shared/widgets) | L2 — lib/shared/widgets (v1.3 §15) | L2 | - | FIG-129 |
| IMP-242 | IdentityDocumentCameraSurface | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-130 |
| IMP-243 | IdentityFaceCameraSurface | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-130 |
| IMP-245 | PlatformGlyph | Local (games) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-155 |
| IMP-246 | AppPageIndicator | L1 (DS package) | L1 — Design System package (D-019) | L1 | - | FIG-151 |
| IMP-250 | ShopCatalogHeaderFrame | Local (shop) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-153 |
| IMP-251 | PasswordAccountCard | Local (auth) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-157 |
| IMP-252 | ContinueAsCard | Local (auth) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-157 |
| IMP-253 | AccountSwitcherRow | Local (player_profile) | Local — feature presentation/**/widgets (D-067) | Local | - | FIG-157 |

