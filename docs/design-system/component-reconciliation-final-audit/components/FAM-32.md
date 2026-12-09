# FAM-32 — Signed-in Account

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 1 / 2 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 1 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 3 (3 / 2) |
| سطح فعلی → هدف | Local → L2 |
| Instance در Figma (EN v0.2) | 8 |
| ردیف مهاجرت | 5 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-157 — Signed-in Account
- Figma: [21056:1607](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-1607) · صفحه Auth · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 6، First 2 · فیچرهای کد: auth، player_profile
- درخت داخلی Figma: Small Button
- سطح هدف: **L2** — used in 1 Figma sections / 2 code features
- [کاندید] Canonical: IMP-251 PasswordAccountCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-251 | PasswordAccountCard | primary | Local | lib/features/auth/src/presentation/password/widgets/password_account_card.dart:6 | 1 | NONE | 11/0 | 6.3 | PROMOTE_TO_L2 |
| IMP-252 | ContinueAsCard | parallel | Local | lib/features/auth/src/presentation/entry/widgets/continue_as_card.dart:5 | 1 | NONE | 7/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-253 | AccountSwitcherRow | parallel | Local | lib/features/player_profile/src/presentation/widgets/account_switcher_list.dart:61 | 1 | PARTIAL_ELEMENTID_ONLY | 2/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Button | IMP-251 | REBUILT_INLINE | TextButton |
| Small Button | IMP-252 | REBUILT_INLINE | TextButton InkWell |
| Small Button | IMP-253 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Signed-in Account: PasswordAccountCard → PROMOTE_TO_L2، ContinueAsCard → MERGE_INTO_CANONICAL، AccountSwitcherRow → MERGE_INTO_CANONICAL (2 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
