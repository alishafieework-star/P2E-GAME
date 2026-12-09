# 01 — تحلیل معماری فعلی و مشکلات ریشه‌ای

وضعیت مبنا:
- Commit `2c1040e3`، به‌علاوه تغییرات کاری هم‌زمان Settings phase‑08 (D‑376).
- Drift کد نسبت به ممیزی نهایی: هیچ‌یک از ۲۵۳ پیاده‌سازی (IMP) تغییر نکرده است. فقط `_IdentityVerificationFlowState` ۲۱ خط بزرگ‌تر شده و l10n تولیدی تغییر کرده است (`evidence/code-drift-since-final-audit.json`).
- `dart run tool/check_architecture.dart` پاس می‌شود (`evidence/check-architecture-run.txt`).

برچسب‌ها: **[واقعیت]** از کد، رجیستر یا Figma خوانده شده. **[استنتاج]** نتیجه‌گیری معمار است.

## ۱. آنچه سالم است و باید حفظ شود

| بخش | شاهد | تصمیم |
|---|---|---|
| جداسازی پکیج DS از اپ و Viewer (D‑019) | `packages/design_system` به `lib/` وابسته نیست؛ Checker آن را enforce می‌کند. | حفظ؛ همین L1 است. |
| `tool/check_architecture.dart` | لایه‌های core/ui/shared/features/app، edgeهای مجاز فیچرها (D‑101)، ممنوعیت `src/` و ویجت‌های Material (D‑067)، رنگ و Radius خام در features/shared، Header فایل‌های GENERATED، Platform branching | حفظ و توسعه. سیستم کنترلی موازی ساخته نمی‌شود. |
| قرارداد Identity v1.1 (D‑032/D‑033): `ElementIdentity` و `UiIdentityScope` و `UiRuntimeLocator` | ۴۵۷ ارجاع؛ runtime locator مسیرمحور | حفظ. فقط منبع fileKey/nodeId و پوشش آن اصلاح می‌شود. |
| Generatorها با `--check` و Snapshot فقط‌خواندنی (D‑008/D‑016) | ۲۹ Generator با بررسی Stale | حفظ الگو. ورودی و خروجی آن‌ها بازآرایی می‌شود. |
| Skin×Brightness resolver (D‑046) و نقش‌های معنایی | `skin_roles.g.dart` و `product_skin.g.dart` | حفظ؛ لایه Semantic است. |
| Enum برای محورهای Variant (D‑009)، بدون پارامتر Color/TextStyle | AppBadge، AppButton و AppTextField | حفظ. استثناهای موجود (F‑010) حذف می‌شوند. |
| Golden قطعی Windows/DPR1 با فونت واقعی (D‑047) | ۷۰ از ۷۰ پاس در کپی ایزوله | حفظ به‌عنوان Regression gate. **اثبات تطابق با Figma نیست.** |
| رجیسترها (decisions، errata، overrides، platform‑exceptions، designer‑requests) و Sync فایل‌های Agent (D‑018) | ۳۷۶ تصمیم | حفظ؛ محل ثبت ADRها همین‌جاست. |
| معماری Server‑driven (D‑184/D‑185)، Transitionها، Motion، Localization و RTL | قوانین فعال | دست‌نخورده. هر مهاجرتی باید این رفتارها را حفظ کند. |
| Contractهای خانواده‌ها (۷۸ فایل در `docs/design-system/contracts`) | متن غنی، ولی بدون قالب واحد | حفظ محتوا. یک Header ماشین‌خوان اضافه می‌شود. |

## ۲. مشکلات ریشه‌ای (Root causes)

همه ۴۹ یافته F‑###، ۳۱ یافته RF‑### و یافته‌های ممیزی نهایی به هفت علت ریشه‌ای برمی‌گردند. نگاشت هر یافته به علت و اقدام در `13-audit-traceability-and-self-audit.md` آمده است.

### RC‑1 — چند منبع طراحی بدون مدل Provenance [واقعیت]
- کد و Snapshotها به پنج فایل Figma ارجاع می‌دهند (`7PGTHT5…` ۴۱۶ ارجاع، `fIJ70…` ۱۳، `7BurK…` ۵، `zfeAaux…` ۲، `6j6P4…` ۱). هیچ ارجاعی به فایل مرجع `7P9rKyX2Qketzjwwah4peT` نیست.
- Tokenها از منابع ناهمگن تولید می‌شوند: HTML prototype (`P2E - v2.0.html`، `html_journey`)، JSONهای مهندسی (`design/engineering/*.json`) و ۴۳ Snapshot.
- Snapshotها در دو محل‌اند: ۱۵ مورد در `docs/snapshots` (اکتبر) و ۲۸ مورد در `design/figma` (دسامبر، فقط Settings). فایل `design/figma/LATEST` وجود ندارد.
- [واقعیت] تصمیم‌های D‑164 (Shop از wireframe اندازه‌گیری‌شده، نه نزدیک‌ترین کنترل DS) و D‑193 (Mission از فایل `6j6P4…`) واگرایی را مجاز کرده‌اند.
- [استنتاج] بخش بزرگی از «پیاده‌سازی موازی» نتیجه مستقیم این است: هر فیچر با منبع خودش ساخته شده است. تا Provenance یکپارچه نشود، ادغام کامپوننت‌ها پایدار نمی‌ماند.

### RC‑2 — Token Pipeline بر اساس فیچر سازمان‌دهی شده، نه بر اساس لایه [واقعیت]
- ۱۷ فایل Token فیچری داخل پکیج DS تولید و از `design_system.dart` export می‌شوند.
- ۱۸ import از کامپوننت‌های L1 به این فایل‌ها وجود دارد. نمونه‌ها:
  - `AppSwitch` ← `GamesComponentMetrics.switch*`
  - `AppProgressBar` ← `reelProgress*`
  - `AppTextField` ← `ShopText.discountInput`
  - `AppSheet` ← `HtmlJourneyTokens.sheet*`
  - `AppBarContent` ← `bookmarkBadge*`
  - `AppFilterSheet` ← `MissionMetrics`
- [استنتاج] Tokenهای کامپوننت‌های پایه، زیر نام اولین فیچری که به آن‌ها نیاز داشته ثبت شده‌اند. نتیجه:
  - L1 در عمل به دامنه وابسته شده است.
  - مالکیت Token نامشخص است.
  - تغییر یک فیچر می‌تواند کنترل پایه را تغییر دهد.
- [واقعیت] F‑002: مدل Theme در Figma مرجع به یک Theme collection با Mode تبدیل شده، ولی Pipeline هنوز دو Collection مجزای Light و Dark را فرض می‌کند.
- F‑026 و F‑027: نام‌ها و تعداد متغیرها تغییر کرده است.
- F‑028: Typography مرکزی نیست؛ فارسی در Figma با Kalameh است و در کد با Vazirmatn.

### RC‑3 — Identity به‌صورت Literal و پراکنده [واقعیت]
- fileKey، nodeId و componentId به‌صورت رشته Literal در هر ویجت و در Specهای تولیدی تکرار شده‌اند.
- از ۲۵۳ پیاده‌سازی، ۱۲۹ هیچ Identity ندارند و ۹۴ فقط `elementId` دارند.
- هیچ رجیستری‌ای componentId را به Figma Set وصل نمی‌کند (F‑036).
- Light twinها در فایل مرجع با Variable Mode ادغام شده‌اند، پس nodeIdهای Light قدیمی دیگر نظیر ندارند (RF‑030).
- [استنتاج] چون Identity یک منبع مرکزی ندارد، جابه‌جایی فایل Figma برابر است با بازنویسی صدها Literal.

### RC‑4 — هیچ «دروازه» بصری‌ای در برابر Figma وجود ندارد [واقعیت]
- F‑048 و RF‑029: Goldenها با Baseline خود Flutter مقایسه می‌شوند و Baselineها «pending review» هستند.
- در ممیزی نهایی فقط یک مقایسه کیفی با Figma انجام شد.
- [استنتاج] درستی بصری تنها با چشم و در هر فیچر جداگانه بررسی شده است. همین مسیر به ساخت نسخه محلی «دقیق‌تر» به‌جای اصلاح DS انجامیده است (D‑164).

### RC‑5 — قانون «کی کامپوننت جدید بسازیم» وجود ندارد و Contractها ماشین‌خوان نیستند [واقعیت]
- ۱۲۱ پیاده‌سازی موازی و ۱۰۹ پیاده‌سازی موازی متمایز که باید مهاجرت کنند.
- ۴۵۵ کلاس ویجت بدون نگاشت؛ ۱۴۰ مورد از آن‌ها با الگوهای تکراری Figma منطبق‌اند.
- از Compositeها فقط ۱۵٪ اجزای داخلی را از فرزند Canonical می‌گیرند.
- Contractها قالب واحد ندارند: فقط ۲ فایل بخش Variant و ۷ فایل بخش Identity دارند.
- Checker امروز «تکرار»، «Identity» و «Composite» را نمی‌سنجد.
- [استنتاج] بدون رجیستری و قانون ورود، ساختن ویجت محلی کم‌هزینه‌ترین مسیر است و همیشه انتخاب می‌شود.

### RC‑6 — تعریف سطوح ناقص بود و مستندات Agent کهنه‌اند [واقعیت]
- F‑006 با تصمیم مالک حل شد، ولی ثبت نشده است.
- D‑017 و D‑101 می‌گویند Game card در API عمومی فیچر games بماند. Featureهای home و missions از طریق edgeهای مجاز Checker از آن استفاده می‌کنند.
- AGENTS.md و ۱۸ ارجاع در Ruleها هنوز به `lib/ui` اشاره دارند، که دیگر وجود ندارد؛ DS در `packages/design_system` است.
- `docs/agents/figma-map.md` به `7PGTHT5…` و `6j6P4…` اشاره می‌کند (F‑039).
- `lib/shared/widgets` چند ویجت تک‌مصرفی دارد (F‑038)، مثل `settings_*`.

### RC‑7 — Variantهای کد به‌جای Figma بر اساس نیاز فیچر رشد کرده‌اند [واقعیت]
- AppTextField حالت `detached-shop-discount` دارد.
- AppBar نشان Bookmark مخصوص Games دارد.
- AppBadge محور icon `none/outline` دارد که در Set مرجع نیست.
- AppButton پارامتر رنگ آزاد دارد (F‑010) و ۳۰٪ فراخوانی‌ها رنگ را Override می‌کنند (F‑030).
- محورهای `Language=EN|FA` در Figma (F‑009) معادل مشخصی در کد ندارند.
- [استنتاج] بدون «Variant registry» که به محور Figma گره خورده باشد، هر نیاز فیچری به یک پارامتر جدید در L1 تبدیل می‌شود.

## ۳. اصلاحاتی که به یافته‌های ممیزی‌ها وارد است

| یافته قبلی | اصلاح | شاهد |
|---|---|---|
| ممیزی نهایی: «۶ نقض Local→فیچر دیگر» | نقض نیستند. هر سه import در `featureEdges` مصوب D‑101 (`home:games`، `home:missions`، `games:missions`) هستند و Checker پاس می‌شود. سؤال واقعی معماری است، نه نقض: آیا کارت‌های ارائه‌ای باید در API فیچر بمانند؟ (ADR‑DS‑02) | `tool/check_architecture.dart:18-26` |
| ممیزی نهایی: ۴۳۸ نقطه مهاجرت | **۳۰۷ call site یکتا** از **۱۰۹ پیاده‌سازی موازی متمایز**، به‌علاوه **۹۲ ردیف جزء داخلی در ۶۹ پیاده‌سازی والد**. شمارش ۴۳۸ دوگانه بود، چون یک call site به چند FIG نگاشت می‌شد. | `data/migration-dedup.json` |
| Canonical انتخاب‌شده با امتیاز ترکیبی | ۷ مورد با سطح هدف L1، Canonical غیر‌L1 دارند و ۲ مورد Canonical خصوصی (`_Progress` و `_SummaryValue`). نمونه: «LabeledDivider» برای Divider انتخاب شده، در حالی که طبق D‑067 مال Auth است. انتخاب این ۹ مورد در 05 بازبینی شد. | `05-component-standardization-strategy.md` |
| «پیاده‌سازی موازی = باید ادغام شود» | بعضی از موازی‌ها با تصمیم مصوب‌اند (D‑164 Shop، D‑193 Mission) یا Wrapper معتبرند. سیاست چهارحالته در ADR‑DS‑08 آمده است. | registers |
| Golden ۷۰/۷۰ | فقط Regression gate است و تطابق با Figma را ثابت نمی‌کند. | D‑047 |
