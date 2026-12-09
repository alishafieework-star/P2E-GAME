# 13 — نقشه وابستگی کامپوننت‌ها

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

دو گراف ثبت شد (`evidence/dependency-edges.json`): Nested Instanceهای Figma (148 یال) و Call siteهای Flutter بین پیاده‌سازی‌های نگاشت‌شده (165 یال).

## نتیجه

- پایه‌ای‌ترین کامپوننت‌ها در Flutter (بیشترین وابسته): AppButton (33)، GamesItemImage (9)، AppBadge (7)، SettingsChoiceMark (7)، GamesItemAction (7)، RewardBadge (5)، AppBarContent (5)، PlayerAvatar (5).
- هر تغییر در این‌ها روی همه وابسته‌ها اثر دارد؛ استانداردسازی باید از پایین به بالا انجام شود.

## Figma: کامپوننت → کامپوننت تودرتو

| FIG | کامپوننت | تودرتو | تعداد |
|---|---|---|---|
| FIG-017 | Radio Button | Radio | 1 |
| FIG-018 | Chat Composer | Base Label Text Field | 1 |
| FIG-022 | Tabs | Tab Item | 2 |
| FIG-028 | Radio Box | Radio | 1 |
| FIG-029 | Price Tag / Points | Price Tag / Icon | 1 |
| FIG-035 | App Bar Container | Price Tag / Icon | 2 |
| FIG-036 | Navigator Bar Container | Vertical Navigation Item | 5 |
| FIG-040 | Step Wizard | Tour Step Dot | 2 |
| FIG-042 | List Item / Toggle | Switch | 1 |
| FIG-043 | List Item / Radio | Radio | 1 |
| FIG-045 | Details Card | Price Tag / Points | 2 |
| FIG-045 | Details Card | Price Tag / Icon | 1 |
| FIG-046 | Bottom CTA | Medium Fill Button | 2 |
| FIG-047 | Theme Option | Radio | 1 |
| FIG-048 | Theme Picker | Theme Option | 3 |
| FIG-048 | Theme Picker | Radio | 3 |
| FIG-056 | Event Card | Large Badge Base | 1 |
| FIG-056 | Event Card | Small Button | 1 |
| FIG-057 | Daily Streak | Price Tag / Points | 1 |
| FIG-057 | Daily Streak | Price Tag / Icon | 1 |
| FIG-057 | Daily Streak | Small Button | 1 |
| FIG-057 | Daily Streak | Small Fill Button | 1 |
| FIG-060 | Mission Card | Thumbnail | 1 |
| FIG-060 | Mission Card | Large Badge Base | 1 |
| FIG-060 | Mission Card | Small Button | 1 |
| FIG-060 | Mission Card | Mission Item | 4 |
| FIG-060 | Mission Card | Progress Bar | 4 |
| FIG-060 | Mission Card | Price Tag / Points | 8 |
| FIG-060 | Mission Card | Price Tag / Icon | 8 |
| FIG-060 | Mission Card | Timer | 1 |
| FIG-060 | Mission Card | Small Fill Button | 1 |
| FIG-061 | Mission Item | Progress Bar | 1 |
| FIG-061 | Mission Item | Price Tag / Points | 2 |
| FIG-061 | Mission Item | Price Tag / Icon | 2 |
| FIG-064 | Requirements Card | Requirement Row | 4 |
| FIG-064 | Requirements Card | Progress Bar | 4 |
| FIG-065 | Requirement Row | Progress Bar | 1 |
| FIG-066 | Report Row | Large Badge Base | 1 |
| FIG-067 | Mission History Row | Large Badge Base | 1 |
| FIG-067 | Mission History Row | Price Tag / Points | 1 |
| FIG-067 | Mission History Row | Price Tag / Icon | 1 |
| FIG-068 | Game Compact Card | Price Tag / Points | 1 |
| FIG-068 | Game Compact Card | Price Tag / Icon | 1 |
| FIG-069 | Games Expand Card | Price Tag / Points | 1 |
| FIG-069 | Games Expand Card | Price Tag / Icon | 1 |
| FIG-069 | Games Expand Card | Small Button | 1 |
| FIG-070 | Game Studio Block | Game Compact Card | 4 |
| FIG-070 | Game Studio Block | Price Tag / Points | 4 |
| FIG-070 | Game Studio Block | Price Tag / Icon | 4 |
| FIG-070 | Game Studio Block | Medium Fill Button | 1 |
| FIG-071 | Live Event Card | Price Tag / Points | 1 |
| FIG-071 | Live Event Card | Price Tag / Icon | 1 |
| FIG-072 | Coming Soon Card | Price Tag / Points | 1 |
| FIG-072 | Coming Soon Card | Price Tag / Icon | 1 |
| FIG-072 | Coming Soon Card | Medium Fill Button | 1 |
| FIG-074 | Game Hero Card | Game Row | 1 |
| FIG-074 | Game Hero Card | Small Button | 1 |
| FIG-075 | Game Level Card | Price Tag / Icon | 1 |
| FIG-076 | Studio Card | Small Button | 1 |
| FIG-077 | Game Row | Small Button | 1 |
| FIG-078 | Game List Row | Progress Bar | 1 |
| FIG-078 | Game List Row | Icon Button | 2 |
| FIG-086 | Rate This Game | Small Button | 1 |
| FIG-087 | Ad Section Header | Small Badge Base | 1 |
| FIG-088 | Sponsored Game Card | Small Badge Base | 1 |
| FIG-089 | Sponsored Studio Card | Small Badge Base | 1 |
| FIG-090 | Sponsored Quest | Ad Section Header | 1 |
| FIG-090 | Sponsored Quest | Small Badge Base | 1 |
| FIG-090 | Sponsored Quest | Mission Card | 1 |
| FIG-090 | Sponsored Quest | Thumbnail | 1 |
| FIG-090 | Sponsored Quest | Large Badge Base | 1 |
| FIG-090 | Sponsored Quest | Mission Item | 1 |
| FIG-090 | Sponsored Quest | Progress Bar | 1 |
| FIG-090 | Sponsored Quest | Price Tag / Points | 2 |
| FIG-090 | Sponsored Quest | Price Tag / Icon | 2 |
| FIG-090 | Sponsored Quest | Small Fill Button | 1 |
| FIG-092 | Campaign List Card | Price Tag / Points | 1 |
| FIG-092 | Campaign List Card | Price Tag / Icon | 1 |
| FIG-093 | Event and Offer Card | Price Tag / Points | 1 |
| FIG-093 | Event and Offer Card | Price Tag / Icon | 1 |
| FIG-097 | Server Item | My Game Mark | 1 |
| FIG-101 | Leaderboard Row | Price Tag / Points | 1 |
| FIG-101 | Leaderboard Row | Price Tag / Icon | 1 |
| FIG-102 | Shop Card | Teal Coin | 1 |
| FIG-102 | Shop Card | Price Tag / Icon | 3 |
| FIG-102 | Shop Card | Small Fill Button - Dark Mode | 1 |
| FIG-103 | Inventory Item | Large Badge Base | 1 |
| FIG-104 | Payment Method | Large Badge Base | 1 |
| FIG-105 | Transaction Card | Teal Coin | 1 |
| FIG-105 | Transaction Card | Price Tag / Icon | 1 |
| FIG-105 | Transaction Card | Large Badge Base | 1 |
| FIG-106 | Receipt Card | Price Tag / Points | 3 |
| FIG-106 | Receipt Card | Price Tag / Icon | 2 |
| FIG-108 | Help Island | Help Tab | 3 |
| FIG-112 | Help Step | Small Button | 1 |
| FIG-116 | Helpful Prompt | Small Button | 2 |
| FIG-122 | Menu Item | Large Badge Base | 1 |
| FIG-124 | Achievement Row | Large Badge Base | 1 |
| FIG-124 | Achievement Row | Price Tag / Points | 1 |
| FIG-124 | Achievement Row | Price Tag / Icon | 1 |
| FIG-125 | My Game Row | Large Badge Base | 1 |
| FIG-125 | My Game Row | Small Button | 1 |
| FIG-132 | Device Row | Large Badge Base | 1 |
| FIG-126 | Linked Account Row | Large Badge Base | 1 |
| FIG-126 | Linked Account Row | Small Button | 1 |
| FIG-133 | Wallet Card (Legacy) | Price Tag / Icon | 1 |
| FIG-134 | Wallet Row (Legacy) | Price Tag / Points | 2 |
| FIG-134 | Wallet Row (Legacy) | Price Tag / Icon | 1 |
| FIG-127 | Choice Row | Medium Badge Base | 1 |
| FIG-127 | Choice Row | Radio | 1 |
| FIG-129 | Address Card | Medium Badge Base | 1 |
| FIG-130 | Camera View | iPhone - Status Bar | 1 |
| FIG-130 | Camera View | Step Wizard | 1 |
| FIG-130 | Camera View | Tour Step Dot | 5 |
| FIG-130 | Camera View | ID Card | 1 |
| FIG-135 | Wallet Card | Card Finish | 1 |
| FIG-135 | Wallet Card | Card Wordmark | 1 |
| FIG-135 | Wallet Card | Card Chip | 1 |
| FIG-135 | Wallet Card | Platform Icons | 1 |
| FIG-136 | Bill Card | Logo Tile | 1 |
| FIG-136 | Bill Card | Companies Logo | 1 |
| FIG-137 | Card Option | Card Finish | 1 |
| FIG-137 | Card Option | Radio | 1 |
| FIG-138 | Design Tile | Wallet Card | 1 |
| FIG-138 | Design Tile | Card Finish | 1 |
| FIG-138 | Design Tile | Card Wordmark | 1 |
| FIG-138 | Design Tile | Card Chip | 1 |
| FIG-138 | Design Tile | Platform Icons | 1 |
| FIG-139 | Card Editor | Wallet Card | 1 |
| FIG-139 | Card Editor | Card Finish | 1 |
| FIG-139 | Card Editor | Card Wordmark | 1 |
| FIG-139 | Card Editor | Card Chip | 1 |
| FIG-139 | Card Editor | Platform Icons | 1 |
| FIG-140 | Method Option | Logo Tile | 1 |
| FIG-140 | Method Option | Companies Logo | 1 |
| FIG-140 | Method Option | Radio | 1 |
| FIG-141 | Chip Swatch | Card Chip | 1 |
| FIG-143 | Wallet Transaction | Teal Coin | 1 |
| FIG-143 | Wallet Transaction | Price Tag / Icon | 2 |
| FIG-148 | Wallet Promo | Logo Tile | 2 |
| FIG-148 | Wallet Promo | Companies Logo | 2 |
| FIG-150 | Logo Tile | Companies Logo | 1 |
| FIG-155 | Platform Mark | Platform Icons | 1 |
| FIG-156 | Shetab Tile | Platform Icons | 1 |
| FIG-152 | Tier Badge | Large Badge Base | 1 |
| FIG-153 | Catalog Header | Tier Badge | 1 |
| FIG-153 | Catalog Header | Large Badge Base | 1 |
| FIG-157 | Signed-in Account | Small Button | 1 |

## Flutter: پیاده‌سازی → پیاده‌سازی

| از | به | تعداد Call |
|---|---|---|
| DownloadGameRow | AppButton | 3 |
| GameActionRow | AppButton | 3 |
| AddressMapControls | AddressMapIconAction | 3 |
| AiSummaryCard | _QuietIcon | 3 |
| StudioCard | AppButton | 2 |
| HomeStreakCard | AppButton | 2 |
| _AppRow | AppButton | 2 |
| AccountWalletBody | AppButton | 2 |
| AddressMapFooter | AppButton | 2 |
| IdentityActionFooter | AppButton | 2 |
| SettingsActions | AppButton | 2 |
| GamesTourMessage | AppButton | 2 |
| _Tabs | _Tab | 2 |
| ShopInventoryTabs | ShopFilterChip | 2 |
| MissionRewardRow | _RewardPill | 2 |
| ShopReceipt | ShopMoneyIcon | 2 |
| HomeDiscoverSection | CollectionSection | 2 |
| LabeledDivider | _DividerStroke | 2 |
| MissionReceipt | _ReceiptValue | 2 |
| StudioCard | GamesItemImage | 2 |
| GamePlayProgressSection | _ProgressCard | 2 |
| PlayerHubInstalledGame | _Stat | 2 |
| IdentityDocumentChoices | _IdentityChoice | 2 |
| GameReviewAction | AppButton | 1 |
| ComingSoonCard | AppButton | 1 |
| FollowerPerk | AppButton | 1 |
| StudioEventCard | AppButton | 1 |
| _Bar | AppButton | 1 |
| MissionSponsoredQuest | AppButton | 1 |
| MissionTaskCard | AppButton | 1 |
| AccountMenuStatusView | AppButton | 1 |
| AddressMapPreview | AppButton | 1 |
| SettingsDeviceCard | AppButton | 1 |
| GameInfoRow | AppButton | 1 |
| ShopPhysicalPrizeCard | ShopGradientButton | 1 |
| StudioCard | AppBadge | 1 |
| GameActionRow | AppBadge | 1 |
| SponsoredGameCard | AppBadge | 1 |
| HomeDiscoverSection | AppBadge | 1 |
| HomeSponsoredCard | AppBadge | 1 |
| MissionSponsoredQuest | AppBadge | 1 |
| IdentityDocumentChoices | AppBadge | 1 |
| AccountStatus | AppStatusChip | 1 |
| _AppRow | MissionCardBadge | 1 |
| ShopPaymentMethodRow | ShopMethodBadge | 1 |
| MissionSponsoredQuest | MissionSourceTag | 1 |
| ShopDiscountField | AppTextField | 1 |
| AccountLimitOption | AppFilterChip | 1 |
| IdentityDocumentChoices | SettingsChoiceMark | 1 |
| SettingsRow | SettingsChoiceMark | 1 |
| LinkedServiceChoice | SettingsChoiceMark | 1 |
| SettingsRecoveryOption | SettingsChoiceMark | 1 |
| SettingsThemePicker | SettingsChoiceMark | 1 |
| ShopDeliveryRecipient | SettingsChoiceMark | 1 |
| AddressSavedCard | SettingsChoiceMark | 1 |
| ShopPaymentMethodRow | ShopSelectionMark | 1 |
| ProfilePreferenceRow | AppSwitch | 1 |
| SettingsRow | AppSwitch | 1 |
| ComingSoonCard | RewardBadge | 1 |
| GameCompactCard | RewardBadge | 1 |
| GameExpandCard | RewardBadge | 1 |
| StudioEventCard | RewardBadge | 1 |
| EventOfferCard | RewardBadge | 1 |
| LeaderboardRankRow | LeaderboardPointsTag | 1 |
| MissionPanel | MissionRewardRow | 1 |
| HomeStreakCard | _CoinTag | 1 |
| _CoinTag | HtmlCoinMark | 1 |
| ShopPhysicalPrizeCard | ShopMoneyIcon | 1 |
| DownloadGameRow | AppProgressBar | 1 |
| _AppRow | AppProgressBar | 1 |
| ShopPhysicalPrizeCard | AppProgressBar | 1 |
| MissionPanel | MissionProgressLine | 1 |
| ProfileAchievementRow | ProfileProgressTrack | 1 |
| _ProgressCard | _ProgressTrack | 1 |
| ReviewTile | _QuietIcon | 1 |
| _GamesBar | GamesSearchIcon | 1 |
| _ProgressCard | GamesItemAction | 1 |
| _ReviewStars | GamesItemAction | 1 |
| StudioCard | GamesItemAction | 1 |
| GameActionRow | GamesItemAction | 1 |
| ReelTile | GamesItemAction | 1 |
| SponsoredGameCard | GamesItemAction | 1 |
| StudioNewsRow | GamesItemAction | 1 |
| GamesTourSpotlight | _FocusPainter | 1 |
| TourSpotlight | _HolePainter | 1 |
| _GameDetailsBar | AppBarContent | 1 |
| _GamesBar | AppBarContent | 1 |
| GamesBackBar | AppBarContent | 1 |
| HomeAppBarContent | AppBarContent | 1 |
| _ShopAppBar | AppBarContent | 1 |
| AppNavigationItem | NavigationItemPresentation | 1 |
| GamePlayProgressSection | AppSectionHeader | 1 |
| HomeDiscoverSection | AppSectionHeader | 1 |
| MissionSponsoredQuest | AppSectionHeader | 1 |
| AccountLanguageBody | SettingsRow | 1 |
| ShopPhysicalPrizeCard | ShopPackDivider | 1 |
| ShopReceipt | _SummaryDivider | 1 |
| ShopReceipt | _SummaryValue | 1 |
| SettingsThemePicker | _ThemePreview | 1 |
| AccountAddressMapScreen | _MapPage | 1 |
| HomeStoryTile | _StoryRingPainter | 1 |
| HomeStreakCard | _Week | 1 |
| MissionTaskCard | MissionPanel | 1 |
| _AppRow | MissionSurfaceCard | 1 |
| MissionReadyQuestCard | MissionSurfaceCard | 1 |
| MissionSponsoredQuest | MissionSurfaceCard | 1 |
| MissionTaskCard | MissionSurfaceCard | 1 |
| StudioListedGame | GamesItemImage | 1 |
| DownloadGameRow | GamesItemImage | 1 |
| GameActionRow | GamesItemImage | 1 |
| ReelTile | GamesItemImage | 1 |
| SponsoredGameCard | GamesItemImage | 1 |
| StudioEventCard | GamesItemImage | 1 |
| StudioNewsRow | GamesItemImage | 1 |
| _LiveQuestCountdown | Countdown | 1 |
| QuestCard | Countdown | 1 |
| Countdown | _FlipDigit | 1 |
| FeaturedGameHero | HomeHeroBanner | 1 |
| _ProgressCard | _ProgressRing | 1 |
| FeaturedGameHero | GameInfoRow | 1 |
| GameExpandCard | GameInfoRow | 1 |
| QuestCard | GameInfoRow | 1 |
| GameActionRow | ChartRankMark | 1 |
| RatingSummary | _HistogramRow | 1 |
| GameReviewAction | _ReviewStars | 1 |
| HomeDiscoverSection | HomeSponsoredCard | 1 |
| ContinueAsCard | PlayerAvatar | 1 |
| _GamesBar | PlayerAvatar | 1 |
| HomeAppBarContent | PlayerAvatar | 1 |
| _ShopAppBar | PlayerAvatar | 1 |
| LeaderboardRankRow | PlayerAvatar | 1 |
| _RankingRows | LeaderboardRankRow | 1 |
| LeaderboardRankRow | _NameSkeleton | 1 |
| _RankingRows | _RaisedRank | 1 |
| ShopTransactionCard | _TransactionStatus | 1 |
| IdentityDocumentCameraSurface | _DocumentGuide | 1 |
| Countdown | _Dots | 1 |
| AccountWalletBody | _WalletDots | 1 |

