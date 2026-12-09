# 04 — استانداردها، پیش‌نویس قوانین و پیشگیری

وضعیت: **پیش‌نویس.** هیچ فایل قانون فعال (`AGENTS.md`، `docs/agents/rules/*`، `.agents/skills/*`، `decisions.md`، `tool/check_architecture.dart`) تغییر نکرده است.
اعمال این پیش‌نویس‌ها کار فاز 0 و 1 است و فقط بعد از تأیید Master Plan انجام می‌شود. سیستم جدیدی ساخته نمی‌شود. همه‌چیز در زیرساخت موجود قرار می‌گیرد:
- رجیسترها
- Ruleهای Canonical و Sync
- Checker
- Skillها
- `--check` Generatorها

## ۱. استاندارد Component Contract (ADR-DS-05)

Contractهای متنی فعلی در `docs/design-system/contracts/` حفظ می‌شوند. هر کدام یک Header ماشین‌خوان در ابتدای فایل می‌گیرد. اگر یک خانواده چند Contract دارد، Header در Contract اصلی آن خانواده قرار می‌گیرد.

```yaml
---
family: FAM-03                       # از رجیستری ممیزی نهایی
figIds: [FIG-010, FIG-011, FIG-012]
master:
  fileKey: master                    # فقط نام منطقی؛ مقدار از DesignSource
  setIds: ["<setId در 7P9rK>"]        # از node-map
componentId: badge.base              # پایدار؛ در ElementIdentity
level: L1                            # L1 | L2 | Local
layer: primitive                     # foundations | primitive | pattern (فقط L1)
dartClass: AppBadge
library: package:p2e_design_system/design_system.dart
axes:                                # محور Figma → Enum
  - figma: "Size"      dart: BadgeSize      values: {Small: small, Medium: medium, Large: large}
  - figma: "Type"      dart: BadgeAppearance values: {...}
  - figma: "Language"  dart: null           covered-by: Directionality
  - figma: "Theme"     dart: null           covered-by: Brightness
invalidCombinations: [...]           # در debug assert می‌شود
extensions:                          # Variant فقط‌کدی؛ هر کدام دلیل و D-###
  - name: iconMode.none   reason: "..."   decision: D-###
states: [enabled, pressed, disabled] # WidgetState؛ Stateهای Figma
tokens: [tokens/components/badge.g.dart]
slots: [label, icon]
allowedWrappers:                     # ADR-DS-08
  - {class: MissionCardBadge, kind: WRAPPER, feature: missions}
goldens: [apps/design_system_viewer/test/goldens/badge_*.png]
parity: [apps/design_system_viewer/test/figma_parity/badge_test.dart]
status: final                        # final | provisional
provenance: figma-master             # figma-master | engineering | html-flow | figma-measured
---
```

قواعد:
- `componentId` بعد از ثبت تغییر نمی‌کند. تغییر نام کلاس آن را عوض نمی‌کند.
- `axes` باید با Snapshot Master یکی باشد. Registry check هر محور جاافتاده یا اضافه را خطا می‌گیرد.
- `extensions` فقط با یک D-### مجاز است.

## ۲. فرایند ساخت کامپوننت جدید (Reuse-first)

```mermaid
flowchart TD
  A[نیاز UI جدید] --> B{در رجیستری خانواده‌ای با این نقش هست؟}
  B -- بله --> C{Variant/State لازم در Master هست؟}
  C -- بله --> D[استفاده از Canonical]
  C -- نه، Master دارد ولی کد ندارد --> E[EXTEND: افزودن Variant به Canonical + Contract]
  C -- نه، Master هم ندارد --> F[R-### درخواست طراح؛ موقتاً extension با D-### یا Slot]
  B -- نه --> G{در Master Set هست؟}
  G -- بله --> H{سطح طبق ADR-DS-02؟}
  H --> I[CREATE در همان سطح با Contract + Identity + Gallery + Parity]
  G -- نه --> J{تک‌مالک است؟}
  J -- بله --> K[Local widget در feature/widgets، بدون Contract، فقط از Canonicalها]
  J -- نه --> F
```

- **CREATE مجاز است** فقط وقتی هم Master Set وجود دارد و هم هیچ پیاده‌سازی قابل ارتقا در رجیستری یا `unmapped-widget-classes` نیست. اسکنر این شرط را بررسی می‌کند.
- **Local widget مجاز است** اگر فقط از Canonicalها ساخته شود. بازسازی یکی از ۹ جزء پایه ممنوع است (ADR-DS-07).
- **ارتقا به L2** وقتی لازم می‌شود که مصرف‌کننده دوم ظاهر شود. Checker (R-REG-02) هشدار می‌دهد که یک Local widget از فیچر دیگر import شده است.

## ۳. کنترل تغییرات

| تغییر | چه کسی تأیید می‌کند | چه چیزی باید همراهش باشد |
|---|---|---|
| Variant یا State جدید روی L1/L2 | مالک (اگر extension است) | Contract header، Gallery، Parity test، Golden |
| تغییر Token (مقدار) | فقط از Snapshot جدید Master | `p2e-figma-snapshot` diff، Regenerate، `--check` |
| Token جدید | Generator همان لایه | Header با Provenance |
| تغییر Contract (محور، سطح، componentId) | ADR جدید یا D-### | به‌روزرسانی رجیستری و Identity |
| تغییر سطح (Promote/Move) | طبق ADR-DS-02؛ D-### برای استثنا | Expand-Contract (re-export موقت) |
| Override بصری | `overrides.md` (O-###) | `// OVERRIDE(O-###)` |
| ورود فایل Figma جدید یا نسخه جدید Master | مالک | Snapshot + manifest + node-map diff |

## ۴. تشخیص Drift (Figma ↔ Doc ↔ Code)

| Drift | تشخیص با | چه زمانی |
|---|---|---|
| Figma ↔ Snapshot | `p2e-figma-snapshot` (diff با Snapshot قبلی) و manifest versionId | هر انتشار طراح؛ دستی |
| Snapshot ↔ Token | `--check` هر Generator (موجود) | CI |
| Snapshot ↔ Contract axes | `tool/registry/check.dart` | CI |
| Contract ↔ Code (Enum، کلاس، componentId) | `tool/registry/check.dart` با اسکن AST | CI |
| Code ↔ Render ↔ Figma | Parity harness (G-VIS) | CI برای L1/L2 |
| Identity literal | R-ID-01 | CI (Ratchet) |
| Agent rule ↔ Canonical | `sync_agent_files.dart --check` (موجود) | CI |
| مسیر کهنه در Ruleها (`lib/ui`) | R-DOC-01 (grep ساده در Checker) | CI |

## ۵. قوانین جدید Checker (مشخصات)

همه قوانین در همان `tool/check_architecture.dart` اضافه می‌شوند. قوانینی که AST لازم دارند در `tool/registry/` قرار می‌گیرند و از همان CI اجرا می‌شوند. اسکنر AST ممیزی (`astscan2.dart`) پایه آن است.

| شناسه | قاعده | روش | حالت شروع | Baseline امروز | هدف |
|---|---|---|---|---|---|
| R-DS-01 | کامپوننت L1 Token فیچری import نکند | lexical (import path در `src/components`) | Ratchet | 18 | 0 پایان فاز 2 |
| R-DS-02 | `design_system.dart` Token فیچری export نکند | lexical | Ratchet | 17 | 0 پایان فاز 2 |
| R-DS-03 | Primitive به Pattern وابسته نباشد | lexical + لیست پوشه‌ها در رجیستری | Warn | سنجیده می‌شود در فاز 1 | 0 |
| R-DS-04 | `lib/shared/widgets` provider/repository/go_router import نکند | lexical | Error (اگر Baseline=0) یا Ratchet | سنجیده می‌شود | 0 |
| R-ID-01 | Literal fileKey/nodeId بیرون از `identity/generated` | regex `[0-9A-Za-z]{22}` و `\d+:\d+` در `ElementIdentity(` | Ratchet | 437 | 0 پایان Wave C |
| R-REG-01 | هر کلاس عمومی L1/L2 در رجیستری | AST + registry | Ratchet | سنجیده می‌شود | 0 |
| R-REG-02 | import یک Local widget از فیچر دیگر = هشدار ارتقا | lexical | Warn | — | — |
| R-CMP-01 | کلاس نگاشت‌شده Composite یکی از ۹ جزء پایه را بازسازی نکند | AST shape (از ممیزی: REBUILT_*) | Ratchet | 75 | 0 در خانواده‌های مهاجرت‌شده |
| R-TOK-01 | Header تولیدی شامل `source`، `snapshot`، `layer` | lexical | Ratchet | همه قدیمی | 100٪ پایان فاز 2 |
| R-DOC-01 | ارجاع به `lib/ui` در Ruleها و Skillها | grep | Error بعد از فاز 0 | 23 | 0 |
| R-RAW-01 | `Duration(` با عدد Literal در features و shared/widgets (F-031) | lexical | Ratchet | سنجیده می‌شود در فاز 1 | 0 پایان Wave C |
| R-RAW-02 | `TextButton.styleFrom` یا `TextField(` خام در `presentation/**/widgets` (F-032، F-033) | lexical | Ratchet | ~40 (F-033) | 0 پایان Wave C |
| R-RAW-03 | `Alignment.centerLeft/Right` یا `begin/end` فیزیکی در گرادیان بدون `// PHYSICAL:` (F-034) | lexical | Ratchet | سنجیده می‌شود | 0 |

**Ratchet:** فایل `tool/architecture_baseline.json` شمارش هر قاعده را نگه می‌دارد. Checker افزایش را خطا می‌گیرد و کاهش را می‌پذیرد. پایین آوردن Baseline در همان PR انجام می‌شود. این همان الگوی `overrides.md` است و سیستم جدید نیست.

## ۶. پیش‌نویس متن برای فایل‌های Canonical (بعد از تأیید)

### AGENTS.md — تغییرات پیشنهادی
- «Layers»: `lib/ui` جای خود را به `packages/design_system/lib/src` (L1) و `lib/shared/widgets` (L2) می‌دهد. پیوند به ADR-DS-02 اضافه می‌شود.
- «Source of truth» بند ۱: فایل Master `7P9rKyX2Qketzjwwah4peT`. مقادیر از `design/figma/<snapshot>` با manifest. فایل‌های قدیمی تاریخی‌اند.
- بند جدید «Component levels» با یک جمله برای هر سطح، قانون ارتقا و قانون Reuse-first.
- Non-negotiable rule جدید ۱۴: «Reuse before create. Never rebuild Button, IconButton, Badge, Progress Bar, Price Tag, Thumbnail, Timer, Divider, Radio/Switch inside a composite.»
- «Build order» جای خود را به ترتیب فازها در ADR-DS-09 می‌دهد.

### `docs/agents/rules/ui-components.md`
- glob به `packages/design_system/lib/**` و `lib/shared/widgets/**` تغییر می‌کند.
- بخش «Contract header required» و «Identity from registry (no literals)» اضافه می‌شود.

### `docs/agents/rules/tokens-theme.md`
- سه سطح Token و Header تولیدی.
- ممنوعیت Token با نام فیچر در DS.

### `docs/agents/rules/features-screens.md`
- استفاده فقط از Canonicalها.
- Local widget مجاز با شرط ۹ جزء.
- قانون ارتقا.

### `docs/agents/figma-map.md`
- بازنویسی با fileKey Master، صفحات و Setهای Master.
- اشاره به `design/registry/node-map.json`.

### Skillها
- `p2e-component-contract`: خروجی Header بالا.
- `p2e-build-ds-component`: مسیرها و Registry check.
- `p2e-figma-snapshot`: مسیر واحد `design/figma` و manifest.
- `p2e-build-screen`: گام «جست‌وجو در رجیستری قبل از ساخت».

### رجیستر تصمیم
۱۲ ردیف D-### برای ADR-DS-01…12، که از D-377 به بعد اختصاص می‌یابند، اگر شماره آزاد باشد. ردیف‌ها به `docs/architecture/adr/` پیوند می‌دهند. D-017 و D-101 (بخش کارت‌ها)، D-164 و D-193 با علامت «Partially superseded by D-###» به‌روز می‌شوند.
