<div dir="rtl">

# 05 — کامپوننت‌ها، Variantها و Stateهای مفقود

مخرج: 157 Main Component در 25 صفحه. منبع: `data/component-mapping.csv`.

## 1. MISSING_IN_FLUTTER: کامپوننت Figma بدون پیاده‌سازی (52 Main Component، 332 Variant)

بر اساس AGENTS.md (Build order)، عدم پیاده‌سازی برای Featureهایی که هنوز شروع نشده‌اند **لزوماً خطا نیست**. ستون «محدوده» این را از کمبود واقعی جدا می‌کند.

| صفحه | کامپوننت‌ها | تعداد | محدوده |
|---|---|---|---|
| Wallet | Wallet Card, Bill Card, Card Option, Design Tile, Card Editor, Method Option, Chip Swatch, Wallet Action, Wallet Transaction, Feature Row, Detail Row, Balance Split, Wallet Insight, Wallet Promo, Card Wordmark, Logo Tile, Tier Badge, Catalog Header, Colour Swatch, Shetab Tile | 20 | Feature Wallet هنوز پیاده نشده (فقط AccountWalletBody در Settings) |
| Support | Help Tab, Help Island, Help Search Bar, Help Quick Card, Help Message Row, Help Step, Help Contact Row, FAQ Row, Answer Step, Helpful Prompt, Ticket Row, Department Card, Topic Row, Chat Message / Short, Chat Message / Long | 15 | Feature Support وجود ندارد |
| Social | Clan Chat Message, Post Card, Channel Row, Server Item, Friend Avatar, Clan Card, Member Row | 7 | Feature Social وجود ندارد (Leaderboard Row نامزد دارد) |
| Text Field System | Base Label Text Field, Chat Composer | 2 | **کمبود واقعی در L1** (F-011) |
| Toast & Notification | Notification | 1 | **کمبود واقعی در L1** (F-012) |
| Tab System | Segmented Control | 1 | **کمبود واقعی در L1** |
| Selection Control | Radio Box | 1 | **کمبود واقعی در L1** |
| Icon Button System | Icon Button | 1 | **کمبود واقعی**؛ سه پیاده‌سازی محلی دارد (ProfileBackBar plate، AddressMapIconAction، AccountMenuClose) |
| Common | Step Wizard, List Item, Map Callout | 3 | Step Wizard نامزد محلی دارد (AddressSteps)؛ List Item و Map Callout ندارند |
| Ads | Sponsored Studio Card | 1 | Feature Ads فعلاً در Home و Games ادغام شده |

**جمع کمبودهای واقعی در Global L1 یا L2 (صفحات System و Common):** 10 Main Component. این‌ها برای ساخت صفحات فعلی هم کاربرد دارند.

## 2. MISSING_VARIANT و MISSING_STATE در کامپوننت‌های پیاده‌شده

| کامپوننت | Figma | Flutter | مفقود | یافته |
|---|---|---|---|---|
| AppButton | `Button=Filled\|Tonal\|Outlined\|Text\|Disable\|Gradient` | `AppButtonType {filled, tonal, outlined, text, disabled}` | **Gradient** (در 5 Set) | F-008 |
| AppTextField / FieldVisualState | `State=Default\|Focused\|Written\|Success\|Warning\|Error` (Base Label) | بدون `warning` | **Warning**، Leading Icon، Multiline | F-011 |
| AppBarContent | `Page=Home\|Mission\|Game\|Store\|Store Sub Page\|Back\|Games` | `{home, downloadableGame, back, games, mission}` | **Store، Store Sub Page** | F-021 |
| AppNavigationItem | `State=Default\|Hover\|Active` | `{inactive, active}` | **Hover** به‌صورت Variant (Motion D-136 جایگزین است) | F-021 |
| Toast (3 پیاده‌سازی) | `Status=Success\|Info\|Warning\|Error × Action=Yes\|No` | بدون Status و Action | **4 Status، 2 Action** | F-013 |
| AppProgressBar | Fill = Gradient | Fill = Solid tone | **Gradient** | F-018 |
| Price Tag | `Type × Size × Style(Pill\|Plain\|Glass)` | 5 ویجت جدا | **Style به‌شکل Variant** | F-019 |
| Leaderboard Row | 4 Variant (State) | LeaderboardRankRow | Stateها تأیید نشد | MISSING_STATE (UNVERIFIED) |
| همه Setها | `Language=EN\|FA` | Directionality | نامعلوم، چون مقایسه بصری نشد | F-009 |

## 3. MISSING_IN_FIGMA: کامپوننت Flutter بدون Set در فایل فعلی

از 69 ویجت عمومی L1+L2، **40 مورد** به هیچ Set فایل فعلی نگاشت نشدند (فهرست کامل در 04 §جهت معکوس). این 40 مورد سه گروه دارند:

- **Primitive یا جزء داخلی که Set جداگانه لازم ندارند (14):** PressAction، UiIdentityScope، ElementIdentity، ButtonHitRegion، ButtonHitTarget، PageMotionScope، PageBodyMotion، PageBarMotion، PageScaffold، AppBarScaffoldAdapter، AppNavigationBarHost، AppOtpCell، AppFieldSurface و AppIcon. AppIcon به صفحه Icons وصل است که خارج از صفحات Component است.
- **کامپوننت با معنای DS بدون Set در صفحات Component فایل فعلی (10):** AppSheet، AppDialog، AppFilterSheet، AppCheckbox، AppSearchField، AppShelf، AppFilterBar، AppStatusChip، AppKeyValueRow، AppStickyActionBar. ممکن است در فایل‌های دیگر Figma وجود داشته باشند. AppSearchField احتمالاً با Help Search Bar مرتبط است. «Modal Frame» فقط به‌شکل Frame در صفحه EN Dark دیده شد.
- **Shared widgetها (16):** PlayerAvatar، SectionError، CollectionSection، GameInfoRow، RatingBadge، AccountAvatar، Confetti و دیگران. برای Friend Avatar و Member Row در Figma شباهت نامی وجود دارد، اما تأیید نشد.

وضعیت همه این موارد: **UNVERIFIED / MISSING_IN_FIGMA**. تشخیص قطعی بدون خواندن فایل‌های دیگر Figma ممکن نیست.

## 4. MISSING_IN_DOCUMENTATION

- کامپوننت‌های جدید Figma هیچ Contractی در `docs/design-system/contracts/` ندارند: Toast System، Tab System فعلی، Price Tag System، Progress Bar System فعلی، Notification، Radio Box، Segmented Control، Icon Button System، Base Label Text Field.
- ماتریس مرجع لایه‌ها کامپوننت‌هایی را فهرست می‌کند که وجود ندارند (F-040).
- تصمیم سطح (F-006) و تصمیم فایل مرجع (F-001) هیچ سندی ندارند.

</div>
