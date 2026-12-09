# ADR-DS-06 — مدیریت Variant و State

وضعیت: **تأییدشده توسط مالک (OD-01) — ثبت‌شده به‌صورت D-382 در decisions.md — فعال**. منبع پیش‌نویس: `docs/design-system/architecture-standardization-master-plan/` (P0، 2026-12-06).
رابطه با تصمیم‌های فعلی: تکمیل D-009؛ رفع F-009، F-010
یافته‌های پوشش‌داده‌شده: F-008, F-009, F-010, F-011, F-020, F-021, F-030, F-041, F-042, F-043, RF-011, RF-013..016, RF-027, RC-7

## زمینه
Variantهای کد بر اساس نیاز فیچر رشد کرده‌اند (shop-discount در TextField، bookmark در AppBar، رنگ آزاد در AppButton). محور Language معادل ندارد.

## گزینه‌ها
| گزینه | مزایا | معایب | هزینه مهاجرت | ریسک |
|---|---|---|---|---|
| A. پارامتر آزاد برای هر نیاز | انعطاف | RC-7 ادامه می‌یابد | 0 | بالا |
| B. Enum برابر محورهای Figma + Extension ثبت‌شده (انتخاب) | قابل ردیابی؛ Checker پذیر | حذف پارامترهای رنگ آزاد و مهاجرت ۳۰٪ فراخوانی‌های AppButton | متوسط | متوسط |

## تصمیم پیشنهادی
B.
- هر محور Figma یک Enum است و نام خام در Contract ثبت می‌شود.
- محور Language با Directionality و Locale پوشش داده می‌شود، محور Theme با Brightness، و Size بین Setهای جدا با یک Enum در همان کلاس.
- State تعاملی (pressed، hover، focus، disabled، loading) از WidgetState است و پارامتر جدا نیست.
- Variant فقط‌کدی فقط به‌صورت `extension` با دلیل در Contract.
- پارامتر Color، TextStyle یا EdgeInsets عمومی در L1 حذف می‌شود و جای آن را Enum tone/appearance می‌گیرد.
- Variant مخصوص یک فیچر (shop-discount، bookmarkBadge) از L1 خارج می‌شود و به Slot یا Composite در L2/Local منتقل می‌شود.

## پیامدها
AppButton (F-010/F-030)، AppTextField، AppBarContent و AppBadge (icon mode) در Phase 4 اصلاح می‌شوند.
