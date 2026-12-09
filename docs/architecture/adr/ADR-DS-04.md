# ADR-DS-04 — Identity متمرکز و نگاشت Node

وضعیت: **تأییدشده توسط مالک (OD-01) — ثبت‌شده به‌صورت D-380 در decisions.md — فعال**. منبع پیش‌نویس: `docs/design-system/architecture-standardization-master-plan/` (P0، 2026-12-06).
رابطه با تصمیم‌های فعلی: تکمیل D-032/D-033 (قرارداد v1.1 بدون تغییر)
یافته‌های پوشش‌داده‌شده: F-005, F-024, F-035, F-036, RF-022, RF-030, BL-001, RC-3

## زمینه
۴۳۷ Literal fileKey در کد هست و هیچ‌کدام به فایل مرجع نیست. ۱۲۹ پیاده‌سازی Identity ندارند. رجیستری componentId↔Set وجود ندارد.

## گزینه‌ها
| گزینه | مزایا | معایب | هزینه مهاجرت | ریسک |
|---|---|---|---|---|
| A. جست‌وجو و جایگزینی fileKey | سریع | nodeIdها اشتباه می‌مانند | کم | بالا |
| B. رجیستری تولیدی + ثابت DesignSource + node-map + Ratchet (انتخاب) | یک منبع؛ تغییر بعدی فایل Figma فقط رجیستری را عوض می‌کند | ابزار تولید رجیستری و یک بار نگاشت node | متوسط | کم |

## تصمیم پیشنهادی
B.
- `design/registry/components.json` (تولیدی از Contract header + Snapshot Master) و `design/registry/node-map.json` (قدیم→Master با وضعیت).
- Generator یک کلاس Dart به نام `DesignSource` و جدول `ComponentSource` (componentId→setId/variantIds) در `identity/generated` می‌سازد.
- ElementIdentity، fileKey و nodeId را از این جدول Resolve می‌کند و فقط componentId و variant key را از ویجت می‌گیرد.
- **Literal ممنوع است.** Checker از شمارش امروز با Ratchet کاهشی اجرا می‌شود.
- Identity برای هر کلاس عمومی L1 و L2 اجباری است. وضعیت `provisional` فقط برای کامپوننت بدون Set در Master.

## پیامدها
Phase 1: نگاشت nodeها با خواندن فقط‌خواندنی Figma. Phase 3: مهاجرت Literalها خانواده به خانواده. Inspector و Viewer باید با Resolver جدید هم‌خوان شوند.
