# 07 — نقشه مصرف کامپوننت‌ها

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

منبع: Call siteهای AST (سازنده، `const`، tear-off). برای Private Widgetها فقط همان فایل شمرده شد. جزئیات هر محل (فایل، خط، کلاس والد، متد، پارامترها، آرگومان خام) در `data/component-usage.csv` (1004 ردیف) است.

## نتیجه

- پرمصرف‌ترین: AppButton (223)، AppSectionHeader (56)، SettingsRow (38)، CollectionSection (26)، AppBarContent (19)، PlayerAvatar (19)، AppStatusChip (17)، ShopMoneyIcon (17).
- بدون مصرف کشف‌شده (کلاس عمومی): ShopPriceLine، AppIcon، ShopTicketDivider، MissionStoryCard، FeaturedGameHero. مصرف AppIcon از طریق Subclass است (false positive، RF-031).
- فقط در Viewer: AppNavigationItem (1)، AppKeyValueRow (9)، AppStickyActionBar (3).

## جدول مصرف

| IMP | نام | سطح | کل | محصول | Viewer | تفکیک Feature | آرگومان خام در Call site |
|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | L1 (DS package) | 223 | 215 | 8 | app:4 auth:14 games:30 home:6 legal:3 missions:31 onboarding:2 player_profile:93 shop:22 tour:2 shared/other:3 shared/widgets:3 DS:2 viewer/test:8 | 43 |
| IMP-098 | AppSectionHeader | L1 (DS package) | 56 | 41 | 15 | games:27 home:5 missions:4 shop:5 viewer/test:15 | 0 |
| IMP-102 | SettingsRow | Local (player_profile) | 38 | 38 | 0 | player_profile:38 | 0 |
| IMP-099 | CollectionSection | L2 (shared/widgets) | 26 | 26 | 0 | games:12 home:7 missions:2 shop:5 | 0 |
| IMP-079 | AppBarContent | L1 (DS package) | 19 | 16 | 3 | app:1 auth:4 games:4 home:1 player_profile:1 shop:4 shared/widgets:1 viewer/test:3 | 0 |
| IMP-203 | PlayerAvatar | L2 (shared/widgets) | 19 | 19 | 0 | auth:5 games:1 home:1 onboarding:1 player_profile:7 shop:1 shared/other:1 shared/widgets:2 | 2 |
| IMP-004 | AppStatusChip | L1 (DS package) | 17 | 1 | 16 | player_profile:1 viewer/test:16 | 0 |
| IMP-059 | ShopMoneyIcon | Local (shop) | 17 | 17 | 0 | shop:17 | 0 |
| IMP-092 | ProfilePageHeading | L2 (shared/widgets) | 16 | 16 | 0 | legal:1 player_profile:13 shop:2 | 0 |
| IMP-159 | GamesItemImage | Local (games) | 14 | 14 | 0 | games:14 | 0 |
| IMP-029 | ConfirmationToast | L2 (shared/widgets) | 13 | 13 | 0 | games:1 missions:6 player_profile:4 shared/widgets:2 | 0 |
| IMP-040 | AppFilterChip | L1 (DS package) | 13 | 3 | 10 | games:1 player_profile:1 DS:1 viewer/test:10 | 2 |
| IMP-061 | AppProgressBar | L1 (DS package) | 12 | 7 | 5 | app:1 games:3 missions:1 player_profile:1 shop:1 viewer/test:5 | 1 |
| IMP-082 | ProfileBackBar | L2 (shared/widgets) | 12 | 12 | 0 | legal:1 player_profile:9 shop:2 | 0 |
| IMP-010 | AppTextField | L1 (DS package) | 11 | 9 | 2 | auth:2 player_profile:4 shop:3 viewer/test:2 | 0 |
| IMP-119 | _MenuRow | Private (player_profile) | 11 | 11 | 0 | player_profile:11 | 0 |
| IMP-003 | AppBadge | L1 (DS package) | 10 | 8 | 2 | games:4 home:2 missions:1 player_profile:1 viewer/test:2 | 0 |
| IMP-051 | RewardBadge | L2 (shared/widgets) | 10 | 10 | 0 | games:4 missions:4 onboarding:1 shared/widgets:1 | 0 |
| IMP-072 | GamesItemAction | Local (games) | 10 | 10 | 0 | games:10 | 0 |
| IMP-094 | MissionHeading | Local (missions) | 10 | 10 | 0 | missions:10 | 0 |
| IMP-246 | AppPageIndicator | L1 (DS package) | 10 | 9 | 1 | games:3 home:1 missions:3 shop:2 viewer/test:1 | 1 |
| IMP-044 | SettingsChoiceMark | L2 (shared/widgets) | 9 | 9 | 0 | player_profile:7 shop:1 shared/widgets:1 | 0 |
| IMP-120 | AppKeyValueRow | L1 (DS package) | 9 | 0 | 9 | viewer/test:9 | 0 |
| IMP-167 | StudioCard | Local (games) | 9 | 3 | 6 | games:3 viewer/test:6 | 0 |
| IMP-157 | MissionSurfaceCard | Local (missions) | 7 | 7 | 0 | missions:7 | 0 |
| IMP-179 | GameActionRow | Local (games) | 7 | 1 | 6 | games:1 viewer/test:6 | 0 |
| IMP-227 | StudioStat | Local (games) | 7 | 1 | 6 | games:1 viewer/test:6 | 0 |
| IMP-105 | AccountToggleRow | Screen-local (player_profile) | 6 | 6 | 0 | player_profile:6 | 0 |
| IMP-002 | ShopGradientButton | Local (shop) | 5 | 5 | 0 | shop:5 | 0 |
| IMP-016 | AppPasswordField | L1 (DS package) | 5 | 4 | 1 | auth:3 player_profile:1 viewer/test:1 | 0 |
| IMP-041 | ShopFilterChip | Local (shop) | 5 | 5 | 0 | shop:5 | 0 |
| IMP-093 | GamesPageIntro | Local (games) | 5 | 3 | 2 | games:3 viewer/test:2 | 0 |
| IMP-123 | _AboutFact | Private (games) | 5 | 5 | 0 | games:5 | 0 |
| IMP-125 | IdentityActionFooter | Local (player_profile) | 5 | 5 | 0 | player_profile:5 | 0 |
| IMP-164 | GameCompactCard | Local (games) | 5 | 5 | 0 | app:1 games:4 | 0 |
| IMP-180 | GameInfoRow | L2 (shared/widgets) | 5 | 5 | 0 | games:3 missions:1 player_profile:1 | 0 |
| IMP-208 | ShopPackCard | Local (shop) | 5 | 5 | 0 | shop:5 | 0 |
| IMP-012 | IdentityFormField | Local (player_profile) | 4 | 4 | 0 | player_profile:4 | 0 |
| IMP-017 | SettingsPasswordField | Local (player_profile) | 4 | 4 | 0 | player_profile:4 | 0 |
| IMP-021 | AppRadio | L1 (DS package) | 4 | 3 | 1 | player_profile:3 viewer/test:1 | 0 |
| IMP-022 | AppRadioGroup | L1 (DS package) | 4 | 3 | 1 | player_profile:3 viewer/test:1 | 0 |
| IMP-030 | AppToast | Local (auth) | 4 | 4 | 0 | auth:4 | 0 |
| IMP-033 | AppSegmentedTabs | L1 (DS package) | 4 | 1 | 3 | player_profile:1 viewer/test:3 | 0 |
| IMP-046 | AppSwitch | L1 (DS package) | 4 | 3 | 1 | games:1 player_profile:2 viewer/test:1 | 0 |
| IMP-053 | MissionRewardRow | Local (missions) | 4 | 4 | 0 | missions:4 | 0 |
| IMP-067 | AddressMapIconAction | Local (player_profile) | 4 | 4 | 0 | player_profile:4 | 0 |
| IMP-069 | _QuietIcon | Private (games) | 4 | 4 | 0 | games:4 | 0 |
| IMP-095 | JourneyHeader | Local (auth) | 4 | 4 | 0 | auth:4 | 1 |
| IMP-210 | ShopCategoryCard | Local (shop) | 4 | 4 | 0 | shop:4 | 0 |
| IMP-214 | ShopPaymentMethodRow | Local (shop) | 4 | 4 | 0 | shop:4 | 0 |
| IMP-220 | MissionReceipt | Local (missions) | 4 | 4 | 0 | missions:4 | 0 |
| IMP-005 | MissionCardBadge | Local (missions) | 3 | 3 | 0 | missions:3 | 0 |
| IMP-009 | UsernameStatusBadge | Screen-local (auth) | 3 | 3 | 0 | auth:3 | 0 |
| IMP-018 | AppOtpField | L1 (DS package) | 3 | 2 | 1 | auth:1 shop:1 viewer/test:1 | 1 |
| IMP-019 | AppOtpCell | L1 (DS package) | 3 | 2 | 1 | player_profile:1 DS:1 viewer/test:1 | 0 |
| IMP-023 | AppRadioPresentation | L1 (DS package) | 3 | 2 | 1 | missions:1 DS:1 viewer/test:1 | 0 |
| IMP-062 | MissionProgressLine | Local (missions) | 3 | 3 | 0 | missions:3 | 0 |
| IMP-070 | _CircleIconButton | Private (games) | 3 | 3 | 0 | games:3 | 0 |
| IMP-071 | GamesSearchIcon | Local (games) | 3 | 3 | 0 | games:3 | 0 |
| IMP-097 | IdentityIntroTitle | Local (player_profile) | 3 | 3 | 0 | player_profile:3 | 0 |
| IMP-109 | ShopPackDivider | Local (shop) | 3 | 3 | 0 | shop:3 | 0 |
| IMP-122 | _ReceiptValue | Private (missions) | 3 | 3 | 0 | missions:3 | 0 |
| IMP-124 | AppStickyActionBar | L1 (DS package) | 3 | 0 | 3 | viewer/test:3 | 0 |
| IMP-154 | MissionReadyQuestCard | Local (missions) | 3 | 3 | 0 | missions:3 | 0 |
| IMP-158 | MissionPanelCard | Local (missions) | 3 | 3 | 0 | missions:3 | 0 |
| IMP-171 | FollowerPerk | Local (games) | 3 | 1 | 2 | games:1 viewer/test:2 | 0 |
| IMP-196 | SponsoredGameCard | Local (games) | 3 | 2 | 1 | games:2 viewer/test:1 | 0 |
| IMP-202 | EventOfferCard | L2 (shared/widgets) | 3 | 3 | 0 | games:2 missions:1 | 0 |
| IMP-204 | LeaderboardRankRow | L2 (shared/widgets) | 3 | 3 | 0 | games:1 onboarding:2 | 0 |
| IMP-206 | _RankingRows | Private (games) | 3 | 3 | 0 | games:3 | 0 |
| IMP-209 | ShopPhysicalPrizeCard | Local (shop) | 3 | 3 | 0 | shop:3 | 0 |
| IMP-221 | AppSearchField | L1 (DS package) | 3 | 2 | 1 | games:2 viewer/test:1 | 0 |
| IMP-225 | _Stat | Private (player_profile) | 3 | 3 | 0 | player_profile:3 | 0 |
| IMP-008 | MissionSourceTag | Local (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-011 | AppFieldSurface | L1 (DS package) | 2 | 1 | 1 | DS:1 viewer/test:1 | 0 |
| IMP-020 | SettingsPasswordOtp | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-028 | ShopPrizeMediaSlider | Local (shop) | 2 | 2 | 0 | shop:2 | 0 |
| IMP-031 | SettingsPasswordToast | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-038 | _Tab | Private (legal) | 2 | 2 | 0 | legal:2 | 0 |
| IMP-048 | AccountLimitOption | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-052 | LeaderboardPointsTag | L2 (shared/widgets) | 2 | 2 | 0 | shared/widgets:2 | 0 |
| IMP-054 | _RewardPill | Private (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-063 | ProfileProgressTrack | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-064 | PlayerHubProgress | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-068 | AccountMenuClose | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-083 | GamesBackBar | Local (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-084 | AccountSubpageBar | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-086 | _GamesBar | Private (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-088 | AppNavigationBar | L1 (DS package) | 2 | 1 | 1 | app:1 viewer/test:1 | 0 |
| IMP-089 | AppNavigationBarHost | L1 (DS package) | 2 | 1 | 1 | app:1 viewer/test:1 | 0 |
| IMP-091 | NavigationItemPresentation | L1 (DS package) | 2 | 2 | 0 | DS:2 | 1 |
| IMP-106 | ProfilePreferenceRow | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-114 | _Divider | Private (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-115 | _DividerStroke | Private (auth) | 2 | 2 | 0 | auth:2 | 0 |
| IMP-118 | SettingsVolumeRow | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-139 | ReelTile | Local (games) | 2 | 1 | 1 | games:1 viewer/test:1 | 0 |
| IMP-147 | _Marker | Private (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-148 | MissionQuestSteps | Local (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-151 | _Segment | Private (onboarding) | 2 | 2 | 0 | onboarding:2 | 0 |
| IMP-153 | MissionTaskCard | Local (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-155 | MissionPanel | Local (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-160 | Countdown | Local (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-166 | GameExpandCard | Local (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-169 | StudioEventCard | Local (games) | 2 | 1 | 1 | games:1 viewer/test:1 | 0 |
| IMP-170 | ComingSoonCard | Local (games) | 2 | 1 | 1 | games:1 viewer/test:1 | 0 |
| IMP-173 | HomeHeroBanner | Local (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-175 | GamePlayProgressSection | Screen-local (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-176 | _ProgressCard | Private (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-185 | _AppRow | Private (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-186 | StudioNewsRow | Local (games) | 2 | 1 | 1 | games:1 viewer/test:1 | 0 |
| IMP-188 | GamesChartList | Screen-local (games) | 2 | 2 | 0 | games:2 | 0 |
| IMP-194 | _ReviewStars | Private (games) | 2 | 2 | 0 | games:2 | 1 |
| IMP-200 | MissionCampaignBanner | Local (missions) | 2 | 2 | 0 | missions:2 | 0 |
| IMP-205 | _NameSkeleton | L2-private | 2 | 2 | 0 | shared/widgets:2 | 0 |
| IMP-219 | ShopPhysicalReceipt | Local (shop) | 2 | 2 | 0 | shop:2 | 0 |
| IMP-226 | _Stat | Private (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-236 | _IdentityChoice | Private (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-237 | ShopDeliveryRecipient | Local (shop) | 2 | 2 | 0 | shop:2 | 0 |
| IMP-240 | AccountMenuStatusView | Local (player_profile) | 2 | 2 | 0 | player_profile:2 | 0 |
| IMP-241 | AddressSavedCard | L2 (shared/widgets) | 2 | 2 | 0 | player_profile:1 shop:1 | 0 |
| IMP-250 | ShopCatalogHeaderFrame | Local (shop) | 2 | 2 | 0 | shop:2 | 0 |
| IMP-006 | ShopMethodBadge | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-007 | AccountMenuBadge | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-013 | AddressInputField | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-014 | ProfileDisplayNameField | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 1 |
| IMP-015 | ShopDiscountField | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-025 | GameMediaTile | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-026 | GameMediaViewer | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-027 | ShopPhysicalMedia | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-032 | ShopPhysicalNotice | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-034 | MissionGamesTabs | Local (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-035 | ShopInventoryTabs | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-036 | SourceLegalTabs | Local (legal) | 1 | 1 | 0 | legal:1 | 0 |
| IMP-037 | _Tabs | Private (legal) | 1 | 1 | 0 | legal:1 | 0 |
| IMP-042 | _ChartChipSlot | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-043 | _IdeaPill | Private (auth) | 1 | 1 | 0 | auth:1 | 1 |
| IMP-045 | ShopSelectionMark | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-047 | SettingsRecoveryOption | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-049 | LinkedServiceChoice | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-050 | RewardPill | L2 (shared/widgets) | 1 | 1 | 0 | auth:1 | 0 |
| IMP-056 | _CoinTag | Private (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-057 | _PointsPill | Private (auth) | 1 | 1 | 0 | auth:1 | 0 |
| IMP-058 | HtmlCoinMark | L2 (shared/widgets) | 1 | 1 | 0 | home:1 | 0 |
| IMP-065 | _ProgressTrack | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-066 | _DataProgress | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-073 | TourSpotlight | Screen-local (tour) | 1 | 1 | 0 | tour:1 | 0 |
| IMP-074 | GamesTourSpotlight | Local (tour) | 1 | 1 | 0 | tour:1 | 0 |
| IMP-075 | _FocusPainter | Private (tour) | 1 | 1 | 0 | tour:1 | 0 |
| IMP-076 | _HolePainter | Private (tour) | 1 | 1 | 0 | tour:1 | 0 |
| IMP-077 | _Progress | Private (tour) | 1 | 1 | 0 | tour:1 | 0 |
| IMP-078 | GamesTourMessage | Local (tour) | 1 | 1 | 0 | tour:1 | 0 |
| IMP-080 | HomeAppBarContent | Screen-local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-081 | _ShopAppBar | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-085 | _GameDetailsBar | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-087 | _Bar | Private (legal) | 1 | 1 | 0 | legal:1 | 0 |
| IMP-090 | AppNavigationItem | L1 (DS package) | 1 | 0 | 1 | viewer/test:1 | 0 |
| IMP-096 | AuthIntro | L2 (shared/widgets) | 1 | 1 | 0 | auth:1 | 0 |
| IMP-100 | AddressSteps | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-101 | IdentityFlowForm | Screen-local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-103 | ProfileSummaryRow | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-107 | AccountLanguageBody | Screen-local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-108 | ShopHairline | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-111 | _CoinDivider | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-112 | _SummaryDivider | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-113 | LabeledDivider | Local (auth) | 1 | 1 | 0 | auth:1 | 0 |
| IMP-121 | _SummaryValue | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-126 | SettingsActions | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-128 | SettingsThemePicker | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-129 | _ThemePreview | Private (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-130 | AccountAddressMapScreen | Screen-local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-131 | _MapPage | Private (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-132 | AddressMapPreview | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-133 | AddressMapPin | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-134 | AddressMapControls | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-135 | AddressMapFooter | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-136 | HomeStoryTile | Local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-137 | _StoryRingPainter | Private (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-138 | HomeReelTile | Local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-140 | HomeEventBanner | Local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-141 | HomeEventSlideView | Local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-142 | HomeStreakCard | Local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-143 | _Week | Private (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-144 | _Day | Private (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-145 | _ClaimBar | Private (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-146 | QuestProgress | Local (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-149 | _Node | Private (onboarding) | 1 | 1 | 0 | onboarding:1 | 0 |
| IMP-150 | _SegmentPaint | Private (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-152 | QuestCard | Local (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-161 | _FlipDigit | Private (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-162 | _LiveQuestCountdown | Private (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-165 | _GameCard | Private (onboarding) | 1 | 1 | 0 | onboarding:1 | 0 |
| IMP-168 | _GamesSection | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-172 | StudioPerkLockIcon | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-177 | _ProgressRing | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-178 | StudioListedGame | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-181 | MissionGameRow | Local (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-182 | DownloadGameRow | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-183 | ProfileGameRow | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-184 | PlayerHubInstalledGame | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-187 | ChartRankMark | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-189 | ReviewTile | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-190 | RatingSummary | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-191 | _HistogramRow | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-192 | AiSummaryCard | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-193 | GameReviewAction | Screen-local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-195 | HomeDiscoverSection | Screen-local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-197 | HomeSponsoredCard | Local (home) | 1 | 1 | 0 | home:1 | 0 |
| IMP-198 | MissionSponsoredQuest | Local (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-199 | SponsoredQuestReward | Local (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-201 | CampaignScreen | Screen-local (missions) | 1 | 1 | 0 | app:1 | 0 |
| IMP-207 | _RaisedRank | Private (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-211 | ShopOwnedItemCard | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-212 | ShopInventoryItems | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-213 | ShopPointsInventory | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-215 | ShopTransactionCard | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-216 | _TransactionStatus | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-217 | ShopReceipt | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-218 | ShopReceiptPaper | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-222 | ShopPhysicalMessageBubble | Local (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-223 | AccountMenuItem | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-224 | AccountMenuStat | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-228 | ProfileInviteStats | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-229 | PlayerHubStatArtwork | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-230 | ProfileAchievementRow | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-231 | PlayerHubAchievement | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-232 | SettingsDeviceCard | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-233 | SettingsLinkedCard | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-234 | AccountWalletBody | Screen-local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-235 | IdentityDocumentChoices | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-238 | _VerificationStatus | Private (shop) | 1 | 1 | 0 | shop:1 | 0 |
| IMP-239 | AccountStatus | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-242 | IdentityDocumentCameraSurface | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-243 | IdentityFaceCameraSurface | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-244 | _DocumentGuide | Private (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-245 | PlatformGlyph | Local (games) | 1 | 1 | 0 | games:1 | 0 |
| IMP-247 | _Dots | Private (missions) | 1 | 1 | 0 | missions:1 | 0 |
| IMP-248 | _Dots | Private (onboarding) | 1 | 1 | 0 | onboarding:1 | 0 |
| IMP-249 | _WalletDots | Private (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-251 | PasswordAccountCard | Local (auth) | 1 | 1 | 0 | auth:1 | 0 |
| IMP-252 | ContinueAsCard | Local (auth) | 1 | 1 | 0 | auth:1 | 0 |
| IMP-253 | AccountSwitcherRow | Local (player_profile) | 1 | 1 | 0 | player_profile:1 | 0 |
| IMP-055 | ShopPriceLine | Local (shop) | 0 | 0 | 0 |  | 0 |
| IMP-060 | AppIcon | L1 (DS package) | 0 | 0 | 0 |  | 0 |
| IMP-110 | ShopTicketDivider | Local (shop) | 0 | 0 | 0 |  | 0 |
| IMP-156 | MissionStoryCard | Local (missions) | 0 | 0 | 0 |  | 0 |
| IMP-174 | FeaturedGameHero | Screen-local (games) | 0 | 0 | 0 |  | 0 |

