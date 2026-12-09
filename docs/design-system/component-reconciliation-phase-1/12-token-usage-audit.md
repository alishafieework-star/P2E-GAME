# 12 — مصرف Design Token در سطح کامپوننت

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## روش و محدودیت

شمارش با regex درون بازه خطوط هر کلاس: `Color(0x`/`Colors.`، `EdgeInsets*` عددی، `Radius.circular` عددی، `fontSize:` عددی، `Duration(`، `SizedBox` با عدد، چیدمان فیزیکی (left/right)، برچسب‌های `OVERRIDE(` و `PHYSICAL:`، و ارجاع به Token. این روش ایستا است و ممکن است مقادیر صفر یا مقادیر در Helperهای بیرون کلاس را کم یا زیاد بشمارد. ثابت‌های محلی `static const` با مقدار بصری در هیچ پیاده‌سازی پیدا نشد.

## نتیجه

- 5 کامپوننت DS (L1) مقدار خام دارند و **در بازه پیاده‌سازی‌ها هیچ برچسب OVERRIDE پیدا نشد** (RF-021، قاعده ۲ AGENTS.md).
- آرگومان خام در Call siteها (ستون `rawValueArgs` در `data/component-usage.csv`): 55 مورد. پارامترهای Color که Token پاس می‌دهند (F-010، F-030) خام شمرده نمی‌شوند و در این فاز دوباره بررسی نشدند.
- Featureها در بازه کلاس‌های نگاشت‌شده تقریباً مقدار خام ندارند؛ مقدارهای خام عمدتاً در کامپوننت‌های DS هستند.

| سطح | IMP | کل خام | Color | EdgeInsets | Radius | fontSize | Duration | SizedBox | فیزیکی | OVERRIDE | PHYSICAL | ارجاع Token |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| L1 | 26 | 30 | 5 | 7 | 4 | 1 | 2 | 11 | 0 | 0 | 0 | 39 |
| Local | 135 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 0 | 4 | 382 |
| Screen-local | 15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 86 |
| Private | 61 | 2 | 0 | 1 | 1 | 0 | 0 | 0 | 2 | 0 | 2 | 200 |
| L2 | 15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 132 |
| L2-private | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 |

## بیشترین مقدار خام در کلاس

| IMP | نام | سطح | کل | Color | EdgeInsets | Radius | fontSize | Duration | SizedBox | OVERRIDE |
|---|---|---|---|---|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | L1 | 12 | 2 | 3 | 3 | 1 | 1 | 2 | 0 |
| IMP-120 | AppKeyValueRow | L1 | 7 | 0 | 1 | 0 | 0 | 0 | 6 | 0 |
| IMP-004 | AppStatusChip | L1 | 4 | 3 | 0 | 1 | 0 | 0 | 0 | 0 |
| IMP-124 | AppStickyActionBar | L1 | 4 | 0 | 1 | 0 | 0 | 0 | 3 | 0 |
| IMP-061 | AppProgressBar | L1 | 3 | 0 | 2 | 0 | 0 | 1 | 0 | 0 |
| IMP-057 | _PointsPill | Private | 1 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| IMP-077 | _Progress | Private | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 |

## بیشترین آرگومان خام در Call site

| IMP | نام | آرگومان خام |
|---|---|---|
| IMP-001 | AppButton | 43 |
| IMP-040 | AppFilterChip | 2 |
| IMP-203 | PlayerAvatar | 2 |
| IMP-014 | ProfileDisplayNameField | 1 |
| IMP-018 | AppOtpField | 1 |
| IMP-043 | _IdeaPill | 1 |
| IMP-061 | AppProgressBar | 1 |
| IMP-091 | NavigationItemPresentation | 1 |
| IMP-095 | JourneyHeader | 1 |
| IMP-194 | _ReviewStars | 1 |
| IMP-246 | AppPageIndicator | 1 |

