# FAM-19 — Map and Address

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 5 / 19 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 4 / 0 / 0 / 1 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 7 (5 / 1) |
| سطح فعلی → هدف | Local L2 → Local L2 |
| Instance در Figma (EN v0.2) | 22 |
| ردیف مهاجرت | 3 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-053 — Map
- Figma: [20606:271](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20606-271) · صفحه Common · 1 Variant · محورها `-`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Settings 3 · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-130 AccountAddressMapScreen
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-130 | AccountAddressMapScreen | primary | Local | lib/features/player_profile/src/presentation/account_address_map_screen.dart:24 | 1 | NONE | 0/0 | 5.3 | KEEP_FIX |
| IMP-131 | _MapPage | part | Local | lib/features/player_profile/src/presentation/account_address_map_screen.dart:52 | 1 | NONE | 1/1 | 1.3 | KEEP_AS_PART |
| IMP-132 | AddressMapPreview | parallel | Local | lib/features/player_profile/src/presentation/widgets/address_map_preview.dart:8 | 1 | PARTIAL_ELEMENTID_ONLY | 3/2 | 1.5 | MERGE_INTO_CANONICAL |


### FIG-049 — Map Marker
- Figma: [20607:279](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-279) · صفحه Common · 7 Variant · محورها `Type`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Settings 4 · فیچرهای کد: player_profile
- درخت داخلی Figma: Logo Tile
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-133 AddressMapPin
- بصری: UNVERIFIED · VD-025 VD-026 VD-027 VD-028

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-133 | AddressMapPin | primary | Local | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:237 | 1 | NONE | 2/6 | 4.8 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Logo Tile | IMP-133 | NOT_FOUND_IN_SUBTREE |  |

### FIG-050 — Map Control
- Figma: [20607:296](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-296) · صفحه Common · 3 Variant · محورها `Type`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Settings 2 · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-134 AddressMapControls
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-067 | AddressMapIconAction | part | Local | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:108 | 4 | PARTIAL_ELEMENTID_ONLY | 0/4 | 0.7 | KEEP_AS_PART |
| IMP-134 | AddressMapControls | primary | Local | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:168 | 1 | NONE | 0/5 | 4.3 | KEEP_FIX |


### FIG-051 — Map Callout
- Figma: [21056:621](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-621) · صفحه Common · 2 Variant · محورها `Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM · دلیل نبود: COMPONENT_NOT_FOUND
- [واقعیت] اعتبارسنجی مجدد: Candidate rejected. AddressMapFooter is a bottom footer with AppButton, not a pin callout (Outline icon + 2 texts). No callout over the map was found.
- بخش‌های Figma: Settings 1 · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-135 | AddressMapFooter | candidate | Local | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:337 | 1 | PARTIAL_ELEMENTID_ONLY | 6/2 | -1.2 | VERIFY |


### FIG-129 — Address Card
- Figma: [20604:268](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-268) · صفحه Profile · 6 Variant · محورها `Type|Language`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Shop 8، Settings 2، Wallet 2 · فیچرهای کد: player_profile، shop
- درخت داخلی Figma: Medium Badge Base، Radio
- سطح هدف: **L2** — used in 3 Figma sections / 2 code features
- [کاندید] Canonical: IMP-241 AddressSavedCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-241 | AddressSavedCard | primary | L2 | lib/shared/widgets/settings_address_card.dart:13 | 2 | PARTIAL_ELEMENTID_ONLY | 12/2 | 8.19 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Medium Badge Base | IMP-241 | REBUILT_INLINE | src:AddressSavedCard:badge |
| Radio | IMP-241 | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Map: AccountAddressMapScreen → KEEP_FIX، AddressMapPreview → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
