<div dir="rtl">

# 07 — ممیزی Design Token

این گزارش **مشکلات تعریف** (Token وجود ندارد یا مقدارش اشتباه است) را از **مشکلات استفاده** (Token وجود دارد ولی استفاده نمی‌شود یا Override می‌شود) جدا می‌کند.

## 1. ساختار Figma فعلی (خوانده‌شده با `getLocalVariableCollectionsAsync` و `getLocalTextStylesAsync`)

| Collection | متغیر | Mode | نکته |
|---|---|---|---|
| Color Palette | 242 | 1 | Primitive |
| Theme | 14 | 2 (Dark، Light) | همه Alias به Palette |
| Base Color | 27 | 1 | Primary، Status، Medal، Overlay، Brand |
| Supporting Colors | 10 | 1 | On Container و Container برای Pink، Purple، Cyan، Teal، Emerald |
| **جمع** | **293** | | AGENTS.md هنوز 282 می‌گوید (F-039) |
| Text Styles | 126 | — | 63 English/Outfit + 63 Persian/KalamehFaNum |
| Effect Styles | 0 | — | F-029 |
| Spacing و Radius Variables | 0 | — | F-029 |

## 2. مشکلات تعریف

| # | مشکل | شواهد | یافته | P |
|---|---|---|---|---|
| D1 | Generator و قوانین مدل «دو Collection جدا، بدون Alias» را فرض می‌کنند | rules/tokens-theme.md؛ Variable IDهای Light (16429:195 و دیگران) دیگر وجود ندارند | F-002 | P0 |
| D2 | 28 فایل تولیدی از دست‌کم 6 منبع؛ 15 فایل با نام Feature داخل DS | `tokens/generated/*` | F-003 | P0 |
| D3 | 314 ثابت `Color(0x…)` در فایل‌های تولیدی؛ #00A6F4 به‌تنهایی 23 بار | grep | F-003 | P0 |
| D4 | نام نقش‌های Supporting در کد قدیمی است: `Primary/Teal` (83 بار)، `Primary/Pink` (49)، `Primary/Purple` (28)، `Countainer/*` (52) | ThemedRole با String | F-026 | P1 |
| D5 | جفت Cyan (Container/Cyan #c0f0ff، On Container/Cyan #004a74) Token ندارد؛ #C0F0FF هشت بار خام آمده است | product_skin.g.dart | F-026 | P1 |
| D6 | Base Color از 2 به 27 متغیر رسیده؛ Medal، Overlay، Brand و Status/Warning در SkinRoleValues نیستند | use_figma | F-027 | P1 |
| D7 | نقش‌های کد بدون معادل در Figma فعلی: red500، blackVariant@30، whiteVariant@30، baseBlack40، baseWhite40 | product_skin.g.dart | F-027 | P1 |
| D8 | Typography مرکزی وجود ندارد: 33 از 63 Style انگلیسی ارجاع دارند، 0 از 63 Style فارسی؛ فونت FA در کد Vazirmatn است و در Figma KalamehFaNum | bundled_typography.dart، pubspec | F-028 | P1 |
| D9 | `actionOnAccent` Light = #404040 ≠ Palette/On Primary #ffffff | product_skin.g.dart | F-025 | P2 |
| D10 | 48 رنگ Dark-only در توکن‌های Settings بدون نسخه Light | settings_*_instances.g.dart | F-049 | P2 |
| D11 | Shadow، Spacing و Radius در Figma منبع متغیر ندارند | use_figma | F-029 | P2 |

### آنچه درست است

همه نقش‌های Surface (Lowest، Low، Base، High، Highest)، On Surface (Base، Variant، Emphasis) و Outline در Dark و Light، مقدار به مقدار با Neutral palette فایل فعلی **مطابق‌اند**. مشکل Tokenها «مقدار اشتباه» نیست؛ مشکل «منبع و ساختار» است.

## 3. مشکلات استفاده

| # | مشکل | تعداد (مخرج) | یافته |
|---|---|---|---|
| U1 | Color override روی AppButton | 63 از 211 فراخوانی، در 43 فایل | F-030 |
| U2 | AppButton پارامتر Color عمومی دارد (پیش‌شرط U1) | 3 پارامتر | F-010 |
| U3 | Duration خام | 58 در کل؛ 36 در Features، 13 در app، 6 در DS | F-031 |
| U4 | TextStyle و Size خام در کامپوننت DS | literalFontSize: 18 در DS؛ literalSizedBox: 11 در DS | F-014 |
| U5 | رنگ خام بیرون از tokens | 7 مورد (app: 5، auth: 1 با OVERRIDE O-001، DS: 1) | F-050، F-051 |
| U6 | `Colors.*` در DS | 5 مورد در 2 فایل (احتمالاً Colors.transparent؛ تأیید موردی نشد) | — |
| U7 | BoxShadow مستقیم | 16 مورد (onboarding: 7، games: 3، shop: 2، DS: 2، legal: 1، tour: 1) | F-029 |
| U8 | Icons.* یا CupertinoIcons.* | **0** ✓ | — |
| U9 | برچسب OVERRIDE ثبت‌شده | 3 مورد (O-001 و دو مورد دیگر) | — |

پیمایش الگوها شامل Viewer هم بوده و ستون byLayer در `data/statistics.json` آن را جدا کرده است. اعداد Viewer مشکل محصول نیستند، چون قانون 2 فقط محصول را پوشش می‌دهد.

## 4. نتیجه‌گیری

ترتیب اصلاح الزامی است: ابتدا F-001 (مرجع واحد)، سپس F-002 (Generator مبتنی بر Mode و Snapshot جدید)، سپس F-026 و F-027 (جدول Alias نام قدیم به جدید)، و فقط بعد از آن‌ها مهاجرت استفاده‌ها (F-030). اصلاح دستی رنگ‌ها پیش از F-002 ریسک بالای Regression دارد.

</div>
