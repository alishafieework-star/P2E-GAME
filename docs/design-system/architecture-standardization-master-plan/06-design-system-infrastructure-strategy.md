# 06 — استراتژی زیرساخت Design System

اصل این بخش: **از ابزار موجود استفاده کن و ابزار موازی نساز.** هر بند زیر یک ابزار موجود را نام می‌برد که گسترش داده می‌شود.

## ۱. Snapshot و Provenance (ADR-DS-01)

| امروز | هدف | ابزار موجودی که استفاده می‌شود |
|---|---|---|
| ۱۵ Snapshot در `docs/snapshots/` (اکتبر، از `7PGTHT5`) | آرشیو فقط‌خواندنی. Generatorها تا مهاجرتشان از آن می‌خوانند | — |
| ۲۸ Snapshot در `design/figma/` (همه از `fIJ70`، Settings) بدون `LATEST` | `design/figma/<date>_master-<scope>/` با `manifest.json` و فایل `LATEST` | `tool/figma/*.js` (variables_export، text_styles_export، component_set_spec، icons_export_svg، page_inventory) و skill `p2e-figma-snapshot` |
| Snapshot مرجع وجود ندارد | Snapshot کامل Master در فاز 1: Variables (Theme collection و modes)، ۶۳ Text style، Icons، ۱۵۷ Set با Variantها و رندر PNG هر Variant | همان اسکریپت‌ها، فقط‌خواندنی |

نمونه `manifest.json`:
```json
{ "fileKey": "7P9rKyX2Qketzjwwah4peT", "role": "master", "versionId": "<از Figma>", "capturedAt": "2026-12-..",
  "scope": ["variables","textStyles","icons","componentSets","renders"], "tool": "tool/figma/*.js", "readOnly": true }
```

## ۲. Token (ADR-DS-03)

### ۲.۱ سطوح و مسیرها
| سطح | مسیر خروجی | Generator | منبع |
|---|---|---|---|
| Core | `packages/design_system/lib/src/tokens/generated/core/` | تقسیم بخش core از `generate_skins.cjs` و `generate_buttons.dart` | Variables Master |
| Semantic | `…/generated/semantic/` | `generate_skins.cjs`، با Theme collection و modes (F-002) | Variables Master |
| Component (L1) | `…/generated/components/<family>.g.dart` | `generate_buttons.dart`، `generate_badges.cjs`، `generate_fields.cjs`، `generate_app_bars.cjs`، `generate_navigation.cjs` و بخش‌های L1 از `generate_games_components.cjs`، `generate_shop_components.cjs`، `generate_html_journey.dart`، `generate_mission_motion.dart` | Component Sets Master و engineering JSON |
| Product (L2) | `lib/shared/tokens/generated/<family>.g.dart` | بخش‌های L2 از shop، mission، games و home | Master و engineering |
| Feature | `lib/features/<f>/src/presentation/tokens/generated/` | بقیه Generatorهای فیچری | Master، HTML-measured یا engineering |

### ۲.۲ جابه‌جایی فایل‌های Token فیچری (۱۷ export)
از شمارش واقعی import (سند 01):
- **گروه ۱ (ds=0، جابه‌جایی مستقیم):**
  - `account_menu`
  - `home`
  - `mission_tours`
  - `player_profile`
  - `settings_account_instances`
  - `settings_profile_instances`
  - `settings_menu_item`
  - `settings_face_guide`
  - `games_tour_motion`

  خروجی Generator به مسیر فیچر می‌رود. DS این فایل‌ها را export نمی‌کند. import در `lib/` به‌روز می‌شود (۲۵۰+ فایل؛ مکانیکی، با یک codemod).
- **گروه ۲ (ds>0، تقسیم لازم):**
  - `shop_components` (3)
  - `html_journey` (5)
  - `games_components` (5)
  - `game_details` (1)
  - `mission_components` (1)
  - `mission_motion` (2)
  - `auth_entry` (1)
  - `adaptive` (2)
  - `collection` (3)

  بخشی که L1 مصرف می‌کند به `components/<family>` منتقل می‌شود و نامش دامنه‌زدایی می‌شود. مثال: `GamesComponentMetrics.switch*` به `SwitchTokens` تبدیل می‌شود. بقیه به فیچر یا L2 می‌رود.
- **گروه ۳ (پایه، می‌ماند):** `button_motion`، `skin_roles`، `button_tokens`. این‌ها L1 هستند و نامشان دامنه ندارد.

**روش Expand-Contract برای هر فایل:**
1. Generator در مسیر جدید هم خروجی می‌دهد.
2. فایل قدیم یک `export` از مسیر جدید با `@Deprecated` می‌شود.
3. codemod importها را به‌روز می‌کند.
4. export قدیم حذف و Baseline قاعده R-DS-02 یک واحد کم می‌شود.

هر فایل یک PR است و با Revert برمی‌گردد.

### ۲.۳ کتابخانه مشترک Generator
`tool/tokens/lib/emit.cjs` و نسخه Dart آن: Header استاندارد، خواندن manifest، حالت `--check`، و نام‌گذاری. Generatorها بازنویسی نمی‌شوند. هر Generator هنگام جابه‌جایی خروجی‌اش emit مشترک را به کار می‌گیرد.

## ۳. Theme و Typography
- **Theme (F-002):** Generator نقش‌های Semantic را از Theme collection با دو mode (Dark/Light) و Alias می‌خواند. Skin resolver (D-046) بدون تغییر API باقی می‌ماند و فقط منبع داده عوض می‌شود.
  - شکاف‌های Light (R-010) به‌صورت `provisional` علامت می‌خورند.
  - Light هیچ‌وقت از Dark ساخته نمی‌شود.
- **Typography:** ۶۳ Text style با نام کامل Figma ادامه دارد (F-028: برخی Styleها نسبت به Master تغییر کرده‌اند و در Snapshot مقایسه می‌شوند).
  - Persian با Vazirmatn موقت تا R-003 ادامه دارد.
  - هر جایگزینی (مثلاً Kalameh در Master) تصمیم مالک لازم دارد (OD-06).
- **Spacing، Radius و Effect (F-029):** Token مهندسی با Provenance `figma-measured` و مرجع nodeId.

## ۴. Identity (ADR-DS-04)

| جزء | محل | توضیح |
|---|---|---|
| `design/registry/node-map.json` | تولید در فاز 1 | ستون‌ها: `oldFileKey`، `oldNodeId`، `masterSetId`، `masterVariantId`، `status` (`mapped`/`no-equivalent`/`ambiguous`) و `method` (`name+axes`، `structure`، `manual`). منبع: Snapshotهای قدیمی و Snapshot Master، با تطبیق نام Set و محورها؛ موارد مبهم با `get_metadata` فقط‌خواندنی بررسی می‌شوند. |
| `design/registry/components.json` | تولید از Contract header، Snapshot و AST | منبع واحد FAM/FIG/componentId/class/level |
| `packages/design_system/lib/src/identity/generated/design_source.g.dart` | تولید | `DesignSource.master` و جدول `componentId → setId, variantIds` |
| `ElementIdentity` | بدون تغییر قرارداد v1.1 | فقط یک Factory جدید `ElementIdentity.resolved(componentId, variant)` |
| Inspector و Viewer | به‌روزرسانی Resolver | فایل‌های `apps/design_system_viewer/lib/specs/generated/**` از رجیستری بازتولید می‌شوند |

ترتیب مهاجرت Literalها:
1. ۵ مورد `7BurK…` در DS.
2. ۲ مورد `zfeAaux…` در icon_registry. بررسی می‌شود که نسخه کتابخانه Icon است یا نه (OD-09).
3. ۱۳ مورد `fIJ70…`.
4. ۱ مورد `6j6P4…`.
5. ۴۱۶ مورد `7PGTHT5…`، خانواده به خانواده.

## ۵. رجیستری و اسکنر (ADR-DS-05)
اسکریپت‌های ممیزی نهایی به `tool/registry/` تبدیل می‌شوند:

| ممیزی | ابزار |
|---|---|
| `astscan2.dart` | `tool/registry/scan.dart` (Dart، بدون node در CI) |
| `analyze.js` و `build-final.js` | `tool/registry/build.dart` |
| — | `tool/registry/check.dart`: قوانین R-REG، R-CMP و R-ID |

خروجی (`design/registry/components.json`) تولیدی است و دستی ویرایش نمی‌شود (rule 12).

## ۶. اعتبارسنجی بصری (ADR-DS-10)
- **محل:** `apps/design_system_viewer/test/figma_parity/`. Harness جدا نمی‌سازیم. همان Viewer، فونت باندل و Skinها استفاده می‌شوند.
- **مرجع:** `design/figma/<master-snapshot>/renders/<setId>/<variantId>@1x.png` که با `get_screenshot` فقط‌خواندنی گرفته می‌شود.
- **مقایسه:** اندازه باید دقیق باشد، ΔE ≤ 2 روی نواحی Solid، و نسبت پیکسل متفاوت ≤ 1٪ بعد از mask متن. متن جداگانه با Metrics (baseline، line height، width) مقایسه می‌شود.
- **Goldenهای موجود** (۷۰) Regression باقی می‌مانند. وضعیت pending-review آن‌ها (D-047) با اولین پاس Parity هر خانواده بسته می‌شود.
