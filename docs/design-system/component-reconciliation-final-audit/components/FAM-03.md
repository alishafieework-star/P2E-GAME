# FAM-03 — Badges

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 3 / 30 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 3 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 7 (7 / 6) |
| سطح فعلی → هدف | L1 Local → L1 |
| Instance در Figma (EN v0.2) | 742 |
| ردیف مهاجرت | 12 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-010 — Small Badge Base
- Figma: [16448:1663](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16448-1663) · صفحه Badge System · 10 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 85، Games 195 · فیچرهای کد: games، home، missions، player_profile، shop
- درخت داخلی Figma: — (اتمی) · فرزندِ: Ad Section Header، Sponsored Game Card، Sponsored Studio Card
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-003 AppBadge
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-003 | AppBadge | primary | L1 | packages/design_system/lib/src/components/badges/app_badge.dart:9 | 8 | STANDARD_DYNAMIC_FILEKEY | 15/0 | 11.95 | KEEP_FIX |
| IMP-004 | AppStatusChip | parallel | L1 | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | 1 | STANDARD_LEGACY_FILEKEY | 0/3 | 5.3 | MERGE_INTO_CANONICAL |
| IMP-005 | MissionCardBadge | parallel | Local | lib/features/missions/src/presentation/widgets/mission_card_badge.dart:8 | 3 | NONE | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-006 | ShopMethodBadge | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:288 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-007 | AccountMenuBadge | parallel | Local | lib/features/player_profile/src/presentation/widgets/account_menu_badge.dart:6 | 1 | PARTIAL_ELEMENTID_ONLY | 0/2 | 0.3 | MERGE_INTO_CANONICAL |
| IMP-008 | MissionSourceTag | parallel | Local | lib/features/missions/src/presentation/widgets/mission_source_tag.dart:4 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |


### FIG-011 — Medium Badge Base
- Figma: [18437:2201](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2201) · صفحه Badge System · 10 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Mission 4، Shop 8، Settings 2، Wallet 2 · فیچرهای کد: games، home، missions، player_profile
- درخت داخلی Figma: — (اتمی) · فرزندِ: Choice Row، Address Card
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-003 AppBadge
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-003 | AppBadge | primary | L1 | packages/design_system/lib/src/components/badges/app_badge.dart:9 | 8 | STANDARD_DYNAMIC_FILEKEY | 15/0 | 11.95 | KEEP_FIX |
| IMP-004 | AppStatusChip | parallel | L1 | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | 1 | STANDARD_LEGACY_FILEKEY | 0/3 | 5.3 | MERGE_INTO_CANONICAL |


### FIG-012 — Large Badge Base
- Figma: [18437:2275](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2275) · صفحه Badge System · 10 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 51، Mission 156، Games 7، Shop 91، Settings 49، Help 3، Wallet 89 · فیچرهای کد: games، home، missions، player_profile، auth
- درخت داخلی Figma: — (اتمی) · فرزندِ: Event Card، Mission Card، Report Row، Mission History Row، Game List Row، Inventory Item، Payment Method، Transaction Card، Menu Item، Achievement Row، My Game Row، Device Row، Linked Account Row، Tier Badge
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-003 AppBadge
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-003 | AppBadge | primary | L1 | packages/design_system/lib/src/components/badges/app_badge.dart:9 | 8 | STANDARD_DYNAMIC_FILEKEY | 15/0 | 11.95 | KEEP_FIX |
| IMP-009 | UsernameStatusBadge | parallel | Local | lib/features/auth/src/presentation/username_screen.dart:339 | 3 | NONE | 1/0 | 2.6 | MERGE_INTO_CANONICAL |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Small Badge Base: AppBadge → KEEP_FIX، AppStatusChip → MERGE_INTO_CANONICAL، MissionCardBadge → MERGE_INTO_CANONICAL، ShopMethodBadge → MERGE_INTO_CANONICAL، AccountMenuBadge → MERGE_INTO_CANONICAL، MissionSourceTag → MERGE_INTO_CANONICAL (8 call site، ریسک HIGH)
- Medium Badge Base: AppBadge → KEEP_FIX، AppStatusChip → MERGE_INTO_CANONICAL (1 call site، ریسک HIGH)
- Large Badge Base: AppBadge → KEEP_FIX، UsernameStatusBadge → MERGE_INTO_CANONICAL (3 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
