# ADR-DS-03 — معماری Token، Theme، Typography و Generator

وضعیت: **تأییدشده توسط مالک (OD-01) — ثبت‌شده به‌صورت D-379 در decisions.md — فعال**. منبع پیش‌نویس: `docs/design-system/architecture-standardization-master-plan/` (P0، 2026-12-06).
رابطه با تصمیم‌های فعلی: تکمیل D-008؛ اجرای F-002؛ جایگزینی ساختار خروجی Generatorهای فیچری
یافته‌های پوشش‌داده‌شده: F-002, F-003, F-017, F-025, F-026, F-027, F-028, F-029, F-043, F-046, RC-2

## زمینه
۱۷ فایل Token فیچری در DS export می‌شوند. ۱۸ import از L1 به آن‌ها هست. Theme collection با Mode در Pipeline نیست.

## گزینه‌ها
| گزینه | مزایا | معایب | هزینه مهاجرت | ریسک |
|---|---|---|---|---|
| A. همه Tokenها در DS، فقط با namespace فیچری | جابه‌جایی کم | L1 همچنان دامنه‌دار است؛ RC-2 حل نمی‌شود | کم | بالا |
| B. سه سطح Token + خروجی هر لایه در همان لایه (انتخاب) | L1 واقعاً مستقل؛ مالکیت روشن | تغییر مسیر خروجی ۱۷ Generator و import در ~۶۰۰ ارجاع فایل (مکانیکی) | متوسط | متوسط (با Expand-Contract کنترل می‌شود) |
| C. پکیج جدید p2e_product_tokens | مرز سخت | پکیج سوم بدون نیاز؛ L2 و Feature هنوز باید جدا شوند | بالا | متوسط |

## تصمیم پیشنهادی
B.
- `tokens/core`: Primitive از Figma variables.
- `tokens/semantic`: نقش × Brightness × Skin، از Theme collection با Dark/Light modes.
- `tokens/components/<family>.g.dart`: از Component Setهای Master.
- خروجی Tokenهای L2 به `lib/shared/tokens/generated` و Tokenهای Feature به `lib/features/<f>/src/presentation/tokens/generated` می‌رود.

مهاجرت به روش **Expand-Contract** انجام می‌شود:
1. ساخت فایل در مقصد جدید.
2. re-export موقت از مسیر قدیم با علامت `@Deprecated`.
3. مهاجرت import.
4. حذف re-export.

Generatorها بازنویسی نمی‌شوند. یک `tool/tokens/lib/emit.cjs` مشترک ساخته می‌شود (Header، manifest، check) و Generatorها به‌تدریج از آن استفاده می‌کنند.

Typography با نام کامل Figma ادامه می‌یابد. Persian منتظر R-003 است و Kalameh در برابر Vazirmatn تصمیم مالک لازم دارد (OD-06).

Spacing، Radius و Effect که در Figma متغیر ندارند (F-029)، Token مهندسی با Provenance «figma-measured» می‌گیرند.

## پیامدها
Phase 2 باید ۱۸ وابستگی L1 را به Tokenهای Component منتقل کند. شش فایل Token با ds=0 بدون شکستن L1 جابه‌جا می‌شوند: account_menu، home، mission_tours، player_profile، settings_* و games_tour_motion.
