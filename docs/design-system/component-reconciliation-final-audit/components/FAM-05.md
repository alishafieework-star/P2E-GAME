# FAM-05 — Radio, Choice and Theme selection

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 7 / 47 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 7 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 13 (9 / 5) |
| سطح فعلی → هدف | L1 L2 Local → L1 L2 Local |
| Instance در Figma (EN v0.2) | 117 |
| ردیف مهاجرت | 22 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-017 — Radio Button
- Figma: [16481:4815](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16481-4815) · صفحه Text Field System · 8 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 6 · فیچرهای کد: player_profile، missions، DS
- درخت داخلی Figma: Radio
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-021 AppRadio
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-021 | AppRadio | primary | L1 | packages/design_system/lib/src/components/fields/app_radio.dart:166 | 3 | PARTIAL_ELEMENTID_ONLY | 0/0 | 8.6 | KEEP_FIX |
| IMP-022 | AppRadioGroup | part | L1 | packages/design_system/lib/src/components/fields/app_radio.dart:147 | 3 | NONE | 0/0 | 4.6 | KEEP_AS_PART |
| IMP-023 | AppRadioPresentation | part | L1 | packages/design_system/lib/src/components/fields/app_radio.dart:10 | 2 | NONE | 16/1 | 5.36 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Radio | IMP-021 | USES_CANONICAL_CHILD | IMP-023:AppRadioPresentation |
| Radio | IMP-022 | REBUILT_AS_OTHER_CLASS | _RadioPolicy@packages/design_system/lib/src/components/fields/app_radio.dart |
| Radio | IMP-023 | USES_CANONICAL_CHILD |  |

### FIG-026 — Radio
- Figma: [19875:20](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-20) · صفحه Selection Control System · 3 Variant · محورها `State`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 6، Shop 16، Settings 32، Wallet 24، Notifications 9 · فیچرهای کد: missions، DS، player_profile، shop، shared/widgets
- درخت داخلی Figma: — (اتمی) · فرزندِ: Radio Button، Radio Box، List Item / Radio، Settings Row، Theme Option، Choice Row، Address Card، Card Option، Method Option
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-023 AppRadioPresentation
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-023 | AppRadioPresentation | primary | L1 | packages/design_system/lib/src/components/fields/app_radio.dart:10 | 2 | NONE | 16/1 | 9.36 | KEEP_FIX |
| IMP-044 | SettingsChoiceMark | parallel | L2 | lib/shared/widgets/settings_choice_mark.dart:6 | 9 | NONE | 6/0 | 5 | MERGE_INTO_CANONICAL |
| IMP-045 | ShopSelectionMark | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:237 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |


### FIG-028 — Radio Box
- Figma: [20303:76](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20303-76) · صفحه Selection Control System · 12 Variant · محورها `State|Surface|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Settings 2، Wallet 5 · فیچرهای کد: player_profile
- درخت داخلی Figma: Radio
- سطح هدف: **L2** — used in 2 Figma sections / 1 code features
- [کاندید] Canonical: IMP-047 SettingsRecoveryOption
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-047 | SettingsRecoveryOption | primary | Local | lib/features/player_profile/src/presentation/widgets/settings_password_surfaces.dart:195 | 1 | PARTIAL_ELEMENTID_ONLY | 7/0 | 6.3 | PROMOTE_TO_L2 |
| IMP-048 | AccountLimitOption | parallel | Local | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:4 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-049 | LinkedServiceChoice | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:163 | 1 | NONE | 2/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Radio | IMP-047 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |
| Radio | IMP-048 | NOT_FOUND_IN_SUBTREE |  |
| Radio | IMP-049 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |

### FIG-043 — List Item / Radio
- Figma: [19875:449](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-449) · صفحه Common · 2 Variant · محورها `State`
- وضعیت: **EXISTS_INLINE** (Phase 1: EXISTS_INLINE) · اطمینان MEDIUM

- بخش‌های Figma: — · فیچرهای کد: player_profile
- درخت داخلی Figma: Radio
- سطح هدف: **Local** — single section (—) / 1 code feature(s)
- [کاندید] Canonical: IMP-021 AppRadio
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-021 | AppRadio | part | L1 | packages/design_system/lib/src/components/fields/app_radio.dart:166 | 3 | PARTIAL_ELEMENTID_ONLY | 0/0 | 4.6 | KEEP_FIX |
| IMP-107 | AccountLanguageBody | candidate | Local | lib/features/player_profile/src/presentation/account_language_body.dart:10 | 1 | PARTIAL_ELEMENTID_ONLY | 1/0 | -0.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Radio | IMP-021 | USES_CANONICAL_CHILD | IMP-023:AppRadioPresentation |

### FIG-047 — Theme Option
- Figma: [19875:292](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-292) · صفحه Common · 12 Variant · محورها `Theme|State|Language`
- وضعیت: **EXISTS_EMBEDDED** (Phase 1: EXISTS_EMBEDDED) · اطمینان MEDIUM

- بخش‌های Figma: Settings 3 · فیچرهای کد: player_profile
- درخت داخلی Figma: Radio · فرزندِ: Theme Picker
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-128 SettingsThemePicker
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-128 | SettingsThemePicker | primary | Local | lib/features/player_profile/src/presentation/widgets/settings_theme_picker.dart:10 | 1 | PARTIAL_ELEMENTID_ONLY | 6/0 | 6.3 | KEEP_FIX |
| IMP-129 | _ThemePreview | part | Local | lib/features/player_profile/src/presentation/widgets/settings_theme_picker.dart:146 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Radio | IMP-128 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |
| Radio | IMP-129 | NOT_FOUND_IN_SUBTREE |  |

### FIG-048 — Theme Picker
- Figma: [19875:431](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-431) · صفحه Common · 6 Variant · محورها `Selected|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 1 · فیچرهای کد: player_profile
- درخت داخلی Figma: Theme Option
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-128 SettingsThemePicker
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-128 | SettingsThemePicker | primary | Local | lib/features/player_profile/src/presentation/widgets/settings_theme_picker.dart:10 | 1 | PARTIAL_ELEMENTID_ONLY | 6/0 | 6.3 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Theme Option | IMP-128 | USES_CANONICAL_CHILD | IMP-129:_ThemePreview |

### FIG-127 — Choice Row
- Figma: [20604:175](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-175) · صفحه Profile · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Shop 8، Settings 3، Wallet 2 · فیچرهای کد: player_profile، shop
- درخت داخلی Figma: Medium Badge Base، Radio
- سطح هدف: **L2** — used in 3 Figma sections / 2 code features
- [کاندید] Canonical: IMP-235 IdentityDocumentChoices
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-235 | IdentityDocumentChoices | primary | Local | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:576 | 1 | PARTIAL_ELEMENTID_ONLY | 11/2 | 5.99 | PROMOTE_TO_L2 |
| IMP-236 | _IdentityChoice | part | Local | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:752 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | KEEP_AS_PART |
| IMP-237 | ShopDeliveryRecipient | parallel | Local | lib/features/shop/src/presentation/widgets/shop_delivery_recipient.dart:8 | 2 | PARTIAL_ELEMENTID_ONLY | 9/2 | 2.11 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Medium Badge Base | IMP-235 | USES_CANONICAL_CHILD | IMP-003:AppBadge |
| Medium Badge Base | IMP-236 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Medium Badge Base | IMP-237 | REBUILT_INLINE | src:ShopDeliveryRecipient:badge |
| Radio | IMP-235 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |
| Radio | IMP-236 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Radio | IMP-237 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Radio: AppRadioPresentation → KEEP_FIX، SettingsChoiceMark → MERGE_INTO_CANONICAL، ShopSelectionMark → MERGE_INTO_CANONICAL (10 call site، ریسک HIGH)
- Radio Box: SettingsRecoveryOption → PROMOTE_TO_L2، AccountLimitOption → MERGE_INTO_CANONICAL، LinkedServiceChoice → MERGE_INTO_CANONICAL (3 call site، ریسک LOW)
- Choice Row: IdentityDocumentChoices → PROMOTE_TO_L2، ShopDeliveryRecipient → MERGE_INTO_CANONICAL (2 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
