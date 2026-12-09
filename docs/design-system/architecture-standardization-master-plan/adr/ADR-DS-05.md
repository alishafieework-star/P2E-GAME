# ADR-DS-05 — استاندارد Component Contract و Registry

وضعیت: **پیش‌نویس، منتظر تأیید مالک**. پس از تأیید، به‌صورت D-### در `docs/agents/registers/decisions.md` ثبت می‌شود و فایل به `docs/architecture/adr/` منتقل می‌شود.
رابطه با تصمیم‌های فعلی: تکمیل skill p2e-component-contract
یافته‌های پوشش‌داده‌شده: F-040, F-016, RF-020, RC-5

## زمینه
۷۸ Contract متنی بدون قالب. فقط ۲ فایل بخش Variant و ۷ فایل بخش Identity دارند. رجیستری ماشین‌خوان وجود ندارد.

## گزینه‌ها
| گزینه | مزایا | معایب | هزینه مهاجرت | ریسک |
|---|---|---|---|---|
| A. فقط قالب Markdown | ساده | Checker نمی‌تواند بخواند | کم | متوسط |
| B. Front matter YAML در همان Contract + رجیستری تولیدی (انتخاب) | یک فایل برای انسان و ماشین؛ بدون سیستم موازی | نوشتن Header برای ۳۲ خانواده | کم-متوسط | کم |
| C. Storybook/Code Connect | ابزار آماده | Figma فقط‌خواندنی است (Code Connect نوشتن دارد)؛ Viewer موجود تکراری می‌شود | بالا | متوسط |

## تصمیم پیشنهادی
B. Header هر Contract شامل فیلدهای زیر است. Contract متنی فعلی حفظ می‌شود و Header به آن اضافه می‌شود. رجیستری از Contractها، Snapshot و اسکن AST تولید می‌شود. اسکریپت‌های ممیزی نهایی به `tool/registry/` تبدیل می‌شوند.
- family
- figIds
- masterSetIds
- componentId
- level
- dartClass
- canonical
- axes (Figma→enum)
- extensions
- states
- tokens
- allowedWrappers
- goldens
- status
- provenance

## پیامدها
هر خانواده در چرخه خودش Header می‌گیرد. CI فرمان `dart run tool/registry/check.dart` را اجرا می‌کند.
