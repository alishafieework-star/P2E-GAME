<div dir="rtl">

# 12 — مشکلات داخلی Design System در Figma

همه موارد با اسکریپت فقط‌خواندنی `use_figma` روی فایل `7P9rKyX2Qketzjwwah4peT` مشاهده شدند. **هیچ تغییری در Figma داده نشد.** طبق AGENTS.md، این موارد باید به‌شکل Erratum یا Designer Request ثبت شوند. ثبت در register در این ممیزی انجام نشد، چون فقط نوشتن در فولدر ممیزی مجاز بود.

| # | مشکل | Node | اثر روی Flutter | یافته |
|---|---|---|---|---|
| 1 | Large Fill Button و Large Button فقط 5 Variant دارند: بدون Gradient و بدون Language. Small Icon Button هم 5 Variant دارد و Large Icon Button 10؛ هیچ‌کدام Gradient ندارند | 18437:2005، 18437:2067، 18436:1735، 18437:2129 | ماتریس Variant در کد نمی‌تواند یکنواخت باشد | F-041 |
| 2 | شعاع Small Icon Button برابر 12 است و Small Button برابر 10 | 18436:1735 | | F-041 |
| 3 | Tonal در Small و Medium از Surface Container/High پر می‌شود و در Large از Base | 18437:2005 | | F-020 |
| 4 | Bottom CTA دکمه اصلی را با Rose/500 (Primitive) Override می‌کند | Common › Bottom CTA | | F-041، F-046 |
| 5 | Chip Selected fill = Sky/900 و نقطه Unread در App Bar = Rose/500 (Primitive به جای نقش معنایی) | 19862:42707، 18422:12447 | نقش معنایی معادل ندارد | F-046 |
| 6 | محور Badge «Button» نام دارد. Outlined stroke برابر 1 CENTER است و بقیه 1.5 INSIDE | 16448:1663 | | F-042 |
| 7 | محور Theme با وجود Variable Mode باقی مانده: Games Expand Card (Theme=Dark، تک‌مقدار)، Comment (Dark\|Light)، Event and Offer Card (Default\|Light) | 18457:14486، 18526:11914 | Variant اضافه یا گمراه‌کننده | F-043 |
| 8 | محور تک‌مقدار: Mission Card Style=Default | Mission › Mission Card | | F-043 |
| 9 | Legacy Wallet (Wallet Card و Wallet Row) کنار Wallet Card جدید باقی مانده؛ Transaction Card (Store) و Wallet Transaction (Wallet) هم هم‌پوشانی دارند | 19866:54178، 20133:210، 20502:113، 18994:23130، 20552:900 | منبع نامشخص | F-044 |
| 10 | چهار خانواده نشانگر گام/صفحه: Pager Dots، Step Wizard، Tour Step Dot، Quest Segment | 20490:43 | | F-045 |
| 11 | OTP Field - Dark Mode یتیم است (به هیچ Page متصل نیست) | 16481:3382 | کد به آن اشاره دارد | F-005 |
| 12 | نام‌گذاری: «Trilling Icon» به جای Trailing؛ «Disable» به جای Disabled | 21056:55 و Button Setها | باید در Spec با نام اصلی نگه داشته شود | F-047 |
| 13 | محور Language در Radio، Notification، List Item / Radio، ID Card و Chip Swatch نیست، در حالی که بقیه Setها آن را دارند | — | | F-047 |
| 14 | Radio از INNER_SHADOW استفاده می‌کند، در حالی که هیچ Effect Styleی تعریف نشده | 16481:4815 | سایه بدون Token | F-029 |
| 15 | 0 Effect Style و 0 متغیر Spacing یا Radius | — | Engineering JSON لازم است | F-029 |
| 16 | 14 Set «Light Mode» حذف شده‌اند و Theme به Mode رفته، اما برخی Setها هنوز محور Theme دارند (ردیف 7) | — | | F-002 |

## الگوهای تکراری که Component نیستند

در صفحه‌های Feature، چند الگو به‌شکل Frame تکرار شده‌اند و Main Component ندارند. نمونه‌ها: «Modal Frame» در `EN - Dark Version`، و Frameهای «Filter Tabs»، «Search Box» و «Video Progress» که ID آن‌ها در کد آمده است.
شمارش کامل این Frameها انجام نشد، چون اسکن همه Frameهای فایل خارج از بودجه ممیزی بود و در 14 ثبت شده است.

</div>
