# FAM-24 — Ratings and Reviews

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 4 / 10 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 4 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 6 (4 / 0) |
| سطح فعلی → هدف | Local → Local |
| Instance در Figma (EN v0.2) | 87 |
| ردیف مهاجرت | 1 |
| ریسک | LOW |

## کامپوننت‌ها
### FIG-083 — Comment
- Figma: [18526:11914](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11914) · صفحه Games · 4 Variant · محورها `Theme|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 45 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-189 ReviewTile
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-189 | ReviewTile | primary | Local | lib/features/games/src/presentation/details/widgets/game_ratings.dart:293 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.3 | KEEP_FIX |


### FIG-084 — Rating Summary
- Figma: [21058:44134](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44134) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 15 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-190 RatingSummary
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-190 | RatingSummary | primary | Local | lib/features/games/src/presentation/details/widgets/game_ratings.dart:64 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.3 | KEEP_FIX |
| IMP-191 | _HistogramRow | part | Local | lib/features/games/src/presentation/details/widgets/game_ratings.dart:166 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |


### FIG-085 — AI Review Summary
- Figma: [21058:44159](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44159) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 15 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-192 AiSummaryCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-192 | AiSummaryCard | primary | Local | lib/features/games/src/presentation/details/widgets/game_ratings.dart:220 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.3 | KEEP_FIX |


### FIG-086 — Rate This Game
- Figma: [21058:44190](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44190) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 12 · فیچرهای کد: games
- درخت داخلی Figma: Small Button
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-193 GameReviewAction
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-193 | GameReviewAction | primary | Local | lib/features/games/src/presentation/details/game_review_composer.dart:14 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-194 | _ReviewStars | part | Local | lib/features/games/src/presentation/details/game_review_composer.dart:235 | 2 | NONE | 0/0 | 1.48 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Button | IMP-193 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-194 | REBUILT_AS_OTHER_CLASS | GamesItemAction@lib/features/games/src/presentation/widgets/games_item_parts.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart |


## [پیشنهاد] اصلاح، استخراج و ادغام
- اقدام ادغامی لازم نیست.

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: LOW. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
