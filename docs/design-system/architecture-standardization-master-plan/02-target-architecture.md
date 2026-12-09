# 02 — معماری هدف

اصل راهنما: **حفظ ساختار سالم موجود، تکمیل آن با سه چیزی که کم دارد، و ساختن هیچ سیستم موازی.** سه کمبود:
- مدل Provenance یکپارچه
- تفکیک Token بر اساس لایه
- رجیستری ماشین‌خوان که Checker آن را enforce کند

جزئیات و گزینه‌های هر تصمیم در `adr/` آمده است.

## ۱. لایه‌ها (تعریف دقیق‌شده L1 / L2 / Local)

```mermaid
graph TB
  subgraph SRC["Sources (read-only)"]
    FIG["Figma master 7P9rK…<br/>appearance"]
    ENG["design/engineering/*.json<br/>motion & behaviour values"]
    HTML["HTML prototype<br/>flow only (D-135)"]
  end
  subgraph TOOL["tool/ (build-time)"]
    SNAP["design/figma/&lt;date&gt;_&lt;scope&gt;<br/>snapshots + manifest"]
    GEN["generators (--check)"]
    REG["component registry<br/>design/registry/components.json"]
    CHK["check_architecture.dart<br/>+ registry/identity rules"]
  end
  subgraph L1["L1 — packages/design_system (domain-free)"]
    F["foundations: tokens core+semantic, theme, typography, icons, identity, interaction, motion"]
    P["primitives: Button, IconButton, Badge, TextField…, Radio, Switch, Chip, Progress, Divider, Thumbnail, Tabs"]
    PT["patterns: Sheet, Dialog, Toast, AppBar, Navigator, PageScaffold, Section/Page header, Steps, Shelf"]
  end
  subgraph L2["L2 — lib/shared/widgets (+ lib/shared/tokens)"]
    C["product compositions: PriceTag, Reward*, rows, cards, Leaderboard, Avatar…"]
    PTK["product tokens (generated)"]
  end
  subgraph LOC["Local — lib/features/&lt;f&gt;/src/presentation"]
    W["widgets/ (single-owner)"]
    S["sections/screens (state, routing)"]
    FT["tokens/generated (feature-only)"]
  end
  FIG-->SNAP-->GEN
  ENG-->GEN
  GEN-->F
  GEN-->PTK
  GEN-->FT
  P-->F
  PT-->P
  C-->P
  C-->PT
  W-->C
  W-->P
  S-->W
  S-->C
  REG-.->CHK
```

| سطح | محل | مسئولیت | مجاز به وابستگی | ممنوع |
|---|---|---|---|---|
| **L1 Foundations** | `packages/design_system/lib/src/{tokens/core, tokens/semantic, theme, icons, identity, interaction, adaptive}` | مقادیر پایه، Theme، Typography، Icon، Identity، Press/Hit، Motion پایه | فقط Flutter و پکیج‌های مجاز | هر Token با نام فیچر |
| **L1 Primitives** | `…/components/<family>/` | کنترل‌های بدون دامنه با محورهای Figma به‌صورت Enum | Foundations و L1 دیگر | داده یا نام دامنه (coin، mission، shop…) |
| **L1 Patterns** | `…/components/{sheets,app_bars,navigation,collections,…}` | ساختارهای چندجزئی عمومی با Slot | Primitives و Foundations | محتوای دامنه‌ای ثابت |
| **L2 Product compositions** | `lib/shared/widgets/<family>/` | ترکیب‌های ارائه‌ای (presentational) با معنای محصول که ≥۲ فیچر یا ≥۲ بخش Figma مصرفشان می‌کنند. ورودی Display‑ready و callback می‌گیرند (D‑101، D‑184). | L1 و L2 دیگر و `lib/core` | provider، repository، routing، فیچرها |
| **L2 Product tokens** | `lib/shared/tokens/generated/` | Tokenهای ترکیب‌های L2 (مثلاً Price Tag) | L1 Foundations | — |
| **Local widgets** | `lib/features/<f>/src/presentation/widgets/` | ویجت تک‌مالک (D‑067) | L1، L2، خود فیچر | فیچر دیگر |
| **Local sections/screens** | `lib/features/<f>/src/presentation/**` | State، Navigation، چیدمان Server‑driven | L1، L2، خود فیچر، و API عمومی فیچرهای مجاز (`featureEdges`) | `src/` فیچر دیگر |
| **Feature tokens** | `lib/features/<f>/src/presentation/tokens/generated/` | اندازه‌های صفحه یا ماژول خاص فیچر | L1 Foundations | export از DS |

### تفاوت‌های این تعریف با چارچوب اولیه مالک و دلیل آن‌ها
1. **L1 سه زیرلایه منطقی دارد** (Foundations، Primitives، Patterns). محل فایل‌ها تغییر نمی‌کند؛ این همان ساختار فعلی `src/` است. تفکیک فقط برای قوانین وابستگی است: Primitive نباید به Pattern وابسته باشد. هزینه جابه‌جایی صفر است.
2. **L2 فقط Presentational است.** هر چیزی که State، Repository یا Route دارد در فیچر می‌ماند و از طریق `featureEdges` مصوب به اشتراک گذاشته می‌شود؛ مثال D‑101: بخش بازی‌ها در Home. این مرز را Checker همین حالا برای `widgets/` اعمال می‌کند.
3. **Tokenها هم لایه دارند.** تا وقتی Token فیچری در L1 است، کامپوننت L1 واقعاً مستقل از دامنه نیست (RC‑2). این مهم‌ترین افزوده به چارچوب اولیه است.
4. **ارتقا به L2 Presentational است، نه بر اساس تعداد مصرف:** ویجتی که در ≥۲ فیچر استفاده شود، یا در Figma زیر یک Set واحد در ≥۲ بخش بیاید. مثال: Game Compact Card در Onboarding، Home، Games و Settings. این بخشی از D‑017 و D‑101 را جایگزین می‌کند (ADR‑DS‑02). مالک باید تأیید کند.

## ۲. قوانین وابستگی، Import و Export

| قاعده | وضعیت فعلی | enforce در |
|---|---|---|
| DS ← `lib/` و Viewer: ممنوع | enforce می‌شود | Checker (موجود) |
| مصرف‌کننده ← `p2e_design_system/src`: ممنوع | enforce می‌شود | Checker (موجود) |
| فیچر ← `src/` فیچر دیگر: ممنوع؛ edgeهای API عمومی فقط از `featureEdges` | enforce می‌شود | Checker (موجود) |
| **L1 component ← Token فیچری: ممنوع** | ۱۸ نقض | Checker (جدید: R‑DS‑01) |
| **`design_system.dart` Token فیچری export نکند** | ۱۷ export | Checker (جدید: R‑DS‑02) |
| **L1 Primitive ← L1 Pattern: ممنوع** | سنجیده نشده | Checker (جدید: R‑DS‑03) |
| **L2 (`shared/widgets`) ← provider، repository یا routing: ممنوع** | سنجیده نشده | Checker (جدید: R‑DS‑04) |
| **fileKey یا nodeId Literal بیرون از `identity/generated` ممنوع** | ۴۳۷ مورد | Checker با Ratchet (R‑ID‑01) |
| **کلاس عمومی L1 و L2 بدون ورودی در رجیستری ممنوع** | سنجیده نشده | Registry check (R‑REG‑01) |

Export:
- DS فقط از `design_system.dart` (+ `testing.dart` برای Viewer) export می‌کند.
- هر فیچر فقط از `<feature>.dart` export می‌کند.
- `lib/shared/widgets` به‌ازای هر خانواده یک فایل barrel دارد تا ردیابی مصرف ممکن باشد.

## ۳. Token، Theme و Generator (خلاصه؛ جزئیات در 06 و ADR‑DS‑03)

```
Figma variables (Theme collection, Dark/Light modes) ──► tokens/core (primitive palette, type scale, spacing, radius)
                                                     └─► tokens/semantic (roles × brightness × skin)    [L1]
Figma component sets (master) ───────────────────────► tokens/components/<family>.g.dart               [L1]
L2 composition sources ──────────────────────────────► lib/shared/tokens/generated/<family>.g.dart     [L2]
Feature/screen sources ──────────────────────────────► lib/features/<f>/src/presentation/tokens/generated [Local]
design/engineering/*.json (motion, hit areas) ───────► the layer that owns the component
```

قانون: هر فایل تولیدی Header زیر را دارد:
```
GENERATED by <tool>; source: <fileKey|engineering|html>; snapshot: <path>; layer: <L1|L2|feature>
```
Generator از manifest Snapshot می‌خواند. هر خروجی از سطح خودش بالاتر نمی‌رود.

## ۴. Identity و ارتباط با Figma (خلاصه؛ ADR‑DS‑04)
- **یک منبع:** `design/registry/components.json` (تولیدی) شامل این‌ها است:
  `familyId (FAM-xx)` ↔ `figId (FIG-xxx)` ↔ `master setId` ↔ `componentId` ↔ `Dart class` ↔ `variant axes→enum` ↔ `contract path` ↔ `level`.
- fileKey در کد فقط از یک ثابت تولیدی خوانده می‌شود (`DesignSource.master`). ویجت‌ها componentId و variant key را می‌دهند و nodeId از رجیستری Resolve می‌شود. Literal fileKey و nodeId در ویجت ممنوع است.
- نگاشت nodeIdهای قدیمی به Master در `design/registry/node-map.json` ثبت می‌شود؛ هر ردیف وضعیت `mapped | no-equivalent | ambiguous` دارد.
- ElementIdentity برای هر کلاس عمومی L1 و L2 اجباری است. برای Local فقط وقتی اجباری است که به یک FIG نگاشت شده باشد.

## ۵. Composite و Variant (خلاصه؛ ADR‑DS‑06/07)
- Composite از Slot و Childهای استاندارد ساخته می‌شود.
- ۹ جزء «پایه ممنوع‌الساخت» هرگز درون Composite بازسازی نمی‌شوند:
  - Button
  - IconButton
  - Badge
  - Progress Bar
  - Price Tag
  - Thumbnail
  - Timer
  - Divider
  - Radio/Switch
- استخراج فقط وقتی مجاز است که آن جزء در Figma یک Component Set باشد **یا** در ≥۲ Composite در فایل‌های متفاوت تکرار شود. در غیر این صورت ویجت خصوصی می‌ماند.
- Variant:
  - هر محور Figma یک Enum است.
  - محور `Language` با `Directionality` پوشش داده می‌شود و پارامتر نیست.
  - محور `Theme` با Brightness پوشش داده می‌شود.
  - Variant فقط‌کدی مجاز است فقط اگر در Contract با وضعیت `extension` و دلیل ثبت شود.

## ۶. چه چیزی **تغییر نمی‌کند**
- محل پکیج‌ها و Viewer (D‑019)
- قرارداد Identity v1.1
- Skin resolver
- Golden policy (D‑047) به‌عنوان Regression gate
- مسیر Navigation و Transitionها
- Server‑driven composition
- l10n و ARB
- رجیسترها
