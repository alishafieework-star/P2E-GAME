# FAM-08 — Media Thumbnail

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 2 / 8 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 2 / 0 / 1 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 4 (3 / 2) |
| سطح فعلی → هدف | Local → L1 |
| Instance در Figma (EN v0.2) | 367 |
| ردیف مهاجرت | 3 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-019 — Media Thumbnail
- Figma: [16432:9017](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16432-9017) · صفحه Media System · 4 Variant · محورها `Media|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Shop 34 · فیچرهای کد: games، shop
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free image slot reused by 6+ composites
- [کاندید] Canonical: IMP-025 GameMediaTile
- بصری: UNVERIFIED · VD-007

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-025 | GameMediaTile | primary | Local | lib/features/games/src/presentation/details/widgets/game_media_tile.dart:5 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.3 | PROMOTE_TO_L1 |
| IMP-026 | GameMediaViewer | part | Local | lib/features/games/src/presentation/details/widgets/game_media_viewer.dart:4 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-027 | ShopPhysicalMedia | parallel | Local | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:8 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-028 | ShopPrizeMediaSlider | parallel | Local | lib/features/shop/src/presentation/widgets/shop_prize_detail_content.dart:392 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |


### FIG-062 — Thumbnail
- Figma: [20119:661](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20119-661) · صفحه Mission · 4 Variant · محورها `Type|Language`
- وضعیت: **EXISTS_NONSTANDARD** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: Figma Thumbnail = F(IMG). GamesItemImage = ClipRRect+Image (same anatomy). Six Mission card implementations rebuild it inline (Image+ClipRRect).
- بخش‌های Figma: Home 34، Mission 278، Games 21 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی) · فرزندِ: Mission Card
- سطح هدف: **L1** — domain-free image slot reused by 6+ composites
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-159 | GamesItemImage | candidate | Local | lib/features/games/src/presentation/widgets/games_item_parts.dart:160 | 14 | NONE | 0/0 | -0.82 | VERIFY |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Media Thumbnail: GameMediaTile → PROMOTE_TO_L1، ShopPhysicalMedia → MERGE_INTO_CANONICAL، ShopPrizeMediaSlider → MERGE_INTO_CANONICAL (3 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
