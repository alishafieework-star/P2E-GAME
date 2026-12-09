# FAM-28 — Shop cards and transactions

> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.

## خلاصه
| شاخص | مقدار |
|---|---|
| کامپوننت / Variant | 5 / 72 |
| موجود / جزئی / غیراستاندارد / NF / NIY / OOS | 5 / 0 / 1 / 0 / 0 / 0 |
| پیاده‌سازی (مستقل / موازی) | 9 (6 / 2) |
| سطح فعلی → هدف | Local → Local |
| Instance در Figma (EN v0.2) | 621 |
| ردیف مهاجرت | 13 |
| ریسک | LOW |

## کامپوننت‌ها
### FIG-102 — Shop Card
- Figma: [20122:322](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20122-322) · صفحه Store · 8 Variant · محورها `Type|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Shop 258 · فیچرهای کد: shop
- درخت داخلی Figma: Teal Coin، Price Tag / Icon، Small Fill Button - Dark Mode، Small Fill Button
- سطح هدف: **Local** — single section (Shop) / 1 code feature(s)
- [کاندید] Canonical: IMP-208 ShopPackCard
- بصری: UNVERIFIED · VD-033

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-208 | ShopPackCard | primary | Local | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:19 | 5 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.78 | KEEP_FIX |
| IMP-209 | ShopPhysicalPrizeCard | parallel | Local | lib/features/shop/src/presentation/widgets/shop_physical_prize_card.dart:14 | 3 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.6 | MERGE_INTO_CANONICAL |
| IMP-210 | ShopCategoryCard | candidate | Local | lib/features/shop/src/presentation/widgets/shop_category_card.dart:8 | 4 | PARTIAL_ELEMENTID_ONLY | 0/0 | -1.3 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Teal Coin | IMP-208 | LIBRARY_ASSET |  |
| Teal Coin | IMP-209 | LIBRARY_ASSET |  |
| Price Tag / Icon | IMP-208 | REBUILT_AS_OTHER_CLASS | _CoinPackContents@lib/features/shop/src/presentation/widgets/shop_pack_card.dart _CoinArt@lib/features/shop/src/presentation/widgets/shop_pack_card.dart _InlineCoinValue@lib/features/shop/src/presentation/widgets/shop_pack_card.dart _CoinValue@lib/features/shop/src/presentation/widgets/shop_pack_card.dart |
| Price Tag / Icon | IMP-209 | REBUILT_INLINE | src:ShopGradientButton:coinCompactCtaHeight |
| Small Fill Button - Dark Mode | IMP-208 | LIBRARY_ASSET |  |
| Small Fill Button - Dark Mode | IMP-209 | LIBRARY_ASSET |  |
| Small Fill Button | IMP-208 | USES_NON_CANONICAL_CHILD | IMP-002:ShopGradientButton |
| Small Fill Button | IMP-209 | USES_NON_CANONICAL_CHILD | IMP-002:ShopGradientButton |

### FIG-103 — Inventory Item
- Figma: [20366:802](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20366-802) · صفحه Store · 48 Variant · محورها `Item|Status|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Shop 15 · فیچرهای کد: shop
- درخت داخلی Figma: Large Badge Base
- سطح هدف: **Local** — single section (Shop) / 1 code feature(s)
- [کاندید] Canonical: IMP-211 ShopOwnedItemCard
- بصری: UNVERIFIED · VD-034 VD-035

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-211 | ShopOwnedItemCard | primary | Local | lib/features/shop/src/presentation/widgets/shop_owned_item_card.dart:11 | 1 | NONE | 0/1 | 4.3 | KEEP_FIX |
| IMP-212 | ShopInventoryItems | part | Local | lib/features/shop/src/presentation/widgets/shop_inventory_tabs.dart:54 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-213 | ShopPointsInventory | parallel | Local | lib/features/shop/src/presentation/widgets/shop_points_inventory.dart:6 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 1.3 | MERGE_INTO_CANONICAL |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-211 | REBUILT_INLINE | src:ShopOwnedItemCard:badge |
| Large Badge Base | IMP-212 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| Large Badge Base | IMP-213 | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |

### FIG-104 — Payment Method
- Figma: [19862:43237](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-43237) · صفحه Store · 6 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان HIGH

- بخش‌های Figma: Shop 115 · فیچرهای کد: shop
- درخت داخلی Figma: Large Badge Base
- سطح هدف: **Local** — single section (Shop) / 1 code feature(s)
- [کاندید] Canonical: IMP-214 ShopPaymentMethodRow
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-045 | ShopSelectionMark | part | Local | lib/features/shop/src/presentation/widgets/shop_marks.dart:237 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |
| IMP-214 | ShopPaymentMethodRow | primary | Local | lib/features/shop/src/presentation/widgets/shop_payment_method_row.dart:10 | 4 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.7 | KEEP_FIX |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Large Badge Base | IMP-045 | REBUILT_INLINE | src:ShopSelectionMark:chip |
| Large Badge Base | IMP-214 | REBUILT_AS_OTHER_CLASS | ShopMethodBadge@lib/features/shop/src/presentation/widgets/shop_marks.dart |

### FIG-105 — Transaction Card
- Figma: [18994:23130](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23130) · صفحه Store · 4 Variant · محورها `State|Language`
- وضعیت: **EXISTS_AS_LOCAL_COMPONENT** (Phase 1: EXISTS_AS_LOCAL_COMPONENT) · اطمینان MEDIUM

- بخش‌های Figma: Wallet 153 · فیچرهای کد: shop
- درخت داخلی Figma: Teal Coin، Price Tag / Icon، Large Badge Base
- سطح هدف: **Local** — single section (Wallet) / 1 code feature(s)
- [کاندید] Canonical: IMP-215 ShopTransactionCard
- بصری: UNVERIFIED

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-215 | ShopTransactionCard | primary | Local | lib/features/shop/src/presentation/widgets/shop_transaction_card.dart:11 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | 5.3 | KEEP_FIX |
| IMP-216 | _TransactionStatus | part | Local | lib/features/shop/src/presentation/widgets/shop_transaction_card.dart:256 | 1 | NONE | 0/0 | 1.3 | KEEP_AS_PART |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Teal Coin | IMP-215 | LIBRARY_ASSET |  |
| Teal Coin | IMP-216 | LIBRARY_ASSET |  |
| Price Tag / Icon | IMP-215 | REBUILT_INLINE | src:ShopTransactionCard:coinArtwork |
| Price Tag / Icon | IMP-216 | NOT_FOUND_IN_SUBTREE |  |
| Large Badge Base | IMP-215 | REBUILT_AS_OTHER_CLASS | _TransactionStatus@lib/features/shop/src/presentation/widgets/shop_transaction_card.dart |
| Large Badge Base | IMP-216 | NOT_FOUND_IN_SUBTREE |  |

### FIG-143 — Wallet Transaction
- Figma: [20552:900](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20552-900) · صفحه Wallet · 6 Variant · محورها `State|Language`
- وضعیت: **EXISTS_NONSTANDARD** (Phase 1: CANDIDATE_UNVERIFIED) · اطمینان MEDIUM
- [واقعیت] اعتبارسنجی مجدد: Wallet Transaction anatomy (Teal Coin, texts, Price Tag / Icon ×2, status rows) is rendered by ShopTransactionCard. Same family as Transaction Card (FIG-105).
- بخش‌های Figma: Wallet 80 · فیچرهای کد: shop
- درخت داخلی Figma: Teal Coin، Price Tag / Icon، Logo Tile
- سطح هدف: **Local** — single section (Wallet) / 1 code feature(s)
- [کاندید] Canonical: —
- بصری: UNVERIFIED · VD-036

| IMP | نام | نقش | سطح | فایل | مصرف | Identity | Token/Raw | امتیاز | [پیشنهاد] اقدام |
|---|---|---|---|---|---|---|---|---|---|
| IMP-215 | ShopTransactionCard | candidate | Local | lib/features/shop/src/presentation/widgets/shop_transaction_card.dart:11 | 1 | PARTIAL_ELEMENTID_ONLY | 0/0 | -1.7 | VERIFY |

**اجزای داخلی:**

| جزء | IMP والد | وضعیت | از طریق |
|---|---|---|---|
| Teal Coin | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Price Tag / Icon | — | PARENT_HAS_NO_CLASS_IMPL |  |
| Logo Tile | — | PARENT_HAS_NO_CLASS_IMPL |  |


## [پیشنهاد] اصلاح، استخراج و ادغام
- Shop Card: ShopPackCard → KEEP_FIX، ShopPhysicalPrizeCard → MERGE_INTO_CANONICAL، ShopCategoryCard → VERIFY (3 call site، ریسک LOW)
- Inventory Item: ShopOwnedItemCard → KEEP_FIX، ShopPointsInventory → MERGE_INTO_CANONICAL (1 call site، ریسک LOW)

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) .
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای `data/migration-targets.csv` این خانواده مهاجرت‌شده.
- ریسک: LOW. شواهد: `data/component-master-registry.json`، `data/inner-part-coverage.csv`، `evidence/figma-anatomy.json`.
