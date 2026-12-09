# FAM-13 — Steps, Tour and Pager

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 4 / 53 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 4 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 11 (9 / 5) |
| سطح فعلی → هدف | Local L1 → L1 L2 |
| Instance در Figma (EN v0.2) | 316 |
| ردیف مهاجرت | 5 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-034 — Tour Focus Ring
- Figma: [20047:302](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20047-302) · صفحه Tour Guide System · 1 Variant · محورها `-`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Home 13، Mission 82، Games 43، Social 36، Shop 67، Help 10، Wallet 9 · فیچرهای کد: tour
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-073 TourSpotlight
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-073 | TourSpotlight | primary | Local | lib/features/tour/src/presentation/home_tour.dart:789 | 1 | NONE | 0/0 | 5.3 | PROMOTE_TO_L1 |
| IMP-074 | GamesTourSpotlight | parallel | Local | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:21 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 3.3 | MERGE_INTO_CANONICAL |
| IMP-075 | _FocusPainter | part | Local | lib/features/tour/src/presentation/widgets/games_tour_spotlight.dart:82 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-076 | _HolePainter | part | Local | lib/features/tour/src/presentation/home_tour.dart:818 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |


### FIG-033 — Tour Step Dot
- Figma: [20027:285](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20027-285) · صفحه Tour Guide System · 6 Variant · محورها `State|Size`
- وضعیت: **EXISTS_AS_PRIVATE_WIDGET** (Phase 1: EXISTS_AS_PRIVATE_WIDGET) · اطمینان MEDIUM

- بخش‌های Figma: — · فیچرهای کد: tour
- درخت داخلی Figma: — (اتمی) · فرزندِ: Step Wizard
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-077 _Progress
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-077 | _Progress | primary | Local | lib/features/tour/src/presentation/home_tour.dart:671 | 1 | NONE | 2/1 | 5.63 | PROMOTE_TO_L1 |
| IMP-078 | GamesTourMessage | parallel | Local | lib/features/tour/src/presentation/widgets/games_tour_message.dart:6 | 1 | STANDARD_LEGACY_FILEKEY | 6/0 | 4.3 | MERGE_INTO_CANONICAL |


### FIG-040 — Step Wizard
- Figma: [20632:203392](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20632-203392) · صفحه Common · 40 Variant · محورها `Steps|Current|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Shop 11، Settings 16، Wallet 11 · فیچرهای کد: player_profile
- درخت داخلی Figma: Tour Step Dot · فرزندِ: Camera View
- سطح هدف: **L2** — used in 3 Figma sections / 1 code features
- [کاندید] Canonical: IMP-100 AddressSteps
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-100 | AddressSteps | primary | Local | lib/features/player_profile/src/presentation/widgets/address_steps.dart:7 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | PROMOTE_TO_L2 |
| IMP-101 | IdentityFlowForm | candidate | Local | lib/features/player_profile/src/presentation/identity_flow_form.dart:15 | 1 | NONE | 0/0 | -1.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Tour Step Dot | IMP-100 | NOT_FOUND_IN_SUBTREE |  |

### FIG-151 — Pager Dots
- Figma: [20490:43](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20490-43) · صفحه Wallet · 6 Variant · محورها `Active|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Wallet 18 · فیچرهای کد: games، home، missions، shop، onboarding، player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-246 AppPageIndicator
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-246 | AppPageIndicator | primary | L1 | packages/design_system/lib/src/components/collections/app_page_indicator.dart:6 | 9 | STANDARD_LEGACY_FILEKEY | 0/0 | 11 | KEEP_FIX |
| IMP-247 | _Dots | parallel | Local | lib/features/missions/src/presentation/widgets/countdown.dart:131 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-248 | _Dots | parallel | Local | lib/features/onboarding/src/presentation/onboarding_screen.dart:332 | 1 | NONE | 2/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-249 | _WalletDots | parallel | Local | lib/features/player_profile/src/presentation/account_reference_pages.dart:743 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Tour Focus Ring: TourSpotlight → PROMOTE_TO_L1، GamesTourSpotlight → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)
- Tour Step Dot: _Progress → PROMOTE_TO_L1، GamesTourMessage → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)
- Step Wizard: AddressSteps → PROMOTE_TO_L2، IdentityFlowForm → VERIFY (0 call site، ریسک LOW)
- Pager Dots: AppPageIndicator → KEEP_FIX، _Dots → MERGE_INTO_CANONICAL، _Dots → MERGE_INTO_CANONICAL، _WalletDots → MERGE_INTO_CANONICAL (3 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
