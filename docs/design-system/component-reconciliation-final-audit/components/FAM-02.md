# FAM-02 — Icon Buttons

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 4 / 31 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 4 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 7 (7 / 5) |
| سطح فعلی → هدف | L1 Local → L1 |
| Instance در Figma (EN v0.2) | 34 |
| ردیف مهاجرت | 22 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-007 — Small Icon Button
- Figma: [18436:1735](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1735) · صفحه Button System · 5 Variant · محورها `Button`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: — · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: PARTIALLY_VERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |


### FIG-008 — Medium Icon Button
- Figma: [18437:1933](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1933) · صفحه Button System · 12 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 5 · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: PARTIALLY_VERIFIED · VD-005

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |


### FIG-009 — Large Icon Button
- Figma: [18437:2129](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2129) · صفحه Button System · 10 Variant · محورها `Button|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Wallet 4 · فیچرهای کد: app، auth، games، home، legal، missions، onboarding، player_profile، shop، tour، shared/other، shared/widgets، DS
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-001 AppButton
- بصری: PARTIALLY_VERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-001 | AppButton | primary | L1 | packages/design_system/lib/src/components/buttons/app_button.dart:27 | 215 | STANDARD_DYNAMIC_FILEKEY | 8/0 | 13 | KEEP_FIX |


### FIG-032 — Icon Button
- Figma: [19914:240](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-240) · صفحه Icon Button System · 4 Variant · محورها `Style|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 25 · فیچرهای کد: player_profile، games
- درخت داخلی Figma: — (اتمی) · فرزندِ: Game List Row
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-067 AddressMapIconAction
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-067 | AddressMapIconAction | primary | Local | lib/features/player_profile/src/presentation/widgets/address_map_chrome.dart:108 | 4 | PARTIAL_ELEMENTID_ONLY | 0/4 | 4.7 | PROMOTE_TO_L1 |
| IMP-068 | AccountMenuClose | parallel | Local | lib/features/player_profile/src/presentation/widgets/account_menu_close.dart:7 | 2 | PARTIAL_ELEMENTID_ONLY | 2/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-069 | _QuietIcon | parallel | Local | lib/features/games/src/presentation/details/widgets/game_ratings.dart:414 | 4 | NONE | 0/0 | 1.7 | MERGE_INTO_CANONICAL |
| IMP-070 | _CircleIconButton | parallel | Local | lib/features/games/src/stage/stage_hud.dart:126 | 3 | NONE | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-071 | GamesSearchIcon | parallel | Local | lib/features/games/src/presentation/widgets/games_search_icon.dart:5 | 3 | NONE | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-072 | GamesItemAction | parallel | Local | lib/features/games/src/presentation/widgets/games_item_parts.dart:188 | 10 | NONE | 0/0 | 2.04 | MERGE_INTO_CANONICAL |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Icon Button: AddressMapIconAction → PROMOTE_TO_L1، AccountMenuClose → MERGE_INTO_CANONICAL، _QuietIcon → MERGE_INTO_CANONICAL، _CircleIconButton → MERGE_INTO_CANONICAL، GamesSearchIcon → MERGE_INTO_CANONICAL، GamesItemAction → MERGE_INTO_CANONICAL (22 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
