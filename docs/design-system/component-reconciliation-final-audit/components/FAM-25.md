# FAM-25 — Campaign cards

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 3 / 8 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 2 / 0 / 0 / 1 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 2 (2 / 0) |
| سطح فعلی → هدف | Local L2 → Local L2 |
| Instance در Figma (EN v0.2) | 127 |
| ردیف مهاجرت | 1 |
| ریسک | MEDIUM |

## کامپوننت‌ها
### FIG-091 — Mission Campaign Card
- Figma: [21058:288](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-288) · صفحه Campaign · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Mission 57 · فیچرهای کد: missions
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Mission) / 1 code feature(s)
- [کاندید] Canonical: IMP-200 MissionCampaignBanner
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-200 | MissionCampaignBanner | primary | Local | lib/features/missions/src/presentation/widgets/mission_campaign_banner.dart:4 | 2 | PARTIAL_ELEMENTID_ONLY | 4/0 | 6.48 | KEEP_FIX |


### FIG-092 — Campaign List Card
- Figma: [21058:414](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-414) · صفحه Campaign · 2 Variant · محورها `Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM · دلیل نبود: COMPONENT_NOT_FOUND
- [واقعیت] اعتبارسنجی مجدد: Candidate rejected. MissionCampaignBanner has image + text, no Price Tag / Points and no list layout; it maps to FIG-091.
- بخش‌های Figma: Social 54 · فیچرهای کد: app
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **Local** — single section (Social) / 1 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-201 | CampaignScreen | candidate | Local | lib/features/missions/src/presentation/campaign_screen.dart:19 | 1 | NONE | 0/0 | -1.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | — | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-093 — Event and Offer Card
- Figma: [18526:11872](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11872) · صفحه Campaign · 4 Variant · محورها `Theme|Language`
- وضعیت: **EXISTS_AS_SHARED_COMPONENT** (Phase 1: EXISTS_AS_SHARED_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Games 16 · فیچرهای کد: games، missions
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **L2** — used in 1 Figma sections / 2 code features
- [کاندید] Canonical: IMP-202 EventOfferCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-202 | EventOfferCard | primary | L2 | lib/shared/widgets/event_offer_card.dart:6 | 3 | STANDARD_LEGACY_FILEKEY | 0/0 | 9.6 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | IMP-202 | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge |


## [پیشنهاد] اصلاح، استخراج و ادغام
- اقدام ادغامی لازم نیست.

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ، خانواده‌های L1 فرزند.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: MEDIUM. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
