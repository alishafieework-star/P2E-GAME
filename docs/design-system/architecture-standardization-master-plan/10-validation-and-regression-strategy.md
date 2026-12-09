# 10 — استراتژی تست، اعتبارسنجی و Regression، و معیارهای موفقیت

## ۱. سه دروازه (ADR-DS-10)
| دروازه | چه چیزی را ثابت می‌کند | ابزار | کجا اجرا می‌شود |
|---|---|---|---|
| **G-ARCH** | لایه، وابستگی، رجیستری، Identity، Token header و raw value | `tool/check_architecture.dart`، `tool/registry/check.dart`، `--check` Generatorها، `sync_agent_files --check` | CI، هر PR |
| **G-VIS** | تطابق با Figma Master | `apps/design_system_viewer/test/figma_parity/` | CI برای L1/L2؛ هر PR که خانواده را تغییر دهد |
| **G-BEH** | حفظ رفتار | تست‌های ویجت، integration (`integration_test/*`)، Goldenهای Regression، تست Navigation و Transition، fixtures Server-driven | CI، هر PR |

**ماتریس Parity برای هر Variant L1/L2:**
- Theme: Dark و Light
- Locale و جهت: EN-LTR و FA-RTL (با محور Language در Figma)
- TextScale: 1.0 و 2.0 (مقایسه با Figma فقط در 1.0؛ در 2.0 فقط بررسی Overflow و Clamp)
- Size class: Compact (402dp مطابق Figma)؛ برای Medium و Expanded فقط Layout test

## ۲. معیارهای موفقیت (قابل اندازه‌گیری)

| حوزه | معیار | امروز | هدف | ابزار اندازه‌گیری | فاز |
|---|---|---|---|---|---|
| قوانین معماری | نقض قوانین Checker (موجود و جدید) | ۰ موجود؛ جدید: R-DS-01=18، R-DS-02=17، R-ID-01=437، R-CMP-01=75 | همه 0 در حالت Error | `architecture_baseline.json` | P7 |
| قوانین معماری | ارجاع `lib/ui` در Ruleها و Skillها | 23 | 0 | R-DOC-01 | P0 |
| حذف موازی | پیاده‌سازی DUPLICATE | ۱۰۹ موازی با call site (۱۲۱ نقش parallel) | 0 DUPLICATE؛ WRAPPER و SANCTIONED ثبت‌شده در Contract | رجیستری | P6 |
| استفاده مجدد | call site مهاجرت‌نشده | 307 | 0 | `tool/registry/scan.dart` | P6 |
| ساختار Composite | جزء درونی با Canonical child | ۳۳ از ۲۱۵ (۱۵٪) | ≥۹۰٪ (باقی: Slot یا N/A مستند) | رجیستری inner | P5 |
| ساختار Composite | Inner part تأییدنشده | ۶۹ | 0 | رجیستری | P6 |
| پوشش Variant و State | Variantهای Figma L1/L2 با Enum معادل یا Directionality/Brightness | سنجیده نشده دقیق (RF-027: ۳۵۲ از ۴۶۸ FA) | ۱۰۰٪ یا extension ثبت‌شده | Registry check (axes) | P5 |
| تطابق بصری | Variant L1/L2 با Parity پاس | ~۰ (یک بررسی کیفی) | ۱۰۰٪ یا Override O-### | G-VIS | P5 |
| Token و Theme | Token فیچری در L1 | 18 import / 17 export | 0 / 0 | R-DS-01/02 | P2 |
| Token و Theme | فایل تولیدی با Header provenance | ۰٪ | ۱۰۰٪ | R-TOK-01 | P2 |
| Token و Theme | Semantic از Theme collection | خیر | بله | Generator `--check` | P2 |
| Identity | Identity کلاس عمومی L1/L2 به Master | 0 | ۱۰۰٪ | R-REG-01 + Resolver | P5 |
| Identity | Literal fileKey/nodeId | 437 | 0 | R-ID-01 | P6 |
| Dark/Light | Parity در هر دو Theme | — | ۱۰۰٪ Variantهای دارای Light در Master؛ شکاف‌های R-010 `provisional` | G-VIS | P5 |
| EN/FA و RTL/LTR | تست RTL و FA در هر PR مهاجرت | جزئی | ۱۰۰٪ PRهای P4 تا P6 | G-BEH | P4–P6 |
| حفظ رفتار | شکست integration و Navigation | 0 | 0 در هر PR | CI | همه |
| حفظ رفتار | تغییر مقدار Motion بدون D-### | — | 0 | Diff engineering JSON | همه |
| عملکرد | زمان build فریم لیست‌های اصلی (Home، Games، Shop، Missions) | Baseline در P1 | حداکثر +۵٪ نسبت به Baseline؛ بدون Jank جدید | benchmark یا `flutter test --profile` | P4–P6 |
| عملکرد | اندازه APK | Baseline در P1 | حداکثر +۱٪ | `flutter build apk --analyze-size` | P7 |
| نگهداشت‌پذیری | Contract با Header ماشین‌خوان | ۰ از ۷۸ | ۱۰۰٪ خانواده‌های L1/L2 | Registry check | P5 |
| نگهداشت‌پذیری | Token فایل با نام فیچر در DS | 17 | 0 | R-DS-02 | P2 |
| نگهداشت‌پذیری | ویجت تک‌مصرف در `lib/shared/widgets` | ۱۲+ (F-038) | 0 | اسکنر | P5 |

## ۳. Regression
- Goldenهای موجود (۷۰) از P2 تا P3 باید **بدون diff** بمانند، چون در این فازها مقدار بصری نباید تغییر کند.
- از P4 به بعد، Golden فقط وقتی به‌روز می‌شود که Parity همان Variant پاس شده باشد. Golden جدید نتیجه Parity است، نه جایگزین آن.
- هر تغییر ظاهری ناشی از Master در Shop و Mission (OD-03) در PR جدا با تصویر Before/After و تأیید مالک انجام می‌شود.

## ۴. چه چیزی خودکار نمی‌شود (و چرا)
- **صحت معنایی صفحه در برابر Frame کامل Figma:** صفحه‌ها داده Server-driven دارند و پیکسل برابر نمی‌شوند. صفحه با چک‌لیست کیفی و اسکرین‌شات بررسی می‌شود. اجزای صفحه با Parity کمی بررسی می‌شوند.
- **Persian typography:** تا R-003 وضعیت `provisional` دارد.
