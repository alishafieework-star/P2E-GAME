# FAM-30 — Profile, Stats and Identity verification

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 5 / 22 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 5 / 1 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 10 (9 / 6) |
| سطح فعلی → هدف | Local → L2 Local |
| Instance در Figma (EN v0.2) | 37 |
| ردیف مهاجرت | 13 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-123 — Stat Tile
- Figma: [21058:74563](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74563) · صفحه Profile · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 15 · فیچرهای کد: player_profile، games
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L2** — used in 1 Figma sections / 2 code features
- [کاندید] Canonical: IMP-224 AccountMenuStat
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-224 | AccountMenuStat | primary | Local | lib/features/player_profile/src/presentation/widgets/account_menu_stat.dart:8 | 1 | PARTIAL_ELEMENTID_ONLY | 4/0 | 6.3 | PROMOTE_TO_L2 |
| IMP-225 | _Stat | parallel | Local | lib/features/player_profile/src/presentation/account_menu_screen.dart:545 | 3 | NONE | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-226 | _Stat | parallel | Local | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:138 | 2 | NONE | 4/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-227 | StudioStat | parallel | Local | lib/features/games/src/presentation/widgets/studio_hero.dart:7 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-228 | ProfileInviteStats | parallel | Local | lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:220 | 1 | PARTIAL_ELEMENTID_ONLY | 4/0 | 2.3 | MERGE_INTO_CANONICAL |
| IMP-229 | PlayerHubStatArtwork | part | Local | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:195 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |


### FIG-124 — Achievement Row
- Figma: [20213:90](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-90) · صفحه Profile · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 12 · فیچرهای کد: player_profile
- درخت داخلی Figma: Large Badge Base، Price Tag / Points، Progress Bar
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-230 ProfileAchievementRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-230 | ProfileAchievementRow | primary | Local | lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart:211 | 1 | PARTIAL_ELEMENTID_ONLY | 6/3 | 5.63 | KEEP_FIX |
| IMP-231 | PlayerHubAchievement | parallel | Local | lib/features/player_profile/src/presentation/widgets/player_hub_achievement.dart:6 | 1 | NONE | 1/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-230 | REBUILT_INLINE | src:ProfileAchievementRow:Badge |
| Large Badge Base | IMP-231 | REBUILT_AS_OTHER_CLASS | _BadgeDecor@lib/features/player_profile/src/presentation/widgets/player_hub_achievement.dart |
| Price Tag / Points | IMP-230 | REBUILT_AS_OTHER_CLASS | ProfileAchievementReward@lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart |
| Price Tag / Points | IMP-231 | NOT_FOUND_IN_SUBTREE |  |
| Progress Bar | IMP-230 | USES_NON_CANONICAL_CHILD | IMP-063:ProfileProgressTrack |
| Progress Bar | IMP-231 | NOT_FOUND_IN_SUBTREE |  |

### FIG-128 — Verify Status
- Figma: [20604:196](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-196) · صفحه Profile · 8 Variant · محورها `Status|Language`
- وضعیت: **EXISTS_AS_PRIVATE_WIDGET** (Phase 1: EXISTS_AS_PRIVATE_WIDGET) · اطمینان MEDIUM

- بخش‌های Figma: Shop 1، Wallet 1 · فیچرهای کد: player_profile، shop
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L2** — used in 2 Figma sections / 2 code features
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-004 | AppStatusChip | candidate | L1 | packages/design_system/lib/src/components/badges/app_status_chip.dart:91 | 1 | STANDARD_LEGACY_FILEKEY | 0/3 | 2.3 | VERIFY |
| IMP-238 | _VerificationStatus | candidate | Local | lib/features/shop/src/presentation/shop_verify_first_page.dart:138 | 1 | PARTIAL_ELEMENTID_ONLY | 0/3 | -2.7 | VERIFY |
| IMP-239 | AccountStatus | candidate | Local | lib/features/player_profile/src/presentation/widgets/account_status_parts.dart:26 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | -1.7 | VERIFY |
| IMP-240 | AccountMenuStatusView | candidate | Local | lib/features/player_profile/src/presentation/widgets/account_menu_status_view.dart:4 | 2 | PARTIAL_ELEMENTID_ONLY | 1/0 | -0.52 | VERIFY |


### FIG-130 — Camera View
- Figma: [20605:273](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20605-273) · صفحه Profile · 6 Variant · محورها `Type|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Settings 3 · فیچرهای کد: player_profile
- درخت داخلی Figma: iPhone - Status Bar، Step Wizard، ID Card
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: IMP-242 IdentityDocumentCameraSurface
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-242 | IdentityDocumentCameraSurface | primary | Local | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:16 | 1 | PARTIAL_ELEMENTID_ONLY | 5/0 | 6.3 | KEEP_FIX |
| IMP-243 | IdentityFaceCameraSurface | parallel | Local | lib/features/player_profile/src/presentation/widgets/identity_face_camera_surface.dart:22 | 1 | PARTIAL_ELEMENTID_ONLY | 4/0 | 2.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| iPhone - Status Bar | IMP-242 | LIBRARY_ASSET |  |
| iPhone - Status Bar | IMP-243 | LIBRARY_ASSET |  |
| Step Wizard | IMP-242 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Step Wizard | IMP-243 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| ID Card | IMP-242 | USES_NON_CANONICAL_CHILD | IMP-244:_DocumentGuide |
| ID Card | IMP-243 | REBUILT_INLINE | src:IdentityFaceCameraSurface:Guide |

### FIG-131 — ID Card
- Figma: [20756:203189](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20756-203189) · صفحه Profile · 2 Variant · محورها `Side`
- وضعیت: **EXISTS_PARTIALLY** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان LOW
- [واقعیت] اعتبارسنجی مجدد: _DocumentGuide only positions a guide frame (Stack/PositionedDirectional). The Figma ID Card illustration (rectangles, ellipse, Fill icon) is not drawn.
- بخش‌های Figma: Settings 5 · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی) · فرزندِ: Camera View
- سطح هدف: **Local** — single section (Settings) / 1 code feature(s)
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-244 | _DocumentGuide | candidate | Local | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:344 | 1 | NONE | 0/0 | -1.7 | VERIFY |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Stat Tile: AccountMenuStat → PROMOTE_TO_L2، _Stat → MERGE_INTO_CANONICAL، _Stat → MERGE_INTO_CANONICAL، StudioStat → MERGE_INTO_CANONICAL، ProfileInviteStats → MERGE_INTO_CANONICAL (7 call site، ریسک MEDIUM)
- Achievement Row: ProfileAchievementRow → KEEP_FIX، PlayerHubAchievement → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)
- Camera View: IdentityDocumentCameraSurface → KEEP_FIX، IdentityFaceCameraSurface → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
