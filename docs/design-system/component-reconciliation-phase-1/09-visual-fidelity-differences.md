# 09 — اختلافات بصری و ساختاری

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## محدودیت

**هیچ رندر Flutter، Golden یا مقایسه پیکسلی انجام نشد.** بنابراین هیچ `RENDER_*_VERIFIED` ثبت نشده است. اختلافات زیر دو نوع‌اند:
- `STATIC_MISMATCH_VERIFIED`: شکاف ساختاری که با خواندن Propertyهای Variant در Figma و Enum/State کد تأیید شده (مثلاً State یا Variant که در کد وجود ندارد).
- `PARTIALLY_VERIFIED`: اندازه‌گیری ایستای ممیزی قبلی (F-###) که در این فاز دوباره رندر نشد.
- `UNVERIFIED`: شکاف در نگاشتی با اطمینان پایین.

| راستی‌آزمایی | VD |
|---|---|
| STATIC_MISMATCH_VERIFIED | 30 |
| PARTIALLY_VERIFIED | 8 |
| UNVERIFIED | 6 |

| نوع اختلاف | VD |
|---|---|
| VARIANT_VALUE_NOT_COVERED | 14 |
| NO_TYPED_AXIS | 9 |
| PRIOR_STATIC_MEASUREMENT | 8 |
| VALUE_ONLY_IN_LOCAL_PARALLEL | 4 |
| VALUE_MISSING_FROM_ENUM | 4 |
| LOCAL_ONLY | 2 |
| DATA_ONLY | 1 |
| LABEL_DIFFERS | 1 |
| COVERED_BY_OTHER_WIDGET | 1 |

## اختلافات ساختاری (36)

| VD | FIG | کامپوننت | محور | مقدار Figma | نوع | Variant | پیاده‌سازی | راستی‌آزمایی |
|---|---|---|---|---|---|---|---|---|
| VD-001 | FIG-001 | Small Fill Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | 2 | AppButton | STATIC_MISMATCH_VERIFIED |
| VD-002 | FIG-002 | Medium Fill Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | 2 | AppButton | STATIC_MISMATCH_VERIFIED |
| VD-003 | FIG-004 | Small Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | 2 | AppButton | STATIC_MISMATCH_VERIFIED |
| VD-004 | FIG-005 | Medium Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | 2 | AppButton | STATIC_MISMATCH_VERIFIED |
| VD-005 | FIG-008 | Medium Icon Button | Button | Gradient | VARIANT_VALUE_NOT_COVERED | 2 | AppButton | STATIC_MISMATCH_VERIFIED |
| VD-006 | FIG-014 | Base Label Text Field | State | Warning | VARIANT_VALUE_NOT_COVERED | 2 | AppTextField | STATIC_MISMATCH_VERIFIED |
| VD-007 | FIG-019 | Media Thumbnail | Media | Video | DATA_ONLY | 2 | GameMediaTile | STATIC_MISMATCH_VERIFIED |
| VD-008 | FIG-021 | Notification | Type | Actions Below | VARIANT_VALUE_NOT_COVERED | 4 | ShopPhysicalNotice | UNVERIFIED |
| VD-009 | FIG-021 | Notification | Type | Avatar | VARIANT_VALUE_NOT_COVERED | 1 | ShopPhysicalNotice | UNVERIFIED |
| VD-010 | FIG-021 | Notification | Type | Split Buttons | VARIANT_VALUE_NOT_COVERED | 1 | ShopPhysicalNotice | UNVERIFIED |
| VD-011 | FIG-021 | Notification | Type | Buttons Below | VARIANT_VALUE_NOT_COVERED | 1 | ShopPhysicalNotice | UNVERIFIED |
| VD-012 | FIG-029 | Price Tag / Points | Size | Small | NO_TYPED_AXIS | 24 | RewardPill | STATIC_MISMATCH_VERIFIED |
| VD-013 | FIG-029 | Price Tag / Points | Style | Pill | NO_TYPED_AXIS | 24 | RewardPill | STATIC_MISMATCH_VERIFIED |
| VD-014 | FIG-029 | Price Tag / Points | Size | Medium | NO_TYPED_AXIS | 24 | RewardPill | STATIC_MISMATCH_VERIFIED |
| VD-015 | FIG-029 | Price Tag / Points | Size | Large | NO_TYPED_AXIS | 24 | RewardPill | STATIC_MISMATCH_VERIFIED |
| VD-016 | FIG-029 | Price Tag / Points | Style | Plain | NO_TYPED_AXIS | 24 | RewardPill | STATIC_MISMATCH_VERIFIED |
| VD-017 | FIG-030 | Price Tag / Icon | Size | Small | NO_TYPED_AXIS | 5 | HtmlCoinMark | STATIC_MISMATCH_VERIFIED |
| VD-018 | FIG-030 | Price Tag / Icon | Size | Medium | NO_TYPED_AXIS | 5 | HtmlCoinMark | STATIC_MISMATCH_VERIFIED |
| VD-019 | FIG-030 | Price Tag / Icon | Size | Large | NO_TYPED_AXIS | 5 | HtmlCoinMark | STATIC_MISMATCH_VERIFIED |
| VD-020 | FIG-030 | Price Tag / Icon | Size | X-Large | NO_TYPED_AXIS | 5 | HtmlCoinMark | STATIC_MISMATCH_VERIFIED |
| VD-021 | FIG-035 | App Bar Container | Page | Store | LOCAL_ONLY | 2 | AppBarContent | STATIC_MISMATCH_VERIFIED |
| VD-022 | FIG-035 | App Bar Container | Page | Store Sub Page | LOCAL_ONLY | 2 | AppBarContent | STATIC_MISMATCH_VERIFIED |
| VD-023 | FIG-036 | Navigator Bar Container | Theme | Social | LABEL_DIFFERS | 2 | AppNavigationBar | STATIC_MISMATCH_VERIFIED |
| VD-024 | FIG-037 | Vertical Navigation Item | State | Hover | VALUE_MISSING_FROM_ENUM | 2 | AppNavigationItem | STATIC_MISMATCH_VERIFIED |
| VD-025 | FIG-049 | Map Marker | Type | Progress | VARIANT_VALUE_NOT_COVERED | 1 | AddressMapPin | STATIC_MISMATCH_VERIFIED |
| VD-026 | FIG-049 | Map Marker | Type | Cluster | VARIANT_VALUE_NOT_COVERED | 1 | AddressMapPin | STATIC_MISMATCH_VERIFIED |
| VD-027 | FIG-049 | Map Marker | Type | Brand | VARIANT_VALUE_NOT_COVERED | 1 | AddressMapPin | STATIC_MISMATCH_VERIFIED |
| VD-028 | FIG-049 | Map Marker | Type | Me | VARIANT_VALUE_NOT_COVERED | 1 | AddressMapPin | STATIC_MISMATCH_VERIFIED |
| VD-029 | FIG-064 | Requirements Card | Surface | Base | VARIANT_VALUE_NOT_COVERED | 2 | inline@shop_prizes_screen.dart:142 | UNVERIFIED |
| VD-030 | FIG-064 | Requirements Card | Surface | Bright | VARIANT_VALUE_NOT_COVERED | 2 | inline@shop_prizes_screen.dart:142 | UNVERIFIED |
| VD-031 | FIG-078 | Game List Row | State | Waiting | VALUE_MISSING_FROM_ENUM | 2 | DownloadGameRow | STATIC_MISMATCH_VERIFIED |
| VD-032 | FIG-078 | Game List Row | State | Bookmarked | COVERED_BY_OTHER_WIDGET | 2 | DownloadGameRow | STATIC_MISMATCH_VERIFIED |
| VD-033 | FIG-102 | Shop Card | Type | Voucher | VARIANT_VALUE_NOT_COVERED | 2 | ShopPackCard | STATIC_MISMATCH_VERIFIED |
| VD-034 | FIG-103 | Inventory Item | Status | Used | VALUE_MISSING_FROM_ENUM | 8 | ShopOwnedItemCard | STATIC_MISMATCH_VERIFIED |
| VD-035 | FIG-103 | Inventory Item | Status | Activated | VALUE_MISSING_FROM_ENUM | 8 | ShopOwnedItemCard | STATIC_MISMATCH_VERIFIED |
| VD-036 | FIG-143 | Wallet Transaction | State | Logo | VARIANT_VALUE_NOT_COVERED | 2 | ShopTransactionCard | STATIC_MISMATCH_VERIFIED |

## اندازه‌گیری‌های ممیزی قبلی

| VD | FIG | کامپوننت | موضوع | شرح | منبع | راستی‌آزمایی |
|---|---|---|---|---|---|---|
| VD-037 | FIG-022 | Tabs | geometry/colors | AppSegmentedTabs با Tabs System فعلی تطابق ندارد (اندازه، رنگ، شعاع) | F-014 | PARTIALLY_VERIFIED |
| VD-038 | FIG-031 | Progress Bar | geometry/colors | AppProgressBar با Progress Bar System تفاوت هندسی و رنگی دارد | F-018 | PARTIALLY_VERIFIED |
| VD-039 | FIG-035 | App Bar Container | axes | محورهای App Bar با Figma فعلی هم‌خوان نیستند | F-021 | PARTIALLY_VERIFIED |
| VD-040 | FIG-036 | Navigator Bar Container | axes | محورهای Navigator با Figma فعلی هم‌خوان نیستند | F-021 | PARTIALLY_VERIFIED |
| VD-041 | FIG-020 | Toast | anatomy | هیچ‌یک از سه پیاده‌سازی Toast با Toast System فعلی منطبق نیست | F-013 | PARTIALLY_VERIFIED |
| VD-042 | FIG-001 | Small Fill Button | Button=Gradient | Variant Gradient در AppButton نیست | F-008 | PARTIALLY_VERIFIED |
| VD-043 | FIG-029 | Price Tag / Points | Type×Size×Style | Price Tag System معادل واحد ندارد | F-019 | PARTIALLY_VERIFIED |
| VD-044 | FIG-001 | Small Fill Button | Light actionOnAccent | رنگ actionOnAccent در Light با Palette/On Primary فرق دارد | F-025 | PARTIALLY_VERIFIED |

## کامپوننت‌هایی که اندازه‌گیری بصری دارند

22 کامپوننت PARTIALLY_VERIFIED هستند (اندازه‌گیری ایستای ممیزی قبلی): FIG-001، FIG-002، FIG-003، FIG-004، FIG-005، FIG-006، FIG-007، FIG-008، FIG-009، FIG-010، FIG-011، FIG-012، FIG-013، FIG-015، FIG-022، FIG-023، FIG-031، FIG-035، FIG-036، FIG-037، FIG-068، FIG-069. بقیه UNVERIFIED.

