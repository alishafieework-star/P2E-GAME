# ADR-DS-10 — اعتبارسنجی سه‌دروازه‌ای

وضعیت: **تأییدشده توسط مالک (OD-01) — ثبت‌شده به‌صورت D-386 در decisions.md — فعال**. منبع پیش‌نویس: `docs/design-system/architecture-standardization-master-plan/` (P0، 2026-12-06).
رابطه با تصمیم‌های فعلی: تکمیل D-047 (Baselineها فقط Regression)
یافته‌های پوشش‌داده‌شده: F-048, RF-029, Final audit §06, RC-4

## زمینه
Goldenها Figma را اثبات نمی‌کنند. فقط ۱ از ۱۵۷ کامپوننت با Figma مقایسه شده است.

## گزینه‌ها
| گزینه | مزایا | معایب | هزینه مهاجرت | ریسک |
|---|---|---|---|---|
| A. فقط بازبینی چشمی | ارزان | غیرقابل اندازه‌گیری | کم | بالا |
| B. Harness مرجع: رندر Variant با داده Figma و Diff پیکسلی مقابل Export Master (انتخاب) | اندازه‌پذیر | ساخت Harness و ذخیره رندرهای Figma | متوسط | کم |

## تصمیم پیشنهادی
B. سه دروازه:
- **(G-ARCH)** Checker و Registry check.
- **(G-VIS)** Harness در `apps/design_system_viewer/test/figma_parity/`. Variant با متن نمونه و اندازه Figma، DPR 1، فونت باندل و Dark/Light رندر می‌شود. مقایسه با PNG فقط‌خواندنی Master در Snapshot انجام می‌شود (`renders/<variantId>.png`). معیارها:
  - اندازه دقیق (±0px)
  - ΔE رنگ ≤ 2 در نواحی ثابت
  - Mismatch پیکسلی ≤ 1٪ با mask متن (Anti-aliasing)
  - تفاوت متن با مقایسه Metrics
- **(G-BEH)** تست‌های موجود ویجت، integration و Golden به‌عنوان Regression.

## پیامدها
Phase 3 Harness را می‌سازد. آستانه‌ها تصمیم مالک لازم دارند (OD-05).
