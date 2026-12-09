<div dir="rtl">

# 06 — ممیزی وفاداری بصری

**روش:** مقادیر Figma با اسکریپت فقط‌خواندنی `use_figma` از اولین Variant هر Set (و در صورت لزوم Variantهای دیگر) استخراج شدند: اندازه، Padding، Gap، Radius، Stroke، Fill binding، Effect و Text style. مقادیر Flutter از سورس کامپوننت و Tokenهای تولیدی خوانده شدند.
**این مقایسه پیکسلی نیست.** رندر اجرا نشد (گزارش 14). هر ردیف «تأییدشده» فقط یعنی مقدار کد و مقدار Figma مستقیم خوانده و مقایسه شده‌اند.

Severity: **High** = انحراف آشکار شکل یا رنگ در کامپوننت سراسری؛ **Medium** = اختلاف اندازه 2px یا بیشتر، یا رنگ نزدیک؛ **Low** = ناچیز یا فقط در Light.

## 1. Tab System (F-014)

Node: [19875:200 Tabs](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) و [19875:44 Tab Item](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-44). Flutter: `packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart`.

| Property | Figma | Flutter | اختلاف | State | Severity |
|---|---|---|---|---|---|
| Container radius | 14 | 100 (pill) | +86 | همه | High |
| Container padding | 4 | پارامتر `padding` (پیش‌فرض متغیر) | پارامتر خلاف قانون 4 | همه | Medium |
| Container fill | Surface Container/Base | Surface Container/Lowest | نقش متفاوت | همه | High |
| Container border | ندارد | 1px Outline/Variant | +1px | همه | Medium |
| Item radius | 10 | 100 | +90 | Selected | High |
| Item height | 36 | پارامتر `height=44` (کل ردیف) | تأیید جزئی | همه | Medium |
| Selected fill | Surface Container/Highest | Surface Container/High | یک پله کمتر | Selected | Medium |
| Text style | English Text Style (Label) | TextStyle خام (14/w600، 14/w500، letterSpacing -0.4) | بدون Token | همه | Medium |

## 2. Progress Bar System (F-018)

Node: [19882:62](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62). Flutter: `components/progress/app_progress_bar.dart:97,151-172`.

| Property | Figma | Flutter | اختلاف | Severity |
|---|---|---|---|---|
| اندازه نمونه | 306×6 | عرض انعطاف‌پذیر × 8 (md پیش‌فرض) | ارتفاع +2 | Medium |
| Radius | 6 | ارتفاع/2 | معادل در 6px؛ در 8 و 12 متفاوت | Low |
| Track | Surface Container/Highest | Dark: Highest؛ Light: High | Light یک پله کمتر | Low |
| Fill | GRADIENT_LINEAR | Solid (primary/emerald/amber/teal/purple) | نوع رنگ‌آمیزی | High |
| اندازه‌ها | فقط یک اندازه | sm 6، md 8، lg 12 | دو اندازه بدون منبع Figma | Medium |

## 3. Toast (F-013)

Node: [19845:288 Toast](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288). Flutter: `lib/shared/widgets/confirmation_toast.dart` (14 استفاده).

| Property | Figma | ConfirmationToast | اختلاف | Severity |
|---|---|---|---|---|
| اندازه | 370×44 | عرض محتوا | تأیید نشد | Medium |
| Radius | 14 | از MissionMotion | تأیید عددی نشد | Low |
| Padding | 12/12/12/14 | از MissionMotion | تأیید عددی نشد | Low |
| Fill | Surface Container/High | **On Surface/Emphasis** (معکوس) | رنگ کاملاً متفاوت | High |
| Text color | On Surface/Emphasis | Surface/Base | معکوس | High |
| Effect | Drop Shadow blur 32 | ندارد یا مقدار دیگر | تأیید نشد | Medium |
| Status و Action | 4 × 2 | ندارد | Variant مفقود | High |

## 4. Button System (F-008، F-020، F-041)

Node: [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) و Setهای مرتبط.

| Property | Figma | Flutter (`button_tokens.g.dart`) | نتیجه |
|---|---|---|---|
| Small: height / radius / padding | 36 / 10 / 12 | تولید از Snapshot 2026-10-19 با همین Node IDها | Node ID یکسان؛ اختلاف عددی دیده نشد، اما Snapshot قدیمی است (UNVERIFIED) |
| Medium | 46 / 12 / 16 | همان | همان |
| Large | 56 / 12 / 18 | همان | همان |
| Gap / Stroke | 8 / 1.5 INSIDE | همان | همان |
| Icon size | 20؛ Icon Buttonها 20/24/28 | همان | همان |
| Gradient | وجود دارد | وجود ندارد | **MISSING_VARIANT (High)** |
| Tonal fill | Small/Medium: High؛ Large: Base | از Snapshot | ناهمسانی Figma (F-020) |
| Light colors | از Mode Light در Collection Theme | از Variable IDهای Light حذف‌شده | **UNVERIFIED** (F-002) |

## 5. Switch (Selection Control)

Node: Switch (8 Variant). Figma: 48×28، padding 2، radius 14، Knob 24 با radius 12، Check icon 14، Knob drop shadow 3.
Flutter `AppSwitch` اندازه‌ها را از `GamesComponentMetrics` می‌گیرد (F-017). مقادیر عددی دقیق در این ممیزی با Figma مقایسه نشدند: **UNVERIFIED**.

## 6. Badge (F-042)

Figma: ارتفاع 18/20/22، padding 4/8، radius 6، Status-Small/Medium/Large با اندازه 8/10/12. Stroke در Outlined برابر 1 CENTER است و در بقیه 1.5 INSIDE.
Flutter AppBadge با همان Node IDها (NODE_ID_IN_CODE) تطابق ساختاری دارد. مقایسه عددی Stroke انجام نشد: **UNVERIFIED**.

## 7. Text Field

Figma Base Text Field: ارتفاع کانتینر 60، padding 8/16، radius 16، Stroke Outline/Variant 2. Flutter AppTextField با همین Node ID (`18562:5887`). مقادیر Snapshot اکتبر بدون اختلاف دیده شد، اما رندر مقایسه نشد.

## 8. Navigator Bar و App Bar

- Figma Nav item: 80×68، Indicator 64×32 با radius 16.
- Figma App Bar: 402×64، padding 16.
- Flutter با همان Node IDها؛ اختلاف عددی فقط در Variantهای مفقود دیده شد (F-021).

## 9. رنگ‌های Semantic

همه نقش‌های Surface، On Surface و Outline در Dark و Light با Palette Neutral فایل فعلی **مطابق** هستند (بررسی مقدار به مقدار). استثنا: `actionOnAccent` Light = #404040 در حالی که Palette/On Primary = #ffffff (F-025، Low).

## 10. Featureها (Home، Mission، Settings، Shop)

Contractهای این بخش‌ها به Nodeهای فایل‌های دیگر وصل‌اند (F-004). مقایسه بصری با Main Componentهای جدید فایل فعلی انجام نشد: **UNVERIFIED**. اندازه‌گیری‌های قبلی که در `docs/design-system/contracts/*` ثبت شده‌اند (مثلاً اختلاف پلیت 18px در برابر 16px در reward_badge) معتبرند، اما مرجعشان فایل دیگری است.

</div>
