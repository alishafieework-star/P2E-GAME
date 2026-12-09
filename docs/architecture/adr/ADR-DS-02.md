# ADR-DS-02 — سطوح کامپوننت L1 / L2 / Local و قانون ارتقا

وضعیت: **تأییدشده توسط مالک (OD-01) — ثبت‌شده به‌صورت D-378 در decisions.md — فعال**. منبع پیش‌نویس: `docs/design-system/architecture-standardization-master-plan/` (P0، 2026-12-06).
رابطه با تصمیم‌های فعلی: ثبت F-006؛ جایگزینی بخشی از D-017 («game card در API فیچر games») و D-101 (کارت‌ها)
یافته‌های پوشش‌داده‌شده: F-006, F-022, F-038, F-040, RF-028, RC-6

## زمینه
مالک چارچوب L1/L2/Local را تأیید کرد. D-017 و D-101 کارت‌های بازی را در API عمومی فیچر نگه داشته‌اند و Home از طریق featureEdges آن‌ها را مصرف می‌کند.

## گزینه‌ها
| گزینه | مزایا | معایب | هزینه مهاجرت | ریسک |
|---|---|---|---|---|
| A. کارت‌ها در API فیچر بمانند (وضع موجود) | هزینه صفر؛ Checker پاس | Home و Onboarding و Settings به فیچر games وابسته‌اند؛ مالکیت کارت مشترک نامشخص است | 0 | متوسط |
| B. همه چیزِ چندمصرفی به L2 (انتخاب، فقط Presentational) | مالکیت روشن؛ Edgeهای فیچری فقط برای Section با State | جابه‌جایی فایل و import | متوسط (در چرخه همان خانواده) | کم |
| C. پکیج جداگانه برای L2 | مرز سخت | پیچیدگی Workspace بی‌دلیل | بالا | متوسط |

## تصمیم پیشنهادی
B. تعریف دقیق لایه‌ها در 02-target-architecture.md §1.
- **قانون ارتقا به L2:** ویجت Presentational که در ≥۲ فیچر استفاده شود، یا در Figma زیر یک Set در ≥۲ بخش اپ بیاید.
- **قانون ارتقا به L1:** ویجت بدون معنای دامنه که در Figma در صفحات سیستم پایه (Button/Badge/Field/Selection/Progress/Tab/Toast/Common/Media/Tour/App Bar/Navigator) تعریف شده باشد **و** مسئولیتش بدون داده محصول قابل بیان باشد.
- Section و Moduleهای دارای State در فیچر می‌مانند و از `featureEdges` استفاده می‌کنند.
- جابه‌جایی فقط داخل چرخه همان خانواده انجام می‌شود، نه یکجا.

## پیامدها
GameCompactCard، GameExpandCard، Mission Card (QuestCard)، Leaderboard row، Price Tag، Settings row family و Signed-in Account به L2 منتقل می‌شوند. ۱۲ ویجت تک‌مصرفی `lib/shared/widgets/settings_*` بازبینی می‌شوند: اگر تک‌مالک‌اند به فیچر برمی‌گردند.
