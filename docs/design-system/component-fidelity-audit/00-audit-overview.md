<div dir="rtl">

# 00 — نمای کلی ممیزی وفاداری کامپوننت‌ها

**تاریخ:** 2026-12-06 · **شاخه:** `feat/games-settings-and-survey-followups` (commit `2c1040e3`) · **فایل Figma:** `7P9rKyX2Qketzjwwah4peT`
**نوع ممیزی:** کاملاً فقط‌خواندنی. هیچ کد Flutter، Token، Asset، ID، سند قبلی یا Figma تغییر نکرد. دسترسی Figma فقط با ابزارهای خواندنی (`get_metadata`، `use_figma` با اسکریپت‌های فقط‌خواندنی) انجام شد.

## نتیجه در یک نگاه

1. **مهم‌ترین مشکل ساختاری است، نه بصری (P0).** کد و مستندات به فایل Figma ممیزی‌شده وصل نیستند. همه `designRef`ها و Snapshotها به سه فایل دیگر اشاره می‌کنند و از 95 Node ID نمونه‌برداری‌شده از کد، **53 مورد در فایل فعلی وجود ندارند** (F-001). تا زمانی که مرجع واحد تعیین نشود، هر اصلاح بصری ممکن است به مرجع اشتباه اصلاح شود.
2. **ساختار Token در Figma عوض شده است (P0).** حالا یک Collection «Theme» با دو Mode و Alias وجود دارد، اما Generatorها و قوانین هنوز «دو Collection جدا و بدون Alias» را فرض می‌کنند. Variable IDهای Light قدیمی حذف شده‌اند (F-002). Pipeline توکن هم چندمنبعی است و توکن‌های اختصاصی Feature داخل پکیج DS تولید می‌شوند (F-003).
3. **تعریف سه سطح (Global L1 / Global L2 / Local) متناقض است و تصمیم ثبت‌شده ندارد (P0، F-006).**
4. **پوشش:** از 157 Main Component (148 Set و 9 Component مستقل؛ جمعاً 1023 Variant)، فقط 23 مورد با Node ID در کد قابل ردیابی‌اند. 52 مورد پیاده‌سازی ندارند، بیشترشان در صفحه‌های Wallet، Support و Social که هنوز در Build order نیستند. **هیچ کامپوننتی FULL_MATCH تأیید نشد.**
5. **خانواده‌های تکراری:** Toast سه پیاده‌سازی دارد، Tabs چهار، Progress چهار و Price Tag پنج (F-013، F-014، F-015، F-018، F-019).
6. **اجرای قوانین:** 30٪ فراخوانی‌های AppButton (63 از 211) رنگ را Override می‌کنند (F-030)، و Checker معماری چند قانون را پوشش نمی‌دهد (F-007).

## آمار اصلی (هر عدد با مخرج خودش؛ هیچ «درصد سلامت کلی» داده نمی‌شود)

| شاخص | مقدار |
|---|---|
| صفحات Figma در محدوده | 25 |
| Main Component Figma | 157 (148 Set + 9 مستقل) |
| Variant Figma | 1023 |
| Main Component با Node ID در کد | 23 از 157 (14.6٪) |
| نگاشت فقط از طریق Contract (فایل دیگر) | 30 از 157 (19.1٪) |
| نگاشت فقط با شباهت نام (تأییدنشده) | 55 از 157 (35.0٪) |
| بدون هیچ نامزد Flutter | 49 از 157 (31.2٪) |
| وضعیت اصلی MISSING_IN_FLUTTER | 52 از 157 (33.1٪)، شامل 332 Variant |
| FULL_MATCH | 0 از 157 |
| کلاس Widget/Painter در Flutter | 838 (574 عمومی، 264 خصوصی) در 866 فایل Dart |
| ویجت عمومی L1 (پکیج DS) | 42 (6 بدون استفاده در محصول؛ یکی False positive) |
| ویجت عمومی L2 (`lib/shared/widgets`) | 27 (8 با فقط یک Feature مصرف‌کننده) |
| ویجت عمومی Local | 458 (310 در فولدر widgets، 148 Screen و دیگر) |
| Node ID نمونه از کد که در فایل فعلی نیست | 53 از 95 |
| فراخوانی AppButton با Color override | 63 از 211 (29.9٪) در 43 فایل |
| یافته‌ها | 49 (P0=4، P1=16، P2=21، P3=8) |

## فهرست گزارش‌ها

| فایل | محتوا |
|---|---|
| [01-design-system-architecture.md](01-design-system-architecture.md) | سطوح، لایه‌ها، منبع حقیقت و تعارض تعاریف |
| [02-figma-component-inventory.md](02-figma-component-inventory.md) | فهرست کامل 157 Main Component با محورها و Node ID |
| [03-flutter-component-inventory.md](03-flutter-component-inventory.md) | فهرست Widgetهای عمومی با مسیر، سطح، استفاده و Identity |
| [04-component-mapping-matrix.md](04-component-mapping-matrix.md) | نگاشت سه‌طرفه همراه با سطح شواهد |
| [05-missing-components-and-variants.md](05-missing-components-and-variants.md) | کامپوننت، Variant و State مفقود در هر دو جهت |
| [06-visual-fidelity-audit.md](06-visual-fidelity-audit.md) | اختلاف‌های اندازه‌گیری‌شده |
| [07-design-token-audit.md](07-design-token-audit.md) | Token: مشکلات تعریف و مشکلات استفاده، جدا از هم |
| [08-component-architecture-audit.md](08-component-architecture-audit.md) | سطح، مکان، وابستگی و CDD |
| [09-component-reuse-and-duplication-audit.md](09-component-reuse-and-duplication-audit.md) | تکرار و عدم استفاده مجدد |
| [10-component-id-audit.md](10-component-id-audit.md) | ElementIdentity، designRef و IDهای پیشنهادی |
| [11-component-usage-audit.md](11-component-usage-audit.md) | وفاداری در محل استفاده |
| [12-figma-design-system-audit.md](12-figma-design-system-audit.md) | مشکلات داخلی Figma |
| [13-remediation-backlog.md](13-remediation-backlog.md) | Registry کامل یافته‌ها با همه فیلدها |
| [14-verification-coverage.md](14-verification-coverage.md) | پوشش، محدودیت‌ها و Self-audit |
| [15-remediation-roadmap.md](15-remediation-roadmap.md) | ترتیب اجرای اصلاحات |

**داده‌های ماشینی** در `data/` قرار دارند: `figma-component-inventory`، `flutter-component-inventory`، `component-mapping` و `findings-registry` (هر کدام JSON و CSV)، به‌علاوه `statistics.json`.

**شواهد و اسکریپت‌ها** در `evidence/` قرار دارند. همه اسکریپت‌ها قابل اجرای مجدد هستند و فقط داخل همین فولدر می‌نویسند:
- `scan.dart`: اسکن ایستا
- `calls.js`: شمارش آرگومان فراخوانی‌ها
- `figma_sets.js`: استخراج Figma
- `mapping.js`: نگاشت
- `findings.js`: یافته‌ها
- `build.js` و `reports.js`: تولید data و گزارش‌ها
- `figma-node-id-check.json`: بررسی Node IDها

## محدودیت‌های اصلی (جزئیات در گزارش 14)

- **رندر و Golden اجرا نشد.** اجرای `flutter test` فایل‌هایی بیرون از فولدر ممیزی می‌نویسد (failures و `.dart_tool`). همه اختلاف‌های بصری از مقایسه مقادیر کد با مقادیر Figma به دست آمده‌اند، نه مقایسه پیکسلی.
- **سه فایل Figma دیگری که کد به آن‌ها ارجاع می‌دهد خوانده نشدند**، چون خارج از محدوده لینک‌های داده‌شده بودند.
- **Variantهای FA از نظر بصری مقایسه نشدند** (F-009).
- **شمارش استفاده‌ها مبتنی بر Regex است**؛ tear-off و ارجاع نوع شمرده نمی‌شوند.

</div>
