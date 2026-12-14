# Home tour (FA)

Source: Figma bhvCKliwxvkI59IYMt0MpU (owner's draft copy of Master), read-only, 2026-12-14.

Columns: font is the nearest `font-[...]` in the generated code; notes flag ASCII digits, Persian digits, Latin letters, ZWNJ (kept as-is in the text), U+066C thousands separator, explicit text alignment class, and the component the text comes from. Status-bar time `9:41` is included as found.

Only each frame's "Tour On" layer (dim overlay, focus ring, Tour-Tip) was fetched. The Home body behind the overlay has the same layer structure as Home Page · FA (see 04-home.md) and was not re-extracted.

## Home Page - Tour Guide 1/13 · FA `21061:5124`

Fetched via sublayers: `21061:5127` (frame too large for one call).

- Tour step title: **حساب تو**
- Tour step body: پروفایل، کیف پول، تنظیمات و مرکز تیکت از اینجا باز می‌شوند.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=52px size=68px
- Tour-Tip geometry: right=16px top=134px w=370px; Tour-Tip Arrow: right=16px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): App Bar: account/avatar at the right (start) edge

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | حساب تو | `21061:5135` | Kalameh FaNum:SemiBold | text-right |
| 2 | پروفایل، کیف پول، تنظیمات و مرکز تیکت از اینجا باز می‌شوند. | `21061:5137` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5155;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5154;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×8
- TourStepDot {size=Compact, state=Next} language=— ×4
- TourStepDot {size=Compact} language=— ×1

## Home Page - Tour Guide 2/13 · FA `21061:5228`

Fetched via sublayers: `21061:5231` (frame too large for one call).

- Tour step title: **کیف پول تو**
- Tour step body: امتیازهایی که از بازی‌ها و چالش‌ها می‌گیری اینجا نشان داده می‌شود. سکه امکانات بیشتری باز می‌کند؛ برای افزایش، + را بزن.
- Tour Focus Ring geometry (frame coords, from generated code): right=105px top=52px w=243px h=68px
- Tour-Tip geometry: right=16px top=134px w=370px; Tour-Tip Arrow: right=203px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): App Bar: wallet / points+coins pill

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | کیف پول تو | `21061:5239` | Kalameh FaNum:SemiBold | text-right |
| 2 | امتیازهایی که از بازی‌ها و چالش‌ها می‌گیری اینجا نشان داده می‌شود. سکه امکانات بیشتری باز می‌کند؛ برای افزایش، + را بزن. | `21061:5241` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5259;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5258;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×8
- TourStepDot {size=Compact, state=Next} language=— ×3
- TourStepDot {size=Compact} language=— ×1
- TourStepDot {size=Compact, state=Done} language=— ×1

## Home Page - Tour Guide 3/13 · FA `21061:5332`

Fetched via sublayers: `21061:5335` (frame too large for one call).

- Tour step title: **راهنما در هر صفحه**
- Tour step body: در صفحه‌ای سردرگم شدی؟ ؟ را بزن تا یک معرفی کوتاه از همان صفحه ببینی.
- Tour Focus Ring geometry (frame coords, from generated code): right=328px top=52px size=68px
- Tour-Tip geometry: right=16px top=134px w=370px; Tour-Tip Arrow: right=338px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): App Bar: help "?" button at the left (end) edge

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | راهنما در هر صفحه | `21061:5343` | Kalameh FaNum:SemiBold | text-right |
| 2 | در صفحه‌ای سردرگم شدی؟ ؟ را بزن تا یک معرفی کوتاه از همان صفحه ببینی. | `21061:5345` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5363;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5362;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×8
- TourStepDot {size=Compact, state=Next} language=— ×2
- TourStepDot {size=Compact} language=— ×1
- TourStepDot {size=Compact, state=Done} language=— ×2

## Home Page - Tour Guide 4/13 · FA `21061:5436`

Fetched via sublayers: `21061:5439` (frame too large for one call).

- Tour step title: **استوری‌ها**
- Tour step body: خبرهای بازی‌ها و رویدادها. برای جابه‌جایی در استوری کناره‌ها را بزن و برای بعدی به پهلو بکش.
- Tour Focus Ring geometry (frame coords, from generated code): right=-12px top=108px w=426px h=144px
- Tour-Tip geometry: right=16px top=266px w=370px; Tour-Tip Arrow: right=177px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): Stories row (full width)

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | استوری‌ها | `21061:5447` | Kalameh FaNum:SemiBold | ZWNJ; text-right |
| 2 | خبرهای بازی‌ها و رویدادها. برای جابه‌جایی در استوری کناره‌ها را بزن و برای بعدی به پهلو بکش. | `21061:5449` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5467;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5466;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×8
- TourStepDot {size=Compact, state=Next} language=— ×1
- TourStepDot {size=Compact} language=— ×1
- TourStepDot {size=Compact, state=Done} language=— ×3

## Home Page - Tour Guide 5/13 · FA `21061:5540`

Fetched via sublayers: `21061:5543` (frame too large for one call).

- Tour step title: **رویدادهای زنده**
- Tour step body: تورنمنت‌ها و رویدادها خودکار عوض می‌شوند. برای ورق زدن بکش و برای شرکت، روی یکی بزن.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=248px w=390px h=268px
- Tour-Tip geometry: right=16px top=530px w=370px; Tour-Tip Arrow: right=177px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): Event Banner slider

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | رویدادهای زنده | `21061:5551` | Kalameh FaNum:SemiBold | text-right |
| 2 | تورنمنت‌ها و رویدادها خودکار عوض می‌شوند. برای ورق زدن بکش و برای شرکت، روی یکی بزن. | `21061:5553` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5571;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5570;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×8
- TourStepDot {size=Compact} language=— ×1
- TourStepDot {size=Compact, state=Done} language=— ×4

## Home Page - Tour Guide 6/13 · FA `21061:5644`

Fetched via sublayers: `21061:5647` (frame too large for one call).

- Tour step title: **بازی‌های اسپانسری**
- Tour step body: استودیوها برای نمایش این بازی‌ها هزینه می‌دهند. «چرا این تبلیغ؟» می‌گوید چرا آن‌ها را می‌بینی.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=287px w=296px h=124px
- Tour-Tip geometry: right=16px top=425px w=370px; Tour-Tip Arrow: right=130px bottom=126px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): one Sponsored Card in Discover games · AD

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | بازی‌های اسپانسری | `21061:5655` | Kalameh FaNum:SemiBold | ZWNJ; text-right |
| 2 | استودیوها برای نمایش این بازی‌ها هزینه می‌دهند. «چرا این تبلیغ؟» می‌گوید چرا آن‌ها را می‌بینی. | `21061:5657` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5675;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5674;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourFocusRing {} language=— ×1
- TourStepDot {state=Next} language=— ×7
- TourStepDot {} language=— ×1
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 7/13 · FA `21061:5748`

Fetched via sublayers: `21061:5751` (frame too large for one call).

- Tour step title: **امتیاز هر بازی**
- Tour step body: نشان، امتیاز هر بازی را نشان می‌دهد و ستاره، امتیازی است که بازیکنان دیگر داده‌اند.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=237px w=140px h=224px
- Tour-Tip geometry: right=16px top=475px w=370px; Tour-Tip Arrow: right=52px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): a single Game Compact Card (rightmost, rating badges)

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | امتیاز هر بازی | `21061:5759` | Kalameh FaNum:SemiBold | text-right |
| 2 | نشان، امتیاز هر بازی را نشان می‌دهد و ستاره، امتیازی است که بازیکنان دیگر داده‌اند. | `21061:5761` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5779;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5778;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×6
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×1
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 8/13 · FA `21061:5852`

Fetched via sublayers: `21061:5855` (frame too large for one call).

- Tour step title: **ویدیوهای رویداد**
- Tour step body: کلیپ‌های کوتاه از تورنمنت‌ها و رویدادها. برای تماشا روی یکی بزن؛ «همه» فهرست کامل را باز می‌کند.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=215px w=160px h=268px
- Tour-Tip geometry: right=16px top=497px w=370px; Tour-Tip Arrow: right=62px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): one Reel card in Event reels

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | ویدیوهای رویداد | `21061:5863` | Kalameh FaNum:SemiBold | text-right |
| 2 | کلیپ‌های کوتاه از تورنمنت‌ها و رویدادها. برای تماشا روی یکی بزن؛ «همه» فهرست کامل را باز می‌کند. | `21061:5865` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:5883;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5882;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourFocusRing {} language=— ×1
- TourStepDot {state=Next} language=— ×5
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×2
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 9/13 · FA `21061:5956`

Fetched via sublayers: `21061:5959` (frame too large for one call).

- Tour step title: **بازی ویژه**
- Tour step body: یک بازی منتخب برای شروع. «بازی کن» را بزن و بدون دانلود وارد شو.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=226px w=390px h=246px
- Tour-Tip geometry: right=16px top=486px w=370px; Tour-Tip Arrow: right=177px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): Multiplayer Games · Games Expand Card (featured game)

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | بازی ویژه | `21061:5967` | Kalameh FaNum:SemiBold | text-right |
| 2 | یک بازی منتخب برای شروع. «بازی کن» را بزن و بدون دانلود وارد شو. | `21061:5969` | Kalameh FaNum:Medium | text-right |
| 3 | بعدی | `I21061:5987;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:5986;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×4
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×3
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 10/13 · FA `21061:6060`

Fetched via sublayers: `21061:6063` (frame too large for one call).

- Tour step title: **بازی‌های رقابتی**
- Tour step body: بازی‌های رتبه‌ای. هر برد تو را در جدول همان بازی بالاتر می‌برد.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=237px w=140px h=224px
- Tour-Tip geometry: right=16px top=475px w=370px; Tour-Tip Arrow: right=52px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): a single Game Compact Card in Competition Games

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | بازی‌های رقابتی | `21061:6071` | Kalameh FaNum:SemiBold | ZWNJ; text-right |
| 2 | بازی‌های رتبه‌ای. هر برد تو را در جدول همان بازی بالاتر می‌برد. | `21061:6073` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:6091;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:6090;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×3
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×4
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 11/13 · FA `21061:6164`

Fetched via sublayers: `21061:6167` (frame too large for one call).

- Tour step title: **ورود روزانه**
- Tour step body: روزی یک بار سر بزن و سکه بگیر. بعد از آن، دکمه تا نوبت بعد شمارش معکوس می‌کند.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=220px w=390px h=258px
- Tour-Tip geometry: right=16px top=492px w=370px; Tour-Tip Arrow: right=177px top=-10px w=16px h=20px
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): Daily Streak card

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | ورود روزانه | `21061:6175` | Kalameh FaNum:SemiBold | text-right |
| 2 | روزی یک بار سر بزن و سکه بگیر. بعد از آن، دکمه تا نوبت بعد شمارش معکوس می‌کند. | `21061:6177` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:6195;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:6194;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×2
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×5
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 12/13 · FA `21061:6268`

Fetched via sublayers: `21061:6271` (frame too large for one call).

- Tour step title: **ماموریت‌ها و چالش‌ها**
- Tour step body: هر مرحله را قبل از تمام شدن زمان کامل کن تا امتیاز اضافه روی جایزهٔ بازی‌ات جمع شود.
- Tour Focus Ring geometry (frame coords, from generated code): right=6px top=425px w=390px h=344px
- Tour-Tip geometry: right=16px top=275px w=370px; Tour-Tip Arrow: ?
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): Mission and Quest section

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | ماموریت‌ها و چالش‌ها | `21061:6279` | Kalameh FaNum:SemiBold | ZWNJ; text-right |
| 2 | هر مرحله را قبل از تمام شدن زمان کامل کن تا امتیاز اضافه روی جایزهٔ بازی‌ات جمع شود. | `21061:6281` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | بعدی | `I21061:6299;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:6298;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {state=Next} language=— ×1
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×6
- TourStepDot {size=Compact, state=Done} language=— ×5

## Home Page - Tour Guide 13/13 · FA `21061:6372`

Fetched via sublayers: `21061:6375` (frame too large for one call).

- Tour step title: **بقیهٔ بخش‌ها اینجاست**
- Tour step body: ماموریت‌ها، همهٔ بازی‌ها، دوستان و فروشگاه. نشان قرمز یعنی چیز تازه‌ای منتظرت است.
- Tour Focus Ring geometry (frame coords, from generated code): right=-12px top=790px w=426px h=104px
- Tour-Tip geometry: right=16px top=640px w=370px; Tour-Tip Arrow: ?
- Highlighted Home element (inferred from ring geometry + step text; Tour On layer names do not name the target): Navigator Bar (full width, bottom)

Tour On layer text:

| # | text | node id | font | notes |
|---|---|---|---|---|
| 1 | بقیهٔ بخش‌ها اینجاست | `21061:6383` | Kalameh FaNum:SemiBold | ZWNJ; text-right |
| 2 | ماموریت‌ها، همهٔ بازی‌ها، دوستان و فروشگاه. نشان قرمز یعنی چیز تازه‌ای منتظرت است. | `21061:6385` | Kalameh FaNum:Medium | ZWNJ; text-right |
| 3 | متوجه شدم | `I21061:6403;21030:107` | Kalameh FaNum:SemiBold | text-center |
| 4 | رد شدن | `I21061:6402;21030:107` | Kalameh FaNum:SemiBold | text-center |

Fonts in output: `KalamehFaNum:SemiBold`, `KalamehFaNum:Medium`. `dir` attributes: "auto" ×4.

Component instances (name {explicit non-text props} language; ×count):
- TourStepDot {} language=— ×1
- TourStepDot {state=Done} language=— ×7
- TourStepDot {size=Compact, state=Done} language=— ×5

