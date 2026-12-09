# 10 — نقشه هدف مهاجرت

[پیشنهاد] هیچ کدام اجرا نشده است. 438 ردیف مهاجرت در `data/migration-targets.csv` (MIG-###): هر ردیف = یک call site از پیاده‌سازی موازی → Canonical، یا یک جزء داخلی بازسازی‌شده → فرزند Canonical.

| FIG | کامپوننت | Canonical (مقصد) | سطح هدف | موازی‌ها | Call site | ریسک |
|---|---|---|---|---|---|---|
| FIG-042 | List Item / Toggle | IMP-105 AccountToggleRow | Local | SettingsRow، ProfilePreferenceRow | 40 | HIGH |
| FIG-032 | Icon Button | IMP-067 AddressMapIconAction | L1 | AccountMenuClose، _QuietIcon، _CircleIconButton، GamesSearchIcon، GamesItemAction | 22 | HIGH |
| FIG-035 | App Bar Container | IMP-079 AppBarContent | L1 | HomeAppBarContent، _ShopAppBar، ProfileBackBar، GamesBackBar، AccountSubpageBar، _GameDetailsBar، _GamesBar، _Bar | 22 | HIGH |
| FIG-038 | Page Header | IMP-092 ProfilePageHeading | L1 | GamesPageIntro، MissionHeading، JourneyHeader، AuthIntro، IdentityIntroTitle | 21 | HIGH |
| FIG-029 | Price Tag / Points | IMP-050 RewardPill | L2 | RewardBadge، LeaderboardPointsTag، MissionRewardRow، _RewardPill، ShopPriceLine، _CoinTag، _PointsPill | 20 | HIGH |
| FIG-030 | Price Tag / Icon | IMP-058 HtmlCoinMark | L2 | ShopMoneyIcon | 17 | MEDIUM |
| FIG-044 | Settings Row | IMP-102 SettingsRow | L2 | _DestinationState._settingsRow، SettingsVolumeRow، _MenuRow | 13 | MEDIUM |
| FIG-122 | Menu Item | IMP-223 AccountMenuItem | L2 | _MenuRow | 11 | MEDIUM |
| FIG-026 | Radio | IMP-023 AppRadioPresentation | L1 | SettingsChoiceMark، ShopSelectionMark | 10 | HIGH |
| FIG-039 | Section Header | IMP-098 AppSectionHeader | L1 | MissionHeading | 10 | HIGH |
| FIG-052 | Divider | IMP-113 LabeledDivider | L1 | ShopHairline، ShopPackDivider، ShopTicketDivider، _CoinDivider، _SummaryDivider، _Divider، _DividerStroke، _DestinationState._divider | 10 | HIGH |
| FIG-031 | Progress Bar | IMP-061 AppProgressBar | L1 | MissionProgressLine، ProfileProgressTrack، PlayerHubProgress، _ProgressTrack، _DataProgress | 9 | HIGH |
| FIG-010 | Small Badge Base | IMP-003 AppBadge | L1 | AppStatusChip، MissionCardBadge، ShopMethodBadge، AccountMenuBadge، MissionSourceTag | 8 | HIGH |
| FIG-045 | Details Card | IMP-121 _SummaryValue | L2 | _ReceiptValue، _AboutFact | 8 | HIGH |
| FIG-014 | Base Label Text Field | IMP-010 AppTextField | L1 | IdentityFormField، AddressInputField، ProfileDisplayNameField، ShopDiscountField | 7 | HIGH |
| FIG-025 | Chip | IMP-040 AppFilterChip | L1 | ShopFilterChip، _ChartChipSlot، _IdeaPill | 7 | HIGH |
| FIG-060 | Mission Card | IMP-152 QuestCard | L2 | MissionTaskCard، MissionReadyQuestCard، MissionPanel، MissionStoryCard | 7 | MEDIUM |
| FIG-106 | Receipt Card | IMP-217 ShopReceipt | L2 | ShopReceiptPaper، ShopPhysicalReceipt، MissionReceipt | 7 | MEDIUM |
| FIG-123 | Stat Tile | IMP-224 AccountMenuStat | L2 | _Stat، _Stat، StudioStat، ProfileInviteStats | 7 | MEDIUM |
| FIG-020 | Toast | IMP-029 ConfirmationToast | L1 | AppToast، SettingsPasswordToast | 6 | HIGH |
| FIG-001 | Small Fill Button | IMP-001 AppButton | L1 | ShopGradientButton | 5 | HIGH |
| FIG-002 | Medium Fill Button | IMP-001 AppButton | L1 | ShopGradientButton | 5 | HIGH |
| FIG-004 | Small Button | IMP-001 AppButton | L1 | ShopGradientButton | 5 | HIGH |
| FIG-005 | Medium Button | IMP-001 AppButton | L1 | ShopGradientButton | 5 | HIGH |
| FIG-046 | Bottom CTA | IMP-126 SettingsActions | L2 | IdentityActionFooter، _DestinationState._sheetActions | 5 | LOW |
| FIG-015 | Base Password Field | IMP-016 AppPasswordField | L1 | SettingsPasswordField | 4 | MEDIUM |
| FIG-022 | Tabs | IMP-033 AppSegmentedTabs | L1 | MissionGamesTabs، ShopInventoryTabs، SourceLegalTabs، _Tabs | 4 | HIGH |
| FIG-078 | Game List Row | IMP-182 DownloadGameRow | L2 | ProfileGameRow، PlayerHubInstalledGame، _AppRow | 4 | HIGH |
| FIG-101 | Leaderboard Row | IMP-204 LeaderboardRankRow | L2 | _RankingRows، _RaisedRank | 4 | HIGH |
| FIG-012 | Large Badge Base | IMP-003 AppBadge | L1 | UsernameStatusBadge | 3 | HIGH |
| FIG-019 | Media Thumbnail | IMP-025 GameMediaTile | L1 | ShopPhysicalMedia، ShopPrizeMediaSlider | 3 | MEDIUM |
| FIG-028 | Radio Box | IMP-047 SettingsRecoveryOption | L2 | AccountLimitOption، LinkedServiceChoice | 3 | LOW |
| FIG-058 | Quest Node | IMP-146 QuestProgress | L2 | MissionQuestSteps، _Node | 3 | MEDIUM |
| FIG-102 | Shop Card | IMP-208 ShopPackCard | Local | ShopPhysicalPrizeCard | 3 | LOW |
| FIG-151 | Pager Dots | IMP-246 AppPageIndicator | L1 | _Dots، _Dots، _WalletDots | 3 | HIGH |
| FIG-016 | OTP Field | IMP-018 AppOtpField | L1 | SettingsPasswordOtp | 2 | HIGH |
| FIG-023 | Tab Item | IMP-033 AppSegmentedTabs | L1 | _Tab، MissionGamesTabs._tab | 2 | MEDIUM |
| FIG-059 | Quest Segment | IMP-146 QuestProgress | L2 | _Segment | 2 | MEDIUM |
| FIG-127 | Choice Row | IMP-235 IdentityDocumentChoices | L2 | ShopDeliveryRecipient | 2 | MEDIUM |
| FIG-157 | Signed-in Account | IMP-251 PasswordAccountCard | L2 | ContinueAsCard، AccountSwitcherRow | 2 | MEDIUM |
| FIG-011 | Medium Badge Base | IMP-003 AppBadge | L1 | AppStatusChip | 1 | HIGH |
| FIG-034 | Tour Focus Ring | IMP-073 TourSpotlight | L1 | GamesTourSpotlight | 1 | LOW |
| FIG-033 | Tour Step Dot | IMP-077 _Progress | L1 | GamesTourMessage | 1 | LOW |
| FIG-053 | Map | IMP-130 AccountAddressMapScreen | Local | AddressMapPreview | 1 | LOW |
| FIG-055 | Reel Card | IMP-138 HomeReelTile | L2 | ReelTile | 1 | MEDIUM |
| FIG-063 | Timer | IMP-160 Countdown | L2 | _LiveQuestCountdown | 1 | LOW |
| FIG-068 | Game Compact Card | IMP-164 GameCompactCard | L2 | _GameCard | 1 | HIGH |
| FIG-077 | Game Row | IMP-180 GameInfoRow | L2 | MissionGameRow | 1 | HIGH |
| FIG-080 | Studio Game Row | IMP-178 StudioListedGame | Local | GameActionRow | 1 | LOW |
| FIG-088 | Sponsored Game Card | IMP-196 SponsoredGameCard | L2 | HomeSponsoredCard | 1 | MEDIUM |
| FIG-103 | Inventory Item | IMP-211 ShopOwnedItemCard | Local | ShopPointsInventory | 1 | LOW |
| FIG-124 | Achievement Row | IMP-230 ProfileAchievementRow | Local | PlayerHubAchievement | 1 | LOW |
| FIG-125 | My Game Row | IMP-183 ProfileGameRow | Local | PlayerHubInstalledGame | 1 | LOW |
| FIG-126 | Linked Account Row | IMP-233 SettingsLinkedCard | Local | LinkedServiceChoice | 1 | LOW |
| FIG-130 | Camera View | IMP-242 IdentityDocumentCameraSurface | Local | IdentityFaceCameraSurface | 1 | LOW |
| FIG-074 | Game Hero Card | IMP-173 HomeHeroBanner | Local | FeaturedGameHero | 0 | LOW |

## معیار ریسک
HIGH: بیش از ۲۰ call site یا ≥۳ فیچر؛ MEDIUM: بیش از ۵ یا ۲ فیچر؛ LOW: بقیه. Golden موجود ریسک را کم نمی‌کند چون Baselineها تأیید طراحی نشده‌اند.

## نکته‌های مهاجرت
- [واقعیت] Canonical بعضی کامپوننت‌ها سطح پایین‌تر از هدف دارد (مثلاً Icon Button: AddressMapIconAction محلی؛ Page Header: ProfilePageHeading). اقدام: «PROMOTE»؛ یعنی ابتدا ساخت/ارتقای نسخه L1/L2 با Identity و Token استاندارد، سپس مهاجرت.
- [فرضیه] برای Icon Button، پایه احتمالی AppButton حالت Icon-only (FIG-007…009) است.
