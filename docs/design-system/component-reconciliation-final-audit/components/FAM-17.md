# FAM-17 — List, Settings and Menu rows

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 6 / 24 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 6 / 0 / 1 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 17 (17 / 13) |
| سطح فعلی → هدف | Local → L2 L1 Local |
| Instance در Figma (EN v0.2) | 1379 |
| ردیف مهاجرت | 41 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-041 — List Item
- Figma: [21056:55](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-55) · صفحه Common · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_NONSTANDARD** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: Figma List Item = leading Fill icon + title/subtitle + trailing Fill icon. SettingsRow and ProfileSummaryRow render that anatomy. Belongs to the Settings Row family; no separate class needed.
- بخش‌های Figma: Mission 187، Games 48، Social 7، Shop 172، Notifications 3 · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L2** — used in 5 Figma sections / 1 code features
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-102 | SettingsRow | candidate | Local | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | 38 | PARTIAL_ELEMENTID_ONLY | 3/1 | 0.09 | VERIFY |
| IMP-103 | ProfileSummaryRow | candidate | Local | lib/features/player_profile/src/presentation/widgets/profile_summary_group.dart:86 | 1 | PARTIAL_ELEMENTID_ONLY | 4/0 | -0.7 | VERIFY |
| IMP-104 | _AccountFollowupsState._row | candidate | Local | lib/features/player_profile/src/presentation/account_followups.dart:900 | 0 | NONE | 0/0 | -2 | VERIFY |


### FIG-052 — Divider
- Figma: [20246:140050](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20246-140050) · صفحه Common · 1 Variant · محورها `-`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 254، Help 62، Wallet 74، Notifications 72 · فیچرهای کد: shop، auth، games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — Divider is listed as L1 by the owner rule
- [کاندید] Canonical: IMP-113 LabeledDivider
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-108 | ShopHairline | parallel | Local | lib/features/shop/src/presentation/widgets/shop_identity.dart:78 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-109 | ShopPackDivider | parallel | Local | lib/features/shop/src/presentation/widgets/shop_pack_divider.dart:5 | 3 | NONE | 0/1 | 0.6 | MERGE_INTO_CANONICAL |
| IMP-110 | ShopTicketDivider | parallel | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:180 | 0 | NONE | 0/0 | 1 | MERGE_INTO_CANONICAL |
| IMP-111 | _CoinDivider | parallel | Local | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:626 | 1 | NONE | 0/1 | 0.3 | MERGE_INTO_CANONICAL |
| IMP-112 | _SummaryDivider | parallel | Local | lib/features/shop/src/presentation/widgets/shop_receipt.dart:341 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-113 | LabeledDivider | parallel | Local | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:43 | 1 | PARTIAL_ELEMENTID_ONLY | 1/0 | 2.3 | PROMOTE_TO_L1 |
| IMP-114 | _Divider | parallel | Local | lib/features/games/src/presentation/details/widgets/game_primary_data.dart:371 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-115 | _DividerStroke | parallel | Local | lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:102 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-116 | _DestinationState._divider | parallel | Local | lib/features/player_profile/src/presentation/account_destinations.dart:1875 | 0 | NONE | 0/0 | 1 | MERGE_INTO_CANONICAL |


### FIG-044 — Settings Row
- Figma: [20686:198749](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20686-198749) · صفحه Common · 14 Variant · محورها `Trailing|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 312، Notifications 95 · فیچرهای کد: player_profile
- درخت داخلی Figma: Switch، Radio، Price Tag / Points
- سطح هدف: **L2** — used in 2 Figma sections / 1 code features
- [کاندید] Canonical: IMP-102 SettingsRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-102 | SettingsRow | primary | Local | lib/features/player_profile/src/presentation/widgets/settings_group.dart:131 | 38 | PARTIAL_ELEMENTID_ONLY | 3/1 | 7.09 | PROMOTE_TO_L2 |
| IMP-117 | _DestinationState._settingsRow | parallel | Local | lib/features/player_profile/src/presentation/account_destinations.dart:1996 | 0 | NONE | 0/0 | 1 | MERGE_INTO_CANONICAL |
| IMP-118 | SettingsVolumeRow | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_volume_row.dart:9 | 2 | PARTIAL_ELEMENTID_ONLY | 1/1 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-119 | _MenuRow | parallel | Local | lib/features/player_profile/src/presentation/account_menu_screen.dart:637 | 11 | NONE | 0/0 | 2.08 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Switch | IMP-102 | USES_CANONICAL_CHILD | IMP-046:AppSwitch |
| Switch | IMP-117 | NOT_FOUND_IN_SUBTREE |  |
| Switch | IMP-118 | NOT_FOUND_IN_SUBTREE |  |
| Switch | IMP-119 | NOT_FOUND_IN_SUBTREE |  |
| Radio | IMP-102 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |
| Radio | IMP-117 | NOT_FOUND_IN_SUBTREE |  |
| Radio | IMP-118 | NOT_FOUND_IN_SUBTREE |  |
| Radio | IMP-119 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-102 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-117 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-118 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-119 | NOT_FOUND_IN_SUBTREE |  |

### FIG-122 — Menu Item
- Figma: [21058:74580](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74580) · صفحه Profile · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 53، Wallet 20 · فیچرهای کد: player_profile
- درخت داخلی Figma: Large Badge Base
- سطح هدف: **L2** — used in 2 Figma sections / 1 code features
- [کاندید] Canonical: IMP-223 AccountMenuItem
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-119 | _MenuRow | parallel | Local | lib/features/player_profile/src/presentation/account_menu_screen.dart:637 | 11 | NONE | 0/0 | 2.08 | MERGE_INTO_CANONICAL |
| IMP-223 | AccountMenuItem | primary | Local | lib/features/player_profile/src/presentation/widgets/account_menu_item.dart:21 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.3 | PROMOTE_TO_L2 |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-119 | REBUILT_INLINE | src:_MenuRow:badge |
| Large Badge Base | IMP-223 | REBUILT_INLINE | src:AccountMenuItem:badge |

### FIG-132 — Device Row
- Figma: [19864:50301](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19864-50301) · صفحه Profile · 1 Variant · محورها `-`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: — · فیچرهای کد: player_profile
- درخت داخلی Figma: Large Badge Base
- سطح هدف: **Local** — single section (—) / 1 code feature(s)
- [کاندید] Canonical: IMP-232 SettingsDeviceCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-232 | SettingsDeviceCard | primary | Local | lib/features/player_profile/src/presentation/widgets/settings_device_card.dart:9 | 1 | PARTIAL_ELEMENTID_ONLY | 4/4 | 5.3 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-232 | NOT_FOUND_IN_SUBTREE |  |

### FIG-126 — Linked Account Row
- Figma: [20213:135](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-135) · صفحه Profile · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 20 · فیچرهای کد: player_profile
- درخت داخلی Figma: Large Badge Base، Small Button
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-233 SettingsLinkedCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-049 | LinkedServiceChoice | parallel | Local | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:163 | 1 | NONE | 2/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-233 | SettingsLinkedCard | primary | Local | lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:9 | 1 | PARTIAL_ELEMENTID_ONLY | 11/3 | 5.87 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-049 | NOT_FOUND_IN_SUBTREE |  |
| Large Badge Base | IMP-233 | REBUILT_INLINE | src:SettingsLinkedCard:Badge |
| Small Button | IMP-049 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |
| Small Button | IMP-233 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Divider: ShopHairline → MERGE_INTO_CANONICAL، ShopPackDivider → MERGE_INTO_CANONICAL، ShopTicketDivider → MERGE_INTO_CANONICAL، _CoinDivider → MERGE_INTO_CANONICAL، _SummaryDivider → MERGE_INTO_CANONICAL، LabeledDivider → PROMOTE_TO_L1، _Divider → MERGE_INTO_CANONICAL، _DividerStroke → MERGE_INTO_CANONICAL، _DestinationState._divider → MERGE_INTO_CANONICAL (10 call site، ریسک HIGH)
- Settings Row: SettingsRow → PROMOTE_TO_L2، _DestinationState._settingsRow → MERGE_INTO_CANONICAL، SettingsVolumeRow → MERGE_INTO_CANONICAL، _MenuRow → MERGE_INTO_CANONICAL (13 call site، ریسک MEDIUM)
- Menu Item: _MenuRow → MERGE_INTO_CANONICAL، AccountMenuItem → PROMOTE_TO_L2 (11 call site، ریسک MEDIUM)
- Linked Account Row: LinkedServiceChoice → MERGE_INTO_CANONICAL، SettingsLinkedCard → KEEP_FIX (1 call site، ریسک LOW)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
