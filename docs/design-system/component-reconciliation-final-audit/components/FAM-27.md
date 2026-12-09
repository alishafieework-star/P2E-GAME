# FAM-27 — Leaderboard

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 1 / 4 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 1 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 4 (3 / 2) |
| سطح فعلی → هدف | L2 Local → L2 |
| Instance در Figma (EN v0.2) | 78 |
| ردیف مهاجرت | 6 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-101 — Leaderboard Row
- Figma: [20247:143755](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-143755) · صفحه Social · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Onboarding 3، Games 5، Social 70 · فیچرهای کد: games، onboarding، shared/widgets
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **L2** — used in 3 Figma sections / 3 code features
- [کاندید] Canonical: IMP-204 LeaderboardRankRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-204 | LeaderboardRankRow | primary | L2 | lib/shared/widgets/leaderboard_board.dart:382 | 3 | NONE | 3/0 | 8.6 | KEEP_FIX |
| IMP-205 | _NameSkeleton | part | L2 | lib/shared/widgets/leaderboard_board.dart:239 | 2 | NONE | 0/1 | 2.48 | KEEP_AS_PART |
| IMP-206 | _RankingRows | parallel | Local | lib/features/games/src/presentation/game_leaderboard_screen.dart:405 | 3 | NONE | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-207 | _RaisedRank | parallel | Local | lib/features/games/src/presentation/game_leaderboard_screen.dart:492 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-204 | USES_NON_CANONICAL_CHILD | IMP-052:LeaderboardPointsTag |
| Price Tag / Points | IMP-205 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Points | IMP-206 | USES_NON_CANONICAL_CHILD | IMP-052:LeaderboardPointsTag |
| Price Tag / Points | IMP-207 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Leaderboard Row: LeaderboardRankRow → KEEP_FIX، _RankingRows → MERGE_INTO_CANONICAL، _RaisedRank → MERGE_INTO_CANONICAL (4 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
