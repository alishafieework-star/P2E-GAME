# FAM-04 — Text Fields

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 5 / 54 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 4 / 1 / 0 / 1 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 11 (8 / 6) |
| سطح فعلی → هدف | L1 Local → L1 L2 |
| Instance در Figma (EN v0.2) | 233 |
| ردیف مهاجرت | 13 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-013 — Base Text Field
- Figma: [18562:5887](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18562-5887) · صفحه Text Field System · 10 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 11، First 4 · فیچرهای کد: auth، player_profile، shop، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-010 AppTextField
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-010 | AppTextField | primary | L1 | packages/design_system/lib/src/components/fields/app_text_field.dart:84 | 9 | PARTIAL_ELEMENTID_ONLY | 0/0 | 9 | KEEP_FIX |
| IMP-011 | AppFieldSurface | part | L1 | packages/design_system/lib/src/components/fields/field_surface.dart:8 | 1 | NONE | 23/0 | 5.3 | KEEP_AS_PART |


### FIG-014 — Base Label Text Field
- Figma: [18994:23694](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23694) · صفحه Text Field System · 12 Variant · محورها `State|Language`
- وضعیت: **EXISTS_PARTIALLY** (Phase 1: EXISTS_PARTIALLY) · اطمینان MEDIUM

- بخش‌های Figma: Mission 64، Games 2، Social 26، Shop 3، Settings 40، Help 6، Wallet 13 · فیچرهای کد: auth، player_profile، shop
- درخت داخلی Figma: — (اتمی) · فرزندِ: Chat Composer
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-010 AppTextField
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-006

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-010 | AppTextField | part | L1 | packages/design_system/lib/src/components/fields/app_text_field.dart:84 | 9 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5 | KEEP_FIX |
| IMP-012 | IdentityFormField | parallel | Local | lib/features/player_profile/src/presentation/widgets/identity_form_field.dart:15 | 4 | NONE | 9/0 | 2.7 | MERGE_INTO_CANONICAL |
| IMP-013 | AddressInputField | parallel | Local | lib/features/player_profile/src/presentation/widgets/address_input_field.dart:14 | 1 | NONE | 7/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-014 | ProfileDisplayNameField | parallel | Local | lib/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart:11 | 1 | PARTIAL_ELEMENTID_ONLY | 3/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-015 | ShopDiscountField | parallel | Local | lib/features/shop/src/presentation/widgets/shop_discount_field.dart:7 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |


### FIG-015 — Base Password Field
- Figma: [18675:14621](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18675-14621) · صفحه Text Field System · 20 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 18، Settings 6 · فیچرهای کد: auth، player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-016 AppPasswordField
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-016 | AppPasswordField | primary | L1 | packages/design_system/lib/src/components/fields/app_text_field.dart:104 | 4 | PARTIAL_ELEMENTID_ONLY | 0/0 | 8.7 | KEEP_FIX |
| IMP-017 | SettingsPasswordField | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_password_field.dart:11 | 4 | PARTIAL_ELEMENTID_ONLY | 5/0 | 2.7 | MERGE_INTO_CANONICAL |


### FIG-016 — OTP Field
- Figma: [18832:8031](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18832-8031) · صفحه Text Field System · 10 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 12، Shop 4، Settings 5 · فیچرهای کد: auth، shop، player_profile، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-018 AppOtpField
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-018 | AppOtpField | primary | L1 | packages/design_system/lib/src/components/fields/app_otp_field.dart:249 | 2 | PARTIAL_ELEMENTID_ONLY | 2/1 | 8.81 | KEEP_FIX |
| IMP-019 | AppOtpCell | part | L1 | packages/design_system/lib/src/components/fields/app_otp_field.dart:35 | 2 | NONE | 0/0 | 4.48 | KEEP_AS_PART |
| IMP-020 | SettingsPasswordOtp | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_password_otp.dart:11 | 2 | PARTIAL_ELEMENTID_ONLY | 1/1 | 1.48 | MERGE_INTO_CANONICAL |


### FIG-018 — Chat Composer
- Figma: [21059:4014](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-4014) · صفحه Text Field System · 2 Variant · محورها `Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM · دلیل نبود: COMPONENT_NOT_FOUND
- [واقعیت] اعتبارسنجی مجدد: Candidate rejected. The only composer-like class is _ReviewComposer (game_review_composer.dart): stars + editor + AppButton. Figma Chat Composer is Outline icon + Base Label Text Field + Fill send icon. Anatomy differs.
- بخش‌های Figma: Mission 6، Social 10، Help 3 · فیچرهای کد: —
- درخت داخلی Figma: Base Label Text Field
- سطح هدف: **L2** — used in 3 Figma sections / 0 code features — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-024 | _AccountFollowupsState._support | candidate | Local | lib/features/player_profile/src/presentation/account_followups.dart:830 | 0 | PARTIAL_ELEMENTID_ONLY | 0/0 | -2 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Base Label Text Field | — | PARENT_HAS_NO_CLASS_IMPL |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Base Label Text Field: AppTextField → KEEP_FIX، IdentityFormField → MERGE_INTO_CANONICAL، AddressInputField → MERGE_INTO_CANONICAL، ProfileDisplayNameField → MERGE_INTO_CANONICAL، ShopDiscountField → MERGE_INTO_CANONICAL (7 call site، ریسک HIGH)
- Base Password Field: AppPasswordField → KEEP_FIX، SettingsPasswordField → MERGE_INTO_CANONICAL (4 call site، ریسک MEDIUM)
- OTP Field: AppOtpField → KEEP_FIX، SettingsPasswordOtp → MERGE_INTO_CANONICAL (2 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
