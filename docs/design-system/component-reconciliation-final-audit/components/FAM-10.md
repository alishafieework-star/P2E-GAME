# FAM-10 — Tabs and Segmented Control

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 3 / 13 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 3 / 0 / 1 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 7 (7 / 6) |
| سطح فعلی → هدف | L1 Local → L1 |
| Instance در Figma (EN v0.2) | 376 |
| ردیف مهاجرت | 10 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-022 — Tabs
- Figma: [19875:200](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) · صفحه Tab System · 8 Variant · محورها `Items|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Mission 15، Games 5، Social 49، Shop 5، Settings 4 · فیچرهای کد: player_profile، missions، shop، legal
- درخت داخلی Figma: Tab Item
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-033 AppSegmentedTabs
- بصری: PARTIALLY_VERIFIED · VD-037

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | primary | L1 | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:75 | 1 | STANDARD_LEGACY_FILEKEY | 0/12 | 9.3 | KEEP_FIX |
| IMP-034 | MissionGamesTabs | parallel | Local | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:7 | 1 | NONE | 5/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-035 | ShopInventoryTabs | parallel | Local | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:8 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-036 | SourceLegalTabs | parallel | Local | lib/features/legal/src/presentation/widgets/source_legal_tabs.dart:7 | 1 | PARTIAL_ELEMENTID_ONLY | 4/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-037 | _Tabs | parallel | Local | lib/features/legal/src/presentation/legal_reader_screen.dart:270 | 1 | NONE | 4/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Tab Item | IMP-033 | USES_CANONICAL_CHILD |  |
| Tab Item | IMP-034 | USES_NON_CANONICAL_CHILD |  |
| Tab Item | IMP-035 | REBUILT_INLINE | src:ShopInventoryTabs:Tabs |
| Tab Item | IMP-036 | REBUILT_INLINE | src:SourceLegalTabs:Tabs |
| Tab Item | IMP-037 | USES_NON_CANONICAL_CHILD | IMP-038:_Tab |

### FIG-023 — Tab Item
- Figma: [19875:44](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-44) · صفحه Tab System · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_EMBEDDED** (Phase 1: EXISTS_EMBEDDED) · اطمینان MEDIUM

- بخش‌های Figma: Mission 30، Games 10، Social 240، Shop 10، Settings 8 · فیچرهای کد: player_profile، legal
- درخت داخلی Figma: — (اتمی) · فرزندِ: Tabs
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-033 AppSegmentedTabs
- بصری: PARTIALLY_VERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | primary | L1 | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:75 | 1 | STANDARD_LEGACY_FILEKEY | 0/12 | 9.3 | KEEP_FIX |
| IMP-038 | _Tab | parallel | Local | lib/features/legal/src/presentation/legal_reader_screen.dart:360 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-039 | MissionGamesTabs._tab | parallel | Local | lib/features/missions/src/presentation/widgets/mission_games_tabs.dart:32 | 0 | NONE | 5/0 | 2 | MERGE_INTO_CANONICAL |


### FIG-024 — Segmented Control
- Figma: [19866:51343](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-51343) · صفحه Tab System · 1 Variant · محورها `-`
- وضعیت: **EXISTS_DS_NONSTANDARD_IDENTITY** (Phase 1: NOT_IMPLEMENTED_YET) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: AppSegmentedTabs (DS, componentId tabs.segmented, used in account_destinations.dart:1471) matches the Figma anatomy FH(T*3, FH(T,E), T). Its identity points to file 7BurKbCwclcabEGJ7cLcKz, not the master. Phase 1 NIY described the Social consumer screen, not the component.
- بخش‌های Figma: — · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | candidate | L1 | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart:75 | 1 | STANDARD_LEGACY_FILEKEY | 0/12 | 2.3 | VERIFY |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Tabs: AppSegmentedTabs → KEEP_FIX، MissionGamesTabs → MERGE_INTO_CANONICAL، ShopInventoryTabs → MERGE_INTO_CANONICAL، SourceLegalTabs → MERGE_INTO_CANONICAL، _Tabs → MERGE_INTO_CANONICAL (4 call site، ریسک HIGH)
- Tab Item: AppSegmentedTabs → KEEP_FIX، _Tab → MERGE_INTO_CANONICAL، MissionGamesTabs._tab → MERGE_INTO_CANONICAL (2 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
