# FAM-11 — Price Tag (Points / Icon)

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 2 / 92 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 2 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 11 (10 / 8) |
| سطح فعلی → هدف | L2 Local L1 → L2 |
| Instance در Figma (EN v0.2) | 2877 |
| ردیف مهاجرت | 41 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-029 — Price Tag / Points
- Figma: [20078:366](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-366) · صفحه Price Tag System · 72 Variant · محورها `Type|Size|Style|Language`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Onboarding 18، Authentication 2، Home 170، Mission 164، Games 484، Social 159، Shop 98، Settings 48، Wallet 16 · فیچرهای کد: auth، games، missions، onboarding، shared/widgets، home
- درخت داخلی Figma: Price Tag / Icon · فرزندِ: Settings Row، Details Card، Daily Streak، Mission Item، Mission History Row، Game Compact Card، Games Expand Card، Live Event Card، Coming Soon Card، Campaign List Card، Event and Offer Card، Leaderboard Row، Receipt Card، Achievement Row، Wallet Row (Legacy)
- سطح هدف: **L2** — currency/points semantics = product domain; used in every section (owner rule: domain-bearing → not L1)
- [کاندید] Canonical: IMP-050 RewardPill
- بصری: UNVERIFIED · VD-012 VD-013 VD-014 VD-015 VD-016 VD-043

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-050 | RewardPill | primary | L2 | lib/shared/widgets/reward_pill.dart:4 | 1 | STANDARD_LEGACY_FILEKEY | 8/0 | 10.3 | KEEP_FIX |
| IMP-051 | RewardBadge | parallel | L2 | lib/shared/widgets/reward_badge.dart:8 | 10 | STANDARD_LEGACY_FILEKEY | 1/0 | 7.04 | MERGE_INTO_CANONICAL |
| IMP-052 | LeaderboardPointsTag | parallel | L2 | lib/shared/widgets/leaderboard_board.dart:30 | 2 | NONE | 3/0 | 4.48 | MERGE_INTO_CANONICAL |
| IMP-053 | MissionRewardRow | parallel | Local | lib/features/missions/src/presentation/widgets/mission_panel.dart:7 | 4 | NONE | 0/0 | 1.7 | MERGE_INTO_CANONICAL |
| IMP-054 | _RewardPill | parallel | Local | lib/features/missions/src/presentation/widgets/mission_panel.dart:29 | 2 | NONE | 4/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-055 | ShopPriceLine | parallel | Local | lib/features/shop/src/presentation/widgets/shop_price_line.dart:9 | 0 | NONE | 0/0 | 1 | MERGE_INTO_CANONICAL |
| IMP-056 | _CoinTag | parallel | Local | lib/features/home/src/presentation/widgets/home_streak_card.dart:159 | 1 | NONE | 4/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-057 | _PointsPill | parallel | Local | lib/features/auth/src/presentation/account_journey_screens.dart:629 | 1 | NONE | 5/2 | 1.73 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Icon | IMP-050 | REBUILT_INLINE | src:RewardPill:AppIconId.crown |
| Price Tag / Icon | IMP-051 | REBUILT_INLINE | src:_Crown:AppIconId.crown |
| Price Tag / Icon | IMP-052 | REBUILT_INLINE | src:LeaderboardPointsTag:AppIconId.crown |
| Price Tag / Icon | IMP-053 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Icon | IMP-054 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Icon | IMP-055 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Icon | IMP-056 | USES_CANONICAL_CHILD | IMP-058:HtmlCoinMark |
| Price Tag / Icon | IMP-057 | REBUILT_INLINE | src:_PointsPill:AppIconId.crown |

### FIG-030 — Price Tag / Icon
- Figma: [20078:314](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-314) · صفحه Price Tag System · 20 Variant · محورها `Type|Size`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Onboarding 19، Authentication 5، Home 243، First 4، Mission 346، Games 160، Social 140، Shop 641، Settings 44، Wallet 116 · فیچرهای کد: home، shop
- درخت داخلی Figma: — (اتمی) · فرزندِ: Price Tag / Points، App Bar Container، Mission Item، Game Level Card، Shop Card، Transaction Card، Wallet Card (Legacy)، Wallet Transaction
- سطح هدف: **L2** — currency/points semantics = product domain; used in every section (owner rule: domain-bearing → not L1)
- [کاندید] Canonical: IMP-058 HtmlCoinMark
- بصری: UNVERIFIED · VD-017 VD-018 VD-019 VD-020

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-058 | HtmlCoinMark | primary | L2 | lib/shared/widgets/html_coin_mark.dart:4 | 1 | NONE | 2/0 | 8.3 | KEEP_FIX |
| IMP-059 | ShopMoneyIcon | parallel | Local | lib/features/shop/src/presentation/widgets/shop_money_icon.dart:11 | 17 | NONE | 0/0 | 2.26 | MERGE_INTO_CANONICAL |
| IMP-060 | AppIcon | part | L1 | packages/design_system/lib/src/icons/app_icon.dart:7 | 0 | NONE | 0/0 | 4 | KEEP_AS_PART |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Price Tag / Points: RewardPill → KEEP_FIX، RewardBadge → MERGE_INTO_CANONICAL، LeaderboardPointsTag → MERGE_INTO_CANONICAL، MissionRewardRow → MERGE_INTO_CANONICAL، _RewardPill → MERGE_INTO_CANONICAL، ShopPriceLine → MERGE_INTO_CANONICAL، _CoinTag → MERGE_INTO_CANONICAL، _PointsPill → MERGE_INTO_CANONICAL (20 call site، ریسک HIGH)
- Price Tag / Icon: HtmlCoinMark → KEEP_FIX، ShopMoneyIcon → MERGE_INTO_CANONICAL (17 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
