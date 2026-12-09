# 16 — پوشش راستی‌آزمایی

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه

| روش | پوشش | وضعیت |
|---|---|---|
| ساختار Figma (فایل اصلی) | ۱۵۷/۱۵۷ کامپوننت، 1023/1023 Variant | انجام شد (فقط خواندنی) |
| فایل Figma Copy | ۰ | مسدود: MCP «no edit access»؛ جایگزین: Snapshot |
| AST کد | 867 فایل | انجام شد |
| سیگنال‌های S1–S8 | ۱۵۷/۱۵۷ | انجام شد |
| خواندن دستی کد | 122 نگاشت HIGH/MEDIUM | انجام شد |
| Call site و مصرف | 1004 محل | انجام شد |
| رندر Flutter / Golden | ۰ | انجام نشد |
| رندر Light و Dark | ۰ | انجام نشد |
| رندر FA/RTL | ۰ | انجام نشد |

| وضعیت بصری | کامپوننت |
|---|---|
| UNVERIFIED | 135 |
| PARTIALLY_VERIFIED | 22 |

## وضعیت پیشرفت هر خانواده

قاعده: خانواده‌ای که نگاشت CANDIDATE یا LOW دارد در `IMPLEMENTATIONS_DISCOVERED` می‌ماند. بقیه تا `VARIANTS_AUDITED` (ایستا) رسیده‌اند. مصرف برای همه بررسی شد، ولی چون ممیزی بصری انجام نشده، هیچ خانواده‌ای `VISUAL_AUDIT_COMPLETED` یا `COMPLETED` نیست.

| خانواده | کامپوننت | Variant | وضعیت | مصرف بررسی شد | بصری | نگاشت‌های باز |
|---|---|---|---|---|---|---|
| Button System | 9 | 85 | VARIANTS_AUDITED | بله | خیر | - |
| Badge System | 3 | 30 | VARIANTS_AUDITED | بله | خیر | - |
| Text Field System | 6 | 62 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-018 |
| Media System | 1 | 4 | VARIANTS_AUDITED | بله | خیر | - |
| Toast & Notification System | 2 | 27 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-021 |
| Tab System | 3 | 13 | VARIANTS_AUDITED | بله | خیر | - |
| Selection Control System | 4 | 27 | VARIANTS_AUDITED | بله | خیر | - |
| Price Tag System | 2 | 92 | VARIANTS_AUDITED | بله | خیر | - |
| Progress Bar System | 1 | 42 | VARIANTS_AUDITED | بله | خیر | - |
| Icon Button System | 1 | 4 | VARIANTS_AUDITED | بله | خیر | - |
| Tour Guide System | 2 | 7 | VARIANTS_AUDITED | بله | خیر | - |
| App Bar | 1 | 14 | VARIANTS_AUDITED | بله | خیر | - |
| Navigator Bar | 2 | 16 | VARIANTS_AUDITED | بله | خیر | - |
| Common | 16 | 104 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-041 FIG-051 |
| Home | 4 | 12 | VARIANTS_AUDITED | بله | خیر | - |
| Mission | 10 | 42 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-061 FIG-062 FIG-064 |
| Games | 19 | 54 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-070 |
| Ads | 4 | 8 | VARIANTS_AUDITED | بله | خیر | - |
| Campaign | 3 | 8 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-092 |
| Social | 8 | 20 | VARIANTS_AUDITED | بله | خیر | - |
| Store | 5 | 70 | VARIANTS_AUDITED | بله | خیر | - |
| Support | 15 | 114 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-120 |
| Profile | 13 | 45 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-134 FIG-131 |
| Wallet | 22 | 121 | IMPLEMENTATIONS_DISCOVERED | بله | خیر | FIG-143 FIG-146 FIG-153 |
| Auth | 1 | 2 | VARIANTS_AUDITED | بله | خیر | - |

## Coverage Checklist

- [x] Button System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Badge System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Text Field System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Media System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Toast & Notification System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Tab System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Selection Control System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Price Tag System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Progress Bar System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Icon Button System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Tour Guide System: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] App Bar: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Navigator Bar: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Common: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Home: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Mission: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Games: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Ads: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Campaign: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Social: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Store: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Support: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Profile: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Wallet: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [ ] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری
- [x] Auth: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [x] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری

## موارد تأییدنشده

- همه ظاهرها (رنگ، فاصله، شعاع، سایه، تایپوگرافی) در حالت رندر.
- 14 نگاشت CANDIDATE_UNVERIFIED: FIG-018، FIG-021، FIG-041، FIG-051، FIG-061، FIG-062، FIG-064، FIG-070، FIG-092، FIG-120، FIG-134، FIG-131، FIG-143، FIG-153.
- 29 Node ID تاریخی که از طریق Snapshot حل نشد.
- کد در طول اسکن توسط فرد دیگری در حال ویرایش بود (Snapshot: 2026-12-06T14:32+01:00 (AST rescan 15:1x)).

