# FAM-07 — Chips

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 1 / 4 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 1 / 0 / 0 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 4 (4 / 3) |
| سطح فعلی → هدف | L1 Local → L1 |
| Instance در Figma (EN v0.2) | 667 |
| ردیف مهاجرت | 7 |
| ریسک | HIGH |

## کامپوننت‌ها
### FIG-025 — Chip
- Figma: [19862:42707](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-42707) · صفحه Selection Control System · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_DS_COMPONENT** (Phase 1: EXISTS_AS_DS_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Mission 90، Games 175، Social 120، Shop 25، Settings 30، Help 87، Wallet 125، Notifications 15 · فیچرهای کد: games، player_profile، DS، shop، auth
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **L1** — domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class)
- [کاندید] Canonical: IMP-040 AppFilterChip
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-040 | AppFilterChip | primary | L1 | packages/design_system/lib/src/components/chips/app_filter_chip.dart:98 | 3 | STANDARD_DYNAMIC_FILEKEY | 0/2 | 9.6 | KEEP_FIX |
| IMP-041 | ShopFilterChip | parallel | Local | lib/features/shop/src/presentation/widgets/shop_filter_chip.dart:9 | 5 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.78 | MERGE_INTO_CANONICAL |
| IMP-042 | _ChartChipSlot | parallel | Local | lib/features/games/src/presentation/widgets/games_filter_options.dart:50 | 1 | NONE | 0/0 | 1.3 | MERGE_INTO_CANONICAL |
| IMP-043 | _IdeaPill | parallel | Local | lib/features/auth/src/presentation/username_screen.dart:273 | 1 | PARTIAL_ELEMENTID_ONLY | 0/1 | 0.3 | MERGE_INTO_CANONICAL |



## [پیشنهاد] اصلاح، استخراج و ادغام
- Chip: AppFilterChip → KEEP_FIX، ShopFilterChip → MERGE_INTO_CANONICAL، _ChartChipSlot → MERGE_INTO_CANONICAL، _IdeaPill → MERGE_INTO_CANONICAL (7 call site، ریسک HIGH)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: HIGH. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
