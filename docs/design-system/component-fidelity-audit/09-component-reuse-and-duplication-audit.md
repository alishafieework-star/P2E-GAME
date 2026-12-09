<div dir="rtl">

# 09 — ممیزی استفاده مجدد و تکرار

**روش:** نامزدها بر اساس نقش و نام از اسکن ایستا انتخاب شدند و فایل‌ها خوانده شدند. **شباهت بصری با رندر تأیید نشده است.** برچسب DUPLICATE_IMPLEMENTATION یعنی «چند ویجت یک Main Component فیگما را پیاده می‌کنند»، نه لزوماً اینکه کدشان یکی است.

## 1. پیاده‌سازی‌های موازی (F-015)

| الگو (Figma) | پیاده‌سازی‌ها | تعداد | پیشنهاد مالک نهایی |
|---|---|---|---|
| Toast `19845:288` | ConfirmationToast (shared)، AppToast (auth)، SettingsPasswordToast (player_profile) | 3 | L1 AppToast (F-013) |
| Tabs `19875:200` | AppSegmentedTabs، MissionGamesTabs، ShopInventoryTabs، SourceLegalTabs | 4 | L1 (F-014) |
| Progress Bar `19882:62` | AppProgressBar، MissionProgressLine، ProfileProgressTrack، PlayerHubProgress | 4 | L1 (F-018) |
| Price Tag `20078:366` | RewardBadge، RewardPill، LeaderboardPointsTag، MissionRewardRow، ShopPriceLine | 5 | L1 (F-019) |
| Chip | AppFilterChip، ShopFilterChip | 2 | L1 |
| Radio | AppRadio (بلااستفاده)، SettingsChoiceMark، ShopSelectionMark | 3 | L1 AppRadio (F-016) |
| Page Header | ProfilePageHeading، GamesPageIntro، MissionHeading | 3 | L2 |
| List Item / Toggle و Settings Row | AccountToggleRow، ProfilePreferenceRow، SettingsVolumeRow | 3 | L2 (F-022) |
| Divider | ShopHairline، ShopPackDivider، LabeledDivider | 3 | L1 |
| Game List Row | DownloadGameRow، ProfileGameRow، PlayerHubInstalledGame | 3 | L2 |
| App Bar / Back bar | AppBarContent، HomeAppBarContent، ProfileBackBar، GamesBackBar، AccountSubpageBar | 5 | L1 + Variant (F-021) |
| Icon Button | ProfileBackBar plate، AddressMapIconAction، AccountMenuClose | 3 | L1 (Icon Button System) |
| Stat Tile | AccountMenuStat، ProfileStatsCard | 2 | Local یا L2 |
| Reel Card | HomeReelTile، ReelTile | 2 | L2 |
| Sponsored Game Card | SponsoredGameCard، HomeSponsoredCard | 2 | L2 |
| Signed-in Account | AccountSwitcherRow، ContinueAsCard، PasswordAccountCard | 3 | L2 |
| Achievement / My Game Row | ProfileAchievementRow + PlayerHubAchievement؛ ProfileGameRow + PlayerHubInstalledGame | 2+2 | Local (یک Feature) |

**جمع:** حدود 50 ویجت در 17 الگو، که می‌توانند به 17 کامپوننت تبدیل شوند. عدد دقیق به تأیید بصری بستگی دارد.

## 2. سطح لمسی تکراری (F-033)

حدود 40 مورد `TextButton.styleFrom` در فولدرهای widgets، در کنار PressAction در DS با 95 استفاده. یکسانی Press feedback (D-136) بین این دو مسیر تأیید نشد. GestureDetector و InkWell: 48 مورد در 40 فایل.

## 3. کامپوننت‌های بلااستفاده (F-016)

| کامپوننت | سطح | استفاده در محصول | ملاحظه |
|---|---|---|---|
| AppKeyValueRow | L1 | 0 | ShopReceipt نقش Details Card را دارد |
| AppRadio، AppRadioGroup | L1 | 0 | SettingsChoiceMark و ShopSelectionMark جایگزین شده‌اند |
| AppStickyActionBar | L1 | 0 | IdentityActionFooter جایگزین شده |
| AppNavigationItem | L1 | 0 مستقیم | داخل AppNavigationBar ساخته می‌شود، پس احتمالاً مشکلی نیست |
| AppIcon | L1 | 0 (False positive) | از طریق AssetAppIcon |
| FeaturedGameHero، GameRoutePlaceholder، PlayerHubScreen | Local screen | 0 | |
| MissionStoryCard، AddressKindChoices، HapticStrengthChoices، ShopSurfaceButton، ShopTicketDivider، ShopPlusBenefit، ShopPlusHero، ShopPlusPlan، ShopPriceLine | Local widget | 0 | |
| AuthenticatedPlayerPage | shared/other | 0 | |
| DetailPlaceholder | app | 0 | |

**جمع:** 20 ویجت عمومی با 0 استفاده در محصول. 2 مورد احتمالاً False positive هستند (AppIcon و AppNavigationItem)، پس 18 مورد واقعی باقی می‌ماند. روش شمارش (Regex) tear-off را نمی‌بیند.

## 4. COMPONENT_NOT_REUSED

جاهایی که کامپوننت DS وجود دارد ولی Feature چیز دیگری ساخته است:

- AppRadio در برابر SettingsChoiceMark و ShopSelectionMark
- AppStickyActionBar در برابر IdentityActionFooter
- AppKeyValueRow در برابر ShopReceipt rows
- AppTextField در برابر TextField مستقیم (F-032)
- AppProgressBar در برابر 3 ویجت Progress محلی

</div>
