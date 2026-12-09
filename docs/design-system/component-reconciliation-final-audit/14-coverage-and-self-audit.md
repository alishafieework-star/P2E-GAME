# 14 — پوشش و خودارزیابی

> دسترسی Figma در این مأموریت فقط خواندنی بود (use_figma با کد بدون تغییر، get_metadata، get_screenshot). هیچ کد Flutter، Token، Generator، Asset، ID، گزارش قبلی یا Commit تغییر نکرد.

## پوشش مستقل هر بُعد
| بُعد | کل | پوشش | روش | محدودیت |
|---|---|---|---|---|
| خانواده | 32 | 32 | گروه‌بندی دستی + داده | — |
| کامپوننت | 157 | 157 | Phase 1 + اعتبارسنجی مجدد ۱۶ مورد | Candidateها با آناتومی تعیین تکلیف شدند |
| Variant | 1023 | 1023 | نگاشت Enum/پارامتر (Phase 1) | Render نشده |
| پیاده‌سازی | 253 | 253 | AST + خواندن بازه کلاس | — |
| جزء داخلی | 256 | 256 | Figma tree × گراف کلاس × Heuristic | 69 بدون نتیجه قطعی |
| صفحه Figma | 672 (EN v0.2) | 672 | شمارش Instance و فریم تکراری | FA v0.2 فقط شمارش کل |
| فایل Dart | 1178 | 1178 | AST analyzer 14.7.0 | فایل‌های تولیدی کنار گذاشته شدند |
| Usage | 1004 | 1004 | Phase 1 + کنترل وجود IMP | call siteها دوباره اسکن نشدند |
| اعتبارسنجی بصری | 157 | 1 | Golden ایزوله (۷۰ پاس) + ۱ مقایسه کیفی | ۹۹% بدون مقایسه Render↔Figma |

## معیارهای مأموریت
| معیار | وضعیت |
|---|---|
| بازخوانی AGENTS، قوانین، تصمیم‌ها و دو ممیزی | انجام شد |
| ۲۰ NF دوباره جستجو | انجام شد: ۱ OOS، ۱۹ باقی + ۴ از Candidate |
| ۱۴ Candidate تعیین تکلیف | انجام شد |
| ۲۱ NIY اعتبارسنجی | انجام شد: FIG-024 موجود |
| تجزیه بازگشتی Composite ها | انجام شد (256 ردیف) |
| تکرار چندسطحی بدون شمارش دوگانه | انجام شد |
| Identity پویا/Parent-passed | انجام شد |
| معماری هدف، Canonical، مهاجرت، ریسک | انجام شد (پیشنهاد) |
| Dossier هر خانواده | انجام شد (32) |
| اعتبارسنجی بصری با Render و Overlay | **ناقص**: فقط Golden ایزوله و ۱ مقایسه کیفی |
| git قبل و بعد، تفکیک تغییرات | انجام شد (پایین) |

**نتیجه خودارزیابی:** ممیزی ساختاری کامل است؛ **اعتبارسنجی بصری کامل نیست** و بنابراین مأموریت «کامل» اعلام نمی‌شود.

## نمونه‌گیری کنترلی (دستی)
- RewardPill: AST فرزند Price Tag / Icon را نیافت؛ خواندن کد نشان داد Inline است (DecoratedBox + AssetAppIcon(crown)) و fileKey آن `7PGTHT5…` است → Heuristic اصلاح و دوباره اجرا شد.
- AppSegmentedTabs: وجود در DS و مصرف در account_destinations.dart:1471 دستی تأیید شد.
- Countdown: کلاس در missions موجود و فقط از QuestCard و quest_home_section مصرف می‌شود (تأیید دستی).

## Git
- HEAD قبل و بعد: `2c1040e32ab6117d15e8ee407539f20a85931b75` (بدون Commit جدید). فایل‌ها: `evidence/git-status-before.txt` (207 خط، با `-uall`) و `evidence/git-status-after.txt` (174 خط، پوشه‌های Untracked جمع شده).
- **تغییرات من:** فقط پوشه جدید `docs/design-system/component-reconciliation-final-audit/` (Untracked). اجرای Golden و تحلیل فقط در Scratchpad بیرون از مخزن انجام شد.
- **پوشه‌های ممیزی قبلی** (`component-fidelity-audit/`، `component-reconciliation-phase-1/`): هیچ فایلی پس از Baseline تغییر نکرده است (بررسی mtime: 0 فایل).
- **تغییرات هم‌زمان دیگران (دست نخورده، متعلق به من نیستند):** پس از Baseline این فایل‌ها تغییر کردند یا اضافه شدند:
  - `lib/features/player_profile/src/presentation/identity_verification_flow.dart`
  - `lib/l10n/generated/app_localizations*.dart` (3 فایل تولیدی)
  - `test/app/router/settings_phase03_routes_test.dart`
  - `integration_test/settings_phase08_routed_identity_test.dart`
  - `docs/reports/setting/evidence/main-android/40…46-d376-*` و `docs/reports/setting/evidence/phase-08/d376-*.log/json`
  به نظر می‌رسد این‌ها از کار هم‌زمان Settings phase-08 (D-376) آمده‌اند. AST این ممیزی پیش از این تغییرات گرفته شده است. اثر آن روی نتایج: فقط FAM-30 (Identity verification)، و این اثر بررسی نشده است.
