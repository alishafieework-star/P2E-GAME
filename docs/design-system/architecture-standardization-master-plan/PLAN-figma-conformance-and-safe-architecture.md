# پلن واحد: اصلاح امن معماری و تطبیق همه کامپوننت‌ها با Figma

وضعیت: پیش‌نویس برای تأیید مالک · مرجع بصری: فایل Master `7P9rKyX2Qketzjwwah4peT` (فقط‌خواندنی) · جزئیات تکمیلی: سایر اسناد همین پوشه (00–13 و adr/)

## ۱. هدف نهایی (تعریف «تمام شد»)
1. معماری: لایه‌های L1/L2/Local با قوانین enforce‌شده، بدون Token فیچری در L1، بدون Literal fileKey/nodeId، بدون پیاده‌سازی DUPLICATE.
2. **هر کامپوننت موجود در محدوده (۱۱۳ کامپوننت دارای معادل در Master) با Figma تطبیق داده شده و تست تطابق پاس دارد.** تطبیق یعنی اصلاح کامپوننت موجود، نه فقط ساخت جدید.
3. رفتار محصول (Navigation، Transition، Motion، Server-driven، l10n) دست‌نخورده.
4. همه این‌ها با تست خودکار قابل اثبات است، نه بازبینی چشمی.

## ۲. تطبیق کامپوننت (هسته پلن)
برای هر کامپوننت در هر چرخه خانواده، این ۶ گام روی **همان کامپوننت موجود** اجرا می‌شود. نتیجه هر گام در Contract و رجیستری ثبت می‌شود.

| گام | کار | خروجی |
|---|---|---|
| ۱. استخراج مرجع | از Master: Variantها، محورها، اندازه‌ها، Token‌ها، Text style، رندر PNG هر Variant و State (فقط‌خواندنی) | Snapshot و `renders/` |
| ۲. Diff ساختاری | مقایسه محورها و Stateهای Figma با Enumهای کد؛ فهرست Variant جاافتاده، اضافه و ناهمسان | جدول Gap هر کامپوننت |
| ۳. Diff بصری | رندر کد با داده نمونه Figma، همان اندازه و Theme؛ مقایسه با PNG | گزارش اختلاف (اندازه، رنگ، فاصله، متن) |
| ۴. اصلاح | رفع Gapها روی Canonical موجود: افزودن Variant/State، اصلاح Token به مقدار Master، اصلاح Layout، حذف پارامتر رنگ آزاد؛ ساخت جدید فقط برای ۴ مورد (AppIconButton، AppDivider، AppThumbnail، AppPageHeader) | تغییر کد + Contract |
| ۵. تطبیق Composite | هر Composite باید فرزندان استاندارد را استفاده کند (Button، Badge، Progress، Price Tag، IconButton …)؛ بازسازی داخلی با فرزند Canonical جایگزین می‌شود | R-CMP-01 پاس |
| ۶. مهاجرت مصرف‌کننده‌ها | call siteهای موازی به Canonical منتقل می‌شوند (هر PR یک فیچر)؛ نسخه قدیم Deprecated و بعد حذف | ۰ DUPLICATE |

کامپوننت‌های بدون معادل در Master (۲۳ NF مثل Wallet و ۲۰ NIY مثل Support/Social) تا تصمیم محصول (OD-04) بیرون این پلن می‌مانند و علامت `provisional` دارند.

## ۳. تست‌های تطابق (برای اطمینان از Figma)
پنج لایه تست؛ هر لایه یک نوع اختلاف را می‌گیرد.

| # | تست | چه چیزی را ثابت می‌کند | ابزار | معیار پاس |
|---|---|---|---|---|
| T1 | **Axes/Variant parity** | هر محور و مقدار Figma یک Enum یا پوشش معتبر دارد (Language با Directionality، Theme با Brightness) | `tool/registry/check.dart` روی Snapshot Master | ۱۰۰٪ Variantها پوشش یا extension ثبت‌شده |
| T2 | **Token parity** | هر مقدار رنگ، فاصله، شعاع، Text style کامپوننت برابر Variable/Style در Master است | Generator `--check` + مقایسه با Snapshot | ۰ اختلاف |
| T3 | **Visual parity (Figma ↔ Render)** | رندر Flutter با رندر Figma برابر است | `apps/design_system_viewer/test/figma_parity/` | اندازه دقیق ±0px؛ ΔE ≤ ۲ در نواحی Solid؛ Mismatch پیکسلی ≤ ۱٪ با mask متن (آستانه: OD-05) |
| T4 | **Identity trace** | هر کامپوننت عمومی به nodeId در Master برمی‌گردد | Inspector + R-ID-01 + R-REG-01 | ۱۰۰٪ L1/L2؛ ۰ Literal |
| T5 | **Matrix تست** | رفتار در همه حالت‌ها برابر است | همان T3 | Dark/Light × EN-LTR/FA-RTL × Scale 1.0 و 2.0 (در 2.0 فقط Overflow/Clamp) |

تست‌های حفظ رفتار (جدا از تطابق): تست‌های ویجت و integration فیچرها، Navigation و Transition، Goldenهای Regression، و عدم تغییر engineering JSON (Motion) بدون D-###. بودجه عملکرد: زمان build فریم لیست‌های اصلی حداکثر +۵٪ نسبت به Baseline.

**اجرای تست:** هر PR که کامپوننتی را تغییر دهد باید T1–T5 همان خانواده را پاس کند. Goldenهای موجود فقط Regression‌اند و اثبات Figma نیستند؛ فقط بعد از پاس شدن T3 به‌روز می‌شوند.

## ۴. فازها (ترتیب اجرا و دلیل)
| فاز | کار | چرا اینجا | معیار خروج |
|---|---|---|---|
| **P0** | ثبت ADRها به‌صورت D-###؛ به‌روزرسانی AGENTS.md، Ruleها و figma-map (Master به‌جای کپی، `lib/ui` حذف) | بدون آن Agentها از قوانین کهنه پیروی می‌کنند | ۱۲ تصمیم ثبت؛ Sync پاس |
| **P1** | Snapshot کامل Master با رندر هر Variant؛ نگاشت nodeId قدیم → Master؛ اسکنر/رجیستری؛ قوانین Checker با Ratchet؛ Baseline عملکرد | بدون مرجع و اندازه‌گیری، «مطابق Figma» قابل اثبات نیست | node-map ≥۹۵٪ غیرمبهم؛ رجیستری ۱۵۷ FIG را بازتولید می‌کند |
| **P2** ∥ **P3** | P2: Token لایه‌ای و Theme از Variable Modes (بدون تغییر مقدار، Goldenها بدون diff). P3: Identity مرکزی و Harness T3 (با Button شروع) | پیش‌نیاز همه خانواده‌ها؛ تکرار در هر خانواده ۳۲ بار می‌شود | L1 بدون Token فیچری؛ Harness در CI پایدار |
| **P4** | چرخه ۶ گامی روی ۱۶ خانواده L1 | فرزند قبل از والد | T1–T5 پاس برای هر خانواده |
| **P5** | چرخه روی ۹ خانواده L2 (Price Tag اول) | Price Tag فرزند ۵ خانواده است | Canonical inner ≥۹۰٪ |
| **P6** | Local، ۳۰۷ call site باقی‌مانده، صفحه‌ها | بعد از Canonicalها | ۰ call site مهاجرت‌نشده؛ R-ID-01 = 0 |
| **P7** | حذف Legacy؛ همه قوانین Error؛ بستن Baselineهای pending-review | حذف فقط بعد از صفر شدن مصرف | Baseline فقط صفر |

ترتیب چرخه‌های هر Wave و فایل‌ها: `05-component-standardization-strategy.md`، `09-master-plan-phases.md`، `data/family-strategy.csv`.

## ۵. امنیت تغییرات (چرا معماری امن اصلاح می‌شود)
- هر PR = یک خانواده × یک فیچر؛ با `git revert` برمی‌گردد.
- Expand-Contract: Canonical و نسخه قدیم هم‌زمان کار می‌کنند تا مصرف صفر شود.
- Ratchet: قوانین جدید ابتدا فقط افزایش نقض را رد می‌کنند؛ کار جاری متوقف نمی‌شود.
- در P2 مقدار بصری تغییر نمی‌کند؛ تغییر ظاهر فقط در چرخه خانواده و با Parity.
- تغییر ظاهری ناشی از Master (به‌ویژه Shop و Mission، D-164/D-193) در PR جدا با Before/After و تأیید مالک.
- فایل‌هایی که Agent دیگری روی آن‌ها کار می‌کند (Settings phase-08) قفل می‌شوند؛ FAM-30 آخر Wave B است.
- Figma هیچ‌وقت تغییر نمی‌کند؛ ابزارهای نوشتنی ممنوع‌اند.

## ۶. تصمیم‌های لازم از مالک
- **OD-01:** تأیید این پلن و ۱۲ ADR.
- **OD-02:** انتقال کارت‌های مشترک به L2 (جایگزینی بخشی از D-017/D-101).
- **OD-03:** هم‌ترازی Shop و Mission با Master؛ پیشنهاد: مورد به مورد با تصویر.
- **OD-05:** آستانه بصری T3 و تأییدکننده Baseline (پیشنهاد: ΔE ≤ ۲، ≤ ۱٪ Mismatch).
- **OD-04:** Wallet/Support/Social بیرون از محدوده (مانع هیچ فازی نیست).

## ۷. نامعلوم‌ها (در P1 و P3 اندازه‌گیری می‌شوند)
اندازه واقعی اختلاف بصری هر کامپوننت با Master هنوز اندازه‌گیری نشده (فقط با T3 معلوم می‌شود)؛ پایداری Harness روی CI؛ کیفیت نگاشت nodeId؛ Baseline چهار قاعده جدید و عملکرد.
