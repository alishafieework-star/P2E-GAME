# 04 — الگوهای پنهان، Inline و فریم‌های غیرکامپوننتی

## در Figma: فریم‌های تکرارشونده که کامپوننت نیستند
[واقعیت] از `evidence/figma-screens-en-v02.json` (EN Dark v0.2: 672 صفحه): Tour-Tip (۲۶۰ صفحه)، Modal Frame (۵۵)، Check Box (۴۶)، Search Box (۲۶)، Category Card (۷۴)، Pagination (۱۵۱)، Campaign Banner (۴۷)، Avatar (۷۸)، Laurel/Rate، Reward pill، Receipt Machine، Status timeline، Base Label Text Field جداشده (۳۰)، Filter Tabs، Games Slider، Sheet.
[واقعیت] چهار Set قدیمی خارج از ۱۵۷ هنوز در Shop استفاده می‌شوند: Small Fill Button - Dark Mode (۲۱۸)، Small Button - Dark Mode (۲۴)، Navigator Bar Container - Dark (۱۶)، Vertical Navigation Item - Dark (۶۰).

## در Flutter: کلاس‌های بدون نگاشت منطبق با این الگوها
| ID | الگو | وضعیت Figma | کلاس‌ها | لایه‌ها | Call site |
|---|---|---|---|---|---|
| HP-01 | Tour-Tip / Tour On / Navigator Buttons | "Figma frame (260 screens) |  not a component" | 13 | app feature:player_profile feature:tour shared/other |
| HP-02 | Modal Frame / Sheet | "Figma frame (55 + Sheet) |  not a component" | 35 | feature:games feature:home feature:missions feature:player_profile feature:shop DS |
| HP-03 | Check Box / Filter Check Boxes | "Figma frame (46) |  not a component" | 4 | feature:legal feature:player_profile DS |
| HP-04 | Search Box | "Figma frame (26) |  not a component" | 6 | feature:games feature:player_profile |
| HP-05 | Category Card | "Figma frame (74) |  not a component" | 6 | feature:games feature:missions feature:player_profile feature:shop |
| HP-06 | Pagination / Indicator | Figma frame (151); Pager Dots FIG-151 exists | 3 | feature:games feature:home | 3 |
| HP-07 | Campaign Banner | "Figma frame (47) |  not a component" | 4 | feature:auth feature:home feature:shop |
| HP-08 | Avatar | "Figma frame (78) |  not a component" | 6 | feature:auth feature:home feature:player_profile shared/widgets |
| HP-09 | Laurel / Rate (rating) | "Figma frames |  not components" | 7 | app feature:games feature:player_profile shared/widgets |
| HP-10 | Reward pill (48×22 r12) / coin value | Figma frame; Price Tag FIG-029/030 overlaps | 19 | feature:auth feature:missions feature:player_profile feature:shop shared/widgets | 28 |
| HP-11 | Receipt Machine | "Figma frame |  not a component" | 5 | feature:missions feature:shop |
| HP-12 | Status timeline / status chip | "Figma frame |  not a component" | 4 | feature:home feature:player_profile feature:shop |
| HP-13 | Filter Tabs (Chips) | Figma frame of 6 Chip instances | 7 | feature:missions feature:player_profile feature:shop DS | 14 |
| HP-14 | Games Slider / Reel pager | "Figma frame |  not a component" | 13 | feature:games feature:home feature:missions |
| HP-15 | Section error / empty / load failure | No Figma design (behaviour gap) | 3 | feature:missions feature:shop shared/widgets | 36 |
| HP-16 | Sheet host / surface | Overlaps HP-02 | 5 | feature:player_profile | 21 |

جزئیات هر کلاس: `data/hidden-patterns.csv`.

### برداشت‌ها
- [واقعیت] **Sheet:** AppSheet (DS، ۲۸ مصرف) کنار AccountSheetHost/AccountSheetSurface/ShopSheet و ۱۸ کلاس *Sheet محلی. [پیشنهاد] AppSheet Canonical؛ Surfaceهای محلی به Slot محتوا تبدیل شوند.
- [واقعیت] **Avatar:** AccountAvatar (L2) + AccountMenuAvatar، ProfileEditAvatar، _JourneyAvatar، _AvatarChoice، _Avatar(home). [کاندید] یک PlayerAvatar در L2.
- [واقعیت] **Reward / Coin:** ۱۹ کلاس (ShopCoin*، _CoinValue، ProfileInviteReward، MissionRewardButton…) کنار ۸ پیاده‌سازی موازی Price Tag. [پیشنهاد] همه زیر خانواده FAM-11.
- [واقعیت] **Reel pager** در games و home دو بار پیاده شده (_ReelPager×۲، ReelHeader/HomeReelHeader؛ DUP-010).
- [واقعیت] **Error/Empty:** SectionError (L2، ۲۴ مصرف) و MissionLoadFailure (۱۰) و _Failure (shop)؛ Figma طراحی ندارد (شکاف رفتاری، نه بصری).

## کلاس‌های پرمصرف بدون نگاشت Figma (≥۳ call site)
| کلاس | لایه | Call site | فرزندان |
|---|---|---|---|
| PressAction | DS | 95 |  |
| ElementIdentity | DS | 53 |  |
| SettingsGroupNote | feature:player_profile | 39 |  |
| PageScaffold | DS | 35 | PageMotionScope ElementIdentity UiIdentityScope PageBarMotion PageBodyMotion |
| SettingsGroup | feature:player_profile | 33 |  |
| ShopFrame | feature:shop | 28 | ElementIdentity UiIdentityScope |
| AppSheet | DS | 28 | _SheetMotion _SheetSlide UiIdentityScope ElementIdentity |
| SectionError | shared/widgets | 24 | AppButton |
| GameSurface | feature:games | 20 |  |
| AppShelf | DS | 20 | ElementIdentity UiIdentityScope |
| AccountGlyph | feature:player_profile | 19 |  |
| SettingsGroupsLayout | feature:player_profile | 14 |  |
| ButtonHitRegion | DS | 13 |  |
| AccountSheetHost | feature:player_profile | 12 | AppSheet |
| GamesItemText | feature:games | 10 |  |
| MissionLoadFailure | feature:missions | 10 | AppButton |
| TourTarget | shared/other | 9 |  |
| _AccountArtwork | feature:player_profile | 8 |  |
| IdentityEntryLayout | feature:player_profile | 7 | PageScaffold ProfileBackBar |
| PlayerHubBox | feature:player_profile | 7 |  |
| ShopSizeTransition | feature:shop | 7 |  |
| GamesCatalogContent | feature:games | 6 | _GamesBar TourLayoutScope SectionError _StudioWallpaper |
| IdentityCameraSourceAction | feature:player_profile | 6 | PressAction |
| SettingsPasswordTextLink | feature:player_profile | 6 | PressAction |
| ShopArtworkImage | feature:shop | 6 |  |
| ShopSheet | feature:shop | 6 | AppSheet |
| PageBodyMotion | DS | 6 | PageMotionScope |
| MissionFilterButton | feature:missions | 5 | AppButton |
| _Panel | feature:player_profile | 5 |  |
| AccountMenuAvatar | feature:player_profile | 5 | AccountAvatar |
| AccountSheetSurface | feature:player_profile | 5 | AppButton ButtonHitRegion |
| SettingsPasswordMessage | feature:player_profile | 5 |  |
| ShopPhysicalNoticeGroup | feature:shop | 5 |  |
| AccountAvatar | shared/widgets | 5 |  |
| AppBarScaffoldAdapter | DS | 5 |  |
| ButtonHitTarget | DS | 5 |  |
| _RailAction | feature:home | 4 |  |
| MissionRewardButton | feature:missions | 4 | MissionInactiveAction ElementIdentity UiIdentityScope PressAction |
| MissionInactiveAction | feature:missions | 4 |  |
| AccountControlIdentity | feature:player_profile | 4 | ElementIdentity UiIdentityScope |

[واقعیت] بعضی (PressAction، ElementIdentity، PageScaffold، ButtonHitRegion) زیرساخت هستند و نباید به Figma نگاشت شوند. فهرست کامل 455 کلاس: `data/unmapped-widget-classes.csv`.
