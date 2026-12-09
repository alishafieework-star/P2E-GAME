<div dir="rtl">

# 10 — ممیزی شناسه‌ها (ElementIdentity، componentId، designRef)

**مرجع:** `docs/reference/identity/P2E_UI_Identity_and_Inspection_Contract_v1.1.md` و `docs/design-system/contracts/ui_identity.md` (D-032 تا D-034).
**قاعده ممیزی:** هیچ ID در کد تغییر داده نشد. IDهای این گزارش فقط **پیشنهادی** هستند.

## 1. وضعیت فعلی

| شاخص | مقدار | مخرج |
|---|---|---|
| elementId به‌صورت Literal در کد | 567 | — |
| Literal تکراری | 23 | 567 |
| ویجت عمومی Local در فایل بدون Identity | 95 (75 widget + 20 screen) | 458 |
| ویجت عمومی L2 در فایل بدون Identity | 15 | 27 |
| ویجت عمومی L1 در فایل بدون Identity | 7 | 42 |
| designRef به فایل Figma فعلی | 0 | همه designRefها |
| Registry مرکزی componentId → Figma Set | وجود ندارد | — |
| تشخیص برخورد در Runtime | وجود ندارد (فقط ابزار test_support) | — |

«فایل بدون Identity» یعنی هیچ‌کدام از `ElementIdentity`، `elementId:` یا `UiIdentity` در فایل نیست. ممکن است والد ویجت ID را بدهد، پس این عدد سقف است نه کف (Confidence: Medium).

## 2. مشکلات

| # | مشکل | یافته |
|---|---|---|
| I1 | ویجت‌های پرمصرف بدون ID: PlayerAvatar (19)، GameSurface (22)، ConfirmationToast (14)، GamesItemImage (14) | F-024 |
| I2 | `legal.reader` در دو Screen متفاوت؛ `profile.edit` در دو Layout در account_profile_body.dart:251 و :313 | F-035 |
| I3 | designRef به فایل کپی یا فایل v2 اشاره دارد؛ Setهای جدید فایل فعلی designRef ندارند | F-036، F-001 |
| I4 | OTP Field به Node یتیم 16481:3382 اشاره دارد | F-005 |
| I5 | AppSegmentedTabs به Node «1:1644» در Wireframe بدون fileKey اشاره دارد | F-014 |
| I6 | 14 Set «Light Mode» که در کد ارجاع دارند، در Figma حذف شده‌اند | F-002 |

## 3. IDهای پیشنهادی (اعمال‌نشده)

برای ممیزی، به هر Main Component Figma یک شناسه `FIG-###` و به هر ویجت Flutter یک شناسه `FLT-####` داده شد (`data/*-inventory.csv`). این شناسه‌ها فقط کلید ارتباطی این ممیزی هستند و **نباید در کد استفاده شوند**.

الگوی پیشنهادی componentId برای Setهای جدید، مطابق قالب Contract v1.1 (`family.variant`، lowercase و dash-separated):

| Figma Set | componentId پیشنهادی |
|---|---|
| Toast 19845:288 | `toast.general` |
| Notification | `notification.general` |
| Tabs 19875:200 | `tabs.segmented` |
| Segmented Control | `segmented-control.general` |
| Progress Bar 19882:62 | `progress-bar.linear` |
| Price Tag / Points 20078:366 | `price-tag.points` |
| Radio Box | `radio-box.general` |
| Icon Button | `icon-button.general` |
| Base Label Text Field 18994:23694 | `text-field.labeled` |
| Settings Row | `list-row.settings` |

این جدول پیشنهاد است و تصمیم نیست. ثبت آن با مهارت p2e-design-registers انجام می‌شود.

</div>
