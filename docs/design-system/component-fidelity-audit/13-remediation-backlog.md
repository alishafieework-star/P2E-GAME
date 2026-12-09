<div dir="rtl">

# 13 — Backlog اصلاحات (Finding Registry)

فایل Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط‌خواندنی) · تاریخ ممیزی: 2026-12-06 · تولیدشده با `evidence/scripts/reports.js` از `data/`.

## خلاصه

49 یافته. اولویت: P0=4، P1=16، P2=21، P3=8. اطمینان: High=40، Medium=9.

تعریف اولویت: **P0** پیش‌شرط هر اصلاح دیگر (منبع حقیقت/Token/سطح)؛ **P1** انحراف قابل‌مشاهده یا پرمصرف در کامپوننت سراسری؛ **P2** انحراف محدود، Usage، Docs؛ **P3** بهداشتی/کم‌اثر.

شماره‌های F-023 و F-037 در طول ممیزی ادغام شدند و عمداً خالی‌اند.

| ID | P | دامنه | عنوان | Component | وابستگی | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|
| F-001 | P0 | ARCHITECTURE | منبع Figma در کد و مستندات به فایل ممیزی‌شده وصل نیست | (سراسری) | - | High | High |
| F-002 | P0 | TOKEN | مدل Theme در Figma عوض شده اما Pipeline و قوانین Token هنوز مدل قدیم را فرض می‌کنند | Theme / ColorTokens | F-001 | High | High |
| F-003 | P0 | TOKEN | Pipeline توکن چندمنبعی است و توکن‌های اختصاصی Feature داخل پکیج Design System تولید می‌شوند | tokens/generated/* | F-001, F-002 | High | High |
| F-004 | P1 | DEFINITION | Contractهای v2 (Home، Mission، Settings، Shop) به Nodeهای فایل‌های دیگر وصل‌اند؛ تطابق با صفحات Components فایل فعلی تأیید نمی‌شود | Home/Mission/Settings/Shop widgets | F-001 | Medium | High |
| F-005 | P2 | ID | Node مرجع OTP Field در کد قدیمی است | AppOtpField | F-001 | Low | High |
| F-006 | P0 | ARCHITECTURE | تعریف سه سطح (Global L1 / Global L2 / Local) در مستندات متناقض است و تصمیم ثبت‌شده ندارد | (سراسری) | - | Medium | High |
| F-007 | P1 | PROCESS | tool/check_architecture.dart چند قانون مهم را پوشش نمی‌دهد | check_architecture | F-030, F-031, F-032 | Low | High |
| F-008 | P1 | DEFINITION | Variant «Gradient» دکمه در AppButton وجود ندارد | AppButton | F-002 | Medium | High |
| F-009 | P2 | DEFINITION | محور Language=EN\|FA در تقریباً همه Setهای جدید Figma؛ معادل یا تصمیم در Flutter ندارد | همه کامپوننت‌ها | F-028 | Medium | Medium |
| F-010 | P1 | DEFINITION | AppButton پارامترهای Color (backgroundColor/foregroundColor/borderColor) دارد | AppButton | F-008, F-030 | High | High |
| F-011 | P1 | DEFINITION | Set «Base Label Text Field» (Warning، Leading Icon، Multiline) پیاده نشده است | AppTextField | F-002 | Medium | High |
| F-012 | P1 | DEFINITION | خانواده‌های Figma بدون پیاده‌سازی Flutter | (متعدد) | F-006 | Low | Medium |
| F-013 | P1 | DEFINITION | Toast سه پیاده‌سازی مستقل دارد و هیچ‌کدام با Toast System فعلی منطبق نیست | Toast | F-002, F-003 | Medium | High |
| F-014 | P1 | DEFINITION | AppSegmentedTabs با Tabs System فعلی Figma تطابق ندارد | AppSegmentedTabs | F-001, F-002 | Low (فقط 1 مصرف) | High |
| F-015 | P1 | ARCHITECTURE | پیاده‌سازی‌های موازی برای یک الگوی Figma | (متعدد) | F-006, F-013, F-014, F-018, F-019 | High | Medium |
| F-016 | P2 | USAGE | کامپوننت‌های عمومی بلااستفاده و بازپیاده‌سازی همان نقش | AppKeyValueRow, AppRadio, AppRadioGroup, AppStickyActionBar, AppNavigationItem | F-015 | Low | Medium |
| F-017 | P1 | ARCHITECTURE | کامپوننت‌های DS به توکن‌ها و Presentationهای با نام Feature وابسته‌اند | AppSwitch, AppProgressBar, AppSectionHeader, AppFilterChip, ConfirmationToast | F-003 | Medium | High |
| F-018 | P2 | DEFINITION | AppProgressBar با Progress Bar System تفاوت هندسی و رنگی دارد | AppProgressBar | F-002 | Medium | High |
| F-019 | P1 | DEFINITION | Price Tag System (72 Variant) معادل واحد ندارد | Price Tag / Points | F-002, F-006 | High (پرمصرف) | Medium |
| F-020 | P2 | FIGMA | Binding رنگ Tonal بین اندازه‌های دکمه در Figma ناهمسان است | Button System | - | Low | High |
| F-021 | P2 | DEFINITION | محورهای App Bar و Navigator با Figma فعلی هم‌خوان نیستند | AppBarContent, AppNavigationBar | F-001 | Medium | High |
| F-022 | P2 | ARCHITECTURE | SettingsRow در Feature است ولی در Figma کامپوننت Common (سراسری) است | SettingsRow | F-006 | Low | High |
| F-024 | P2 | ID | ویجت‌های عمومی پرمصرف بدون ElementIdentity در فایل | PlayerAvatar, ConfirmationToast, AccountAvatar, RatingBadge, SettingsChoiceMark, GameSurface, GamesItem*, Mission* | F-006 | Low | Medium |
| F-025 | P2 | TOKEN | actionOnAccent در Light با Palette/On Primary فرق دارد | SkinRoleValues.actionOnAccent | F-002 | Low | High |
| F-026 | P1 | TOKEN | نام‌های Supporting Colors در Figma تغییر کرده و کد هنوز با نام قدیم (String) resolve می‌کند | ThemedRole | F-002 | High | High |
| F-027 | P1 | TOKEN | Collection «Base Color» از 2 به 27 متغیر رسیده؛ کد بخشی را دارد و نقش‌های بدون معادل Figma هم دارد | SkinRoleValues | F-002 | Medium | High |
| F-028 | P1 | TOKEN | Typography: Token مرکزی وجود ندارد؛ Persian در Figma Kalameh است و در کد Vazirmatn | Text styles | F-002 | High | High |
| F-029 | P2 | TOKEN | Effect، Spacing و Radius در Figma متغیر/Style ندارند | Shadow/Spacing/Radius | - | Low | High |
| F-030 | P1 | USAGE | ۳۰٪ فراخوانی‌های AppButton رنگ را Override می‌کنند | AppButton | F-008, F-010 | High | High |
| F-031 | P2 | USAGE | Durationهای خام در Featureها | Motion | F-007 | Low | High |
| F-032 | P2 | USAGE | TextField خام در ویجت‌های Feature | AppTextField | F-011 | Low | High |
| F-033 | P2 | USAGE | سطح لمسی با TextButton.styleFrom در حدود 40 جای Feature بازسازی شده | Tap surface | - | Medium | Medium |
| F-034 | P3 | USAGE | جهت گرادیان فیزیکی بدون برچسب PHYSICAL | - | - | Low | High |
| F-035 | P3 | ID | elementId تکراری در Literalها | - | - | Low | Medium |
| F-036 | P2 | ID | designRef/componentId به فایل کپی اشاره دارد و رجیستری componentId↔Figma Set وجود ندارد | ElementIdentity | F-001 | Low | High |
| F-038 | P2 | ARCHITECTURE | ویجت‌های lib/shared/widgets با فقط یک مصرف‌کننده Feature | AuthIntro, CompleteTapEnvelope, HtmlCoinMark, HtmlDownArrow, RewardPill, SettingsRequestFeedback, AppParallaxCanvas, PlayerPageFrame | F-006 | Low | High |
| F-039 | P2 | DOCS | مستندات و قوانین Agent با وضعیت فعلی همگام نیستند | - | F-001, F-002 | Low | High |
| F-040 | P3 | DOCS | ماتریس مرجع لایه‌ها کامپوننت‌هایی را «تصویب‌شده» می‌داند که وجود ندارند | AppSelectionTile, AppBanner, AppTimeline, AppEmptyState, AppPodium, AppCountdownCard, AppSkeletonCard, AppNpsScale, shared/mission_card, ... | F-006 | Low | High |
| F-041 | P2 | FIGMA | محورهای Button System ناقص و ناهمسان‌اند | Button System | - | Low | High |
| F-042 | P3 | FIGMA | Badge: نام محور «Button» و Stroke ناهمسان | Badge System | - | Low | High |
| F-043 | P2 | FIGMA | باقی‌مانده محور Theme در کامپوننت‌ها با وجود Variable Mode | Games Expand Card, Comment, Event and Offer Card | F-002 | Low | High |
| F-044 | P2 | FIGMA | خانواده‌های تکراری Wallet/Transaction در Figma | Wallet Card, Wallet Row, Transaction Card, Wallet Transaction | - | Low | High |
| F-045 | P3 | FIGMA | چند خانواده مستقل برای نشانگر صفحه/گام | Pager Dots, Step Wizard, Tour Step Dot, Quest Segment | - | Low | Medium |
| F-046 | P2 | FIGMA | استفاده مستقیم از Primitive palette در کامپوننت‌های Figma | Chip, App Bar Container, Bottom CTA | - | Low | High |
| F-047 | P3 | FIGMA | نام‌گذاری ناهمسان در Figma | List Item, Radio, Notification, ID Card, Chip Swatch | - | Low | High |
| F-048 | P1 | PROCESS | هیچ اعتبارسنجی رندر خودکار در برابر Figma فعلی وجود ندارد | (سراسری) | F-001 | Low | High |
| F-049 | P2 | TOKEN | برابری Light/Dark برای ویجت‌های Settings شکسته است | Settings instance widgets | F-002 | Medium | High |
| F-050 | P3 | TOKEN | Override O-001 را می‌توان با Status/Warning جایگزین کرد | PasswordStrength | F-027 | Low | High |
| F-051 | P3 | TOKEN | رنگ خام در لوگوی Startup | AnimatedLogo | - | Low | High |

## جزئیات

### F-001 · P0 · منبع Figma در کد و مستندات به فایل ممیزی‌شده وصل نیست

| فیلد | مقدار |
|---|---|
| Finding ID | F-001 |
| Component | (سراسری) |
| Family | همه |
| Level | همه |
| Category | FIGMA_INCONSISTENCY, UNVERIFIED |
| Severity | P0 |
| Figma Node | - |
| Flutter File | lib/**, packages/design_system/lib/**, docs/** |
| Flutter Class | - |
| Doc Ref | docs/agents/figma-map.md |
| Expected | تمام designRefها، Snapshotها و Contractها به فایل مرجع فعلی 7P9rKyX2Qketzjwwah4peT اشاره کنند یا نسبت آن‌ها با این فایل ثبت شده باشد. |
| Actual | ارجاع‌ها به سه فایل دیگر: 7PGTHT5CQzbTsWZQnPIQce (کپی؛ 423 فایل)، fIJ70UuEUkL93YMFsNeket (176 فایل)، 6j6P4U7CuCpb2veyJfXKoW (41 فایل). صفر ارجاع به فایل فعلی. figma-map.md خودش می‌گوید فایل کپی است (R-005). |
| Exact Difference | 0 از 3 کلید فایل استفاده‌شده با فایل مرجع فعلی یکی است. 53 از 95 Node ID نمونه‌برداری‌شده از کد در فایل فعلی وجود ندارد. |
| Affected Variants | همه |
| Affected States | همه |
| Affected Pages | همه |
| Root Cause | Figma مرجع در طول پروژه چند بار عوض شده (کپی، فایل v2، فایل Shop) و هیچ تصمیم ثبت‌شده‌ای فایل فعلی را مرجع نکرده است. |
| Evidence | grep کلیدهای فایل؛ use_figma getNodeByIdAsync روی 95 ID (evidence/figma-node-id-check.json) |
| Verification Method | Static + Figma read-only |
| Recommended Fix | یک تصمیم (D-###) برای فایل مرجع واحد؛ سپس Snapshot جدید و نگاشت Node ID قدیم→جدید پیش از هر اصلاح بصری. |
| Dependencies | - |
| Regression Risk | High |
| Confidence | High |

### F-002 · P0 · مدل Theme در Figma عوض شده اما Pipeline و قوانین Token هنوز مدل قدیم را فرض می‌کنند

| فیلد | مقدار |
|---|---|
| Finding ID | F-002 |
| Component | Theme / ColorTokens |
| Family | Tokens |
| Level | Global L1 |
| Category | TOKEN_MISMATCH, FIGMA_INCONSISTENCY |
| Severity | P0 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/tokens/generated/button_tokens.g.dart; tool/tokens/*; docs/agents/rules/tokens-theme.md |
| Flutter Class | ColorTokens, SkinRoleValues |
| Doc Ref | docs/agents/rules/tokens-theme.md; docs/agents/figma-map.md |
| Expected | Generator و قوانین با ساختار فعلی Figma سازگار باشند: Collection «Theme» با دو Mode (Dark\|Light) و Alias به Color Palette. |
| Actual | قوانین می‌گویند «دو Collection جدا، تک‌Mode، بدون Alias». در فایل فعلی Collection «Theme» دو Mode دارد و همه 14 متغیر Alias هستند. Variable IDهای Light (مثل VariableID:16429:195، 16429:198) دیگر وجود ندارند؛ 14 Component Set «Light Mode» (مثل 18436:1642، 18422:11443، 18563:6565) حذف شده‌اند ولی در کد ارجاع دارند. |
| Exact Difference | Collectionها: 5→4؛ Mode: 1→2؛ Alias: 0→14؛ Light set IDs ارجاع‌شده در کد: 14 مورد، همه ناموجود. |
| Affected Variants | Light |
| Affected States | همه |
| Affected Pages | همه |
| Root Cause | بازطراحی ساختار متغیرها در Figma پس از Snapshot 2026-10-19. |
| Evidence | use_figma getLocalVariableCollectionsAsync؛ getVariableByIdAsync روی IDهای قدیم |
| Verification Method | Figma read-only |
| Recommended Fix | به‌روزرسانی قانون tokens-theme و Generatorها برای خواندن Mode؛ Snapshot جدید؛ نگاشت ID قدیم→جدید. پیش از آن هیچ Token دستی اصلاح نشود. |
| Dependencies | F-001 |
| Regression Risk | High |
| Confidence | High |

### F-003 · P0 · Pipeline توکن چندمنبعی است و توکن‌های اختصاصی Feature داخل پکیج Design System تولید می‌شوند

| فیلد | مقدار |
|---|---|
| Finding ID | F-003 |
| Component | tokens/generated/* |
| Family | Tokens |
| Level | Global L1 |
| Category | TOKEN_MISMATCH, INCORRECT_LOCATION, DUPLICATE_IMPLEMENTATION |
| Severity | P0 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/tokens/generated/ (28 فایل) |
| Flutter Class | HomeTokens, ShopRoles, MissionMotion, GamesComponentMetrics, SettingsAccountInstanceColors, PlayerProfile*, ... |
| Doc Ref | docs/reports/setting/settings-implementation-prd-v2.md §4 (Level 1 = product-agnostic) |
| Expected | لایه 1 مستقل از محصول؛ یک منبع Token مرکزی (Figma Variables + Engineering JSON ثبت‌شده) و توکن‌های Feature بیرون از DS یا به‌صورت نقش معنایی. |
| Actual | 28 فایل تولیدی از دست‌کم 6 نوع منبع: Snapshot کپی Figma، HTML prototype («NOT Figma»)، JSONهای design/engineering، و سه فایل Figma مختلف. فایل‌هایی مثل home_tokens، shop_components_tokens، mission_components، player_profile، settings_* داخل DS هستند. 314 ثابت Color(0x…) خام در فایل‌های تولیدی؛ #00A6F4 به‌تنهایی 23 بار تکرار شده است. |
| Exact Difference | 314 رنگ خام تولیدی؛ 15 فایل توکن با نام Feature داخل DS. |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | Home, Shop, Mission, Settings, Games, Auth |
| Root Cause | هر فاز Feature Generator اختصاصی خود را ساخته است. |
| Evidence | evidence/flutter-static-scan.json؛ شمارش grep روی tokens/generated |
| Verification Method | Static |
| Recommended Fix | تفکیک لایه Token: Primitive→Semantic→Component؛ انتقال توکن‌های Feature به خارج از DS یا تبدیل به نقش معنایی؛ حذف تکرار رنگ‌ها پس از F-002. |
| Dependencies | F-001, F-002 |
| Regression Risk | High |
| Confidence | High |

### F-004 · P1 · Contractهای v2 (Home، Mission، Settings، Shop) به Nodeهای فایل‌های دیگر وصل‌اند؛ تطابق با صفحات Components فایل فعلی تأیید نمی‌شود

| فیلد | مقدار |
|---|---|
| Finding ID | F-004 |
| Component | Home/Mission/Settings/Shop widgets |
| Family | Feature components |
| Level | Local |
| Category | UNVERIFIED |
| Severity | P1 |
| Figma Node | [19852:3, 19852:4, 19852:7, 18914:11991]() |
| Flutter File | lib/features/{home,missions,player_profile,shop}/** |
| Flutter Class | HomeStoryTile, QuestCard, AccountMenuItem, ShopPackCard, ... |
| Doc Ref | contracts/home.md, quest_card.md, settings_*.md, shop_fidelity.md |
| Expected | هر کامپوننت Feature با Main Component متناظر در صفحات «🚀 Components» فایل فعلی قابل ردیابی باشد. |
| Actual | Contractها به Nodeهای 23168:* و 23115:* (فایل fIJ70…) و 19177:* (فایل 6j6P4…) ارجاع می‌دهند. این Nodeها در فایل فعلی نیستند. صفحات Components فایل فعلی (مثلاً Mission Card 19893:55162، Shop Card 20122:322) Main Componentهای جدیدی دارند که هیچ ارجاعی در کد ندارند. |
| Exact Difference | 0 Node ID از 13 صفحه Components فایل فعلی (به جز Games/Campaign/App Bar/Navigator قدیمی) در کد ارجاع دارد. |
| Affected Variants | همه |
| Affected States | همه |
| Affected Pages | Home, Mission, Settings, Shop |
| Root Cause | F-001 |
| Evidence | mapping.js (evidence=CONTRACT) |
| Verification Method | Static + Figma read-only |
| Recommended Fix | پس از F-001، مقایسه ساختاری Instanceهای فایل v2 با Main Componentهای فایل فعلی و ثبت نگاشت. |
| Dependencies | F-001 |
| Regression Risk | Medium |
| Confidence | High |

### F-005 · P2 · Node مرجع OTP Field در کد قدیمی است

| فیلد | مقدار |
|---|---|
| Finding ID | F-005 |
| Component | AppOtpField |
| Family | Text Field System |
| Level | Global L1 |
| Category | FIGMA_INCONSISTENCY, UNVERIFIED |
| Severity | P2 |
| Figma Node | [18832:8031](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18832-8031) |
| Flutter File | packages/design_system/lib/src/components/fields/app_otp_field.dart |
| Flutter Class | AppOtpField |
| Doc Ref | contracts/text_field_system.md |
| Expected | designRef به Set زنده «OTP Field» 18832:8031. |
| Actual | کد به 16481:3382 «OTP Field - Dark Mode» اشاره می‌کند که در فایل فعلی به هیچ Page متصل نیست (Orphan). |
| Exact Difference | Node ID متفاوت |
| Affected Variants | State × Language |
| Affected States | Default\|Focused\|Written\|Success\|Error |
| Affected Pages | Auth OTP, Shop DCB, Settings password |
| Root Cause | بازسازی Set در Figma |
| Evidence | getNodeByIdAsync(16481:3382) → parent page = null |
| Verification Method | Figma read-only |
| Recommended Fix | به‌روزرسانی designRef پس از تصمیم F-001. |
| Dependencies | F-001 |
| Regression Risk | Low |
| Confidence | High |

### F-006 · P0 · تعریف سه سطح (Global L1 / Global L2 / Local) در مستندات متناقض است و تصمیم ثبت‌شده ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-006 |
| Component | (سراسری) |
| Family | Architecture |
| Level | همه |
| Category | INCORRECT_LEVEL, MISSING_IN_DOCUMENTATION |
| Severity | P0 |
| Figma Node | - |
| Flutter File | packages/design_system, lib/shared/widgets, lib/features/*/presentation/**/widgets |
| Flutter Class | - |
| Doc Ref | reports/home/home-implementation-prd-v2.md §2; reports/setting/settings-implementation-prd-v2.md §4; reference/components/global_component_layer_matrix.md; rules/features-screens.md (D-067) |
| Expected | یک تعریف واحد و ثبت‌شده در decisions.md برای سطوح، معیار ورود، مسیر و قوانین وابستگی. |
| Actual | Home PRD: L2 فقط برای ویجت با ≥2 مصرف‌کننده Feature؛ L3 = تک‌مالک. Settings PRD: L2 = «product composition» که شامل ویجت‌های تک‌مالک در player_profile هم می‌شود. 10 Contract تنظیمات ویجت تک‌مالک را «Level2» می‌نامند. ماتریس مرجع لایه‌ها را «تصویب‌شده» می‌خواند اما طبق AGENTS.md گزارش مرجع تصمیم نیست. در decisions.md هیچ D-### برای «Level» وجود ندارد. |
| Exact Difference | 3 تعریف ناسازگار؛ 0 تصمیم ثبت‌شده. |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | تعریف سطوح در PRDهای فازی شکل گرفته، نه در register. |
| Evidence | grep "Level" در docs |
| Verification Method | Static |
| Recommended Fix | تصمیم مالک برای تعریف واحد؛ نگاشت پیشنهادی در 01-design-system-architecture.md §3 آمده است. |
| Dependencies | - |
| Regression Risk | Medium |
| Confidence | High |

### F-007 · P1 · tool/check_architecture.dart چند قانون مهم را پوشش نمی‌دهد

| فیلد | مقدار |
|---|---|
| Finding ID | F-007 |
| Component | check_architecture |
| Family | Tooling |
| Level | - |
| Category | COMPONENT_NOT_REUSED |
| Severity | P1 |
| Figma Node | - |
| Flutter File | tool/check_architecture.dart:277-283 |
| Flutter Class | - |
| Doc Ref | AGENTS.md rules 2, 4, 6 |
| Expected | Checker تمام قوانین غیرقابل‌مذاکره قابل‌اسکن را اجرا کند. |
| Actual | اجرای Checker در این ممیزی: «Architecture checks passed». اما: (1) کل فولدرهای /widgets/ از فهرست Widgetهای ممنوع معاف‌اند، در حالی که قانون فقط TextButton را مجاز می‌داند (TextField در دو فایل Feature)؛ (2) lib/shared/widgets برای Widgetهای ممنوع بررسی نمی‌شود؛ (3) پارامترهای Color ارسالی به کامپوننت DS بررسی نمی‌شود (F-030)؛ (4) Duration خام در Featureها (36 مورد) بررسی نمی‌شود. |
| Exact Difference | 4 شکاف |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | Regex ساده و استثنای فولدری گسترده |
| Evidence | خروجی اجرای dart run tool/check_architecture.dart؛ خواندن خطوط 270-300 |
| Verification Method | Execution + Static |
| Recommended Fix | افزودن قوانین به Checker پس از تصمیم‌های مرتبط؛ ابتدا در حالت گزارش (ratchet) تا Regression ایجاد نشود. |
| Dependencies | F-030, F-031, F-032 |
| Regression Risk | Low |
| Confidence | High |

### F-008 · P1 · Variant «Gradient» دکمه در AppButton وجود ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-008 |
| Component | AppButton |
| Family | Button System |
| Level | Global L1 |
| Category | MISSING_VARIANT, DUPLICATE_IMPLEMENTATION |
| Severity | P1 |
| Figma Node | [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) |
| Flutter File | packages/design_system/lib/src/tokens/specs/button_spec.dart:12 |
| Flutter Class | AppButtonType |
| Doc Ref | contracts/app_button.md |
| Expected | Button=Gradient در Small/Medium Fill، Small/Medium Button و Medium Icon Button (GRADIENT_LINEAR، متن Alpha/White). |
| Actual | AppButtonType = {filled, tonal, outlined, text, disabled}. Gradient در Feature با ShopGradientButton (5 استفاده، بدون ElementIdentity در فایل) و Color override پیاده شده است. |
| Exact Difference | 1 Variant مفقود در 5 Set (9 Variant EN/FA) |
| Affected Variants | Gradient |
| Affected States | Default |
| Affected Pages | Shop |
| Root Cause | Variant پس از Snapshot اکتبر به Figma اضافه شده است. |
| Evidence | use_figma extraction؛ button_spec.dart |
| Verification Method | Static + Figma read-only |
| Recommended Fix | افزودن AppButtonType.gradient با Token گرادیان از Figma و جایگزینی ShopGradientButton. |
| Dependencies | F-002 |
| Regression Risk | Medium |
| Confidence | High |

### F-009 · P2 · محور Language=EN|FA در تقریباً همه Setهای جدید Figma؛ معادل یا تصمیم در Flutter ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-009 |
| Component | همه کامپوننت‌ها |
| Family | همه |
| Level | همه |
| Category | UNVERIFIED, MISSING_VARIANT |
| Severity | P2 |
| Figma Node | [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | AGENTS.md (RTL) |
| Expected | یا Variant FA از نظر بصری فقط RTL است (و Flutter با Directionality پوشش می‌دهد) یا تفاوت فونت/اندازه دارد که باید پیاده شود. |
| Actual | Variantهای FA بررسی بصری نشدند. Figma برای FA از استایل‌های Persian/* با فونت KalamehFaNum استفاده می‌کند (F-028). |
| Exact Difference | نامشخص |
| Affected Variants | Language=FA |
| Affected States | همه |
| Affected Pages | همه |
| Root Cause | افزودن نسخه FA در Figma پس از آغاز پیاده‌سازی |
| Evidence | axes در figma-component-inventory |
| Verification Method | Not verified |
| Recommended Fix | مقایسه ساختاری EN/FA برای هر Set (فاصله، Alignment، Text Style) پیش از فاز Persian. |
| Dependencies | F-028 |
| Regression Risk | Medium |
| Confidence | Medium |

### F-010 · P1 · AppButton پارامترهای Color (backgroundColor/foregroundColor/borderColor) دارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-010 |
| Component | AppButton |
| Family | Button System |
| Level | Global L1 |
| Category | TOKEN_MISMATCH |
| Severity | P1 |
| Figma Node | [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) |
| Flutter File | packages/design_system/lib/src/components/buttons/app_button.dart:41-43,76-78 |
| Flutter Class | AppButton |
| Doc Ref | AGENTS.md rule 4; rules/ui-components.md |
| Expected | هیچ پارامتر Color برای انتخاب بصری؛ تفاوت‌ها با Enum متناظر Variant. |
| Actual | سه پارامتر Color? عمومی وجود دارد و در 63 فراخوانی استفاده می‌شود (F-030). |
| Exact Difference | 3 پارامتر خلاف قانون |
| Affected Variants | همه |
| Affected States | همه |
| Affected Pages | 43 فایل |
| Root Cause | کمبود Variant (Gradient، Accent، Rose/Destructive) و Toneهای Feature |
| Evidence | app_button.dart |
| Verification Method | Static |
| Recommended Fix | افزودن Variantهای مفقود؛ سپس deprecate پارامترهای Color. |
| Dependencies | F-008, F-030 |
| Regression Risk | High |
| Confidence | High |

### F-011 · P1 · Set «Base Label Text Field» (Warning، Leading Icon، Multiline) پیاده نشده است

| فیلد | مقدار |
|---|---|
| Finding ID | F-011 |
| Component | AppTextField |
| Family | Text Field System |
| Level | Global L1 |
| Category | MISSING_IN_FLUTTER, MISSING_STATE |
| Severity | P1 |
| Figma Node | [18994:23694](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23694) |
| Flutter File | packages/design_system/lib/src/components/fields/field_models.dart:5 |
| Flutter Class | FieldVisualState |
| Doc Ref | contracts/text_field_system.md |
| Expected | State=Default\|Focused\|Written\|Success\|Warning\|Error؛ Leading Icon، Icon Swap، Multiline، Validation Indicator. |
| Actual | FieldVisualState شامل warning نیست؛ پارامتر leadingIcon/multiline برای این Set ثبت نشده است. |
| Exact Difference | 1 State و 3 Property مفقود |
| Affected Variants | 12 |
| Affected States | Warning |
| Affected Pages | Settings forms, KYC forms (احتمالی) |
| Root Cause | Set جدید پس از Contract |
| Evidence | use_figma؛ field_models.dart |
| Verification Method | Static + Figma read-only |
| Recommended Fix | Contract جدید با p2e-component-contract. |
| Dependencies | F-002 |
| Regression Risk | Medium |
| Confidence | High |

### F-012 · P1 · خانواده‌های Figma بدون پیاده‌سازی Flutter

| فیلد | مقدار |
|---|---|
| Finding ID | F-012 |
| Component | (متعدد) |
| Family | Toast & Notification, Tab, Selection, Icon Button, Common, Social, Support, Wallet |
| Level | متعدد |
| Category | MISSING_IN_FLUTTER |
| Severity | P1 |
| Figma Node | [19845:289](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-289) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | - |
| Expected | هر Main Component در محدوده، پیاده‌سازی یا تصمیم «خارج از محدوده» داشته باشد. |
| Actual | جزئیات در 05-missing-components-and-variants.md؛ شامل Notification، Chat Composer، Segmented Control، Radio Box، Icon Button System، List Item، Map Callout، کل Social (7 از 8)، کل Support (15)، تقریباً کل Wallet. |
| Exact Difference | شمارش دقیق در data/component-mapping.csv (status=MISSING_IN_FLUTTER) |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | Social, Support, Wallet, Common |
| Root Cause | این Featureها هنوز در Build order نیستند (AGENTS.md)؛ عدم پیاده‌سازی لزوماً خطا نیست. |
| Evidence | mapping.js |
| Verification Method | Static + Figma read-only |
| Recommended Fix | برای هر خانواده: تصمیم «در محدوده/خارج» و ترتیب ساخت. |
| Dependencies | F-006 |
| Regression Risk | Low |
| Confidence | Medium |

### F-013 · P1 · Toast سه پیاده‌سازی مستقل دارد و هیچ‌کدام با Toast System فعلی منطبق نیست

| فیلد | مقدار |
|---|---|
| Finding ID | F-013 |
| Component | Toast |
| Family | Toast & Notification System |
| Level | Global L1 (Figma DS page) |
| Category | DUPLICATE_IMPLEMENTATION, INCORRECT_LEVEL, VISUAL_MISMATCH |
| Severity | P1 |
| Figma Node | [19845:288](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) |
| Flutter File | lib/shared/widgets/confirmation_toast.dart; lib/features/auth/src/presentation/entry/widgets/auth_entry_widgets.dart:463; lib/features/player_profile/src/presentation/widgets/settings_password_toast.dart |
| Flutter Class | ConfirmationToast, AppToast, SettingsPasswordToast |
| Doc Ref | - |
| Expected | Toast 370x44، r14، padding 12/12/12/14، gap10، fill Surface Container/High، Drop Shadow 32، متن English/Baseline/Label-Medium به رنگ On Surface/Emphasis؛ محورها Status×Action. |
| Actual | ConfirmationToast: پس‌زمینه On Surface/Emphasis و متن Surface/Base (معکوس)، شعاع و فاصله از MissionMotion. AppToast در Feature auth با پیشوند App*. SettingsPasswordToast در player_profile با سایه اختصاصی. هیچ‌کدام Status/Action ندارند. |
| Exact Difference | Fill: Surface Container/High → On Surface/Emphasis (معکوس)؛ 3 پیاده‌سازی؛ 0 پوشش Status (4) و Action (2) |
| Affected Variants | Status×Action×Language=16 |
| Affected States | Success\|Info\|Warning\|Error |
| Affected Pages | Games, Missions, Settings, Auth |
| Root Cause | Toast System پس از پیاده‌سازی‌ها به Figma اضافه شده |
| Evidence | use_figma extraction؛ grep |
| Verification Method | Static + Figma read-only |
| Recommended Fix | AppToast واحد در DS از روی Set 19845:288؛ مهاجرت سه مصرف‌کننده. |
| Dependencies | F-002, F-003 |
| Regression Risk | Medium |
| Confidence | High |

### F-014 · P1 · AppSegmentedTabs با Tabs System فعلی Figma تطابق ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-014 |
| Component | AppSegmentedTabs |
| Family | Tab System |
| Level | Global L1 |
| Category | VISUAL_MISMATCH, TOKEN_MISMATCH |
| Severity | P1 |
| Figma Node | [19875:200](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) |
| Flutter File | packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart |
| Flutter Class | AppSegmentedTabs |
| Doc Ref | contracts/app_segmented_tabs.md |
| Expected | Tabs Row: r14، padding 4، gap 2، fill Surface Container/Base، بدون Border؛ Tab Item: ارتفاع 36، r10، Selected fill Surface Container/Highest. |
| Actual | Container: r100 (pill)، Border 1px Outline/Variant، fill Surface Container/Lowest (Dark)؛ Active pill: r100، fill Surface Container/High؛ TextStyle خام (14/w600 و w500، letterSpacing -0.4) به جای Text Style؛ پارامترهای height (double) و padding (EdgeInsetsDirectional) خلاف قانون 4؛ Contract به Node «1:1644» در Wireframe بدون fileKey ارجاع می‌دهد. |
| Exact Difference | Container radius: 14→100 (+86)؛ Item radius: 10→100؛ Container fill Base→Lowest؛ Active fill Highest→High؛ Border 0→1 |
| Affected Variants | Items=2..5 |
| Affected States | Selected\|Default |
| Affected Pages | Settings (1 استفاده) |
| Root Cause | ساخت از Wireframe قبل از Tab System |
| Evidence | app_segmented_tabs.dart:22-110,146,224-225؛ use_figma |
| Verification Method | Static + Figma read-only |
| Recommended Fix | بازسازی بر اساس 19875:200/19875:44 پس از تصمیم F-001. |
| Dependencies | F-001, F-002 |
| Regression Risk | Low (فقط 1 مصرف) |
| Confidence | High |

### F-015 · P1 · پیاده‌سازی‌های موازی برای یک الگوی Figma

| فیلد | مقدار |
|---|---|
| Finding ID | F-015 |
| Component | (متعدد) |
| Family | متعدد |
| Level | متعدد |
| Category | DUPLICATE_IMPLEMENTATION, COMPONENT_NOT_REUSED |
| Severity | P1 |
| Figma Node | [19875:200](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) |
| Flutter File | به 09-component-reuse-and-duplication-audit.md |
| Flutter Class | - |
| Doc Ref | - |
| Expected | یک پیاده‌سازی برای هر Main Component Figma (با Variant). |
| Actual | Tabs ×4، Progress ×4، Price Tag ×5، Page Header ×3، Toggle row ×3، Divider ×3، Game row ×3، App/Back bar ×5، Stat tile ×2، Reel tile ×2، Sponsored card ×2، Signed-in account ×3. |
| Exact Difference | ≈40 Widget تکراری در 12 الگو |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | نبود Main Component پیش از ساخت Featureها + نبود تعریف سطح (F-006) |
| Evidence | mapping.js؛ scan.json |
| Verification Method | Static (شباهت نقش؛ تأیید بصری نشده) |
| Recommended Fix | استخراج/ادغام به ترتیب Roadmap فاز 3. |
| Dependencies | F-006, F-013, F-014, F-018, F-019 |
| Regression Risk | High |
| Confidence | Medium |

### F-016 · P2 · کامپوننت‌های عمومی بلااستفاده و بازپیاده‌سازی همان نقش

| فیلد | مقدار |
|---|---|
| Finding ID | F-016 |
| Component | AppKeyValueRow, AppRadio, AppRadioGroup, AppStickyActionBar, AppNavigationItem |
| Family | DS |
| Level | Global L1 |
| Category | UNUSED_COMPONENT, COMPONENT_NOT_REUSED |
| Severity | P2 |
| Figma Node | [20207:2683](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20207-2683) |
| Flutter File | packages/design_system/lib/src/components/{collections,fields,navigation}/ |
| Flutter Class | AppKeyValueRow, AppRadio, AppRadioGroup, AppStickyActionBar |
| Doc Ref | contracts/app_key_value_row.md, app_sticky_action_bar.md |
| Expected | کامپوننت عمومی یا مصرف شود یا دلیل نگه‌داری ثبت شود. |
| Actual | 0 استفاده در محصول (فقط Viewer/تست). هم‌زمان SettingsChoiceMark و ShopSelectionMark نقش Radio را دارند؛ IdentityActionFooter نقش Bottom CTA را دارد. 13 ویجت عمومی Feature هم 0 استفاده دارند (FeaturedGameHero، MissionStoryCard، PlayerHubScreen، ShopPlusHero/Plan/Benefit، ShopPriceLine، ...). |
| Exact Difference | 5 DS + 15 Feature/shared بدون استفاده |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | ساخت بر اساس ماتریس مرجع قبل از نیاز واقعی |
| Evidence | scan.json (uses=0) |
| Verification Method | Static (regex؛ ممکن است استفاده از طریق tear-off را نبیند) |
| Recommended Fix | یا جایگزینی نسخه‌های تکراری با DS یا حذف پس از تأیید مالک. |
| Dependencies | F-015 |
| Regression Risk | Low |
| Confidence | Medium |

### F-017 · P1 · کامپوننت‌های DS به توکن‌ها و Presentationهای با نام Feature وابسته‌اند

| فیلد | مقدار |
|---|---|
| Finding ID | F-017 |
| Component | AppSwitch, AppProgressBar, AppSectionHeader, AppFilterChip, ConfirmationToast |
| Family | DS |
| Level | Global L1 |
| Category | INCORRECT_LOCATION, INCORRECT_LEVEL |
| Severity | P1 |
| Figma Node | [19875:27](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-27) |
| Flutter File | components/fields/app_switch.dart:81-136; components/progress/app_progress_bar.dart:151-160; collections/app_section_header.dart:9; chips/app_filter_chip.dart:16 |
| Flutter Class | - |
| Doc Ref | settings PRD §4 |
| Expected | L1 مستقل از Feature؛ Variant ها به محورهای Figma نگاشت شوند نه به نام صفحه. |
| Actual | AppSwitch اندازه‌ها را از GamesComponentMetrics می‌گیرد؛ AppProgressPresentation.reel؛ AppSectionHeaderPresentation.shop؛ AppFilterChipPresentation.gamesChart/gamesRecent؛ ConfirmationToast (shared) از MissionMotion استفاده می‌کند. |
| Exact Difference | 5 کامپوننت |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | F-003 |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | تبدیل Presentationهای Feature به Variant معنایی یا انتقال ترکیب به Feature. |
| Dependencies | F-003 |
| Regression Risk | Medium |
| Confidence | High |

### F-018 · P2 · AppProgressBar با Progress Bar System تفاوت هندسی و رنگی دارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-018 |
| Component | AppProgressBar |
| Family | Progress Bar System |
| Level | Global L1 |
| Category | VISUAL_MISMATCH, MISSING_VARIANT |
| Severity | P2 |
| Figma Node | [19882:62](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62) |
| Flutter File | packages/design_system/lib/src/components/progress/app_progress_bar.dart:97,151-172 |
| Flutter Class | AppProgressBar |
| Doc Ref | contracts/app_progress_bar.md |
| Expected | ارتفاع 6، شعاع 6، Track = Surface Container/Highest، Fill = GRADIENT_LINEAR. |
| Actual | پیش‌فرض height=md=8 (sm=6، lg=12)؛ Fill یکی از Toneهای ساده (primary/emerald/amber/teal/purple)؛ Track Light = Surface Container/High. |
| Exact Difference | Height پیش‌فرض: 6→8 (+2)؛ Fill: Gradient→Solid؛ دو اندازه اضافه (8 و 12) که در Figma نیست. |
| Affected Variants | Value 0..100 |
| Affected States | - |
| Affected Pages | Missions, Games, Profile, Shop (7 استفاده) |
| Root Cause | Contract قبل از Progress Bar System |
| Evidence | use_figma؛ app_progress_bar.dart |
| Verification Method | Static + Figma read-only |
| Recommended Fix | تصمیم مالک درباره اندازه‌های غیر Figma؛ افزودن Gradient. |
| Dependencies | F-002 |
| Regression Risk | Medium |
| Confidence | High |

### F-019 · P1 · Price Tag System (72 Variant) معادل واحد ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-019 |
| Component | Price Tag / Points |
| Family | Price Tag System |
| Level | Global L1 |
| Category | MISSING_IN_FLUTTER, DUPLICATE_IMPLEMENTATION, INCORRECT_LEVEL |
| Severity | P1 |
| Figma Node | [20078:366](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-366) |
| Flutter File | lib/shared/widgets/reward_badge.dart; reward_pill.dart; leaderboard_board.dart:31; lib/features/shop/.../shop_price_line (unused) |
| Flutter Class | RewardBadge, RewardPill, LeaderboardPointsTag, ShopPriceLine, MissionRewardRow |
| Doc Ref | contracts/reward_badge.md |
| Expected | یک کامپوننت با محورهای Type(Token\|Points\|Coins\|Rial) × Size(S\|M\|L) × Style(Pill\|Plain\|Glass). |
| Actual | حداقل 5 پیاده‌سازی موازی در shared و Featureها. Contract reward_badge خودش اختلاف پلیت 18px در برابر 16px Instance را ثبت کرده است. |
| Exact Difference | 5 پیاده‌سازی؛ 0 پوشش Style=Glass/Plain به‌صورت Variant |
| Affected Variants | 72 |
| Affected States | - |
| Affected Pages | Home, Games, Missions, Shop, Leaderboard |
| Root Cause | Price Tag System جدید است |
| Evidence | mapping.js؛ contracts/settings_achievements_instances.md |
| Verification Method | Static |
| Recommended Fix | AppPriceTag در DS (چون مستقل از Domain است مگر تصمیم دیگری گرفته شود). |
| Dependencies | F-002, F-006 |
| Regression Risk | High (پرمصرف) |
| Confidence | Medium |

### F-020 · P2 · Binding رنگ Tonal بین اندازه‌های دکمه در Figma ناهمسان است

| فیلد | مقدار |
|---|---|
| Finding ID | F-020 |
| Component | Button System |
| Family | Button System |
| Level | Global L1 |
| Category | FIGMA_INCONSISTENCY |
| Severity | P2 |
| Figma Node | [18437:2005](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) |
| Flutter File | packages/design_system/lib/src/tokens/generated/button_tokens.g.dart |
| Flutter Class | - |
| Doc Ref | contracts/app_button.md |
| Expected | یک نقش ثابت برای Tonal در همه اندازه‌ها، یا تفاوت مستند. |
| Actual | Small/Medium Tonal = Surface Container/High؛ Large Tonal = Surface Container/Base. Small Icon Tonal = Base؛ Medium Icon = High؛ Large Icon = Base. |
| Exact Difference | High (#262626 Dark) در برابر Base (#171717 Dark) |
| Affected Variants | Tonal |
| Affected States | Default |
| Affected Pages | - |
| Root Cause | ویرایش دستی Variantها |
| Evidence | use_figma extraction |
| Verification Method | Figma read-only |
| Recommended Fix | سؤال از طراح (Designer Request). |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-021 · P2 · محورهای App Bar و Navigator با Figma فعلی هم‌خوان نیستند

| فیلد | مقدار |
|---|---|
| Finding ID | F-021 |
| Component | AppBarContent, AppNavigationBar |
| Family | App Bar / Navigator Bar |
| Level | Global L1 |
| Category | MISSING_VARIANT, MISSING_STATE |
| Severity | P2 |
| Figma Node | [18422:12447](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-12447) |
| Flutter File | packages/design_system/lib/src/tokens/app_bar_spec.dart:11; navigation_spec.dart:11 |
| Flutter Class | AppBarCategory, AppNavigationItemState |
| Doc Ref | contracts/app_bar.md, navigation_bar.md |
| Expected | Page = Home\|Mission\|Game\|Store\|Store Sub Page\|Back\|Games؛ Navigation Item State = Default\|Hover\|Active. |
| Actual | AppBarCategory = {home, downloadableGame, back, games, mission}؛ Store و Store Sub Page در Enum نیستند (Shop هدر خودش را می‌سازد). AppNavigationItemState = {inactive, active}؛ Hover به‌صورت Motion (D-136) و نه Variant. |
| Exact Difference | 2 Variant مفقود App Bar؛ 1 State به شکل دیگر |
| Affected Variants | Page |
| Affected States | Hover |
| Affected Pages | Shop |
| Root Cause | افزوده شدن Variant در Figma |
| Evidence | enumها؛ use_figma |
| Verification Method | Static + Figma read-only |
| Recommended Fix | افزودن Store/Store Sub Page یا ثبت تصمیم. |
| Dependencies | F-001 |
| Regression Risk | Medium |
| Confidence | High |

### F-022 · P2 · SettingsRow در Feature است ولی در Figma کامپوننت Common (سراسری) است

| فیلد | مقدار |
|---|---|
| Finding ID | F-022 |
| Component | SettingsRow |
| Family | Common |
| Level | Local (فعلی) → Global L2/L1 (پیشنهادی) |
| Category | INCORRECT_LEVEL |
| Severity | P2 |
| Figma Node | [20686:198749](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20686-198749) |
| Flutter File | lib/features/player_profile/src/presentation/widgets/ |
| Flutter Class | SettingsRow, SettingsGroup, SettingsGroupNote |
| Doc Ref | contracts/settings_menu_item_instance.md |
| Expected | هم‌ترازی سطح با Figma یا ثبت تصمیم. |
| Actual | 38 استفاده، همه در player_profile. Figma آن را در صفحه Common با Trailing=Chevron\|Value\|Toggle\|Radio\|Reward تعریف کرده است. |
| Exact Difference | سطح ناهمسان |
| Affected Variants | Trailing×7 |
| Affected States | - |
| Affected Pages | Settings |
| Root Cause | F-006 |
| Evidence | scan.json |
| Verification Method | Static |
| Recommended Fix | منتظر تصمیم F-006؛ تا وقتی مصرف‌کننده دوم نیست، Local قابل قبول است. |
| Dependencies | F-006 |
| Regression Risk | Low |
| Confidence | High |

### F-024 · P2 · ویجت‌های عمومی پرمصرف بدون ElementIdentity در فایل

| فیلد | مقدار |
|---|---|
| Finding ID | F-024 |
| Component | PlayerAvatar, ConfirmationToast, AccountAvatar, RatingBadge, SettingsChoiceMark, GameSurface, GamesItem*, Mission* |
| Family | متعدد |
| Level | L2 / Local |
| Category | MISSING_ID |
| Severity | P2 |
| Figma Node | - |
| Flutter File | lib/shared/widgets/player_avatar.dart و دیگران |
| Flutter Class | - |
| Doc Ref | reference/identity/P2E_UI_Identity_and_Inspection_Contract_v1.1.md §2 |
| Expected | نمونه‌های مهم و قابل انتخاب elementId داشته باشند (قرارداد v1.1). ویجت‌های صرفاً تزئینی معاف‌اند. |
| Actual | 95 ویجت عمومی Feature و 14 ویجت shared در فایلی بدون هیچ ElementIdentity/elementId هستند؛ از جمله PlayerAvatar (19 استفاده)، ConfirmationToast (14)، GameSurface (22)، GamesItemImage (14). |
| Exact Difference | 109 ویجت |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | قرارداد Identity فقط برای DS اجباری شده |
| Evidence | scan.json fileHasIdentity=false |
| Verification Method | Static (سطح فایل؛ ممکن است والد ID داشته باشد) |
| Recommended Fix | تعیین فهرست ویجت‌های «قابل انتخاب» و افزودن ID طبق قرارداد. |
| Dependencies | F-006 |
| Regression Risk | Low |
| Confidence | Medium |

### F-025 · P2 · actionOnAccent در Light با Palette/On Primary فرق دارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-025 |
| Component | SkinRoleValues.actionOnAccent |
| Family | Tokens |
| Level | Global L1 |
| Category | TOKEN_MISMATCH |
| Severity | P2 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/tokens/generated/product_skin.g.dart |
| Flutter Class | productSkin.light |
| Doc Ref | - |
| Expected | Palette/On Primary = #ffffff (یک Mode). |
| Actual | Light: #404040؛ Dark: #ffffff. |
| Exact Difference | Light: #ffffff → #404040 |
| Affected Variants | Light |
| Affected States | - |
| Affected Pages | دکمه‌های Filled در Light |
| Root Cause | منبع HTML prototype |
| Evidence | parse product_skin.g.dart؛ use_figma |
| Verification Method | Static + Figma read-only |
| Recommended Fix | تأیید مالک؛ Light در حال حاضر ثانویه است (D-065). |
| Dependencies | F-002 |
| Regression Risk | Low |
| Confidence | High |

### F-026 · P1 · نام‌های Supporting Colors در Figma تغییر کرده و کد هنوز با نام قدیم (String) resolve می‌کند

| فیلد | مقدار |
|---|---|
| Finding ID | F-026 |
| Component | ThemedRole |
| Family | Tokens |
| Level | Global L1 |
| Category | TOKEN_MISMATCH, MISSING_IN_FLUTTER |
| Severity | P1 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/theme/themed_role.dart؛ tokens/generated/* |
| Flutter Class | ThemedRole |
| Doc Ref | docs/agents/registers/errata.md (E-007) |
| Expected | On Container/{Pink,Purple,Cyan,Teal,Emerald} و Container/{…}؛ Collection «Supporting Colors». |
| Actual | کد: 'Primary/Teal' (83 بار)، 'Primary/Pink' (49)، 'Primary/Purple' (28)، 'Countainer/*' (52)، Collection «Supportin Colors». جفت Cyan جدید (Container/Cyan #c0f0ff، On Container/Cyan #004a74) در SkinRoleValues نیست، در حالی که #C0F0FF هشت بار به‌صورت خام آمده است. |
| Exact Difference | 5 نام تغییرکرده؛ 2 Token مفقود |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | اصلاح Typo/نام در Figma |
| Evidence | grep؛ use_figma |
| Verification Method | Static + Figma read-only |
| Recommended Fix | جدول Alias نام قدیم→جدید در Generator؛ بعد مهاجرت. |
| Dependencies | F-002 |
| Regression Risk | High |
| Confidence | High |

### F-027 · P1 · Collection «Base Color» از 2 به 27 متغیر رسیده؛ کد بخشی را دارد و نقش‌های بدون معادل Figma هم دارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-027 |
| Component | SkinRoleValues |
| Family | Tokens |
| Level | Global L1 |
| Category | TOKEN_MISMATCH, MISSING_IN_FLUTTER |
| Severity | P1 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/tokens/generated/skin_roles.g.dart |
| Flutter Class | SkinRoleValues |
| Doc Ref | docs/agents/figma-map.md (Base Color = 2) |
| Expected | Palette/Primary, Primary Container, On Primary, Status/{Success,Warning,Error}+Container, Medal/*, Overlay/*, Brand/* به‌صورت Token معنایی. |
| Actual | فقط actionAccent، alphaBlack/White و چند نقش status. Medal، Overlay (Scrim 80/70، Black 50/35، White 90/20/14/6)، Brand، Status/Warning در SkinRoleValues نیستند و در توکن‌های Feature به‌صورت خام تکرار شده‌اند. نقش‌های کد بدون معادل در Base Color فعلی: red500، blackVariant/whiteVariant (@30)، baseBlack40/baseWhite40. |
| Exact Difference | ≈20 متغیر بدون نقش؛ 5 نقش کد بدون متغیر Figma |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | F-002 |
| Evidence | use_figma؛ product_skin.g.dart |
| Verification Method | Static + Figma read-only |
| Recommended Fix | تولید مجدد SkinRoleValues از Snapshot جدید. |
| Dependencies | F-002 |
| Regression Risk | Medium |
| Confidence | High |

### F-028 · P1 · Typography: Token مرکزی وجود ندارد؛ Persian در Figma Kalameh است و در کد Vazirmatn

| فیلد | مقدار |
|---|---|
| Finding ID | F-028 |
| Component | Text styles |
| Family | Typography |
| Level | Global L1 |
| Category | TOKEN_MISMATCH, MISSING_IN_FLUTTER |
| Severity | P1 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/theme/bundled_typography.dart:5-12؛ packages/design_system/pubspec.yaml:24-37 |
| Flutter Class | BundledTypography |
| Doc Ref | decisions.md D-207؛ rules/l10n-rtl.md |
| Expected | 126 Text Style (63 English/Outfit + 63 Persian/KalamehFaNum) به‌صورت یک مجموعه Token. |
| Actual | فقط 33 Style انگلیسی در 9 فایل تولیدی پراکنده ارجاع دارند؛ هیچ Persian Style ای نیست. pubspec فقط Outfit، Vazirmatn و JetBrains Mono را ثبت کرده؛ فونت‌های KalamehNoEn در assets هست ولی ثبت نشده. Figma از خانواده KalamehFaNum استفاده می‌کند، نه KalamehNoEn. AppSegmentedTabs و AppProgressBar TextStyle خام دارند. |
| Exact Difference | 30 Style انگلیسی و 63 Style فارسی بدون Token؛ خانواده فونت FA: Vazirmatn ≠ KalamehFaNum |
| Affected Variants | Language=FA |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | Persian typography بعد از Snapshot اضافه شده؛ D-207 هنوز فعال نشده |
| Evidence | use_figma getLocalTextStylesAsync؛ grep |
| Verification Method | Static + Figma read-only |
| Recommended Fix | Typography token set واحد؛ تصمیم درباره KalamehFaNum در برابر KalamehNoEn و مجوز فونت. |
| Dependencies | F-002 |
| Regression Risk | High |
| Confidence | High |

### F-029 · P2 · Effect، Spacing و Radius در Figma متغیر/Style ندارند

| فیلد | مقدار |
|---|---|
| Finding ID | F-029 |
| Component | Shadow/Spacing/Radius |
| Family | Tokens |
| Level | Global L1 |
| Category | FIGMA_INCONSISTENCY |
| Severity | P2 |
| Figma Node | [19845:288](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) |
| Flutter File | tokens/generated/settings_profile_instances.g.dart (SettingsProfileInstanceShadows) |
| Flutter Class | - |
| Doc Ref | - |
| Expected | Shadow، Spacing و Radius قابل ردیابی به منبع. |
| Actual | Figma: 0 Effect Style، 0 متغیر Spacing/Radius. سایه Toast (Drop Shadow 32) و Knob سوئیچ (3) مقدار مستقل‌اند. در کد سایه‌ها در توکن‌های Feature و 16 BoxShadow مستقیم. |
| Exact Difference | - |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | ساختار Figma |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | Designer Request برای Effect Styles و Spacing/Radius Variables؛ تا آن زمان Engineering JSON ثبت‌شده. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-030 · P1 · ۳۰٪ فراخوانی‌های AppButton رنگ را Override می‌کنند

| فیلد | مقدار |
|---|---|
| Finding ID | F-030 |
| Component | AppButton |
| Family | Button System |
| Level | Global L1 |
| Category | TOKEN_MISMATCH, INLINE_IMPLEMENTATION |
| Severity | P1 |
| Figma Node | [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) |
| Flutter File | 43 فایل (فهرست در 11-component-usage-audit.md) |
| Flutter Class | AppButton |
| Doc Ref | AGENTS.md rule 4 |
| Expected | انتخاب ظاهر فقط با type/size/tone. |
| Actual | 63 از 211 فراخوانی (43 فایل) backgroundColor/foregroundColor/borderColor می‌دهند؛ پرتکرارترین: SettingsAccountInstanceColors.primary (12)، ShopRoles.emphasis (11)، onPrimary (10)، ShopRoles.surfaceHigh (5)، ShopPaints.plusHeroStart (5). |
| Exact Difference | 63 Override |
| Affected Variants | filled/tonal |
| Affected States | همه |
| Affected Pages | Settings, Shop, Games, Home, Auth |
| Root Cause | F-008/F-010 |
| Evidence | evidence/scripts/calls.js |
| Verification Method | Static |
| Recommended Fix | پس از افزودن Variantها، جایگزینی تدریجی با Golden قبل/بعد. |
| Dependencies | F-008, F-010 |
| Regression Risk | High |
| Confidence | High |

### F-031 · P2 · Durationهای خام در Featureها

| فیلد | مقدار |
|---|---|
| Finding ID | F-031 |
| Component | Motion |
| Family | Motion tokens |
| Level | Local |
| Category | TOKEN_MISMATCH |
| Severity | P2 |
| Figma Node | - |
| Flutter File | lib/features/auth (12), player_profile (10), games (7), missions (4), shop (2), onboarding (1) |
| Flutter Class | - |
| Doc Ref | rules/features-screens.md |
| Expected | 0 Duration خام در Features. |
| Actual | 36 مورد Duration(milliseconds\|seconds: n) در Features (بخشی در fake data sources که مجاز است). |
| Exact Difference | 36 |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | Auth, Settings, Games |
| Root Cause | Checker پوشش نمی‌دهد (F-007) |
| Evidence | scan.json literalDuration |
| Verification Method | Static |
| Recommended Fix | تفکیک موارد Fake از UI؛ انتقال موارد UI به Motion token. |
| Dependencies | F-007 |
| Regression Risk | Low |
| Confidence | High |

### F-032 · P2 · TextField خام در ویجت‌های Feature

| فیلد | مقدار |
|---|---|
| Finding ID | F-032 |
| Component | AppTextField |
| Family | Text Field System |
| Level | Local |
| Category | COMPONENT_NOT_REUSED, INLINE_IMPLEMENTATION |
| Severity | P2 |
| Figma Node | [18562:5887](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18562-5887) |
| Flutter File | lib/features/player_profile/src/presentation/widgets/profile_edit_identity_fields.dart:63; address_map_chrome.dart:73 |
| Flutter Class | - |
| Doc Ref | AGENTS.md rule 6 |
| Expected | AppTextField/AppSearchField. |
| Actual | TextField مستقیم بدون OVERRIDE. |
| Exact Difference | 2 مورد |
| Affected Variants | - |
| Affected States | Focus/Error |
| Affected Pages | Settings: Edit profile, Address map |
| Root Cause | F-007 |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | بررسی اینکه آیا Variant مفقود (F-011) دلیل است. |
| Dependencies | F-011 |
| Regression Risk | Low |
| Confidence | High |

### F-033 · P2 · سطح لمسی با TextButton.styleFrom در حدود 40 جای Feature بازسازی شده

| فیلد | مقدار |
|---|---|
| Finding ID | F-033 |
| Component | Tap surface |
| Family | Interaction |
| Level | Local |
| Category | DUPLICATE_IMPLEMENTATION, INLINE_IMPLEMENTATION |
| Severity | P2 |
| Figma Node | - |
| Flutter File | lib/features/** (مثلاً missions/.../mission_tap_surface.dart:11، player_profile/.../player_hub_widgets.dart:182) |
| Flutter Class | MissionTapSurface, PlayerHubTapSurface, ... |
| Doc Ref | rules/features-screens.md؛ D-136 |
| Expected | یک Primitive مشترک برای سطح لمسی (PressAction) تا Press feedback یکسان بماند. |
| Actual | ≈40 مورد TextButton.styleFrom در فایل‌های widgets؛ PressAction در DS 95 استفاده دارد. یکسانی Press feedback بین این دو تأیید نشد. |
| Exact Difference | ≈40 |
| Affected Variants | - |
| Affected States | Pressed/Hover |
| Affected Pages | Missions, Shop, Settings, Games |
| Root Cause | قانون TextButton را در widgets مجاز کرده |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | بررسی تفاوت رفتار و ادغام در PressAction یا یک AppTapSurface. |
| Dependencies | - |
| Regression Risk | Medium |
| Confidence | Medium |

### F-034 · P3 · جهت گرادیان فیزیکی بدون برچسب PHYSICAL

| فیلد | مقدار |
|---|---|
| Finding ID | F-034 |
| Component | - |
| Family | RTL |
| Level | Local |
| Category | UNVERIFIED |
| Severity | P3 |
| Figma Node | - |
| Flutter File | home_story_tile.dart:152; home_viewer_chrome.dart:256; onboarding_ring.dart:338; shop_receipt_paper.dart:86 |
| Flutter Class | - |
| Doc Ref | rules/l10n-rtl.md |
| Expected | AlignmentDirectional یا // PHYSICAL. |
| Actual | Alignment.topLeft/bottomRight بدون برچسب. |
| Exact Difference | 4 |
| Affected Variants | FA |
| Affected States | - |
| Affected Pages | Home, Onboarding, Shop |
| Root Cause | - |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | تصمیم آیا گرادیان باید Mirror شود. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-035 · P3 · elementId تکراری در Literalها

| فیلد | مقدار |
|---|---|
| Finding ID | F-035 |
| Component | - |
| Family | Identity |
| Level | همه |
| Category | DUPLICATE_ID |
| Severity | P3 |
| Figma Node | - |
| Flutter File | مثلاً legal_reader_screen.dart:103 و source_legal_reader.dart:53 («legal.reader»)؛ account_profile_body.dart:251 و :313 («profile.edit») |
| Flutter Class | - |
| Doc Ref | identity contract v1.1 §2.1 |
| Expected | elementId در محدوده Route یکتا. |
| Actual | 23 Literal دو بار آمده‌اند. بخشی شاخه‌های جایگزین یک عنصرند (مثل home.discover در حالت خطا/داده) که مجاز است؛ legal.reader در دو Screen متفاوت و profile.edit در دو Layout متفاوت نیاز به بررسی دارند. |
| Exact Difference | 23 تکرار Literal (ID پویا بررسی نشد) |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | Legal, Settings, Shop, Home |
| Root Cause | - |
| Evidence | grep elementId |
| Verification Method | Static |
| Recommended Fix | اجرای ابزار test_support تشخیص برخورد روی Routeها. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | Medium |

### F-036 · P2 · designRef/componentId به فایل کپی اشاره دارد و رجیستری componentId↔Figma Set وجود ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-036 |
| Component | ElementIdentity |
| Family | Identity |
| Level | Global L1 |
| Category | MISSING_ID, INCORRECT_LOCATION |
| Severity | P2 |
| Figma Node | - |
| Flutter File | packages/design_system/lib/src/identity/element_identity.dart |
| Flutter Class | ElementIdentity |
| Doc Ref | reference/identity v1.1 §2 |
| Expected | componentId پایدار + designRef {fileKey,nodeId} قابل ردیابی به فایل مرجع. |
| Actual | designRefها 7PGTHT5… یا fIJ70… هستند؛ Setهای جدید فایل فعلی designRef ندارند؛ هیچ Registry مرکزی componentId→Figma Set نیست. |
| Exact Difference | - |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | همه |
| Root Cause | F-001 |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | Registry ماشینی (data/flutter-component-inventory.json نقطه شروع است). |
| Dependencies | F-001 |
| Regression Risk | Low |
| Confidence | High |

### F-038 · P2 · ویجت‌های lib/shared/widgets با فقط یک مصرف‌کننده Feature

| فیلد | مقدار |
|---|---|
| Finding ID | F-038 |
| Component | AuthIntro, CompleteTapEnvelope, HtmlCoinMark, HtmlDownArrow, RewardPill, SettingsRequestFeedback, AppParallaxCanvas, PlayerPageFrame |
| Family | shared |
| Level | Global L2 (فعلی) → Local (پیشنهادی) |
| Category | INCORRECT_LEVEL |
| Severity | P2 |
| Figma Node | - |
| Flutter File | lib/shared/widgets/ |
| Flutter Class | - |
| Doc Ref | rules/features-screens.md (D-067) |
| Expected | shared فقط برای ≥2 Feature. |
| Actual | 8 ویجت فقط یک Feature مصرف‌کننده دارند (auth، home، player_profile، games). PlayerPageFrame علاوه بر player_profile از AuthenticatedPlayerPage در lib/shared (غیر widgets، خودش بلااستفاده) مصرف می‌شود. |
| Exact Difference | 8 از 27 ویجت عمومی shared |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | F-006 |
| Evidence | scan.json consumers |
| Verification Method | Static |
| Recommended Fix | انتقال به Feature پس از تصمیم F-006 (یا ثبت دلیل). |
| Dependencies | F-006 |
| Regression Risk | Low |
| Confidence | High |

### F-039 · P2 · مستندات و قوانین Agent با وضعیت فعلی همگام نیستند

| فیلد | مقدار |
|---|---|
| Finding ID | F-039 |
| Component | - |
| Family | Docs |
| Level | - |
| Category | MISSING_IN_DOCUMENTATION |
| Severity | P2 |
| Figma Node | - |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | AGENTS.md; docs/agents/figma-map.md; docs/agents/rules/{ui-components,tokens-theme,features-screens,icons-fonts}.md |
| Expected | مسیرها، شمارش‌ها و ساختار Figma به‌روز. |
| Actual | قوانین هنوز به lib/ui/** و lib/ui/patterns اشاره می‌کنند (DS در packages/design_system است). AGENTS.md: 282 متغیر و 63 Style؛ Figma فعلی: 293 متغیر (242+14+27+10) و 126 Style. figma-map.md آخرین تأیید 2026-10-19 روی فایل کپی، با Setهای جداگانه Light/Dark. |
| Exact Difference | متغیر: 282→293؛ Style: 63→126؛ مسیر DS: lib/ui→packages/design_system |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | به‌روزرسانی نشدن پس از D-019 و تغییر Figma |
| Evidence | خواندن فایل‌ها |
| Verification Method | Static |
| Recommended Fix | به‌روزرسانی Canonical و اجرای sync_agent_files. |
| Dependencies | F-001, F-002 |
| Regression Risk | Low |
| Confidence | High |

### F-040 · P3 · ماتریس مرجع لایه‌ها کامپوننت‌هایی را «تصویب‌شده» می‌داند که وجود ندارند

| فیلد | مقدار |
|---|---|
| Finding ID | F-040 |
| Component | AppSelectionTile, AppBanner, AppTimeline, AppEmptyState, AppPodium, AppCountdownCard, AppSkeletonCard, AppNpsScale, shared/mission_card, ... |
| Family | - |
| Level | L1/L2 |
| Category | MISSING_IN_FLUTTER |
| Severity | P3 |
| Figma Node | - |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | docs/reference/components/global_component_layer_matrix.md |
| Expected | سند مرجع تصمیم نیست (AGENTS.md)؛ وضعیت باید «پیشنهاد» باشد. |
| Actual | فولدرهای selection/، banners/، timeline/، feedback/، gamification/، cards/، loading/، rating/ در DS وجود ندارند. |
| Exact Difference | ≥8 L1 و ≥9 L2 |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | - |
| Evidence | ls |
| Verification Method | Static |
| Recommended Fix | برچسب «پیشنهادی» یا تصمیم. |
| Dependencies | F-006 |
| Regression Risk | Low |
| Confidence | High |

### F-041 · P2 · محورهای Button System ناقص و ناهمسان‌اند

| فیلد | مقدار |
|---|---|
| Finding ID | F-041 |
| Component | Button System |
| Family | Button System |
| Level | Global L1 |
| Category | FIGMA_INCONSISTENCY, MISSING_VARIANT |
| Severity | P2 |
| Figma Node | [18437:2005](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | - |
| Expected | همه Setها: Button × Language یکسان. |
| Actual | Large Fill / Large Button: 5 Variant، بدون Gradient و بدون Language. Small Icon Button: 5 Variant بدون Language/Gradient. Large Icon Button: 10 بدون Gradient. شعاع Small Icon Button = 12 در حالی که Small Button = 10. Bottom CTA دکمه اصلی را با Rose/500 Override می‌کند. |
| Exact Difference | Variant مفقود: Large×2 (Gradient+FA = 7 هر کدام)، Small Icon (7)، Large Icon (2) |
| Affected Variants | Gradient, FA |
| Affected States | - |
| Affected Pages | - |
| Root Cause | گسترش ناقص |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | Designer Request. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-042 · P3 · Badge: نام محور «Button» و Stroke ناهمسان

| فیلد | مقدار |
|---|---|
| Finding ID | F-042 |
| Component | Badge System |
| Family | Badge System |
| Level | Global L1 |
| Category | FIGMA_INCONSISTENCY |
| Severity | P3 |
| Figma Node | [16448:1663](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16448-1663) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | - |
| Expected | نام محور معنادار؛ Stroke یکسان. |
| Actual | محور Badge «Button» نام دارد. Outlined: stroke 1 CENTER؛ بقیه: 1.5 INSIDE نامرئی. |
| Exact Difference | - |
| Affected Variants | Outlined |
| Affected States | - |
| Affected Pages | - |
| Root Cause | کپی از Button |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | Designer Request. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-043 · P2 · باقی‌مانده محور Theme در کامپوننت‌ها با وجود Variable Mode

| فیلد | مقدار |
|---|---|
| Finding ID | F-043 |
| Component | Games Expand Card, Comment, Event and Offer Card |
| Family | Games/Campaign |
| Level | Local |
| Category | FIGMA_INCONSISTENCY |
| Severity | P2 |
| Figma Node | [18457:14486](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14486) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | - |
| Expected | Theme از طریق Variable Mode. |
| Actual | Games Expand Card: Theme=Dark (تک‌مقدار)؛ Comment: Theme=Dark\|Light؛ Event and Offer Card: Theme=Default\|Light. |
| Exact Difference | 3 Set |
| Affected Variants | Theme |
| Affected States | - |
| Affected Pages | Games, Campaign |
| Root Cause | مهاجرت ناقص به Mode |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | Designer Request. |
| Dependencies | F-002 |
| Regression Risk | Low |
| Confidence | High |

### F-044 · P2 · خانواده‌های تکراری Wallet/Transaction در Figma

| فیلد | مقدار |
|---|---|
| Finding ID | F-044 |
| Component | Wallet Card, Wallet Row, Transaction Card, Wallet Transaction |
| Family | Profile/Wallet/Store |
| Level | Local |
| Category | FIGMA_INCONSISTENCY, DUPLICATE_IMPLEMENTATION |
| Severity | P2 |
| Figma Node | [19866:54178](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-54178) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | - |
| Expected | یک Main Component برای هر مفهوم. |
| Actual | Profile › Legacy Wallet: Wallet Card 19866:54178 و Wallet Row 20133:210؛ Wallet: Wallet Card 20502:113؛ Store: Transaction Card 18994:23130 (State=Default\|Packages) و Wallet: Wallet Transaction 20552:900 (State=Default\|Packages\|Logo، با Propertyهای اضافه). |
| Exact Difference | 2 زوج تکراری |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | Profile, Wallet, Store |
| Root Cause | نسخه قدیم حذف نشده |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | تصمیم طراح: کدام نسخه معتبر است. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-045 · P3 · چند خانواده مستقل برای نشانگر صفحه/گام

| فیلد | مقدار |
|---|---|
| Finding ID | F-045 |
| Component | Pager Dots, Step Wizard, Tour Step Dot, Quest Segment |
| Family | Common/Wallet/Tour/Mission |
| Level | - |
| Category | FIGMA_INCONSISTENCY |
| Severity | P3 |
| Figma Node | [20490:43](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20490-43) |
| Flutter File | AppPageIndicator |
| Flutter Class | AppPageIndicator |
| Doc Ref | contracts/page_indicator.md |
| Expected | یک خانواده با Variant یا توجیه تفاوت. |
| Actual | 4 خانواده مستقل. |
| Exact Difference | - |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | - |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | Designer Request. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | Medium |

### F-046 · P2 · استفاده مستقیم از Primitive palette در کامپوننت‌های Figma

| فیلد | مقدار |
|---|---|
| Finding ID | F-046 |
| Component | Chip, App Bar Container, Bottom CTA |
| Family | Selection/App Bar/Common |
| Level | Global |
| Category | FIGMA_INCONSISTENCY, TOKEN_MISMATCH |
| Severity | P2 |
| Figma Node | [19862:42707](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-42707) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | - |
| Expected | Binding به نقش معنایی. |
| Actual | Chip Selected fill = Sky/900؛ نقطه Unread در App Bar = Rose/500؛ دکمه اصلی Bottom CTA = Rose/500 (Override روی Medium Fill Button). |
| Exact Difference | 3 مورد |
| Affected Variants | Selected |
| Affected States | - |
| Affected Pages | - |
| Root Cause | - |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | Designer Request. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-047 · P3 · نام‌گذاری ناهمسان در Figma

| فیلد | مقدار |
|---|---|
| Finding ID | F-047 |
| Component | List Item, Radio, Notification, ID Card, Chip Swatch |
| Family | متعدد |
| Level | - |
| Category | FIGMA_INCONSISTENCY |
| Severity | P3 |
| Figma Node | [21056:55](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-55) |
| Flutter File | - |
| Flutter Class | - |
| Doc Ref | errata.md |
| Expected | نام‌گذاری یکسان. |
| Actual | لایه «Trilling Icon» (Trailing)؛ «Disable» به جای Disabled؛ Radio، Notification، List Item / Radio، ID Card و Chip Swatch محور Language ندارند در حالی که بقیه دارند. |
| Exact Difference | - |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | - |
| Evidence | use_figma |
| Verification Method | Figma read-only |
| Recommended Fix | ثبت در errata.md (در مرحله اصلاح). |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

### F-048 · P1 · هیچ اعتبارسنجی رندر خودکار در برابر Figma فعلی وجود ندارد

| فیلد | مقدار |
|---|---|
| Finding ID | F-048 |
| Component | (سراسری) |
| Family | Verification |
| Level | - |
| Category | UNVERIFIED |
| Severity | P1 |
| Figma Node | - |
| Flutter File | packages/design_system/test/goldens/ (2 فایل تست، 70 Baseline) |
| Flutter Class | - |
| Doc Ref | rules/tests-goldens.md |
| Expected | Golden یا مقایسه پیکسلی برای Variantهای Figma. |
| Actual | فقط 2 فایل Golden در DS (readiness، otp_status) و چند Golden در test/. Baselineها از رندر Flutter هستند، نه Figma. پوشه failures محلی (gitignored) از 2026-11-29 وجود دارد. در این ممیزی رندر اجرا نشد (F-048 محدودیت). |
| Exact Difference | - |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | - |
| Root Cause | - |
| Evidence | find goldens |
| Verification Method | Static |
| Recommended Fix | Harness مقایسه Figma PNG ↔ Golden در مرحله بعد. |
| Dependencies | F-001 |
| Regression Risk | Low |
| Confidence | High |

### F-049 · P2 · برابری Light/Dark برای ویجت‌های Settings شکسته است

| فیلد | مقدار |
|---|---|
| Finding ID | F-049 |
| Component | Settings instance widgets |
| Family | Settings |
| Level | Local |
| Category | MISSING_VARIANT, TOKEN_MISMATCH |
| Severity | P2 |
| Figma Node | - |
| Flutter File | tokens/generated/settings_account_instances.g.dart:57-77 و settings_profile_instances.g.dart |
| Flutter Class | SettingsAccountInstanceColors |
| Doc Ref | decisions.md D-231 |
| Expected | Figma فعلی Light را برای همه نقش‌ها از طریق Mode دارد. |
| Actual | رنگ‌های ثابت Dark (مثلاً primary #00a6f4، avatarContainer #d0c4e8) بدون نسخه Light؛ D-231 Light جدید را معوق کرده است. |
| Exact Difference | 48 رنگ خام Dark-only در دو فایل |
| Affected Variants | Light |
| Affected States | - |
| Affected Pages | Settings |
| Root Cause | D-231 + F-002 |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | پس از F-002، بازتولید با Mode. |
| Dependencies | F-002 |
| Regression Risk | Medium |
| Confidence | High |

### F-050 · P3 · Override O-001 را می‌توان با Status/Warning جایگزین کرد

| فیلد | مقدار |
|---|---|
| Finding ID | F-050 |
| Component | PasswordStrength |
| Family | Auth |
| Level | Local |
| Category | TOKEN_MISMATCH |
| Severity | P3 |
| Figma Node | - |
| Flutter File | lib/features/auth/src/presentation/password/widgets/password_strength.dart:29 |
| Flutter Class | PasswordStrength |
| Doc Ref | registers/overrides.md O-001 |
| Expected | Status/Warning #fe9a00. |
| Actual | #FF9F0A (HTML amber). |
| Exact Difference | #FF9F0A ≠ #FE9A00 (ΔR=1، ΔG=5، ΔB=10) |
| Affected Variants | - |
| Affected States | Medium strength |
| Affected Pages | Auth |
| Root Cause | Token در زمان Override نبود |
| Evidence | grep؛ use_figma |
| Verification Method | Static + Figma read-only |
| Recommended Fix | تصمیم مالک. |
| Dependencies | F-027 |
| Regression Risk | Low |
| Confidence | High |

### F-051 · P3 · رنگ خام در لوگوی Startup

| فیلد | مقدار |
|---|---|
| Finding ID | F-051 |
| Component | AnimatedLogo |
| Family | App |
| Level | app |
| Category | TOKEN_MISMATCH |
| Severity | P3 |
| Figma Node | - |
| Flutter File | lib/app/startup/animated_logo.dart:351-394 |
| Flutter Class | - |
| Doc Ref | AGENTS.md rule 2 |
| Expected | Token یا OVERRIDE. |
| Actual | 5 Color(0x…) بدون برچسب. |
| Exact Difference | 5 |
| Affected Variants | - |
| Affected States | - |
| Affected Pages | Splash |
| Root Cause | - |
| Evidence | grep |
| Verification Method | Static |
| Recommended Fix | افزودن Token یا OVERRIDE. |
| Dependencies | - |
| Regression Risk | Low |
| Confidence | High |

نسخه ماشینی: `data/findings-registry.json` و `.csv`.

</div>
