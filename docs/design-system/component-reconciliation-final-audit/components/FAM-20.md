# FAM-20 — Home modules

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 4 / 12 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 4 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 9 (5 / 1) |
| سطح فعلی → هدف | Local → Local L2 |
| Instance در Figma (EN v0.2) | 306 |
| ردیف مهاجرت | 5 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-054 — Story
- Figma: [20247:142744](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-142744) · صفحه Home · 6 Variant · محورها `Segments|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 102 · فیچرهای کد: home
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Home) / 1 code feature(s)
- [کاندید] Canonical: IMP-136 HomeStoryTile
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-136 | HomeStoryTile | primary | Local | lib/features/home/src/presentation/widgets/home_story_tile.dart:15 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-137 | _StoryRingPainter | part | Local | lib/features/home/src/presentation/widgets/home_story_tile.dart:136 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |


### FIG-055 — Reel Card
- Figma: [21032:122459](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-122459) · صفحه Home · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 68، Games 68 · فیچرهای کد: home، games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L2** — used in 2 Figma sections / 2 code features
- [کاندید] Canonical: IMP-138 HomeReelTile
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-138 | HomeReelTile | primary | Local | lib/features/home/src/presentation/widgets/home_reel_tile.dart:8 | 1 | NONE | 0/0 | 5.3 | PROMOTE_TO_L2 |
| IMP-139 | ReelTile | parallel | Local | lib/features/games/src/presentation/widgets/reel_tile.dart:9 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |


### FIG-056 — Event Card
- Figma: [21035:21184](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21184) · صفحه Home · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Home 51 · فیچرهای کد: home
- درخت داخلی Figma: Large Badge Base، Small Button
- سطح هدف: **Local** — single section (Home) / 1 code feature(s)
- [کاندید] Canonical: IMP-140 HomeEventBanner
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-140 | HomeEventBanner | primary | Local | lib/features/home/src/presentation/widgets/home_event_banner.dart:19 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-141 | HomeEventSlideView | candidate | Local | lib/features/home/src/presentation/widgets/home_event_banner.dart:6 | 1 | NONE | 0/0 | -1.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-140 | NOT_FOUND_IN_SUBTREE |  |
| Small Button | IMP-140 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |

### FIG-057 — Daily Streak
- Figma: [21035:21310](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21310) · صفحه Home · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 17 · فیچرهای کد: home
- درخت داخلی Figma: Price Tag / Points، Small Button، Small Fill Button
- سطح هدف: **Local** — single section (Home) / 1 code feature(s)
- [کاندید] Canonical: IMP-142 HomeStreakCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-142 | HomeStreakCard | primary | Local | lib/features/home/src/presentation/widgets/home_streak_card.dart:24 | 1 | PARTIAL_ELEMENTID_ONLY | 7/0 | 6.3 | KEEP_FIX |
| IMP-143 | _Week | part | Local | lib/features/home/src/presentation/widgets/home_streak_card.dart:210 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-144 | _Day | part | Local | lib/features/home/src/presentation/widgets/home_streak_card.dart:353 | 1 | NONE | 2/0 | 2.3 | KEEP_AS_PART |
| IMP-145 | _ClaimBar | part | Local | lib/features/home/src/presentation/widgets/home_streak_card.dart:465 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-142 | USES_NON_CANONICAL_CHILD | IMP-056:_CoinTag |
| Price Tag / Points | IMP-143 | REBUILT_INLINE | src:_Day:rewardTotal |
| Price Tag / Points | IMP-144 | REBUILT_INLINE | src:_Day:rewardTotal |
| Price Tag / Points | IMP-145 | NOT_FOUND_IN_SUBTREE |  |
| Small Button | IMP-142 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-143 | NOT_FOUND_IN_SUBTREE |  |
| Small Button | IMP-144 | NOT_FOUND_IN_SUBTREE |  |
| Small Button | IMP-145 | NOT_FOUND_IN_SUBTREE |  |
| Small Fill Button | IMP-142 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Fill Button | IMP-143 | NOT_FOUND_IN_SUBTREE |  |
| Small Fill Button | IMP-144 | NOT_FOUND_IN_SUBTREE |  |
| Small Fill Button | IMP-145 | NOT_FOUND_IN_SUBTREE |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Reel Card: HomeReelTile → PROMOTE_TO_L2، ReelTile → MERGE_INTO_CANONICAL (1 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
