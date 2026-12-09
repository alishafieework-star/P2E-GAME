<div dir="rtl">

# 15 — نقشه راه اصلاح

این نقشه راه **پیشنهاد** است. هیچ مرحله‌ای بدون تأیید مالک و ثبت در `decisions.md` اجرا نمی‌شود. ترتیب مراحل بر اساس وابستگی یافته‌هاست، نه فقط بر اساس شدت.

## فاز 0: تصمیم‌ها (بدون تغییر کد)

| گام | یافته | خروجی |
|---|---|---|
| 0.1 | F-001 | تصمیم D-###: فایل مرجع Figma واحد و رابطه آن با فایل کپی، v2 و Shop |
| 0.2 | F-006 | تصمیم D-###: تعریف واحد L1، L2 و Local (پیشنهاد در 01 §3) |
| 0.3 | F-012 | تصمیم «در محدوده یا خارج» برای Wallet، Support، Social و Notification |
| 0.4 | F-020، F-041 تا F-047 | ثبت Errata و Designer Requestها برای مشکلات داخلی Figma |

## فاز 1: پایه Token

| گام | یافته | کار | ریسک |
|---|---|---|---|
| 1.1 | F-002 | Snapshot جدید از فایل مرجع؛ Generator مبتنی بر Mode و Alias؛ به‌روزرسانی tokens-theme.md | High |
| 1.2 | F-026، F-027 | جدول Alias نام قدیم به جدید؛ افزودن Cyan، Medal، Overlay، Brand و Status/Warning | Medium |
| 1.3 | F-028 | مجموعه Typography token واحد، 126 Style (تصمیم فونت FA و مجوز آن) | High |
| 1.4 | F-003 | تفکیک Primitive / Semantic / Component؛ خروج توکن‌های Feature از DS | High |
| 1.5 | F-039 | همگام‌سازی AGENTS.md، figma-map و قوانین؛ اجرای sync_agent_files | Low |

معیار ورود به فاز بعد: Golden قبل و بعد بدون تغییر ناخواسته در Dark.

## فاز 2: کامپوننت‌های L1

| گام | یافته | کار |
|---|---|---|
| 2.1 | F-008، F-010 | AppButtonType.gradient؛ سپس deprecate پارامترهای Color |
| 2.2 | F-013 | AppToast واحد (Status × Action) |
| 2.3 | F-014 | بازسازی AppSegmentedTabs از روی Tab System |
| 2.4 | F-018 | AppProgressBar: Gradient و تصمیم درباره اندازه‌ها |
| 2.5 | F-019 | AppPriceTag |
| 2.6 | F-011 | Base Label Text Field (Warning، Leading Icon، Multiline) |
| 2.7 | F-021 | App Bar: Store و Store Sub Page |
| 2.8 | F-017 | حذف وابستگی DS به GamesComponentMetrics و Presentationهای Feature |
| 2.9 | F-012 | Notification، Radio Box، Segmented Control، Icon Button، List Item (بسته به نتیجه 0.3) |

هر گام با مهارت‌های p2e-component-contract و p2e-build-ds-component، Gallery و Golden همراه است.

## فاز 3: مهاجرت استفاده و ادغام تکرارها

| گام | یافته | کار |
|---|---|---|
| 3.1 | F-030 | جایگزینی 63 Override رنگ AppButton، فایل به فایل |
| 3.2 | F-015، F-016 | ادغام 17 الگوی تکراری؛ حذف یا استفاده از 18 ویجت بلااستفاده |
| 3.3 | F-022، F-038 | جابه‌جایی سطوح طبق تصمیم 0.2 |
| 3.4 | F-032، F-033 | TextField به AppTextField؛ سطوح لمسی به PressAction |
| 3.5 | F-031، F-034، F-050، F-051 | Duration، Alignment و رنگ‌های خام |

## فاز 4: شناسه و اعتبارسنجی

| گام | یافته | کار |
|---|---|---|
| 4.1 | F-036 | Registry ماشینی componentId به Figma Set (نقطه شروع: `data/`) |
| 4.2 | F-024، F-035 | ID برای ویجت‌های قابل انتخاب؛ رفع برخوردها با ابزار test_support |
| 4.3 | F-007 | گسترش Checker در حالت Ratchet |
| 4.4 | F-048 | Harness مقایسه PNG فیگما با Golden؛ اجرای مجدد این ممیزی |
| 4.5 | F-009 | ممیزی EN و FA پیش از فاز Persian |

## اجرای مجدد ممیزی

```
dart run docs/design-system/component-fidelity-audit/evidence/scripts/scan.dart . docs/design-system/component-fidelity-audit/evidence/flutter-static-scan.json
node docs/design-system/component-fidelity-audit/evidence/scripts/build.js
node docs/design-system/component-fidelity-audit/evidence/scripts/reports.js
```

`figma_sets.js` و `mapping.js` باید پس از هر Snapshot جدید Figma دوباره استخراج یا بازبینی شوند.

</div>
