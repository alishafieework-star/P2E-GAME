# FAM-15 — Navigator Bar

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 2 / 16 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 2 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 4 (2 / 0) |
| سطح فعلی → هدف | L1 → L1 |
| Instance در Figma (EN v0.2) | 292 |
| ردیف مهاجرت | 1 |
| ریسک | LOW |

## کامپوننت‌ها
### FIG-036 — Navigator Bar Container
- Figma: [18422:11475](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11475) · صفحه Navigator Bar · 10 Variant · محورها `Theme|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 17، Shop 101، Settings 55، Help 9، Wallet 17، Notifications 8 · فیچرهای کد: app
- درخت داخلی Figma: Vertical Navigation Item
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-088 AppNavigationBar
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-023 VD-040

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-088 | AppNavigationBar | primary | L1 | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:15 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 8.3 | KEEP_FIX |
| IMP-089 | AppNavigationBarHost | part | L1 | packages/design_system/lib/src/components/navigation/app_navigation_bar.dart:186 | 1 | NONE | 1/0 | 5.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Vertical Navigation Item | IMP-088 | USES_NON_CANONICAL_CHILD | IMP-091:NavigationItemPresentation |
| Vertical Navigation Item | IMP-089 | NOT_FOUND_IN_SUBTREE |  |

### FIG-037 — Vertical Navigation Item
- Figma: [18422:11155](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11155) · صفحه Navigator Bar · 6 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 85 · فیچرهای کد: DS
- درخت داخلی Figma: — (اتمی) · فرزندِ: Navigator Bar Container
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-090 AppNavigationItem
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-024

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-090 | AppNavigationItem | primary | L1 | packages/design_system/lib/src/components/navigation/navigation_item.dart:17 | 0 | PARTIAL_ELEMENTID_ONLY | 0/0 | 8 | KEEP_FIX |
| IMP-091 | NavigationItemPresentation | part | L1 | packages/design_system/lib/src/components/navigation/navigation_item.dart:67 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 4.48 | KEEP_AS_PART |



## [پیشنهاد] اصلاح، استخراج و ادغام
- اقدام ادغامی لازم نیست.

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: LOW. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
