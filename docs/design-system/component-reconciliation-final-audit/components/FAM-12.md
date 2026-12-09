# FAM-12 — Progress Bar

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 1 / 42 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 1 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 6 (6 / 5) |
| سطح فعلی → هدف | L1 Local → L1 |
| Instance در Figma (EN v0.2) | 19 |
| ردیف مهاجرت | 9 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-031 — Progress Bar
- Figma: [19882:62](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62) · صفحه Progress Bar System · 42 Variant · محورها `Value|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 15، Settings 4 · فیچرهای کد: app، games، missions، player_profile، shop
- درخت داخلی Figma: — (اتمی) · فرزندِ: Mission Item، Requirement Row، Game List Row، Achievement Row
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-061 AppProgressBar
- بصری: PARTIALLY_VERIFIED · VD-038

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-061 | AppProgressBar | primary | L1 | packages/design_system/lib/src/components/progress/app_progress_bar.dart:87 | 7 | STANDARD_DYNAMIC_FILEKEY | 0/3 | 9.9 | KEEP_FIX |
| IMP-062 | MissionProgressLine | parallel | Local | lib/features/missions/src/presentation/widgets/mission_panel.dart:88 | 3 | NONE | 1/0 | 2.6 | MERGE_INTO_CANONICAL |
| IMP-063 | ProfileProgressTrack | parallel | Local | lib/features/player_profile/src/presentation/widgets/profile_progress_track.dart:9 | 2 | PARTIAL_ELEMENTID_ONLY | 1/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-064 | PlayerHubProgress | parallel | Local | lib/features/player_profile/src/presentation/widgets/player_hub_widgets.dart:290 | 2 | NONE | 2/0 | 2.48 | MERGE_INTO_CANONICAL |
| IMP-065 | _ProgressTrack | parallel | Local | lib/features/games/src/presentation/details/game_play_progress_section.dart:588 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-066 | _DataProgress | parallel | Local | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:888 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Progress Bar: AppProgressBar → KEEP_FIX، MissionProgressLine → MERGE_INTO_CANONICAL، ProfileProgressTrack → MERGE_INTO_CANONICAL، PlayerHubProgress → MERGE_INTO_CANONICAL، _ProgressTrack → MERGE_INTO_CANONICAL، _DataProgress → MERGE_INTO_CANONICAL (9 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
