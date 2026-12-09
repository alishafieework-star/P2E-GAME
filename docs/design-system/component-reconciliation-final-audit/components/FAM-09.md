# FAM-09 — Toast and Notification

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 2 / 27 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 2 / 1 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 3 (3 / 2) |
| سطح فعلی → هدف | L2 Local → L1 |
| Instance در Figma (EN v0.2) | 7 |
| ردیف مهاجرت | 6 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-020 — Toast
- Figma: [19845:288](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) · صفحه Toast & Notification System · 16 Variant · محورها `Status|Action|Language`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Social 4، Settings 2، Notifications 1 · فیچرهای کد: games، missions، player_profile، shared/widgets، auth
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-029 ConfirmationToast
- بصری: UNVERIFIED · VD-041

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-029 | ConfirmationToast | primary | L2 | lib/shared/widgets/confirmation_toast.dart:6 | 13 | NONE | 6/0 | 9.15 | MOVE_TO_L1 |
| IMP-030 | AppToast | parallel | Local | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:461 | 4 | PARTIAL_ELEMENTID_ONLY | 3/0 | 2.7 | MERGE_INTO_CANONICAL |
| IMP-031 | SettingsPasswordToast | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_password_toast.dart:11 | 2 | NONE | 2/0 | 2.48 | MERGE_INTO_CANONICAL |


### FIG-021 — Notification
- Figma: [19845:289](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-289) · صفحه Toast & Notification System · 11 Variant · محورها `Type|Status`
- وضعیت: **EXISTS_PARTIALLY** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: ShopPhysicalNotice has Figma anatomy icon + two texts + trailing action for one Type. Figma Type axis (Avatar, Split Buttons, Buttons Below, Actions Below) is not supported.
- بخش‌های Figma: — · فیچرهای کد: shop
- درخت داخلی Figma: Small Button
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: —
- بصری: UNVERIFIED · VD-008 VD-009 VD-010 VD-011

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-032 | ShopPhysicalNotice | candidate | Local | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:701 | 1 | NONE | 0/0 | -1.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Button | — | PARENT_HAS_NO_CLASS_IMPL |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Toast: ConfirmationToast → MOVE_TO_L1، AppToast → MERGE_INTO_CANONICAL، SettingsPasswordToast → MERGE_INTO_CANONICAL (6 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
