# FAM-18 — Details, Receipt and Bottom CTA

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 3 / 10 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 3 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 10 (10 / 9) |
| سطح فعلی → هدف | Local → L2 |
| Instance در Figma (EN v0.2) | 296 |
| ردیف مهاجرت | 24 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-045 — Details Card
- Figma: [20207:2683](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20207-2683) · صفحه Common · 4 Variant · محورها `Surface|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Mission 50، Games 24، Shop 34 · فیچرهای کد: shop، missions، games
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **L2** — used in 3 Figma sections / 3 code features
- [کاندید] Canonical: IMP-121 _SummaryValue
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-120 | AppKeyValueRow | candidate | L1 | packages/design_system/lib/src/components/collections/app_key_value_row.dart:108 | 0 | STANDARD_LEGACY_FILEKEY | 0/8 | 2 | VERIFY |
| IMP-121 | _SummaryValue | parallel | Local | lib/features/shop/src/presentation/widgets/shop_receipt.dart:254 | 1 | NONE | 1/0 | 2.3 | PROMOTE_TO_L2 |
| IMP-122 | _ReceiptValue | parallel | Local | lib/features/missions/src/presentation/widgets/mission_receipt.dart:192 | 3 | NONE | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-123 | _AboutFact | parallel | Local | lib/features/games/src/presentation/details/game_about_section.dart:156 | 5 | NONE | 0/0 | 1.78 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-121 | REBUILT_INLINE | src:_SummaryValue:reward |
| Price Tag / Points | IMP-122 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-123 | NOT_FOUND_IN_SUBTREE |  |

### FIG-046 — Bottom CTA
- Figma: [21056:320](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-320) · صفحه Common · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Mission 23، Games 9، Social 9، Shop 74، Settings 17، Help 1، Wallet 12 · فیچرهای کد: player_profile
- درخت داخلی Figma: Medium Fill Button
- سطح هدف: **L2** — used in 7 Figma sections / 1 code features
- [کاندید] Canonical: IMP-126 SettingsActions
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-124 | AppStickyActionBar | candidate | L1 | packages/design_system/lib/src/components/navigation/app_sticky_action_bar.dart:55 | 0 | STANDARD_LEGACY_FILEKEY | 0/4 | 2 | VERIFY |
| IMP-125 | IdentityActionFooter | parallel | Local | lib/features/player_profile/src/presentation/widgets/identity_capture_surfaces.dart:138 | 5 | PARTIAL_ELEMENTID_ONLY | 1/2 | 1.44 | MERGE_INTO_CANONICAL |
| IMP-126 | SettingsActions | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_actions.dart:6 | 1 | PARTIAL_ELEMENTID_ONLY | 1/0 | 2.3 | PROMOTE_TO_L2 |
| IMP-127 | _DestinationState._sheetActions | parallel | Local | lib/features/player_profile/src/presentation/account_destinations.dart:1913 | 0 | NONE | 0/0 | 1 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Medium Fill Button | IMP-125 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Medium Fill Button | IMP-126 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Medium Fill Button | IMP-127 | REBUILT_INLINE | src:_DestinationState:PressAction |

### FIG-106 — Receipt Card
- Figma: [20278:86](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20278-86) · صفحه Store · 4 Variant · محورها `Surface|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Shop 38، Wallet 5 · فیچرهای کد: shop، missions
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **L2** — used in 2 Figma sections / 2 code features
- [کاندید] Canonical: IMP-217 ShopReceipt
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-217 | ShopReceipt | primary | Local | lib/features/shop/src/presentation/widgets/shop_receipt.dart:26 | 1 | PARTIAL_ELEMENTID_ONLY | 0/1 | 4.3 | PROMOTE_TO_L2 |
| IMP-218 | ShopReceiptPaper | parallel | Local | lib/features/shop/src/presentation/widgets/shop_receipt_paper.dart:9 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-219 | ShopPhysicalReceipt | parallel | Local | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:482 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-220 | MissionReceipt | parallel | Local | lib/features/missions/src/presentation/widgets/mission_receipt.dart:11 | 4 | NONE | 6/0 | 2.7 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-217 | REBUILT_INLINE | src:ShopReceipt:pointsAmount |
| Price Tag / Points | IMP-218 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-219 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Price Tag / Points | IMP-220 | USES_NON_CANONICAL_CHILD | IMP-053:MissionRewardRow IMP-054:_RewardPill |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Details Card: AppKeyValueRow → VERIFY، _SummaryValue → PROMOTE_TO_L2، _ReceiptValue → MERGE_INTO_CANONICAL، _AboutFact → MERGE_INTO_CANONICAL (8 call site، ریسک HIGH)
- Bottom CTA: AppStickyActionBar → VERIFY، IdentityActionFooter → MERGE_INTO_CANONICAL، SettingsActions → PROMOTE_TO_L2، _DestinationState._sheetActions → MERGE_INTO_CANONICAL (5 call site، ریسک LOW)
- Receipt Card: ShopReceipt → PROMOTE_TO_L2، ShopReceiptPaper → MERGE_INTO_CANONICAL، ShopPhysicalReceipt → MERGE_INTO_CANONICAL، MissionReceipt → MERGE_INTO_CANONICAL (7 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
