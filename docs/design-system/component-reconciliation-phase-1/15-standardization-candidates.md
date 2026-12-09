# 15 — نامزدهای استانداردسازی

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

> **همه موارد این گزارش پیشنهاد هستند، نه یافته وضعیت فعلی و نه تصمیم.** هیچ کامپوننتی ساخته، ادغام، جابه‌جا یا حذف نشد. هر پیشنهاد پیش از اجرا تصمیم مالک و ثبت در `decisions.md` لازم دارد.

## ۱. ادغام پیاده‌سازی‌های موازی (60)

| FIG | کامپوننت | نامزد استاندارد اولیه | تعداد پیاده‌سازی | نیاز | سطح پیشنهادی |
|---|---|---|---|---|---|
| FIG-001 | Small Fill Button | AppButton | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-002 | Medium Fill Button | AppButton | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-004 | Small Button | AppButton | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-005 | Medium Button | AppButton | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-010 | Small Badge Base | AppBadge | 6 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-011 | Medium Badge Base | AppBadge | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-012 | Large Badge Base | AppBadge | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-014 | Base Label Text Field | AppTextField | 5 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-015 | Base Password Field | AppPasswordField | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-016 | OTP Field | AppOtpField | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-019 | Media Thumbnail | GameMediaTile | 4 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-020 | Toast | ConfirmationToast | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-022 | Tabs | AppSegmentedTabs | 5 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-023 | Tab Item | AppSegmentedTabs | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-025 | Chip | AppFilterChip | 4 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-026 | Radio | AppRadioPresentation | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-028 | Radio Box | SettingsRecoveryOption | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-029 | Price Tag / Points | RewardPill | 8 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-030 | Price Tag / Icon | HtmlCoinMark | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-031 | Progress Bar | AppProgressBar | 6 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-032 | Icon Button | AddressMapIconAction | 6 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-034 | Tour Focus Ring | TourSpotlight | 4 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-033 | Tour Step Dot | _Progress | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-035 | App Bar Container | AppBarContent | 9 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-038 | Page Header | ProfilePageHeading | 6 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-039 | Section Header | AppSectionHeader | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-040 | Step Wizard | AddressSteps | 2 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-041 | List Item | SettingsRow | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-042 | List Item / Toggle | AccountToggleRow | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-052 | Divider | ShopHairline | 9 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-044 | Settings Row | SettingsRow | 4 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-045 | Details Card | AppKeyValueRow | 4 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-046 | Bottom CTA | AppStickyActionBar | 4 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-053 | Map | AccountAddressMapScreen | 3 | ادغام موازی‌ها | L1 یا L2 (نیاز به تصمیم F-006) |
| FIG-055 | Reel Card | HomeReelTile | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-058 | Quest Node | QuestProgress | 4 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-059 | Quest Segment | QuestProgress | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-060 | Mission Card | QuestCard | 6 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-061 | Mission Item | MissionPanelCard | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-063 | Timer | Countdown | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-068 | Game Compact Card | GameCompactCard | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-074 | Game Hero Card | HomeHeroBanner | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-077 | Game Row | GameActionRow | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-078 | Game List Row | DownloadGameRow | 4 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-080 | Studio Game Row | StudioListedGame | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-088 | Sponsored Game Card | SponsoredGameCard | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-101 | Leaderboard Row | LeaderboardRankRow | 4 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-102 | Shop Card | ShopPackCard | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-103 | Inventory Item | ShopOwnedItemCard | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-106 | Receipt Card | ShopReceipt | 4 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-122 | Menu Item | AccountMenuItem | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-123 | Stat Tile | AccountMenuStat | 6 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-124 | Achievement Row | ProfileAchievementRow | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-125 | My Game Row | ProfileGameRow | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-126 | Linked Account Row | SettingsLinkedCard | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-127 | Choice Row | IdentityDocumentChoices | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-128 | Verify Status | _VerificationStatus | 4 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-130 | Camera View | IdentityDocumentCameraSurface | 2 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-151 | Pager Dots | AppPageIndicator | 4 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |
| FIG-157 | Signed-in Account | PasswordAccountCard | 3 | ادغام موازی‌ها | Local یا L2 (نیاز به تصمیم) |

## ۲. تکمیل Variant

| RF | موضوع |
|---|---|
| RF-011 | Variant Gradient دکمه فقط در ShopGradientButton (Shop) وجود دارد؛ Gradient Icon Button هیچ پیاده‌سازی ندارد |
| RF-012 | صفحات App Bar «Store» و «Store Sub Page» فقط در _ShopAppBar پیاده شده‌اند |
| RF-013 | آیتم Navigator حالت Hover ندارد و برچسب Social در کد Leaderboard است |
| RF-014 | DownloadGameRow حالت Waiting ندارد |
| RF-015 | Inventory Item وضعیت Used و Activated ندارد |
| RF-016 | Shop Card نوع Voucher ندارد |
| RF-017 | Map Marker فقط Pin را پوشش می‌دهد و یک Marker رستری (D-283) دارد |
| RF-018 | Price Tag محورهای نوع‌دار Type×Size×Style ندارد و هشت پیاده‌سازی موازی دارد |

## ۳. استخراج از Inline، Embedded و Private

| FIG | کامپوننت | پیاده‌سازی فعلی |
|---|---|---|
| FIG-014 | Base Label Text Field | AppTextField, IdentityFormField, AddressInputField, ProfileDisplayNameField, ShopDiscountField |
| FIG-018 | Chat Composer | _AccountFollowupsState._support |
| FIG-023 | Tab Item | AppSegmentedTabs, _Tab, MissionGamesTabs._tab |
| FIG-029 | Price Tag / Points | RewardPill, RewardBadge, LeaderboardPointsTag, MissionRewardRow, _RewardPill, ShopPriceLine, _CoinTag, _PointsPill |
| FIG-032 | Icon Button | AddressMapIconAction, AccountMenuClose, _QuietIcon, _CircleIconButton, GamesSearchIcon, GamesItemAction |
| FIG-034 | Tour Focus Ring | TourSpotlight, GamesTourSpotlight, _FocusPainter, _HolePainter |
| FIG-033 | Tour Step Dot | _Progress, GamesTourMessage |
| FIG-043 | List Item / Radio | AccountLanguageBody, AppRadio |
| FIG-052 | Divider | ShopHairline, ShopPackDivider, ShopTicketDivider, _CoinDivider, _SummaryDivider, LabeledDivider, _Divider, _DividerStroke, _DestinationState._divider |
| FIG-044 | Settings Row | SettingsRow, _DestinationState._settingsRow, SettingsVolumeRow, _MenuRow |
| FIG-047 | Theme Option | SettingsThemePicker, _ThemePreview |
| FIG-053 | Map | AccountAddressMapScreen, _MapPage, AddressMapPreview |
| FIG-049 | Map Marker | AddressMapPin |
| FIG-058 | Quest Node | QuestProgress, _Marker, MissionQuestSteps, _Node |
| FIG-059 | Quest Segment | QuestProgress, _SegmentPaint, _Segment |
| FIG-063 | Timer | Countdown, _FlipDigit, _LiveQuestCountdown |
| FIG-068 | Game Compact Card | GameCompactCard, _GameCard |
| FIG-070 | Game Studio Block | StudioCard, _GamesSection |
| FIG-075 | Game Level Card | GamePlayProgressSection, _ProgressCard, _ProgressRing |
| FIG-078 | Game List Row | DownloadGameRow, ProfileGameRow, PlayerHubInstalledGame, _AppRow |
| FIG-081 | Top Chart Row | GameActionRow, ChartRankMark, GamesChartList |
| FIG-087 | Ad Section Header | HomeDiscoverSection, AppSectionHeader |
| FIG-089 | Sponsored Studio Card | StudioCard |
| FIG-092 | Campaign List Card | CampaignScreen |
| FIG-098 | Friend Avatar | PlayerAvatar |
| FIG-101 | Leaderboard Row | LeaderboardRankRow, _NameSkeleton, _RankingRows, _RaisedRank |
| FIG-122 | Menu Item | AccountMenuItem, _MenuRow |
| FIG-123 | Stat Tile | AccountMenuStat, _Stat, _Stat, StudioStat, ProfileInviteStats, PlayerHubStatArtwork |
| FIG-133 | Wallet Card (Legacy) | AccountWalletBody |
| FIG-127 | Choice Row | IdentityDocumentChoices, _IdentityChoice, ShopDeliveryRecipient |
| FIG-128 | Verify Status | _VerificationStatus, AccountStatus, AccountMenuStatusView, AppStatusChip |
| FIG-131 | ID Card | _DocumentGuide |
| FIG-146 | Balance Split | AccountWalletBody |

## ۴. تغییر سطح

7 مورد در گزارش ۱۰. مهم‌ترین‌ها: کامپوننت‌های DS فقط-Viewer (AppNavigationItem (1)، AppKeyValueRow (9)، AppStickyActionBar (3))، Local با مصرف چند Feature، و L2 با یک مصرف‌کننده (F-038).

## ۵. Token و شناسه

- مقادیر خام کامپوننت‌های DS (RF-021): AppSegmentedTabs، AppKeyValueRow، AppStatusChip، AppStickyActionBar، AppProgressBar.
- 75 کلاس عمومی بدون سازوکار شناسه (RF-022).
- ایجاد رجیستری componentId ↔ FIG ↔ Node ID فایل اصلی (F-036).

## ۶. موارد نیازمند تصمیم مالک

| RF | موضوع |
|---|---|
| RF-011 | Variant Gradient دکمه فقط در ShopGradientButton (Shop) وجود دارد؛ Gradient Icon Button هیچ پیاده‌سازی ندارد |
| RF-012 | صفحات App Bar «Store» و «Store Sub Page» فقط در _ShopAppBar پیاده شده‌اند |
| RF-013 | آیتم Navigator حالت Hover ندارد و برچسب Social در کد Leaderboard است |
| RF-018 | Price Tag محورهای نوع‌دار Type×Size×Style ندارد و هشت پیاده‌سازی موازی دارد |
| RF-023 | ۱۷ کامپوننت از ۲۲ کامپوننت Wallet پس از جست‌وجوی عمیق پیدا نشدند و هیچ تصمیم دامنه‌ای برای Wallet ثبت نشده است |
| RF-026 | 60 کامپوننت Figma بیش از یک پیاده‌سازی مستقل در Flutter دارند |
| RF-028 | تعریف سه سطح L1/L2/Local هنوز تصمیم ثبت‌شده ندارد؛ سطح پیشنهادی در گزارش ۱۰ فقط پیشنهاد است |

