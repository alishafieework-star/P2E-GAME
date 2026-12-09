# 05 — استراتژی استانداردسازی کامپوننت‌ها (خانواده به خانواده)

داده کامل: [data/family-strategy.csv](data/family-strategy.csv). این جدول را `evidence/scripts/family.js` از رجیستری ممیزی نهایی و dedupe همین Plan می‌سازد.
شماره call siteها **یکتا** هستند (۳۰۷ کل، [migration-dedup.json](data/migration-dedup.json)). یک call site ممکن است در چند خانواده شمرده شود، اگر چند FIG را پوشش دهد.

## ۱. قاعده تصمیم برای هر خانواده
انتخاب‌های مجاز (به ترتیب ترجیح):
1. **KEEP:** درست است.
2. **KEEP_FIX:** Canonical درست است ولی Token، Identity یا Variant اصلاح لازم دارد.
3. **EXTEND:** Variant یا State جاافتاده به Canonical اضافه می‌شود.
4. **MERGE:** موازی DUPLICATE به Canonical می‌رود (ADR-DS-08).
5. **WRAP:** Wrapper دامنه روی Canonical می‌ماند و فقط Canonical را می‌سازد.
6. **MOVE_LEVEL / PROMOTE:** تغییر سطح طبق ADR-DS-02.
7. **CREATE:** فقط وقتی هیچ پیاده‌سازی قابل ارتقا وجود ندارد یا Canonical فعلی دامنه‌دار است و نمی‌توان آن را عمومی کرد.
8. **DELETE_LEGACY:** فقط بعد از مهاجرت کامل، صفر مصرف و پاس شدن Gateها.
9. **DEFER:** محدوده محصول.

## ۲. جدول خانواده‌ها

### Wave A — L1 (فاز 4)
مجموع: 16 خانواده، 68 موازی، 185 call site (با هم‌پوشانی بین خانواده‌ها)، 10 جزء درونی تأییدنشده.

| # | خانواده | سطح هدف | Canonical تأییدشده | عملیات | موازی / call site | درونی (canon/rebuilt/unverified) | یادداشت | پیوند |
|---|---|---|---|---|---|---|---|---|
| 1 | FAM-01 Buttons | L1 | AppButton (L1) — keep | KEEP_FIX + MERGE | 1 / 5 | 0/0/0 از 0 | حذف پارامترهای رنگ آزاد به‌نفع Enum tone (F-010/F-030)؛ Press از engineering JSON؛ Token دکمه به tokens/components/button؛ ShopGradientButton → AppButton tone=gradient فقط اگر Master دارد وگرنه Variant extension ثبت‌شده (D-164 بازسنجی) | BL-006..009, F-010, F-030, RF-011 |
| 2 | FAM-02 Icon Buttons | L1 | CR-01: AppIconButton جدید = Facade نازک روی AppButton icon-only (به‌جای AddressMapIconAction محلی) | CREATE(facade) + MERGE | 5 / 22 | 0/0/0 از 0 | ۵ پیاده‌سازی محلی (AccountMenuClose، _QuietIcon، _CircleIconButton، GamesSearchIcon، GamesItemAction) و AddressMapIconAction به Facade مهاجرت؛ Facade ظاهر نمی‌سازد | BL-023, BL-032, F-013 |
| 3 | FAM-03 Badges | L1 | AppBadge (L1) — keep; AppStatusChip ادغام | KEEP_FIX + EXTEND + MERGE | 6 / 11 | 0/0/0 از 0 | محور Icon mode (none/outline) با Master تطبیق؛ AppStatusChip به Variant یا Wrapper نازک؛ ۵ Badge محلی (Mission/Shop/AccountMenu/MissionSource/Username) مهاجرت | BL-010..012, F-008, F-009 |
| 4 | FAM-12 Progress Bar | L1 | AppProgressBar (L1) — keep | KEEP_FIX + MERGE | 5 / 9 | 0/0/0 از 0 | جداکردن reelProgress (games token) به Variant یا Slot؛ ۵ Track محلی مهاجرت | BL-022 |
| 5 | FAM-17 Divider (FIG-052, sub-family of FAM-17) | L1 | CR-02: AppDivider جدید در L1 (LabeledDivider در Auth می‌ماند به‌عنوان Wrapper، D-067) | CREATE + MERGE | 7 / (in FAM-17) | — | Divider ساده و Labeled از Master؛ ۷ Divider محلی Shop/Summary/Coin مهاجرت | BL-035, D-067 |
| 6 | FAM-08 Media Thumbnail | L1 | CR-03: AppThumbnail جدید در L1 (GameMediaTile → Wrapper دامنه) | CREATE + WRAP + MERGE | 2 / 3 | 0/0/0 از 0 | FIG-062 Thumbnail و FIG-019 Media Thumbnail؛ ShopPhysicalMedia و ShopPrizeMediaSlider به Thumbnail | BL-016, BL-031 |
| 7 | FAM-09 Toast and Notification | L1 | CR-04: AppToast در L1 (ConfirmationToast L2 → ادغام در L1؛ AppToast محلی همنام حذف) | MOVE_LEVEL + MERGE | 2 / 6 | 0/0/0 از 1 | Notification (FIG-021) Variant همان Toast؛ ShopPhysicalNotice بازبینی | BL-017 |
| 8 | FAM-07 Chips | L1 | AppFilterChip (L1) — keep | KEEP_FIX + MERGE | 3 / 7 | 0/0/0 از 0 | جداکردن Chart-chip از games token؛ ShopFilterChip (D-164) بازسنجی با Master؛ _IdeaPill مهاجرت | BL-020, D-164 |
| 9 | FAM-06 Switch and Toggle rows | L1 + Local | AppSwitch (L1) — keep؛ AccountToggleRow محلی | KEEP_FIX + MERGE | 2 / 40 | 2/0/1 از 3 | AppSwitch از GamesComponentMetrics جدا؛ ردیف Toggle در FAM-17 حل می‌شود | BL-067 |
| 10 | FAM-05 Radio, Choice and Theme selection | L1 + L2 + Local | AppRadio/AppRadioPresentation (L1)؛ Radio Box و Choice Row → L2 ChoiceOption | KEEP_FIX + PROMOTE_L2 + MERGE | 5 / 15 | 5/2/4 از 16 | SettingsChoiceMark و ShopSelectionMark به AppRadioPresentation؛ SettingsRecoveryOption/AccountLimitOption/LinkedServiceChoice/IdentityDocumentChoices یک L2 ChoiceOption؛ Theme Picker محلی | BL-021, BL-036, BL-058 |
| 11 | FAM-04 Text Fields | L1 | AppTextField / AppPasswordField / AppOtpField (L1) — keep | KEEP_FIX + MERGE | 6 / 13 | 0/0/0 از 1 | shop-discount و AuthEntry token از L1 خارج (Slot)؛ IdentityFormField/AddressInputField/ProfileDisplayNameField/SettingsPassword* مهاجرت؛ Chat Composer NF → ADR-DS-12 | BL-013..015, F-020 |
| 12 | FAM-10 Tabs and Segmented Control | L1 | AppSegmentedTabs (L1) — keep؛ Segmented Control از Master Set جدا | KEEP_FIX + EXTEND + MERGE | 6 / 6 | 1/2/0 از 5 | ۴ Tabs محلی (MissionGames/ShopInventory/SourceLegal/_Tabs) مهاجرت | BL-018, BL-019 |
| 13 | FAM-13 Steps, Tour and Pager | L1 + L2 | CR-05: AppPageIndicator (L1) برای Dots و Tour Step Dot؛ CR-06: AppTourSpotlight در L1 (TourSpotlight فعلی ارتقا)؛ Step Wizard → L2 | PROMOTE_L1 + MERGE | 5 / 5 | 0/0/1 از 1 | GamesTourSpotlight و _Progress مهاجرت؛ AddressSteps → L2 StepWizard؛ IdentityFlowForm بازبینی | BL-024, BL-025, BL-030, BL-033, BL-034, BL-039 |
| 14 | FAM-14 App Bar | L1 | AppBarContent (L1) — keep | KEEP_FIX + MERGE | 8 / 22 | 0/6/3 از 9 | bookmarkBadge (games) به Slot؛ ۸ AppBar محلی مهاجرت؛ Chrome cap 1.3 حفظ | BL-026, F-021 |
| 15 | FAM-15 Navigator Bar | L1 | AppNavigationBar / AppNavigationItem (L1) — keep | KEEP_FIX | 0 / 0 | 0/0/1 از 2 | فقط Identity و Token مرجع؛ ریسک کم | — |
| 16 | FAM-16 Page and Section Headers | L1 | CR-07: AppPageHeader جدید در L1 (ProfilePageHeading → حذف پس از مهاجرت)؛ AppSectionHeader (L1) keep | CREATE + MERGE | 5 / 21 | 1/1/0 از 2 | GamesPageIntro/MissionHeading/JourneyHeader/AuthIntro/IdentityIntroTitle مهاجرت؛ Ad Section Header Variant یا Slot | BL-027, BL-028 |

### Wave B — L2 (فاز 5)
مجموع: 9 خانواده، 55 موازی، 117 call site (با هم‌پوشانی بین خانواده‌ها)، 46 جزء درونی تأییدنشده.

| # | خانواده | سطح هدف | Canonical تأییدشده | عملیات | موازی / call site | درونی (canon/rebuilt/unverified) | یادداشت | پیوند |
|---|---|---|---|---|---|---|---|---|
| 1 | FAM-11 Price Tag (Points / Icon) | L2 | RewardPill (L2) برای Points و HtmlCoinMark (L2) برای Icon — keep؛ یکی‌سازی در یک خانواده PriceTag | KEEP_FIX + MERGE | 8 / 37 | 1/4/3 از 8 | اولین L2 چون فرزند ۵ خانواده است؛ RewardBadge، LeaderboardPointsTag، MissionRewardRow، _RewardPill، ShopPriceLine، _CoinTag، ShopMoneyIcon مهاجرت؛ Token به lib/shared/tokens | BL-037, BL-038 |
| 2 | FAM-17 List, Settings and Menu rows | L2 + Local | SettingsRow → L2 ListRow (با Slotهای Leading/Trailing: Switch، Radio، Chevron، Badge)؛ AccountMenuItem → Variant | PROMOTE_L2 + MERGE | 13 / 24 | 1/5/12 از 19 | List Item NONSTANDARD → همان ListRow؛ Device و Linked Account محلی می‌مانند ولی روی ListRow | BL-029, BL-040, BL-056, BL-075 |
| 3 | FAM-18 Details, Receipt and Bottom CTA | L2 | CR-08: AppKeyValueRow (L1) پایه Details؛ DetailsCard L2 روی آن (_SummaryValue خصوصی کنار گذاشته)؛ AppStickyActionBar (L1) برای Bottom CTA | PROMOTE_L2 + MERGE | 9 / 20 | 2/3/4 از 10 | Receipt (ShopReceipt) → L2 ReceiptCard با Paper؛ MissionReceipt مهاجرت؛ SettingsActions/IdentityActionFooter → AppStickyActionBar | BL-041, BL-042, BL-054 |
| 4 | FAM-21 Mission Card and Quest | L2 + Local | QuestCard → L2 MissionCard؛ QuestProgress و Countdown → L2 | PROMOTE_L2 + MERGE | 8 / 13 | 5/16/14 از 50 | MissionTaskCard/ReadyQuest/Panel/Story ادغام؛ Mission Item استخراج نمی‌شود مگر شرط ADR-DS-07؛ NF Requirements → فقط وقتی فیچر بخواهد؛ FIG-067 OOS؛ D-193 بازسنجی | BL-044..047, D-193 |
| 5 | FAM-22 Game cards | L2 + Local | GameCompactCard، GameExpandCard، SponsoredGameCard → L2 (جایگزینی بخشی D-017/D-101)؛ بقیه Local | PROMOTE_L2 + MERGE | 3 / 2 | 6/2/4 از 19 | Home و Onboarding و Settings مصرف‌کننده؛ HomeSponsoredCard و _GameCard مهاجرت؛ Hero/Level/Studio محلی | BL-048, BL-049, BL-052, BL-069 |
| 6 | FAM-23 Game rows | L2 + Local | GameInfoRow (L2) keep؛ DownloadGameRow → L2 GameListRow | PROMOTE_L2 + MERGE | 4 / 6 | 6/14/3 از 23 | ProfileGameRow/PlayerHubInstalledGame/_AppRow/MissionGameRow مهاجرت؛ Chart/Bookmark روی GameActionRow محلی | BL-050, BL-051, BL-070, BL-074 |
| 7 | FAM-27 Leaderboard | L2 | LeaderboardRankRow (L2) — keep | KEEP_FIX + MERGE | 2 / 4 | 0/0/2 از 4 | _RankingRows و _RaisedRank مهاجرت | BL-053 |
| 8 | FAM-30 Profile, Stats and Identity verification | L2 + Local | AccountMenuStat → L2 StatTile؛ Verify Status → AppBadge/AppStatusChip Variant | PROMOTE_L2 + MERGE | 6 / 9 | 0/4/4 از 12 | ۵ Stat محلی مهاجرت؛ Camera و ID Card محلی؛ کار هم‌زمان Settings phase-08 (D-376) باید اول Merge شود | BL-057, BL-073, BL-076 |
| 9 | FAM-32 Signed-in Account | L2 | PasswordAccountCard → L2 SignedInAccountCard | PROMOTE_L2 + MERGE | 2 / 2 | 0/3/0 از 3 | ContinueAsCard (Auth) و AccountSwitcherRow (Settings) مهاجرت | BL-059 |

### Wave C — Local (فاز 6)
مجموع: 5 خانواده، 4 موازی، 6 call site (با هم‌پوشانی بین خانواده‌ها)، 13 جزء درونی تأییدنشده.

| # | خانواده | سطح هدف | Canonical تأییدشده | عملیات | موازی / call site | درونی (canon/rebuilt/unverified) | یادداشت | پیوند |
|---|---|---|---|---|---|---|---|---|
| 1 | FAM-19 Map and Address | Local + L2 | AddressSavedCard (L2) keep؛ Map/Marker/Control محلی | KEEP_FIX | 1 / 1 | 0/1/1 از 3 | AddressMapIconAction به AppIconButton (FAM-02)؛ Callout NF | BL-068 |
| 2 | FAM-20 Home modules | Local + L2 | HomeReelTile → L2 ReelTile (Home + Games)؛ بقیه Local | PROMOTE_L2(1) + KEEP | 1 / 1 | 2/3/8 از 14 | ReelTile محلی مهاجرت؛ Progress درونی به AppProgressBar | BL-043 |
| 3 | FAM-24 Ratings and Reviews | Local | همه Local — keep | KEEP_FIX | 0 / 0 | 1/1/0 از 2 | فقط اجزای درونی (Stars، Progress) و Identity | — |
| 4 | FAM-25 Campaign cards | Local + L2 | EventOfferCard (L2) keep؛ MissionCampaignBanner Local | KEEP_FIX | 0 / 0 | 0/0/0 از 2 | Campaign List Card NF | — |
| 5 | FAM-28 Shop cards and transactions | Local | Shop cards همه Local — keep | KEEP_FIX + INNER | 2 / 4 | 0/7/4 از 22 | اجزای درونی: Price Tag، Badge، Radio، Divider از canonical؛ Wallet Transaction NONSTANDARD → ADR-DS-12 | BL-071, BL-072 |

### خارج از فازهای اجرایی (ADR-DS-12)

| # | خانواده | سطح هدف | Canonical تأییدشده | عملیات | موازی / call site | درونی (canon/rebuilt/unverified) | یادداشت | پیوند |
|---|---|---|---|---|---|---|---|---|
| — | FAM-26 Social | Local + L2 | — (NIY؛ PlayerAvatar L2 موجود) | DEFER | 0 / 0 | 0/0/0 از 1 | ADR-DS-12: ساخت هم‌زمان با فیچر Social | BL-079 |
| — | FAM-29 Support and Chat | Local + L2 | — (NIY؛ D-232/D-235) | DEFER | 0 / 0 | 0/0/0 از 3 | ADR-DS-12؛ Chat bubble موجود در Shop محلی می‌ماند | BL-055 |
| — | FAM-31 Wallet and Payment cards | Local | — (۱۷ NF؛ فیچر Wallet ندارد) | DEFER | 0 / 0 | 0/1/0 از 21 | ADR-DS-12؛ AccountWalletBody Legacy تا تصمیم مالک (OD-04) | BL-078 |

## ۳. اصلاح Canonicalهای ممیزی نهایی (CR)
ممیزی نهایی Canonical را با امتیاز خودکار انتخاب کرد. در نه مورد، این انتخاب با قانون سطح سازگار نیست. Plan انتخاب را این‌طور اصلاح می‌کند (هر مورد در چرخه خانواده با Master دوباره سنجیده می‌شود):

| CR | FIG | Canonical ممیزی | مشکل | Canonical هدف |
|---|---|---|---|---|
| CR-01 | FIG-032 Icon Button | AddressMapIconAction (Local) | L1 نمی‌تواند به Local وابسته باشد | AppIconButton (Facade روی AppButton icon-only؛ FIG-007..009 هم همین را دارند) |
| CR-02 | FIG-052 Divider | LabeledDivider (Auth، D-067) | تک‌مالک Auth است ولی ۷ Divider دیگر دارد | AppDivider در L1؛ LabeledDivider Wrapper در Auth |
| CR-03 | FIG-019 Media Thumbnail | GameMediaTile (Local) | دامنه‌دار (game) | AppThumbnail در L1؛ GameMediaTile Wrapper |
| CR-04 | FIG-020 Toast | ConfirmationToast (L2) | سطح هدف L1 است | AppToast در L1 (منتقل‌شده از ConfirmationToast) |
| CR-05 | FIG-033 Tour Step Dot | _Progress (خصوصی) | کلاس خصوصی نمی‌تواند Canonical باشد | AppPageIndicator (L1، موجود) |
| CR-06 | FIG-034 Tour Focus Ring | TourSpotlight (Local) | سطح هدف L1 است | AppTourSpotlight (ارتقای TourSpotlight؛ Painterها همراهش) |
| CR-07 | FIG-038 Page Header | ProfilePageHeading (L2) | سطح هدف L1؛ نام دامنه‌دار | AppPageHeader در L1 |
| CR-08 | FIG-045 Details Card | _SummaryValue (خصوصی) | خصوصی؛ AppKeyValueRow در L1 موجود است | L2 DetailsCard روی AppKeyValueRow |
| CR-09 | FIG-046 Bottom CTA | SettingsActions (Local) | AppStickyActionBar در L1 موجود است | AppStickyActionBar |

با این اصلاح، **CREATE واقعی فقط ۴ مورد** است: AppIconButton (Facade)، AppDivider، AppThumbnail و AppPageHeader. بقیه موارد Promote یا Move هستند.

## ۴. چرخه هر خانواده (همان ترتیب برای همه)
1. **Re-scan:** اسکنر رجیستری روی HEAD اجرا می‌شود و call siteها، موازی‌ها و Inner partها به‌روز می‌شوند (حل محدودیت «Call siteها تا HEAD»).
2. **Contract header:** شامل محورها، Stateها، Tokenها، سطح، allowedWrappers و masterSetIds (ADR-DS-05).
3. **طبقه‌بندی موازی‌ها:** هر موازی DUPLICATE، WRAPPER، SANCTIONED یا DIFFERENT می‌شود (ADR-DS-08). Inner partهای `NOT_FOUND` و `SLOT_POSSIBLE` با رندر بررسی می‌شوند.
4. **اصلاح یا توسعه Canonical** با Token و Identity مرجع. G-VIS باید مقابل Master پاس شود.
5. **مهاجرت:** هر PR یک فیچر را پوشش می‌دهد. G-ARCH، G-VIS و G-BEH باید پاس شوند.
6. **حذف Legacy:** بعد از صفر شدن مصرف.
7. **Ratchet:** شمارش‌های Checker برای آن خانواده قفل می‌شوند.

## ۵. مسیر اصلاح برای هر نوع مشکل (بخش ۶ درخواست)
| نوع مشکل | شاهد ممیزی | مسیر اصلاح | Gate | فاز |
|---|---|---|---|---|
| نقض لایه | ۱۸ L1→Token فیچری؛ ۶ Local→فیچر (مصوب با featureEdges) | جابه‌جایی Token (ADR-DS-03)؛ کارت‌های Presentational به L2 (ADR-DS-02) | R-DS-01..04 | P2، P5 |
| Token، Theme و Typography | F-002، F-003، F-025..F-029 | سه سطح Token؛ Theme collection؛ Provenance | R-TOK-01، `--check` | P2 |
| fileKey قدیمی و Identity | ۴۳۷ Literal؛ ۰ Master؛ ۱۲۹ بدون Identity | node-map؛ DesignSource؛ ElementIdentity.resolved | R-ID-01، R-REG-01 | P1، P3، چرخه‌ها |
| پیاده‌سازی موازی | ۱۰۹ موازی با ۳۰۷ call site | طبقه‌بندی چهارحالته؛ MERGE یا WRAP | رجیستری: ۰ DUPLICATE | P4–P6 |
| پیاده‌سازی inline و embedded | REBUILT_INLINE ۴۷ | جایگزینی با Canonical در چرخه والد | R-CMP-01 | P5، P6 |
| بازسازی اجزای داخلی | REBUILT_AS_OTHER_CLASS ۲۸؛ ۷۵ زیردرخت تکراری | ۹ جزء ممنوع‌الساخت؛ Slot | R-CMP-01 | P5 |
| کامپوننت غیراستاندارد و الگوی پنهان | ۴ NONSTANDARD؛ ۱۴۰ Hidden؛ ۴۵۵ unmapped | طبقه‌بندی در P1؛ نگاشت به خانواده یا «Local معتبر» | رجیستری | P1، چرخه‌ها |
| Variant و State ناقص | F-008، F-011، RF-013..016، RF-027 | EXTEND در Canonical؛ extension ثبت‌شده؛ R-### طراح | Registry axes | P4–P6 |
| اختلاف بصری | VD-* ممیزی فاز ۱؛ F-014، F-018 | Parity و اصلاح Token یا Layout | G-VIS | P3–P6 |
| سطح اشتباه | ۹ Canonical (CR-01..09)؛ F-022، F-038 | Promote یا Move با Expand-Contract | رجیستری level | P4، P5 |
| استفاده نادرست از کامپوننت استاندارد | F-030 (۳۰٪ AppButton با رنگ آزاد)؛ F-033 (TextButton.styleFrom) | Enum tone؛ codemod؛ حذف پارامتر | R-RAW-02؛ deprecation در analyzer | P4، P6 |
| Override | O-### موجود؛ RF-021 مقادیر خام بدون برچسب در DS | Token یا O-### ثبت‌شده؛ F-050 حذف O-001 | Checker OVERRIDE (موجود) | چرخه‌ها |
| کامپوننت بلااستفاده و Legacy | F-016، RF-019، RF-020 | Deprecated و حذف بعد از صفر مصرف؛ کامپوننت DS که فقط در Viewer مصرف می‌شود یا Canonical می‌شود (AppKeyValueRow) یا حذف | اسکنر مصرف | P7 |

**حفظ موارد معتبر:** Wrapperهای دامنه که فقط Canonical را می‌سازند، Compositeهای واقعی، و Variantهای ثبت‌شده با D-### حفظ می‌شوند (ADR-DS-08).
