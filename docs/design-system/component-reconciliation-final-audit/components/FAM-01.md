# FAM-01 — Buttons

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 6 / 58 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 6 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 2 (2 / 1) |
| سطح فعلی → هدف | L1 Local → L1 |
| Instance در Figma (EN v0.2) | 1876 |
| ردیف مهاجرت | 20 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-001 — Small Fill Button
- Figma: [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) · صفحه Button System · 12 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 9، Home 17، Mission 257، Shop 12 · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی) · فرزندِ: Daily Streak، Mission Card، Shop Card
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-001 VD-042 VD-044

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |
| IMP-002 | ShopGradientButton | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | NONE | 0/0 | 1.78 | MERGE_INTO_CANONICAL |


### FIG-002 — Medium Fill Button
- Figma: [18437:1809](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1809) · صفحه Button System · 12 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Onboarding 3، Authentication 45، Home 4، First 4، Mission 54، Games 47، Social 17، Shop 97، Settings 96، Help 4، Wallet 75، Notifications 6 · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی) · فرزندِ: Bottom CTA، Game Studio Block، Coming Soon Card
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-002

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |
| IMP-002 | ShopGradientButton | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | NONE | 0/0 | 1.78 | MERGE_INTO_CANONICAL |


### FIG-003 — Large Fill Button
- Figma: [18437:2005](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) · صفحه Button System · 5 Variant · محورها `Button`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: — · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |


### FIG-004 — Small Button
- Figma: [18436:1673](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1673) · صفحه Button System · 12 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Onboarding 3، Authentication 6، Home 145، First 2، Mission 225، Games 285، Social 121، Shop 147، Settings 21، Help 44، Wallet 39، Notifications 12 · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی) · فرزندِ: Notification، Event Card، Daily Streak، Mission Card، Games Expand Card، Studio Card، Game Row، Game List Row، Rate This Game، Help Step، Helpful Prompt، My Game Row، Linked Account Row، Signed-in Account
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-003

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |
| IMP-002 | ShopGradientButton | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | NONE | 0/0 | 1.78 | MERGE_INTO_CANONICAL |


### FIG-005 — Medium Button
- Figma: [18437:1871](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1871) · صفحه Button System · 12 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Mission 15، Social 7، Shop 49، Settings 3، Wallet 5 · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-004

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |
| IMP-002 | ShopGradientButton | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:69 | 5 | NONE | 0/0 | 1.78 | MERGE_INTO_CANONICAL |


### FIG-006 — Large Button
- Figma: [18437:2067](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2067) · صفحه Button System · 5 Variant · محورها `Button`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: — · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Small Fill Button: AppButton → KEEP_FIX، ShopGradientButton → MERGE_INTO_CANONICAL (5 call site، ریسک HIGH)
- Medium Fill Button: AppButton → KEEP_FIX، ShopGradientButton → MERGE_INTO_CANONICAL (5 call site، ریسک HIGH)
- Small Button: AppButton → KEEP_FIX، ShopGradientButton → MERGE_INTO_CANONICAL (5 call site، ریسک HIGH)
- Medium Button: AppButton → KEEP_FIX، ShopGradientButton → MERGE_INTO_CANONICAL (5 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
