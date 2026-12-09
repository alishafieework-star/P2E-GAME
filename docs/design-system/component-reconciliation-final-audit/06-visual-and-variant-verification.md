# 06 — اعتبارسنجی بصری و Variant

> دسترسی Figma در این مأموریت فقط خواندنی بود (use_figma با کد بدون تغییر، get_metadata، get_screenshot). هیچ کد Flutter، Token، Generator، Asset، ID، گزارش قبلی یا Commit تغییر نکرد.

## آنچه واقعاً انجام شد
1. [واقعیت] **Golden در محیط ایزوله:** پکیج `packages/design_system` به Scratchpad کپی شد (بدون build/.dart_tool/failures) و `flutter test test/goldens` اجرا شد: **۷۰ از ۷۰ پاس** (`evidence/ds-golden-run-isolated.txt`). یعنی Render فعلی = Baselineهای ثبت‌شده. این Baselineها طبق D-047 «initial Windows references, pending review» هستند و **با Figma مقایسه نشده‌اند**.
2. [واقعیت] **مقایسه کیفی Render↔Figma برای Large Badge Base (18437:2275):** Screenshot فقط‌خواندنی Figma (`evidence/figma-large-badge-base-18437-2275.png`) و Golden `badge-en-dark-1.0-product-402.png`:
   - Figma محورهای `Button` (Filled/Tonal/Outlined/Text/Disable) × `Language` دارد و آیکن Edit همیشه حاضر است (EN در ابتدا، FA در انتها).
   - کد محور اضافه `icon = none/fill/outline` و `size` دارد. حالت‌های «none» و «outline» در Figma وجود ندارند (Variant اضافه، نه نقص).
   - [فرضیه، اطمینان پایین] در Golden، آیکن Tonal/Outline صورتی و Text/Outline سبز Render می‌شود، در حالی که Figma آیکن را هم‌رنگ متن نشان می‌دهد. نیاز به بررسی با بزرگ‌نمایی و مقادیر Token.
   - متن نمونه متفاوت است («Continue» در برابر «Text Label»)؛ مقایسه Overlay پیکسلی ممکن نبود.
3. [واقعیت] **ایستا:** 1023 Variant از Phase 1 به Enum/پارامتر کد نگاشت شده (`variant-coverage.csv` Phase 1)، 44 تفاوت بصری ثبت‌شده (VD-001…) معتبر مانده‌اند.

## وضعیت اعتبارسنجی بصری کامپوننت‌ها
| وضعیت | تعداد |
|---|---|
| GOLDEN_EXISTS_NOT_FIGMA_COMPARED | 18 |
| PARTIALLY_VERIFIED | 8 |
| UNVERIFIED | 131 |

- `GOLDEN_EXISTS_NOT_FIGMA_COMPARED`: Golden خانواده‌های Button، Badge، TextField، Password، OTP، Radio، App Bar، Navigator وجود دارد و پاس می‌شود، ولی مقایسه با Figma نشده.
- هیچ کامپوننتی `RENDER_MATCH_VERIFIED` یا FULL_MATCH ندارد.

## چرا Overlay کامل انجام نشد
[واقعیت] Overlay معتبر نیاز به Render با همان داده، اندازه، Theme، Locale و Text scale دارد. Gallery شیت‌ها داده نمونه متفاوت («Continue») و چیدمان شبکه‌ای دارند و Figma فقط Variantها را با «Text Label» نشان می‌دهد. ساخت Harness مخصوص (کد تست جدید) در محیط ایزوله ممکن است، ولی نیاز به تعریف داده نمونه منطبق با Figma دارد. [پیشنهاد] گام بعد: Harness ایزوله با داده Figma برای ۹ کامپوننت L1 پایه، با DPR ۱ و فونت باندل، و Diff پیکسلی.

## تفاوت‌های ثبت‌شده (از Phase 1، معتبر)
| VD | FIG | محور | مقدار Figma | نوع شکاف | پیاده‌سازی |
|---|---|---|---|---|---|
| VD-001 | FIG-001 Small Fill Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | AppButton |
| VD-002 | FIG-002 Medium Fill Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | AppButton |
| VD-003 | FIG-004 Small Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | AppButton |
| VD-004 | FIG-005 Medium Button | Button | Gradient | VALUE_ONLY_IN_LOCAL_PARALLEL | AppButton |
| VD-005 | FIG-008 Medium Icon Button | Button | Gradient | VARIANT_VALUE_NOT_COVERED | AppButton |
| VD-006 | FIG-014 Base Label Text Field | State | Warning | VARIANT_VALUE_NOT_COVERED | AppTextField |
| VD-007 | FIG-019 Media Thumbnail | Media | Video | DATA_ONLY | GameMediaTile |
| VD-008 | FIG-021 Notification | Type | Actions Below | VARIANT_VALUE_NOT_COVERED | ShopPhysicalNotice |
| VD-009 | FIG-021 Notification | Type | Avatar | VARIANT_VALUE_NOT_COVERED | ShopPhysicalNotice |
| VD-010 | FIG-021 Notification | Type | Split Buttons | VARIANT_VALUE_NOT_COVERED | ShopPhysicalNotice |
| VD-011 | FIG-021 Notification | Type | Buttons Below | VARIANT_VALUE_NOT_COVERED | ShopPhysicalNotice |
| VD-012 | FIG-029 Price Tag / Points | Size | Small | NO_TYPED_AXIS | RewardPill |
| VD-013 | FIG-029 Price Tag / Points | Style | Pill | NO_TYPED_AXIS | RewardPill |
| VD-014 | FIG-029 Price Tag / Points | Size | Medium | NO_TYPED_AXIS | RewardPill |
| VD-015 | FIG-029 Price Tag / Points | Size | Large | NO_TYPED_AXIS | RewardPill |
| VD-016 | FIG-029 Price Tag / Points | Style | Plain | NO_TYPED_AXIS | RewardPill |
| VD-017 | FIG-030 Price Tag / Icon | Size | Small | NO_TYPED_AXIS | HtmlCoinMark |
| VD-018 | FIG-030 Price Tag / Icon | Size | Medium | NO_TYPED_AXIS | HtmlCoinMark |
| VD-019 | FIG-030 Price Tag / Icon | Size | Large | NO_TYPED_AXIS | HtmlCoinMark |
| VD-020 | FIG-030 Price Tag / Icon | Size | X-Large | NO_TYPED_AXIS | HtmlCoinMark |
| VD-021 | FIG-035 App Bar Container | Page | Store | LOCAL_ONLY | AppBarContent |
| VD-022 | FIG-035 App Bar Container | Page | Store Sub Page | LOCAL_ONLY | AppBarContent |
| VD-023 | FIG-036 Navigator Bar Container | Theme | Social | LABEL_DIFFERS | AppNavigationBar |
| VD-024 | FIG-037 Vertical Navigation Item | State | Hover | VALUE_MISSING_FROM_ENUM | AppNavigationItem |
| VD-025 | FIG-049 Map Marker | Type | Progress | VARIANT_VALUE_NOT_COVERED | AddressMapPin |
| VD-026 | FIG-049 Map Marker | Type | Cluster | VARIANT_VALUE_NOT_COVERED | AddressMapPin |
| VD-027 | FIG-049 Map Marker | Type | Brand | VARIANT_VALUE_NOT_COVERED | AddressMapPin |
| VD-028 | FIG-049 Map Marker | Type | Me | VARIANT_VALUE_NOT_COVERED | AddressMapPin |
| VD-029 | FIG-064 Requirements Card | Surface | Base | VARIANT_VALUE_NOT_COVERED | inline@shop_prizes_screen.dart:142 |
| VD-030 | FIG-064 Requirements Card | Surface | Bright | VARIANT_VALUE_NOT_COVERED | inline@shop_prizes_screen.dart:142 |
| VD-031 | FIG-078 Game List Row | State | Waiting | VALUE_MISSING_FROM_ENUM | DownloadGameRow |
| VD-032 | FIG-078 Game List Row | State | Bookmarked | COVERED_BY_OTHER_WIDGET | DownloadGameRow |
| VD-033 | FIG-102 Shop Card | Type | Voucher | VARIANT_VALUE_NOT_COVERED | ShopPackCard |
| VD-034 | FIG-103 Inventory Item | Status | Used | VALUE_MISSING_FROM_ENUM | ShopOwnedItemCard |
| VD-035 | FIG-103 Inventory Item | Status | Activated | VALUE_MISSING_FROM_ENUM | ShopOwnedItemCard |
| VD-036 | FIG-143 Wallet Transaction | State | Logo | VARIANT_VALUE_NOT_COVERED | ShopTransactionCard |
| VD-037 | FIG-022 Tabs | geometry/colors |  | PRIOR_STATIC_MEASUREMENT | AppSegmentedTabs |
| VD-038 | FIG-031 Progress Bar | geometry/colors |  | PRIOR_STATIC_MEASUREMENT | AppProgressBar |
| VD-039 | FIG-035 App Bar Container | axes |  | PRIOR_STATIC_MEASUREMENT | AppBarContent |
| VD-040 | FIG-036 Navigator Bar Container | axes |  | PRIOR_STATIC_MEASUREMENT | AppNavigationBar |
| VD-041 | FIG-020 Toast | anatomy |  | PRIOR_STATIC_MEASUREMENT | ConfirmationToast |
| VD-042 | FIG-001 Small Fill Button | Button=Gradient |  | PRIOR_STATIC_MEASUREMENT | AppButton |
| VD-043 | FIG-029 Price Tag / Points | Type×Size×Style |  | PRIOR_STATIC_MEASUREMENT | RewardPill |
