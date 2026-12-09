# FAM-16 — Page and Section Headers

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 3 / 6 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 3 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 9 (7 / 5) |
| سطح فعلی → هدف | L2 Local L1 → L1 L2 |
| Instance در Figma (EN v0.2) | 1098 |
| ردیف مهاجرت | 32 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-038 — Page Header
- Figma: [21056:26](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-26) · صفحه Common · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Authentication 37، First 4، Mission 52، Games 21، Social 17، Shop 64، Settings 69، Help 12، Wallet 53، Notifications 5 · فیچرهای کد: legal، player_profile، shop، games، missions، auth
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-092 ProfilePageHeading
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-092 | ProfilePageHeading | primary | L2 | lib/shared/widgets/settings_page_heading.dart:40 | 16 | PARTIAL_ELEMENTID_ONLY | 0/0 | 8.23 | MOVE_TO_L1 |
| IMP-093 | GamesPageIntro | parallel | Local | lib/features/games/src/presentation/widgets/games_page_intro.dart:8 | 3 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-094 | MissionHeading | parallel | Local | lib/features/missions/src/presentation/widgets/mission_heading.dart:6 | 10 | NONE | 1/0 | 3.04 | MERGE_INTO_CANONICAL |
| IMP-095 | JourneyHeader | parallel | Local | lib/features/auth/src/presentation/widgets/journey_layout.dart:29 | 4 | NONE | 1/0 | 2.7 | MERGE_INTO_CANONICAL |
| IMP-096 | AuthIntro | parallel | L2 | lib/shared/widgets/auth_intro.dart:4 | 1 | STANDARD_LEGACY_FILEKEY | 2/0 | 6.3 | MERGE_INTO_CANONICAL |
| IMP-097 | IdentityIntroTitle | parallel | Local | lib/features/player_profile/src/presentation/widgets/identity_entry_surfaces.dart:355 | 3 | PARTIAL_ELEMENTID_ONLY | 2/0 | 2.6 | MERGE_INTO_CANONICAL |


### FIG-039 — Section Header
- Figma: [21031:373](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21031-373) · صفحه Common · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 85، Mission 184، Games 246، Shop 58، Settings 2، Help 42، Wallet 69 · فیچرهای کد: missions، games، home، shop
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-098 AppSectionHeader
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-094 | MissionHeading | parallel | Local | lib/features/missions/src/presentation/widgets/mission_heading.dart:6 | 10 | NONE | 1/0 | 3.04 | MERGE_INTO_CANONICAL |
| IMP-098 | AppSectionHeader | primary | L1 | packages/design_system/lib/src/components/collections/app_section_header.dart:11 | 41 | STANDARD_DYNAMIC_FILEKEY | 0/0 | 11.62 | KEEP_FIX |
| IMP-099 | CollectionSection | part | L2 | lib/shared/widgets/collection_section.dart:4 | 26 | STANDARD_LEGACY_FILEKEY | 0/0 | 6.43 | KEEP_AS_PART |


### FIG-087 — Ad Section Header
- Figma: [21033:135736](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135736) · صفحه Ads · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_COMPOSITION** (Phase 1: EXISTS_AS_COMPOSITION) · اطمینان MEDIUM

- بخش‌های Figma: Home 17، Mission 8، Games 53 · فیچرهای کد: games، home، missions، shop
- درخت داخلی Figma: Small Badge Base · فرزندِ: Sponsored Quest
- سطح هدف: **L2** — used in 3 Figma sections / 4 code features
- [کاندید] Canonical: IMP-098 AppSectionHeader
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-098 | AppSectionHeader | part | L1 | packages/design_system/lib/src/components/collections/app_section_header.dart:11 | 41 | STANDARD_DYNAMIC_FILEKEY | 0/0 | 7.62 | KEEP_FIX |
| IMP-195 | HomeDiscoverSection | primary | Local | lib/features/home/src/presentation/home_discover_section.dart:13 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Badge Base | IMP-098 | REBUILT_INLINE | src:AppSectionHeader:badge |
| Small Badge Base | IMP-195 | USES_CANONICAL_CHILD | IMP-003:AppBadge |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Page Header: ProfilePageHeading → MOVE_TO_L1، GamesPageIntro → MERGE_INTO_CANONICAL، MissionHeading → MERGE_INTO_CANONICAL، JourneyHeader → MERGE_INTO_CANONICAL، AuthIntro → MERGE_INTO_CANONICAL، IdentityIntroTitle → MERGE_INTO_CANONICAL (21 call site، ریسک HIGH)
- Section Header: MissionHeading → MERGE_INTO_CANONICAL، AppSectionHeader → KEEP_FIX (10 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
