# FAM-06 — Switch and Toggle rows

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 2 / 12 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 2 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 4 (4 / 2) |
| سطح فعلی → هدف | L1 Local → L1 Local |
| Instance در Figma (EN v0.2) | 164 |
| ردیف مهاجرت | 40 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-027 — Switch
- Figma: [19875:27](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-27) · صفحه Selection Control System · 8 Variant · محورها `State|Disabled|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 7، Settings 81، Wallet 3، Notifications 66 · فیچرهای کد: games، player_profile
- درخت داخلی Figma: — (اتمی) · فرزندِ: List Item / Toggle، Settings Row، Feature Row
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-046 AppSwitch
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-046 | AppSwitch | primary | L1 | packages/design_system/lib/src/components/fields/app_switch.dart:11 | 3 | STANDARD_LEGACY_FILEKEY | 0/0 | 10.6 | KEEP_FIX |


### FIG-042 — List Item / Toggle
- Figma: [19866:26](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-26) · صفحه Common · 4 Variant · محورها `Toggle|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 7 · فیچرهای کد: player_profile
- درخت داخلی Figma: Switch
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-105 AccountToggleRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-102 | SettingsRow | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | 38 | PARTIAL_ELEMENTID_ONLY | 3/1 | 3.09 | MERGE_INTO_CANONICAL |
| IMP-105 | AccountToggleRow | primary | Local | lib/features/player_profile/src/presentation/account_destinations.dart:2141 | 6 | NONE | 3/0 | 6.85 | KEEP_FIX |
| IMP-106 | ProfilePreferenceRow | parallel | Local | lib/features/player_profile/src/presentation/widgets/profile_preference_row.dart:8 | 2 | PARTIAL_ELEMENTID_ONLY | 2/0 | 2.48 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Switch | IMP-102 | USES_CANONICAL_CHILD | IMP-046:AppSwitch |
| Switch | IMP-105 | NOT_FOUND_IN_SUBTREE |  |
| Switch | IMP-106 | USES_CANONICAL_CHILD | IMP-046:AppSwitch |


## [پیشنهاد] اصلاح، استخراج و ادغام
- List Item / Toggle: SettingsRow → MERGE_INTO_CANONICAL، AccountToggleRow → KEEP_FIX، ProfilePreferenceRow → MERGE_INTO_CANONICAL (40 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
