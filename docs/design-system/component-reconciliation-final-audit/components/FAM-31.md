# FAM-31 — Wallet and Payment cards

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 22 / 111 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 5 / 2 / 0 / 17 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 2 (2 / 0) |
| سطح فعلی → هدف | Local → Local |
| Instance در Figma (EN v0.2) | 887 |
| ردیف مهاجرت | 1 |
| ریسک | LOW |

## کامپوننت‌ها
### FIG-133 — Wallet Card (Legacy)
- Figma: [19866:54178](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-54178) · صفحه Profile · 1 Variant · محورها `-`
- وضعیت: **EXISTS_INLINE** (Phase 1: EXISTS_INLINE) · اطمینان MEDIUM

- بخش‌های Figma: Wallet 132 · فیچرهای کد: player_profile
- درخت داخلی Figma: Price Tag / Icon
- سطح هدف: **Local** — single section (Wallet) / 1 code feature(s)
- [کاندید] Canonical: IMP-234 AccountWalletBody
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-234 | AccountWalletBody | primary | Local | lib/features/player_profile/src/presentation/account_reference_pages.dart:361 | 1 | PARTIAL_ELEMENTID_ONLY | 1/0 | 6.3 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Icon | IMP-234 | REBUILT_INLINE | src:AccountWalletBody:AppIconId.crown |

### FIG-134 — Wallet Row (Legacy)
- Figma: [20133:210](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20133-210) · صفحه Profile · 1 Variant · محورها `-`
- وضعیت: **EXISTS_EMBEDDED** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان LOW
- [واقعیت] اعتبارسنجی مجدد: AccountWalletBody renders the legacy wallet row content (balance texts, coin) inline. No standalone row.
- بخش‌های Figma: — · فیچرهای کد: player_profile
- درخت داخلی Figma: Price Tag / Points
- سطح هدف: **Local** — single section (—) / 1 code feature(s)
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-234 | AccountWalletBody | candidate | Local | lib/features/player_profile/src/presentation/account_reference_pages.dart:361 | 1 | PARTIAL_ELEMENTID_ONLY | 1/0 | -0.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Price Tag / Points | — | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-135 — Wallet Card
- Figma: [20502:113](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-113) · صفحه Wallet · 6 Variant · محورها `State|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 132 · فیچرهای کد: —
- درخت داخلی Figma: Card Finish، Card Wordmark، Card Chip، Platform Icons · فرزندِ: Design Tile، Card Editor
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Card Finish | — | PARENT_NOT_IMPLEMENTED |  |
| Card Wordmark | — | PARENT_NOT_IMPLEMENTED |  |
| Card Chip | — | PARENT_NOT_IMPLEMENTED |  |
| Platform Icons | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-136 — Bill Card
- Figma: [20502:335](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-335) · صفحه Wallet · 6 Variant · محورها `State|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 18 · فیچرهای کد: —
- درخت داخلی Figma: Logo Tile
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Logo Tile | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-137 — Card Option
- Figma: [20506:778](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-778) · صفحه Wallet · 12 Variant · محورها `State|Surface|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 3 · فیچرهای کد: —
- درخت داخلی Figma: Card Finish، Radio
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Card Finish | — | PARENT_NOT_IMPLEMENTED |  |
| Radio | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-138 — Design Tile
- Figma: [20506:779](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-779) · صفحه Wallet · 20 Variant · محورها `Access|State|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 80 · فیچرهای کد: —
- درخت داخلی Figma: Wallet Card
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Wallet Card | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-139 — Card Editor
- Figma: [20506:780](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-780) · صفحه Wallet · 6 Variant · محورها `Content|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 1 · فیچرهای کد: —
- درخت داخلی Figma: Wallet Card
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Wallet Card | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-140 — Method Option
- Figma: [20520:1135](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1135) · صفحه Wallet · 8 Variant · محورها `State|Surface|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 10 · فیچرهای کد: —
- درخت داخلی Figma: Logo Tile، Radio
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Logo Tile | — | PARENT_NOT_IMPLEMENTED |  |
| Radio | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-141 — Chip Swatch
- Figma: [20573:197734](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20573-197734) · صفحه Wallet · 2 Variant · محورها `State`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: — · فیچرهای کد: —
- درخت داخلی Figma: Card Chip
- سطح هدف: **Local** — single section (—) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Card Chip | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-142 — Wallet Action
- Figma: [20507:849](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-849) · صفحه Wallet · 8 Variant · محورها `State|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 85 · فیچرهای کد: —
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._


### FIG-144 — Feature Row
- Figma: [20507:851](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-851) · صفحه Wallet · 8 Variant · محورها `Trailing|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 90 · فیچرهای کد: —
- درخت داخلی Figma: Switch
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Switch | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-145 — Detail Row
- Figma: [20507:855](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-855) · صفحه Wallet · 4 Variant · محورها `State|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 11 · فیچرهای کد: —
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._


### FIG-146 — Balance Split
- Figma: [21058:76300](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-76300) · صفحه Wallet · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_PARTIALLY** (Phase 1: EXISTS_PARTIALLY) · اطمینان LOW

- بخش‌های Figma: Wallet 3 · فیچرهای کد: player_profile
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Wallet) / 1 code feature(s)
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-234 | AccountWalletBody | candidate | Local | lib/features/player_profile/src/presentation/account_reference_pages.dart:361 | 1 | PARTIAL_ELEMENTID_ONLY | 1/0 | -0.7 | VERIFY |


### FIG-147 — Wallet Insight
- Figma: [20558:1013](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20558-1013) · صفحه Wallet · 4 Variant · محورها `Direction|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 36 · فیچرهای کد: —
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._


### FIG-148 — Wallet Promo
- Figma: [21058:75900](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-75900) · صفحه Wallet · 2 Variant · محورها `Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 13 · فیچرهای کد: —
- درخت داخلی Figma: Logo Tile
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Logo Tile | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-149 — Card Wordmark
- Figma: [20495:275](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20495-275) · صفحه Wallet · 2 Variant · محورها `Brand|Style`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 132 · فیچرهای کد: —
- درخت داخلی Figma: — (اتمی) · فرزندِ: Wallet Card
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._


### FIG-150 — Logo Tile
- Figma: [20502:459](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-459) · صفحه Wallet · 3 Variant · محورها `Size`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 63 · فیچرهای کد: —
- درخت داخلی Figma: Companies Logo · فرزندِ: Map Marker، Bill Card، Method Option، Wallet Transaction، Wallet Promo
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Companies Logo | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-155 — Platform Mark
- Figma: [20509:715](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20509-715) · صفحه Wallet · 1 Variant · محورها `-`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Wallet 25 · فیچرهای کد: games
- درخت داخلی Figma: Platform Icons
- سطح هدف: **Local** — single section (Wallet) / 1 code feature(s)
- [کاندید] Canonical: IMP-245 PlatformGlyph
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-245 | PlatformGlyph | primary | Local | lib/features/games/src/presentation/details/widgets/game_about_card.dart:130 | 1 | NONE | 0/0 | 5.3 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Platform Icons | IMP-245 | LIBRARY_ASSET |  |

### FIG-156 — Shetab Tile
- Figma: [20520:1025](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1025) · صفحه Wallet · 1 Variant · محورها `-`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 4 · فیچرهای کد: —
- درخت داخلی Figma: Platform Icons
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Platform Icons | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-152 — Tier Badge
- Figma: [20603:1063](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1063) · صفحه Wallet · 10 Variant · محورها `Tier|Language`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 21 · فیچرهای کد: —
- درخت داخلی Figma: Large Badge Base · فرزندِ: Catalog Header
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | — | PARENT_NOT_IMPLEMENTED |  |

### FIG-153 — Catalog Header
- Figma: [21059:1766](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-1766) · صفحه Wallet · 2 Variant · محورها `Language`
- وضعیت: **EXISTS_PARTIALLY** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان LOW
- [واقعیت] اعتبارسنجی مجدد: ShopCatalogHeaderFrame renders title + subtitle; the nested Tier Badge (→ Large Badge Base) is absent.
- بخش‌های Figma: Wallet 16 · فیچرهای کد: shop
- درخت داخلی Figma: Tier Badge
- سطح هدف: **Local** — single section (Wallet) / 1 code feature(s)
- [کاندید] Canonical: —
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-250 | ShopCatalogHeaderFrame | candidate | Local | lib/features/shop/src/presentation/widgets/shop_coin_packs_header.dart:29 | 2 | PARTIAL_ELEMENTID_ONLY | 0/0 | -1.52 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Tier Badge | — | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-154 — Colour Swatch
- Figma: [20603:1082](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1082) · صفحه Wallet · 2 Variant · محورها `State`
- وضعیت: **NOT_FOUND_AFTER_DEEP_SEARCH** (Phase 1: NOT_FOUND_AFTER_DEEP_SEARCH) · اطمینان UNVERIFIED · دلیل نبود: FEATURE_ABSENT_NO_SCOPE_DECISION

- بخش‌های Figma: Wallet 12 · فیچرهای کد: —
- درخت داخلی Figma: — (اتمی)
- سطح هدف: **Local** — single section (Wallet) / 0 code feature(s) — not built
- [کاندید] Canonical: —
- بصری: UNVERIFIED

_پیاده‌سازی ندارد._



## [پیشنهاد] اصلاح، استخراج و ادغام
- اقدام ادغامی لازم نیست.

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: LOW. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
