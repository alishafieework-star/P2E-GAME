# 00 — خلاصه اجرایی: Master Plan معماری و استانداردسازی Design System

تاریخ: 2026-12-06 · وضعیت: **پیش‌نویس، منتظر تأیید مالک** · HEAD: `2c1040e3` · Figma: فقط‌خواندنی، بدون هیچ تغییر؛ داده‌ها از Snapshotها و ممیزی‌های قبلی · بدون تغییر کد و بدون Commit

## نتیجه در یک نگاه
- **ساختار فعلی سالم است و بازنویسی لازم نیست.** این بخش‌ها می‌مانند:
  - جداسازی پکیج DS و Viewer
  - Checker معماری
  - قرارداد Identity v1.1
  - Generatorهای دارای `--check`
  - Skin resolver
  - رجیسترها
- **مشکل در سه چیزی است که وجود ندارد:**
  1. یک مرجع Figma واحد با Provenance.
  2. Token تفکیک‌شده بر اساس لایه. امروز ۱۷ فایل Token با نام فیچر از DS export می‌شوند و ۱۸ کامپوننت L1 به آن‌ها وابسته‌اند.
  3. رجیستری ماشین‌خوان که Checker آن را enforce کند. هیچ Identity به Master اشاره نمی‌کند و ۴۳۷ fileKey قدیمی Literal هستند.
- **حجم واقعی کار** از ممیزی نهایی کمتر است:
  - ۳۰۷ call site یکتا از ۱۰۹ پیاده‌سازی موازی، نه ۴۳۸ ردیف.
  - فقط **۴ کامپوننت واقعاً جدید** لازم است: AppIconButton (Facade روی AppButton)، AppDivider، AppThumbnail و AppPageHeader.
  - بقیه کار Fix، Extend، Merge یا Promote روی کد موجود است.

## معماری هدف (02)
| سطح | محل | قاعده |
|---|---|---|
| L1 Foundations / Primitives / Patterns | `packages/design_system` | بدون دامنه؛ Token فقط core، semantic و component؛ Primitive به Pattern وابسته نیست |
| L2 Product compositions | `lib/shared/widgets/<family>` + `lib/shared/tokens` | فقط Presentational؛ ≥۲ فیچر یا ≥۲ بخش Figma؛ بدون provider یا routing |
| Local | `lib/features/<f>/src/presentation` | ویجت تک‌مالک؛ Section دارای State؛ Token فیچر؛ edgeهای مصوب `featureEdges` |

قوانین کلیدی:
- Reuse-first: ساخت جدید فقط وقتی Master Set دارد و هیچ پیاده‌سازی قابل ارتقا نیست.
- ۹ جزء پایه هرگز درون Composite بازسازی نمی‌شوند.
- Variant برابر محور Figma است؛ Language با Directionality و Theme با Brightness پوشش داده می‌شود.
- Identity از رجیستری Resolve می‌شود و Literal ممنوع است.
- سه دروازه اعتبارسنجی: معماری، بصری مقابل Master، رفتار.

## تصمیم‌های کلیدی (۱۲ ADR در [adr/](adr/))
| ADR | تصمیم |
|---|---|
| 01 | Master `7P9rK…` منبع ظاهر است؛ engineering JSON منبع Motion؛ HTML فقط برای جریان؛ Snapshot واحد با manifest |
| 02 | سطوح L1، L2 و Local با قانون ارتقا؛ جایگزینی بخشی از D-017 و D-101 |
| 03 | سه سطح Token؛ خروجی هر لایه در همان لایه؛ Expand-Contract |
| 04 | رجیستری، `DesignSource`، `node-map`؛ قاعده Ratchet برای Literal |
| 05 | Header YAML در Contractها و رجیستری تولیدی (اسکریپت‌های ممیزی به ابزار تبدیل می‌شوند) |
| 06 | Enum برای هر محور Figma؛ extension فقط با D-###؛ حذف پارامترهای رنگ آزاد |
| 07 | ۹ جزء ممنوع‌الساخت؛ استخراج فقط با دو شرط |
| 08 | طبقه‌بندی چهارحالته موازی‌ها (DUPLICATE، WRAPPER، SANCTIONED، DIFFERENT) |
| 09 | زیرساخت افقی، سپس چرخه عمودی خانواده‌به‌خانواده |
| 10 | سه دروازه؛ Parity harness در Viewer |
| 11 | ثبت در همان رجیسترها و Ruleها؛ Ratchet → Error |
| 12 | Wallet، Support و Social خارج از فازهای اجرایی |

## ترتیب فازها و دلیل (09)
| فاز | محتوا | چرا در این جایگاه |
|---|---|---|
| P0 | ثبت تصمیم‌ها؛ به‌روزرسانی AGENTS.md و Ruleها | بدون آن، Agentها از قوانین کهنه پیروی می‌کنند (`lib/ui` و فایل کپی) |
| P1 | Snapshot Master، node-map، اسکنر رجیستری، قوانین Checker با Ratchet | بدون اندازه‌گیری، «مطابق Figma» قابل اثبات نیست |
| P2 ∥ P3 | Token لایه‌ای و Theme · Identity مرکزی و Parity harness | پیش‌نیاز هر خانواده‌اند؛ تکرار آن‌ها در هر خانواده یعنی ۳۲ بار |
| P4 | Wave A: ۱۶ چرخه L1 (Button → … → Header) | فرزند قبل از والد |
| P5 | Wave B: ۹ چرخه L2 (Price Tag اول) | Price Tag فرزند ۵ خانواده است |
| P6 | Wave C: Local و ۳۰۷ call site، فیچر به فیچر | بعد از Canonicalها |
| P7 | حذف Legacy؛ همه قوانین Error | فقط پس از صفر شدن مصرف |

## تصمیم‌های لازم از مالک (12)
- **قبل از شروع (P0):**
  - **OD-01:** تأیید Plan و ADRها.
  - **OD-02:** انتقال کارت‌های مشترک به L2 (جایگزینی بخشی از D-017 و D-101).
  - **OD-04:** محدوده Wallet، Support و Social. پیشنهاد: خارج از استانداردسازی. مانع هیچ فازی نیست.
- **قبل از P3:**
  - **OD-05:** آستانه بصری و تأییدکننده Baseline.
  - **OD-09:** fileKeyهای ناشناخته.
- **قبل از P4 و P5:**
  - **OD-03:** بازسنجی واگرایی‌های مصوب Shop و Mission (D-164، D-193) مقابل Master. ممکن است ظاهر را تغییر دهد. پیشنهاد: مورد به مورد با Before/After.
- **مستقل:**
  - **OD-06:** فونت Persian.
  - **OD-07:** محل Tokenهای فیچر.
  - **OD-08:** درخواست‌های طراح.

## فهرست اسناد
01 وضعیت فعلی و ریشه‌ها · 02 معماری هدف · 03 فهرست ADR · 04 استانداردها و پیش‌نویس قوانین · 05 استراتژی خانواده‌ها · 06 زیرساخت · 07 مهاجرت · 08 نقشه وابستگی · 09 Master Plan · 10 اعتبارسنجی و معیارها · 11 Backlog · 12 ریسک‌ها و تصمیم‌ها · 13 ردیابی و ممیزی
داده: `data/family-strategy.csv`، `data/backlog.csv`، `data/findings-traceability.csv`، `data/migration-dedup.json` · اسکریپت‌ها: `evidence/scripts/` (اجرای دوباره: `family.js` ← `trace.js`؛ `adr.js` مستقل)
