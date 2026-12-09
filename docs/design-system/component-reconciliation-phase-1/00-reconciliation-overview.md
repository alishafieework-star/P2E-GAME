# 00 — نمای کلی آشتی‌سازی (Reconciliation Overview)

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه

**وضعیت: فاز ۱ از نظر کشف و تطبیق ساختاری پوشش کامل دارد، ولی مأموریت «کامل» اعلام نمی‌شود.** دلیل: هیچ رندر یا مقایسه Golden انجام نشد، رندر FA/RTL و Light/Dark انجام نشد، و فایل Figma Copy از طریق MCP قابل خواندن نبود. جزئیات در گزارش ۱۶ و ۱۷.

- هر ۱۵۷ Main Component (۱۴۸ Component Set و ۹ Component مستقل) و هر 1023 Variant فایل اصلی در Registry ثبت شده و وضعیت پوشش قابل ردیابی دارند.
- **102 کامپوننت (65.0%) در Flutter به شکلی وجود دارند** (DS، Shared، Local، Private، Inline، Embedded، Helper، Composition یا Partial).
- **14 کامپوننت فقط نامزد تأییدنشده دارند** (CANDIDATE_UNVERIFIED).
- **41 کامپوننت واقعاً پیاده‌سازی ندارند**: 21 مورد NOT_IMPLEMENTED_YET (Support با D-232/D-235 و Social با TabPlaceholder) و 20 مورد NOT_FOUND_AFTER_DEEP_SEARCH (۱۷ مورد Wallet و ۳ مورد Mission).
- ممیزی قبلی ۵۲ کامپوننت را MISSING می‌دانست. این عدد بیش‌برآورد بود (RF-002).
- 60 کامپوننت Figma بیش از یک پیاده‌سازی مستقل دارند (گزارش ۰۶).
- 31 یافته ثبت شد: HIGH=6، MEDIUM=12، LOW=10، INFO=3 (data/finding-registry.json).

## شدت

| شدت | موضوع | اثر |
|---|---|---|
| بالا | پیاده‌سازی‌های موازی (RF-026) | 60 کامپوننت؛ استانداردسازی بدون تصمیم سطح ممکن نیست |
| بالا | Wallet بدون تصمیم دامنه (RF-023) | 17 کامپوننت NF؛ 121 Variant |
| بالا | نبود رندر (RF-029) | هیچ ادعای تطابق پیکسلی ممکن نیست |
| بالا | تعریف سطح‌ها (RF-028، F-006) | سطح پیشنهادی فقط پیشنهاد است |
| متوسط | شکاف Variant (RF-011 تا RF-018) | Gradient، Store App Bar، Hover، Price Tag |
| متوسط | شناسه (RF-022) | 75 کلاس عمومی بدون سازوکار شناسه در کلاس |

## اعداد اصلی

| شاخص | مقدار |
|---|---|
| Main Component | 157 |
| Variant | 1023 |
| پیاده‌سازی Flutter ثبت‌شده (IMP) | 253 |
| محل مصرف ثبت‌شده (USE) | 1004 |
| فایل Dart اسکن‌شده با AST | 867 |
| کلاس | 2204 |
| فراخوانی (Call) | 27293 |
| اختلاف ساختاری/بصری ثبت‌شده (VD) | 44 |
| یال وابستگی | 313 |

### وضعیت اصلی هر کامپوننت

| وضعیت | کامپوننت |
|---|---|
| EXISTS_AS_LOCAL_COMPONENT | 55 |
| EXISTS_AS_DS_COMPONENT | 28 |
| NOT_IMPLEMENTED_YET | 21 |
| NOT_FOUND_AFTER_DEEP_SEARCH | 20 |
| CANDIDATE_UNVERIFIED | 14 |
| EXISTS_AS_SHARED_COMPONENT | 7 |
| EXISTS_EMBEDDED | 4 |
| EXISTS_AS_PRIVATE_WIDGET | 3 |
| EXISTS_PARTIALLY | 2 |
| EXISTS_INLINE | 2 |
| EXISTS_AS_COMPOSITION | 1 |

### پوشش Variantها

| پوشش | Variant |
|---|---|
| SUPPORTED_UNVERIFIED | 429 |
| MECHANISM_EXISTS_UNRENDERED | 259 |
| NOT_COVERED_NOT_IMPLEMENTED_YET | 122 |
| NOT_COVERED_NOT_FOUND | 120 |
| PARTIALLY_COVERED_OR_GAP | 51 |
| CANDIDATE_ONLY | 30 |
| COVERED_ELSEWHERE_OR_DIFFERENT | 12 |

## دسترسی Figma

دسترسی به Figma **فقط خواندنی** بود. فایل اصلی `7P9rKyX2Qketzjwwah4peT` با `use_figma` (کد فقط خواندنی) و `get_metadata` خوانده شد. هیچ ابزار نوشتنی فراخوانی نشد. فایل Copy (`7PGTHT5CQzbTsWZQnPIQce`) پاسخ «no edit access» داد؛ مسیر C با Snapshotهای `design/figma/**` و `docs/snapshots/**` و Contractها انجام شد.

## فهرست گزارش‌ها

| # | گزارش |
|---|---|
| 01 | [بازاعتبارسنجی ممیزی قبلی](01-previous-audit-revalidation.md) |
| 02 | [Registry کامپوننت‌های Figma](02-figma-component-registry.md) |
| 03 | [کشف پیاده‌سازی‌های موجود](03-existing-implementation-discovery.md) |
| 04 | [ماتریس آشتی‌سازی](04-component-reconciliation-matrix.md) |
| 05 | [پیاده‌سازی‌های Inline و Embedded](05-inline-and-embedded-components.md) |
| 06 | [پیاده‌سازی‌های موازی](06-parallel-implementations.md) |
| 07 | [نقشه مصرف](07-component-usage-map.md) |
| 08 | [پوشش Variant و State](08-variant-and-state-coverage.md) |
| 09 | [اختلافات بصری](09-visual-fidelity-differences.md) |
| 10 | [سطح و موقعیت](10-component-level-and-location.md) |
| 11 | [شناسه‌ها](11-component-identity-mapping.md) |
| 12 | [مصرف Token](12-token-usage-audit.md) |
| 13 | [وابستگی‌ها](13-component-dependency-map.md) |
| 14 | [کامپوننت‌های واقعاً مفقود](14-confirmed-missing-components.md) |
| 15 | [نامزدهای استانداردسازی](15-standardization-candidates.md) |
| 16 | [پوشش راستی‌آزمایی](16-verification-coverage.md) |
| 17 | [Self-Audit](17-self-audit.md) |

داده‌ها: `data/component-registry.json`، `data/component-reconciliation.csv`، `data/variant-coverage.csv`، `data/implementation-registry.csv`، `data/component-usage.csv`، `data/visual-differences.csv`، `data/finding-registry.json`، `data/verification-coverage.json`. شواهد و اسکریپت‌ها: `evidence/`.

## بازتولید

```
cd docs/design-system/component-reconciliation-phase-1/evidence/scripts
dart run astscan.dart <repoRoot> <scratch>/ast.json      # AST (analyzer 14.7)
node discover.js <repoRoot> <scratch>/ast.json ../discovery-candidates.json
node doc-hits.js <repoRoot> ../doc-comment-and-contract-hits.json
node path-c-bridge.js <repoRoot> ../path-c-bridge.json
node build.js <repoRoot> <scratch>/ast.json
node finalize.js <scratch>/ast.json
```
داوری انسانی در `evidence/scripts/adjudication.js` ثبت است.

