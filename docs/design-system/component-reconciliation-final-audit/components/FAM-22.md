# FAM-22 — Game cards

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 11 / 28 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 11 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 16 (12 / 3) |
| سطح فعلی → هدف | Local → L2 Local |
| Instance در Figma (EN v0.2) | 909 |
| ردیف مهاجرت | 9 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-068 — Game Compact Card
- Figma: [18457:14096](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14096) · صفحه Games · 4 Variant · محورها `Type|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Onboarding 12، Home 136، Games 292، Settings 8 · فیچرهای کد: app، games، onboarding
- درخت داخلی Figma: Price Tag / Points · فرزندِ: Game Studio Block
- سطح هدف: **L2** — used in 4 Figma sections / 3 code features
- [کاندید] Canonical: IMP-164 GameCompactCard
- بصری: PARTIALLY_VERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-164 | GameCompactCard | primary | Local | lib/features/games/src/presentation/widgets/game_compact_card.dart:12 | 5 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.78 | PROMOTE_TO_L2 |
| IMP-165 | _GameCard | parallel | Local | lib/features/onboarding/src/presentation/onboarding_wall.dart:417 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-164 | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge |
| Price Tag / Points | IMP-165 | REBUILT_INLINE | src:_GameCard:reward |

### FIG-069 — Games Expand Card
- Figma: [18457:14486](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14486) · صفحه Games · 2 Variant · محورها `Theme|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 17، Games 34 · فیچرهای کد: games
- درخت داخلی Figma: Price Tag / Points، Small Button
- سطح هدف: **L2** — used in 2 Figma sections / 1 code features
- [کاندید] Canonical: IMP-166 GameExpandCard
- بصری: PARTIALLY_VERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-166 | GameExpandCard | primary | Local | lib/features/games/src/presentation/widgets/game_expand_card.dart:8 | 2 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.48 | PROMOTE_TO_L2 |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-166 | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge |
| Small Button | IMP-166 | USES_CANONICAL_CHILD | IMP-001:AppButton |

### FIG-070 — Game Studio Block
- Figma: [21058:44519](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44519) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_COMPOSITION** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: StudioCard composes GamesItemImage list + AppButton + texts, matching Game Compact Card ×4 + Medium Fill Button. Compact cards are not the canonical GameCompactCard.
- بخش‌های Figma: Games 5 · فیچرهای کد: games
- درخت داخلی Figma: Game Compact Card، Medium Fill Button
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-167 | StudioCard | candidate | Local | lib/features/games/src/presentation/details/widgets/studio_card.dart:17 | 3 | STANDARD_LEGACY_FILEKEY | 0/0 | 0.6 | VERIFY |
| IMP-168 | _GamesSection | candidate | Local | lib/features/games/src/presentation/games_catalog_screen.dart:433 | 1 | NONE | 0/0 | -1.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Game Compact Card | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Medium Fill Button | — | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-071 — Live Event Card
- Figma: [21058:44609](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44609) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 36 · فیچرهای کد: games
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-169 StudioEventCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-169 | StudioEventCard | primary | Local | lib/features/games/src/presentation/widgets/studio_event_card.dart:10 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-169 | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge |

### FIG-072 — Coming Soon Card
- Figma: [21058:44708](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44708) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 12 · فیچرهای کد: games
- درخت داخلی Figma: Price Tag / Points، Medium Fill Button
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-170 ComingSoonCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-170 | ComingSoonCard | primary | Local | lib/features/games/src/presentation/widgets/coming_soon_card.dart:9 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-170 | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge |
| Medium Fill Button | IMP-170 | USES_CANONICAL_CHILD | IMP-001:AppButton |

### FIG-073 — Perk Card
- Figma: [21058:44622](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44622) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 12 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-171 FollowerPerk
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-171 | FollowerPerk | primary | Local | lib/features/games/src/presentation/widgets/follower_perk.dart:29 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-172 | StudioPerkLockIcon | part | Local | lib/features/games/src/presentation/widgets/follower_perk.dart:10 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |


### FIG-074 — Game Hero Card
- Figma: [21059:333](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-333) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 17 · فیچرهای کد: games
- درخت داخلی Figma: Game Row
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-173 HomeHeroBanner
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-173 | HomeHeroBanner | primary | Local | lib/features/games/src/presentation/widgets/home_hero_banner.dart:22 | 2 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.48 | KEEP_FIX |
| IMP-174 | FeaturedGameHero | parallel | Local | lib/features/games/src/presentation/featured_game_hero.dart:15 | 0 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Game Row | IMP-173 | NOT_FOUND_IN_SUBTREE |  |
| Game Row | IMP-174 | USES_NON_CANONICAL_CHILD | IMP-180:GameInfoRow |

### FIG-075 — Game Level Card
- Figma: [21058:44563](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44563) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_PRIVATE_WIDGET** (Phase 1: EXISTS_AS_PRIVATE_WIDGET) · اطمینان MEDIUM

- بخش‌های Figma: Games 5 · فیچرهای کد: games
- درخت داخلی Figma: Price Tag / Icon
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-175 GamePlayProgressSection
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-175 | GamePlayProgressSection | primary | Local | lib/features/games/src/presentation/details/game_play_progress_section.dart:18 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.48 | KEEP_FIX |
| IMP-176 | _ProgressCard | part | Local | lib/features/games/src/presentation/details/game_play_progress_section.dart:136 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | KEEP_AS_PART |
| IMP-177 | _ProgressRing | part | Local | lib/features/games/src/presentation/details/game_play_progress_section.dart:498 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Icon | IMP-175 | REBUILT_INLINE | src:GamePlayProgressSection:AppIconId.star |
| Price Tag / Icon | IMP-176 | NOT_FOUND_IN_SUBTREE |  |
| Price Tag / Icon | IMP-177 | NOT_FOUND_IN_SUBTREE |  |

### FIG-076 — Studio Card
- Figma: [20231:133188](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20231-133188) · صفحه Games · 6 Variant · محورها `Games|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 104 · فیچرهای کد: games
- درخت داخلی Figma: Small Button
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-167 StudioCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-167 | StudioCard | primary | Local | lib/features/games/src/presentation/details/widgets/studio_card.dart:17 | 3 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.6 | KEEP_FIX |
| IMP-178 | StudioListedGame | part | Local | lib/features/games/src/presentation/details/widgets/studio_card.dart:437 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Button | IMP-167 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-178 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |

### FIG-088 — Sponsored Game Card
- Figma: [21033:135766](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135766) · صفحه Ads · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 68، Games 100 · فیچرهای کد: games، home
- درخت داخلی Figma: Small Badge Base
- سطح هدف: **L2** — used in 2 Figma sections / 2 code features
- [کاندید] Canonical: IMP-196 SponsoredGameCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-196 | SponsoredGameCard | primary | Local | lib/features/games/src/presentation/widgets/sponsored_game_card.dart:8 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.48 | PROMOTE_TO_L2 |
| IMP-197 | HomeSponsoredCard | parallel | Local | lib/features/home/src/presentation/widgets/home_sponsored_card.dart:6 | 1 | PARTIAL_ELEMENTID_ONLY | 4/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Badge Base | IMP-196 | USES_CANONICAL_CHILD | IMP-003:AppBadge |
| Small Badge Base | IMP-197 | USES_CANONICAL_CHILD | IMP-003:AppBadge |

### FIG-089 — Sponsored Studio Card
- Figma: [21058:1280](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1280) · صفحه Ads · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 51 · فیچرهای کد: games
- درخت داخلی Figma: Small Badge Base
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-167 StudioCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-167 | StudioCard | primary | Local | lib/features/games/src/presentation/details/widgets/studio_card.dart:17 | 3 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.6 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Badge Base | IMP-167 | USES_CANONICAL_CHILD | IMP-003:AppBadge |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Game Compact Card: GameCompactCard → PROMOTE_TO_L2، _GameCard → MERGE_INTO_CANONICAL (1 call site، ریسک HIGH)
- Games Expand Card: GameExpandCard → PROMOTE_TO_L2 (0 call site، ریسک LOW)
- Game Hero Card: HomeHeroBanner → KEEP_FIX، FeaturedGameHero → MERGE_INTO_CANONICAL (0 call site، ریسک LOW)
- Sponsored Game Card: SponsoredGameCard → PROMOTE_TO_L2، HomeSponsoredCard → MERGE_INTO_CANONICAL (1 call site، ریسک MEDIUM)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
