# FAM-21 — Mission Card and Quest

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 10 / 40 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 6 / 0 / 0 / 3 / 0 / 1 |
| پیاده‌سازی (مستقل / موازی) | 17 (12 / 8) |
| سطح فعلی → هدف | Local → L2 Local |
| Instance در Figma (EN v0.2) | 1173 |
| ردیف مهاجرت | 24 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-058 — Quest Node
- Figma: [19882:108](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-108) · صفحه Mission · 6 Variant · محورها `State|Language`
- وضعیت: **EXISTS_EMBEDDED** (Phase 1: EXISTS_EMBEDDED) · اطمینان MEDIUM

- بخش‌های Figma: Home 136 · فیچرهای کد: missions، onboarding
- درخت داخلی Figma: — (اتمی) · فرزندِ: Mission Item
- سطح هدف: **L2** — used in 1 Figma sections / 2 code features
- [کاندید] Canonical: IMP-146 QuestProgress
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-146 | QuestProgress | primary | Local | lib/features/missions/src/presentation/widgets/quest_progress.dart:17 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | PROMOTE_TO_L2 |
| IMP-147 | _Marker | part | Local | lib/features/missions/src/presentation/widgets/quest_progress.dart:316 | 2 | NONE | 0/0 | 1.48 | KEEP_AS_PART |
| IMP-148 | MissionQuestSteps | parallel | Local | lib/features/missions/src/presentation/widgets/mission_quest_steps.dart:5 | 2 | NONE | 4/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-149 | _Node | parallel | Local | lib/features/onboarding/src/presentation/onboarding_steps.dart:429 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |


### FIG-059 — Quest Segment
- Figma: [19882:118](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-118) · صفحه Mission · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_EMBEDDED** (Phase 1: EXISTS_EMBEDDED) · اطمینان MEDIUM

- بخش‌های Figma: Home 102 · فیچرهای کد: missions، onboarding
- درخت داخلی Figma: — (اتمی) · فرزندِ: Mission Item
- سطح هدف: **L2** — used in 1 Figma sections / 2 code features
- [کاندید] Canonical: IMP-146 QuestProgress
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-146 | QuestProgress | primary | Local | lib/features/missions/src/presentation/widgets/quest_progress.dart:17 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | PROMOTE_TO_L2 |
| IMP-150 | _SegmentPaint | part | Local | lib/features/missions/src/presentation/widgets/quest_progress.dart:378 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-151 | _Segment | parallel | Local | lib/features/onboarding/src/presentation/onboarding_steps.dart:534 | 2 | NONE | 0/0 | 1.48 | MERGE_INTO_CANONICAL |


### FIG-060 — Mission Card
- Figma: [19893:55162](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19893-55162) · صفحه Mission · 2 Variant · محورها `Style|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Home 34، Mission 286، Games 21 · فیچرهای کد: missions
- درخت داخلی Figma: Thumbnail، Large Badge Base، Small Button، Mission Item، Timer، Small Fill Button · فرزندِ: Sponsored Quest
- سطح هدف: **L2** — used in 3 Figma sections / 1 code features
- [کاندید] Canonical: IMP-152 QuestCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-152 | QuestCard | primary | Local | lib/features/missions/src/presentation/widgets/quest_card.dart:33 | 1 | STANDARD_LEGACY_FILEKEY | 0/0 | 7.3 | PROMOTE_TO_L2 |
| IMP-153 | MissionTaskCard | parallel | Local | lib/features/missions/src/presentation/widgets/mission_task_card.dart:8 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.48 | MERGE_INTO_CANONICAL |
| IMP-154 | MissionReadyQuestCard | parallel | Local | lib/features/missions/src/presentation/widgets/mission_ready_card.dart:11 | 3 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-155 | MissionPanel | parallel | Local | lib/features/missions/src/presentation/widgets/mission_panel.dart:164 | 2 | NONE | 3/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-156 | MissionStoryCard | parallel | Local | lib/features/missions/src/presentation/widgets/mission_story_card.dart:4 | 0 | NONE | 2/0 | 2 | MERGE_INTO_CANONICAL |
| IMP-157 | MissionSurfaceCard | part | Local | lib/features/missions/src/presentation/widgets/mission_surface_card.dart:10 | 7 | NONE | 7/0 | 2.9 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Thumbnail | IMP-152 | REBUILT_INLINE | Image ClipRRect |
| Thumbnail | IMP-153 | REBUILT_INLINE | Image ClipRRect |
| Thumbnail | IMP-154 | REBUILT_INLINE | Image ClipRRect |
| Thumbnail | IMP-155 | REBUILT_INLINE | ClipRRect |
| Thumbnail | IMP-156 | REBUILT_INLINE | Image ClipRRect |
| Thumbnail | IMP-157 | REBUILT_INLINE | Image ClipRRect |
| Large Badge Base | IMP-152 | REBUILT_AS_OTHER_CLASS | RewardBadge@lib/shared/widgets/reward_badge.dart |
| Large Badge Base | IMP-153 | REBUILT_AS_OTHER_CLASS | _RewardPill@lib/features/missions/src/presentation/widgets/mission_panel.dart |
| Large Badge Base | IMP-154 | REBUILT_AS_OTHER_CLASS | RewardBadge@lib/shared/widgets/reward_badge.dart |
| Large Badge Base | IMP-155 | REBUILT_AS_OTHER_CLASS | _RewardPill@lib/features/missions/src/presentation/widgets/mission_panel.dart |
| Large Badge Base | IMP-156 | NOT_FOUND_IN_SUBTREE |  |
| Large Badge Base | IMP-157 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Small Button | IMP-152 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-153 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Button | IMP-154 | REBUILT_AS_OTHER_CLASS | MissionRewardButton@lib/features/missions/src/presentation/widgets/mission_reward_button.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart MissionInactiveAction@lib/features/missions/src/presentation/widgets/mission_reward_button.dart |
| Small Button | IMP-155 | NOT_FOUND_IN_SUBTREE |  |
| Small Button | IMP-156 | NOT_FOUND_IN_SUBTREE |  |
| Small Button | IMP-157 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |
| Mission Item | IMP-152 | REBUILT_AS_OTHER_CLASS | QuestEntrance@lib/features/missions/src/presentation/widgets/quest_entrance.dart QuestPanel@lib/features/missions/src/presentation/widgets/quest_card.dart QuestProgress@lib/features/missions/src/presentation/widgets/quest_progress.dart |
| Mission Item | IMP-153 | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| Mission Item | IMP-154 | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| Mission Item | IMP-155 | NOT_FOUND_IN_SUBTREE |  |
| Mission Item | IMP-156 | NOT_FOUND_IN_SUBTREE |  |
| Mission Item | IMP-157 | USES_NON_CANONICAL_CHILD |  |
| Timer | IMP-152 | USES_CANONICAL_CHILD | IMP-160:Countdown IMP-161:_FlipDigit |
| Timer | IMP-153 | NOT_FOUND_IN_SUBTREE |  |
| Timer | IMP-154 | REBUILT_INLINE | src:MissionReadyQuestCard:countdown |
| Timer | IMP-155 | NOT_FOUND_IN_SUBTREE |  |
| Timer | IMP-156 | NOT_FOUND_IN_SUBTREE |  |
| Timer | IMP-157 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Small Fill Button | IMP-152 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Fill Button | IMP-153 | USES_CANONICAL_CHILD | IMP-001:AppButton |
| Small Fill Button | IMP-154 | REBUILT_AS_OTHER_CLASS | MissionRewardButton@lib/features/missions/src/presentation/widgets/mission_reward_button.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart MissionInactiveAction@lib/features/missions/src/presentation/widgets/mission_reward_button.dart |
| Small Fill Button | IMP-155 | NOT_FOUND_IN_SUBTREE |  |
| Small Fill Button | IMP-156 | NOT_FOUND_IN_SUBTREE |  |
| Small Fill Button | IMP-157 | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |

### FIG-061 — Mission Item
- Figma: [19882:242](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-242) · صفحه Mission · 4 Variant · محورها `Type|Language`
- وضعیت: **EXISTS_EMBEDDED** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: QuestPanel (quest_card.dart) contains texts + QuestProgress + RewardBadge, matching Mission Item = texts + Progress Bar + 2× Price Tag / Points. Not a standalone class.
- بخش‌های Figma: Home 34، Mission 376، Games 21 · فیچرهای کد: missions
- درخت داخلی Figma: Progress Bar، Price Tag / Points، Price Tag / Icon، Quest Node، Quest Segment · فرزندِ: Mission Card
- سطح هدف: **L2** — used in 3 Figma sections / 1 code features
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-153 | MissionTaskCard | candidate | Local | lib/features/missions/src/presentation/widgets/mission_task_card.dart:8 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | -1.52 | VERIFY |
| IMP-157 | MissionSurfaceCard | candidate | Local | lib/features/missions/src/presentation/widgets/mission_surface_card.dart:10 | 7 | NONE | 7/0 | -0.1 | VERIFY |
| IMP-158 | MissionPanelCard | candidate | Local | lib/features/missions/src/presentation/widgets/mission_story_card.dart:59 | 3 | NONE | 3/0 | -0.4 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Progress Bar | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Price Tag / Points | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Price Tag / Icon | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Quest Node | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Quest Segment | — | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-063 — Timer
- Figma: [21032:113452](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-113452) · صفحه Mission · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Home 34، Games 21 · فیچرهای کد: missions
- درخت داخلی Figma: — (اتمی) · فرزندِ: Mission Card
- سطح هدف: **L2** — used in 2 Figma sections / 1 code features
- [کاندید] Canonical: IMP-160 Countdown
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-160 | Countdown | primary | Local | lib/features/missions/src/presentation/widgets/countdown.dart:14 | 2 | NONE | 0/0 | 5.48 | PROMOTE_TO_L2 |
| IMP-161 | _FlipDigit | part | Local | lib/features/missions/src/presentation/widgets/countdown.dart:157 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-162 | _LiveQuestCountdown | parallel | Local | lib/features/missions/src/presentation/quest_home_section.dart:236 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |


### FIG-064 — Requirements Card
- Figma: [20208:297](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-297) · صفحه Mission · 4 Variant · محورها `Surface|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM · دلیل نبود: COMPONENT_NOT_FOUND
- [واقعیت] اعتبارسنجی مجدد: Candidate rejected. No class or inline subtree renders Requirement Row ×4; the only "requirements" text is the Shop prize section (shop_prizes_screen.dart).
- بخش‌های Figma: Mission 7 · فیچرهای کد: —
- درخت داخلی Figma: Requirement Row
- سطح هدف: **Local** — single section (Mission) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED · VD-029 VD-030

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-163 | inline@shop_prizes_screen.dart:142 | candidate | Local | lib/features/shop/src/presentation/shop_prizes_screen.dart:142 | 0 | NONE | 0/0 | -2 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Requirement Row | — | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-065 — Requirement Row
- Figma: [20208:190](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-190) · صفحه Mission · 8 Variant · محورها `Status|Surface|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: COMPONENT_NOT_FOUND

- بخش‌های Figma: Mission 21 · فیچرهای کد: —
- درخت داخلی Figma: Progress Bar · فرزندِ: Requirements Card
- سطح هدف: **Local** — single section (Mission) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Progress Bar | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-066 — Report Row
- Figma: [21058:1757](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1757) · صفحه Mission · 2 Variant · محورها `Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: COMPONENT_NOT_FOUND

- بخش‌های Figma: Mission 36 · فیچرهای کد: —
- درخت داخلی Figma: Large Badge Base
- سطح هدف: **Local** — single section (Mission) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-067 — Mission History Row
- Figma: [20247:140425](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-140425) · صفحه Mission · 6 Variant · محورها `Status|Language`
- وضعیت: **OUT_OF_SCOPE_BY_DECISION** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان HIGH · دلیل نبود: DECISION_D-223
- [واقعیت] اعتبارسنجی مجدد: D-223: Mission History opens the existing Shop History at /shop/history; no dedicated Mission History route. Row is intentionally not built.
- بخش‌های Figma: Mission 36 · فیچرهای کد: —
- درخت داخلی Figma: Large Badge Base، Price Tag / Points
- سطح هدف: **Local** — single section (Mission) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | — | PARENT_NOT_IMPLEMENTED |  |
| Price Tag / Points | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-090 — Sponsored Quest
- Figma: [21058:1216](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1216) · صفحه Ads · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Mission 8 · فیچرهای کد: missions
- درخت داخلی Figma: Ad Section Header، Mission Card
- سطح هدف: **Local** — single section (Mission) / 1 code feature(s)
- [کاندید] Canonical: IMP-198 MissionSponsoredQuest
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-198 | MissionSponsoredQuest | primary | Local | lib/features/missions/src/presentation/widgets/mission_sponsored_quest.dart:21 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-199 | SponsoredQuestReward | part | Local | lib/features/missions/src/presentation/widgets/mission_sponsored_quest.dart:9 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Ad Section Header | IMP-198 | USES_NON_CANONICAL_CHILD | IMP-098:AppSectionHeader |
| Ad Section Header | IMP-199 | NOT_FOUND_IN_SUBTREE |  |
| Mission Card | IMP-198 | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| Mission Card | IMP-199 | NOT_FOUND_IN_SUBTREE |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Quest Node: QuestProgress → PROMOTE_TO_L2، MissionQuestSteps → MERGE_INTO_CANONICAL، _Node → MERGE_INTO_CANONICAL (3 call site، ریسک MEDIUM)
- Quest Segment: QuestProgress → PROMOTE_TO_L2، _Segment → MERGE_INTO_CANONICAL (2 call site، ریسک MEDIUM)
- Mission Card: QuestCard → PROMOTE_TO_L2، MissionTaskCard → MERGE_INTO_CANONICAL، MissionReadyQuestCard → MERGE_INTO_CANONICAL، MissionPanel → MERGE_INTO_CANONICAL، MissionStoryCard → MERGE_INTO_CANONICAL (7 call site، ریسک MEDIUM)
- Timer: Countdown → PROMOTE_TO_L2، _LiveQuestCountdown → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
