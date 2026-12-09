<div dir="rtl">

# 11 — ممیزی استفاده (وفاداری در محل مصرف در برابر وفاداری خود کامپوننت)

یک کامپوننت ممکن است خودش درست باشد ولی در محل مصرف با Override، Wrap یا Inline از Figma فاصله بگیرد. این گزارش فقط محل مصرف را بررسی می‌کند.
**روش:** اسکن ایستا (`calls.js`، `scan.dart`). صفحه‌ها رندر نشدند.

## 1. AppButton: Override رنگ (F-030)

- **63 از 211 فراخوانی (29.9٪) در 43 فایل** حداقل یکی از `backgroundColor`، `foregroundColor` یا `borderColor` را می‌دهند.
- پرتکرارترین مقادیر: `SettingsAccountInstanceColors.primary` (12)، `ShopRoles.emphasis` (11)، `onPrimary` (10)، `ShopRoles.surfaceHigh` (5)، `ShopPaints.plusHeroStart` (5).
- **علت ریشه‌ای:** Variant گرادیان (F-008) و Toneهای Feature در AppButton وجود ندارند (F-010). Featureها مجبور به Override شده‌اند.
- **اثر:** در این 63 محل، AppButton عملاً L1 نیست. تغییر Token دکمه به آن‌ها نمی‌رسد.

اجرای دوباره:

```
node docs/design-system/component-fidelity-audit/evidence/scripts/calls.js . AppButton "(backgroundColor|foregroundColor|borderColor):"
```

## 2. الگوهای خام در Featureها (بدون Viewer)

| الگو | Features | shared/widgets | app |
|---|---|---|---|
| Duration خام | 36 (auth 12، player_profile 10، games 7، missions 4، shop 2، onboarding 1) | 0 | 13 |
| EdgeInsets خام | 4 (auth) | 0 | 0 |
| Radius خام | 2 (tour) | 0 | 3 |
| SizedBox با عدد خام | 6 (auth 3، shop 3) | 0 | 3 |
| Alignment فیزیکی | 8 (home 4، onboarding 2، player_profile 1، shop 1)؛ 4 مورد بدون PHYSICAL | 0 | 0 |
| Positioned فیزیکی | 11 (onboarding 7، tour 2، missions 1، shop 1) | 2 | 3 |
| TextAlign فیزیکی | 1 (auth) | 0 | 0 |
| BoxShadow مستقیم | 14 | 0 | 0 |
| برچسب PHYSICAL | 39 | 4 | 1 |

بخشی از موارد Positioned و Alignment ممکن است با برچسب `// PHYSICAL` در خط مجاور توجیه شده باشند. Regex فقط برچسب را در کل فایل می‌شمارد. موارد بدون برچسبی که تأیید شده‌اند در F-034 آمده‌اند.

## 3. Widgetهای ممنوع در محل استفاده

- `TextField` مستقیم: `profile_edit_identity_fields.dart:63` و `address_map_chrome.dart:73` (F-032).
- حدود 40 `TextButton.styleFrom` در فولدرهای widgets. طبق قانون مجاز است، اما الگو را تکرار می‌کند (F-033).

## 4. Override در سطح Instance (Feature ↔ Figma)

از Contractهای موجود (منبع: فایل v2، F-004):

- `account_profile_body.dart`: AppButton با backgroundColor برای دکمه «Edit profile»، در دو Layout با یک elementId (F-035).
- Shop: دکمه‌های Plus و Gradient با ShopGradientButton و ShopPaints (F-008).
- ConfirmationToast در 14 محل با رنگ معکوس (F-013).

## 5. پوشش

- صفحه‌های EN در Figma (صفحه `EN - Dark Version`) با Screenهای Flutter **مقایسه نشدند**. این خارج از ظرفیت ممیزی ایستا بود و در 14 ثبت شده است.
- اعداد این گزارش «وقوع در سورس» هستند، نه «وقوع روی صفحه». یک ویجت با Override ممکن است در چند Route رندر شود.

</div>
