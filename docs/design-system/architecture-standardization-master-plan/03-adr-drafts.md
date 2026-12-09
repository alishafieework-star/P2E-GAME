# 03 — تصمیمات معماری (پیش‌نویس ADR)

هیچ‌کدام فعال نیستند. پس از تأیید مالک، هر ADR یک D-### در رجیستر می‌گیرد (ADR-DS-11).

| ADR | موضوع | انتخاب (خلاصه) | جایگزین/تکمیل | یافته‌ها |
|---|---|---|---|---|
| [ADR-DS-01](adr/ADR-DS-01.md) | مرجعیت منبع و مدل Provenance | B. سه منبع با دامنه مشخص: | تکمیل D-001، D-008، D-016؛ بازبینی D-164 و D-193 (بخش منبع) | F-001, F-004, F-005, F-036, F-039, RF-001, RF-030, RC-1 |
| [ADR-DS-02](adr/ADR-DS-02.md) | سطوح کامپوننت L1 / L2 / Local و قانون ارتقا | B. تعریف دقیق لایه‌ها در 02-target-architecture.md §1. | ثبت F-006؛ جایگزینی بخشی از D-017 («game card در API فیچر games») و D-101 (کارت‌ها) | F-006, F-022, F-038, F-040, RF-028, RC-6 |
| [ADR-DS-03](adr/ADR-DS-03.md) | معماری Token، Theme، Typography و Generator | B. | تکمیل D-008؛ اجرای F-002؛ جایگزینی ساختار خروجی Generatorهای فیچری | F-002, F-003, F-017, F-025, F-026, F-027, F-028, F-029, F-043, F-046, RC-2 |
| [ADR-DS-04](adr/ADR-DS-04.md) | Identity متمرکز و نگاشت Node | B. | تکمیل D-032/D-033 (قرارداد v1.1 بدون تغییر) | F-005, F-024, F-035, F-036, RF-022, RF-030, BL-001, RC-3 |
| [ADR-DS-05](adr/ADR-DS-05.md) | استاندارد Component Contract و Registry | B. Header هر Contract شامل فیلدهای زیر است. Contract متنی فعلی حفظ می‌شود و Header به آن اضافه می‌شود. رجیستری از Contractها، Snapshot و اسکن AST تولید می‌شود.  | تکمیل skill p2e-component-contract | F-040, F-016, RF-020, RC-5 |
| [ADR-DS-06](adr/ADR-DS-06.md) | مدیریت Variant و State | B. | تکمیل D-009؛ رفع F-009، F-010 | F-008, F-009, F-010, F-011, F-020, F-021, F-030, F-041, F-042, F-043, RF-011, RF-013..016, RF-027, RC-7 |
| [ADR-DS-07](adr/ADR-DS-07.md) | معماری Compositeها و قانون استخراج | B. Button، IconButton، Badge، Progress Bar، Price Tag، Thumbnail، Timer، Divider و Radio/Switch هرگز درون Composite بازسازی نمی‌شوند. یک جزء داخلی دیگر فقط وقتی | جدید | Final audit §03 (۱۵٪ Canonical)، F-019, F-045, RF-018 |
| [ADR-DS-08](adr/ADR-DS-08.md) | سیاست تعیین تکلیف پیاده‌سازی‌های موازی | B. هر موازی در یکی از چهار دسته قرار می‌گیرد: | جدید | F-013, F-015, F-016, RF-005, RF-026, Final audit §05 |
| [ADR-DS-09](adr/ADR-DS-09.md) | استراتژی مهاجرت: چرخه خانواده‌به‌خانواده با Expand-Contract | B. فازهای 0 تا 3 زیرساخت هستند. از فاز 4 هر خانواده یک چرخه دارد: Contract header → طبقه‌بندی موازی‌ها → اصلاح یا توسعه Canonical → اعتبارسنجی بصری مقابل Master | جایگزینی بند Build order در AGENTS.md برای کار استانداردسازی | Final audit §10, BL-* |
| [ADR-DS-10](adr/ADR-DS-10.md) | اعتبارسنجی سه‌دروازه‌ای | B. سه دروازه: | تکمیل D-047 (Baselineها فقط Regression) | F-048, RF-029, Final audit §06, RC-4 |
| [ADR-DS-11](adr/ADR-DS-11.md) | Governance: ثبت تصمیم، قوانین Agent و پیشگیری | B. | تکمیل D-018 | F-007, F-039, RC-5, RC-6 |
| [ADR-DS-12](adr/ADR-DS-12.md) | جایگاه بخش‌های توسعه‌نیافته (Wallet، Support، Social) | B. این خانواده‌ها از فازهای اجرایی بیرون‌اند. فقط اجزای مشترکشان (Large Badge Base، Price Tag، Radio، Step Wizard، Logo Tile) در خانواده‌های L1/L2 خودشان استاند | جدید (تصمیم محصول جدا: OD-04) | RF-023, RF-024, RF-025, F-012, F-044 |
