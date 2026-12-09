# FAM-14 — App Bar

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 1 / 14 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 1 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 9 (9 / 8) |
| سطح فعلی → هدف | L1 Local L2 → L1 |
| Instance در Figma (EN v0.2) | 51 |
| ردیف مهاجرت | 28 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-035 — App Bar Container
- Figma: [18422:12447](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-12447) · صفحه App Bar · 14 Variant · محورها `Page|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Authentication 34، Home 17 · فیچرهای کد: app، auth، games، home، player_profile، shop، shared/widgets، legal
- درخت داخلی Figma: Price Tag / Icon
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-079 AppBarContent
- بصری: GOLDEN_EXISTS_NOT_FIGMA_COMPARED · VD-021 VD-022 VD-039

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-079 | AppBarContent | primary | L1 | packages/design_system/lib/src/components/app_bars/app_bar_content.dart:24 | 16 | STANDARD_DYNAMIC_FILEKEY | 1/0 | 12.23 | KEEP_FIX |
| IMP-080 | HomeAppBarContent | parallel | Local | lib/features/home/src/presentation/home_app_bar.dart:16 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-081 | _ShopAppBar | parallel | Local | lib/features/shop/src/presentation/shop_screen.dart:71 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-082 | ProfileBackBar | parallel | L2 | lib/shared/widgets/settings_back_bar.dart:10 | 12 | PARTIAL_ELEMENTID_ONLY | 2/0 | 5.11 | MERGE_INTO_CANONICAL |
| IMP-083 | GamesBackBar | parallel | Local | lib/features/games/src/presentation/widgets/games_back_bar.dart:4 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-084 | AccountSubpageBar | parallel | Local | lib/features/player_profile/src/presentation/widgets/account_chrome.dart:33 | 2 | NONE | 2/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-085 | _GameDetailsBar | parallel | Local | lib/features/games/src/presentation/details/game_details_screen.dart:237 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-086 | _GamesBar | parallel | Local | lib/features/games/src/presentation/games_catalog_screen.dart:298 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-087 | _Bar | parallel | Local | lib/features/legal/src/presentation/legal_reader_screen.dart:218 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Icon | IMP-079 | REBUILT_INLINE | src:_AppBarPresentation:Coins |
| Price Tag / Icon | IMP-080 | REBUILT_INLINE | src:HomeAppBarContent:coins |
| Price Tag / Icon | IMP-081 | REBUILT_INLINE | src:_ShopAppBar:coins |
| Price Tag / Icon | IMP-082 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Icon | IMP-083 | REBUILT_INLINE | src:_AppBarPresentation:Coins |
| Price Tag / Icon | IMP-084 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Icon | IMP-085 | REBUILT_INLINE | src:_AppBarPresentation:Coins |
| Price Tag / Icon | IMP-086 | REBUILT_INLINE | src:_GamesBar:Coins |
| Price Tag / Icon | IMP-087 | NOT_FOUND_IN_SUBTREE |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- App Bar Container: AppBarContent → KEEP_FIX، HomeAppBarContent → MERGE_INTO_CANONICAL، _ShopAppBar → MERGE_INTO_CANONICAL، ProfileBackBar → MERGE_INTO_CANONICAL، GamesBackBar → MERGE_INTO_CANONICAL، AccountSubpageBar → MERGE_INTO_CANONICAL، _GameDetailsBar → MERGE_INTO_CANONICAL، _GamesBar → MERGE_INTO_CANONICAL، _Bar → MERGE_INTO_CANONICAL (22 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
