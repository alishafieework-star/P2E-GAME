# FAM-23 — Game rows

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 7 / 24 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 7 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 11 (9 / 4) |
| سطح فعلی → هدف | Local L2 → L2 Local |
| Instance در Figma (EN v0.2) | 258 |
| ردیف مهاجرت | 21 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-077 — Game Row
- Figma: [21058:43878](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43878) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 17 · فیچرهای کد: games، missions، player_profile
- درخت داخلی Figma: Small Button · فرزندِ: Game Hero Card
- سطح هدف: **L2** — used in 1 Figma sections / 3 code features
- [کاندید] Canonical: IMP-180 GameInfoRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-179 | GameActionRow | primary | Local | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP |
| IMP-180 | GameInfoRow | parallel | L2 | lib/shared/widgets/game_info_row.dart:12 | 5 | STANDARD_LEGACY_FILEKEY | 15/0 | 6.78 | KEEP_FIX |
| IMP-181 | MissionGameRow | parallel | Local | lib/features/missions/src/presentation/widgets/mission_game_row.dart:4 | 1 | NONE | 1/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Small Button | IMP-179 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-180 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-181 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |

### FIG-078 — Game List Row
- Figma: [19914:397](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-397) · صفحه Games · 10 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 46 · فیچرهای کد: games، player_profile، missions
- درخت داخلی Figma: Progress Bar، Icon Button، Large Badge Base، Small Button
- سطح هدف: **L2** — used in 1 Figma sections / 3 code features
- [کاندید] Canonical: IMP-182 DownloadGameRow
- بصری: UNVERIFIED · VD-031 VD-032

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-182 | DownloadGameRow | primary | Local | lib/features/games/src/presentation/widgets/download_game_row.dart:10 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | PROMOTE_TO_L2 |
| IMP-183 | ProfileGameRow | parallel | Local | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:147 | 1 | PARTIAL_ELEMENTID_ONLY | 4/4 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-184 | PlayerHubInstalledGame | parallel | Local | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:54 | 1 | NONE | 2/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-185 | _AppRow | parallel | Local | lib/features/missions/src/presentation/apps_screen.dart:309 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Progress Bar | IMP-182 | USES_CANONICAL_CHILD | IMP-061:AppProgressBar |
| Progress Bar | IMP-183 | NOT_FOUND_IN_SUBTREE |  |
| Progress Bar | IMP-184 | NOT_FOUND_IN_SUBTREE |  |
| Progress Bar | IMP-185 | USES_CANONICAL_CHILD | IMP-061:AppProgressBar |
| Icon Button | IMP-182 | REBUILT_INLINE | src:AppButton:PressAction |
| Icon Button | IMP-183 | REBUILT_INLINE | src:ProfileGameRow:PressAction |
| Icon Button | IMP-184 | REBUILT_INLINE | src:PlayerHubPillAction:PressAction |
| Icon Button | IMP-185 | REBUILT_INLINE | src:MissionSurfaceCard:PressAction |
| Large Badge Base | IMP-182 | NOT_FOUND_IN_SUBTREE |  |
| Large Badge Base | IMP-183 | REBUILT_INLINE | src:ProfileGameRow:Badge |
| Large Badge Base | IMP-184 | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart |
| Large Badge Base | IMP-185 | REBUILT_AS_OTHER_CLASS | MissionCardBadge@lib/features/missions/src/presentation/widgets/mission_card_badge.dart |
| Small Button | IMP-182 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-183 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |
| Small Button | IMP-184 | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart |
| Small Button | IMP-185 | USES_CANONICAL_CHILD | IMP-001:AppButton |

### FIG-079 — Studio News Row
- Figma: [21058:44664](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44664) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 36 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-186 StudioNewsRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-186 | StudioNewsRow | primary | Local | lib/features/games/src/presentation/widgets/studio_news_row.dart:9 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |


### FIG-080 — Studio Game Row
- Figma: [21058:44653](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44653) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 60 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-178 StudioListedGame
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-178 | StudioListedGame | primary | Local | lib/features/games/src/presentation/details/widgets/studio_card.dart:437 | 1 | NONE | 0/0 | 5.3 | KEEP_FIX |
| IMP-179 | GameActionRow | parallel | Local | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |


### FIG-081 — Top Chart Row
- Figma: [21058:43911](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43911) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 94 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-179 GameActionRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-179 | GameActionRow | primary | Local | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-187 | ChartRankMark | part | Local | lib/features/games/src/presentation/widgets/games_item_parts.dart:6 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-188 | GamesChartList | part | Local | lib/features/games/src/presentation/games_catalog_screen.dart:685 | 2 | NONE | 2/0 | 2.48 | KEEP_AS_PART |


### FIG-082 — Bookmark Row
- Figma: [21058:44080](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44080) · صفحه Games · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Games 4 · فیچرهای کد: games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Games) / 1 code feature(s)
- [کاندید] Canonical: IMP-179 GameActionRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-179 | GameActionRow | primary | Local | lib/features/games/src/presentation/widgets/game_action_row.dart:15 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |


### FIG-125 — My Game Row
- Figma: [20213:180](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-180) · صفحه Profile · 4 Variant · محورها `Status|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Settings 1 · فیچرهای کد: player_profile
- درخت داخلی Figma: Large Badge Base، Small Button
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-183 ProfileGameRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-183 | ProfileGameRow | primary | Local | lib/features/player_profile/src/presentation/widgets/profile_games_list.dart:147 | 1 | PARTIAL_ELEMENTID_ONLY | 4/4 | 5.3 | KEEP_FIX |
| IMP-184 | PlayerHubInstalledGame | parallel | Local | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:54 | 1 | NONE | 2/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-183 | REBUILT_INLINE | src:ProfileGameRow:Badge |
| Large Badge Base | IMP-184 | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart |
| Small Button | IMP-183 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |
| Small Button | IMP-184 | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Game Row: GameInfoRow → KEEP_FIX، MissionGameRow → MERGE_INTO_CANONICAL (1 call site، ریسک HIGH)
- Game List Row: DownloadGameRow → PROMOTE_TO_L2، ProfileGameRow → MERGE_INTO_CANONICAL، PlayerHubInstalledGame → MERGE_INTO_CANONICAL، _AppRow → MERGE_INTO_CANONICAL (4 call site، ریسک HIGH)
- Studio Game Row: StudioListedGame → KEEP_FIX، GameActionRow → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)
- My Game Row: ProfileGameRow → KEEP_FIX، PlayerHubInstalledGame → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
