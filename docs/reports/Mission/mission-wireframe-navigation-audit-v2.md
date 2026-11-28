# ممیزی ساختار و مسیرهای Mission — MY-P2E

**تاریخ بررسی:** 2026-11-28  
**نوع سند:** Wireframe / Navigation & Tour Audit — نسخه ۲ — تجمیعی، اصلاح‌شده بر اساس هندسه و خانواده وضعیت‌ها  
**وضعیت:** رجیستری ۳۷ فلش، مبدأ هندسی، خانواده‌های فریم و مسیرهای شرطی تکمیل شده‌اند؛ رفتار اجرایی Prototype تأیید نشده.  
**دامنه:** بخش Mission در EN - Dark Version و اتصالات مستقیم آن در صفحه والد.  
**روش:** فقط خواندن؛ هیچ تغییری در فایل Figma یا نسخه اصلی گزارش داده نشده است؛ این فایل نسخه بازنگری‌شده مستقل است.

## ۱. منبع، روش و قواعد اعتبار شواهد

| منبع | شناسه / توضیح |
|---|---|
| فایل Figma | `fIJ70UuEUkL93YMFsNeket` — MY-P2E Copy |
| صفحه والد | `EN - Dark Version` — [`23115:47194`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-47194) |
| بخش هدف | `Mission` — [`23115:58746`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58746) |
| گروه فلش اصلی | `Flow Arrows · Mission` — [`23115:69435`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69435) |
| گزارش اولیه | `01-figma-structure.md` (ارسالی کاربر) |

[باز کردن Mission در Figma](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58746)

بررسی بر اساس خواندن Metadata زنده (نام، شناسه، نوع، ابعاد و سلسله‌مراتب)، استخراج مستقیم ویژگی Stroke و Dash Pattern از Vectorها، تطبیق فهرست فریم‌ها و فلش‌ها با گزارش اولیه و خواندن ساختار Tour انجام شده است. متن کامل Tooltipها و بعضی توضیحات نمایشی از گزارش اولیه حفظ شده‌اند؛ این متن‌ها در این ممیزی به صورت مستقل حرف‌به‌حرف با Figma بازخوانی نشده‌اند. نام‌های کوتاه‌شده در Metadata نباید متن کامل UI تلقی شوند.

- **E1 — اتصال رسم‌شده:** اتصال واقعاً روی Canvas رسم شده است؛ نام Vector، مختصات ابتدا و انتها و جهت نوک فلش بررسی شده‌اند. در پنج مورد نام مبدأ با فریم هندسی متفاوت است؛ هر دو ثبت می‌شوند. این به معنای Prototype اجرایی نیست.
- **E2 — شاهد UI:** لایه، نام Instance، متن یا ساختار Tour در Figma مشاهده شده است؛ وجود آن، مقصد دقیق یا شرط اجرای اکشن را ثابت نمی‌کند.
- **E3 — توالی آموزشی:** شماره مرحله، Focus Ring، Tour-Tip و Step Wizard ترتیب آموزشی را نشان می‌دهند؛ اتصال اجرایی Next/Back/Skip هنوز اثبات نشده است.
- **E4 — رابطه خانواده/وضعیت:** ارتباطی مبتنی بر نام، هندسه، ساختار و محتوای مشترک یا توضیح صریح کاربر؛ بدون ادعای فلش اختصاصی یا Prototype. برای Claim Failed مسیر مشترک با Reward Claimed طبق قاعده تأییدشده کاربر است.
- **U — نامشخص:** مقصد، Trigger، شرط، رفتار برگشت یا واکنش Prototype شواهد کافی ندارد. این موارد به نقشه قطعی اضافه نمی‌شوند.

این سند مرجع مسیرهای **رسم‌شده و روابط معنایی مستند فریم‌ها** است و نه ادعای کامل بودن ناوبری عملیاتی محصول. Figma مرجع وضعیت بصری است؛ اگر مرجع HTML یا قرارداد Backend جداگانه وجود داشته باشد، باید بعداً با آن تطبیق داده شود. این سند وارد پیاده‌سازی Flutter یا تعریف معماری جدید نمی‌شود.

## ۲. نمای کلی و شمارش ساختاری

| شاخه | زیربخش محصول | زیربخش Tour | فریم محصول | Expand | Keyboard | نمای متمایز | جریان Tour | فریم Tour | کل |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mission Hub | 1 | 1 | 2 | 1 | 0 | 1 | 1 | 6 | 8 |
| Surveys | 2 | 2 | 7 | 1 | 0 | 6 | 2 | 9 | 16 |
| Apps | 2 | 2 | 7 | 3 | 0 | 4 | 2 | 9 | 16 |
| QA Testing | 3 | 3 | 15 | 3 | 2 | 10 | 8 | 32 | 47 |
| Games & Quest | 2 | 2 | 6 | 1 | 0 | 5 | 3 | 14 | 20 |
| Platform | 1 | 1 | 4 | 1 | 0 | 3 | 1 | 8 | 12 |
| History | 1 | 1 | 2 | 0 | 0 | 2 | 1 | 4 | 6 |
| Details & Claim | 1 | 0 | 5 | 0 | 0 | 5 | 0 | 0 | 5 |
| **جمع** | **13** | **12** | **48** | **10** | **2** | **36** | **18** | **82** | **130** |

در مجموع 25 Section داخلی وجود دارد. 130 فریم موبایل شامل 48 فریم محصول و 82 فریم آموزشی است. 36 نمای متمایز پس از حذف 10 نمایش Expand و 2 نمایش Keyboard باقی می‌ماند؛ این عدد شامل Modal، Tab و State نیز هست و معادل 36 Route مستقل نیست. در رجیستری تحلیلی ۵.۳ پس از گروه‌بندی وضعیت‌های محتوایی، ۲۴ گروه غیر Modal و ۸ Overlay ثبت شده‌اند؛ Joined به عنوان نمای متمایز پس از عضویت جدا نگه داشته شده است. Frameهای گروه‌بندی فلش‌ها در این شمارش موبایل لحاظ نشده‌اند. نام Full در QA Test Details را نباید با Expand یکی دانست؛ Full وضعیت تکمیل ظرفیت با CTA Join Waitlist است؛ شرط دقیق گذار به Joined هنوز نامشخص است.

## ۳. سلسله‌مراتب Sectionها

| شاخه | Section محصول | Section آموزش |
|---|---|---|
| Hub | Mission · Main page [`23115:58747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58747) | Main page · Tour [`23115:62221`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62221) |
| Surveys | Mission · Surveys [`23115:59026`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59026) | Surveys · Tour [`23115:65167`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65167) |
| Survey execution | Surveys › Survey [`23115:60477`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60477) | Surveys › Survey · Tour [`23115:64830`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64830) |
| Apps | Mission · Apps [`23115:59109`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59109) | Apps · Tour [`23115:65540`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65540) |
| App Details | Apps › App Details [`23115:60898`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60898) | Apps › App Details · Tour [`23115:64472`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64472) |
| Games | Mission · Games [`23115:59330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59330) | Games · Tour [`23115:63549`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63549) |
| Quest | Games › Quest [`23115:62101`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62101) | Games › Quest · Tour [`23115:64273`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64273) |
| QA Testing | Mission · QA Testing [`23115:59259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59259) | QA Testing · Tour [`23115:65955`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65955) |
| QA Test Details | QA Testing › Test Details [`23115:61265`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61265) | QA Testing › Test Details · Tour [`23115:66832`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66832) |
| QA Reports | QA Testing › Test Details › Reports [`23115:61618`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61618) | QA Testing › Test Details › Reports · Tour [`23115:68098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68098) |
| Platform | Mission · Platform [`23115:60259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60259) | Platform · Tour [`23115:66271`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66271) |
| History | Mission · History [`23115:60092`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60092) | History · Tour [`23115:63224`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63224) |
| Details & Claim | Mission · Details & Claim [`23115:59538`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59538) | — |

## ۴. گروه‌های Flow و مشخصات واقعی خطوط

| گروه | شناسه گروه | تعداد Vector |
|---|---|---:|
| Mission | [`23115:69435`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69435) | 16 |
| Apps | [`23115:59257`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59257) | 1 |
| App Details | [`23115:61263`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61263) | 1 |
| Survey | [`23115:60893`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60893) | 4 |
| Games | [`23115:59535`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59535) | 2 |
| Quest | [`23115:62219`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62219) | 1 |
| QA Test Details | [`23115:61615`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61615) | 2 |
| QA Reports | [`23115:62096`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62096) | 4 |
| Platform | [`23115:60474`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60474) | 2 |
| History | [`23115:60257`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60257) | 1 |
| Details & Claim | [`23115:60090`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60090) | 1 |
| **کل داخلی** | 11 گروه | **35** |
| Home (گروه خارج از Mission) | دو Vector ورودی | **2** |
| **کل مرتبط با Mission** | | **37** |

ویژگی‌های هر 37 Vector به صورت مستقیم خوانده شده است:

| ویژگی | مقدار |
|---|---|
| رنگ Stroke | RGB normalized (0.63, 0.63, 0.67)، معادل گرد شده `#A1A1AB` |
| نوع Paint | SOLID |
| Opacity Stroke | 1 (100%) |
| Stroke weight | 5 |
| Dash Pattern | [16, 12] |
| Fill | [] |
| نوع Node | VECTOR |

در جستجوی گسترده‌تر صفحه EN - Dark Version، 174 Vector با نام مرتبط با فلش/Flow و همین مشخصات خط‌چین مشاهده شد. گروه دیگری از Vectorهای با نام Arrow (مانند Active Arrow و Tour-Tip Arrow) بدون Stroke بود؛ این‌ها با Flow Arrow یکسان نیستند. راهنمای معنای رنگ (Legend) پیدا نشد. همه 37 فلش Mission مورد بررسی هم‌رنگ هستند؛ احتمال رنگ‌های دیگر در صفحات دیگر فایل یا انواع دیگری از اتصال بررسی‌نشده را نمی‌توان رد کرد. هیچ معنای فرضی برای رنگ خاکستری یا رنگ‌های دیگر اختصاص داده نشده است.

## ۵. رجیستری کامل 37 اتصال رسم‌شده

تمام ردیف‌های این جدول از نوع E1 هستند و مشخصات Stroke یکسان دارند. ستون مبدأ بر اساس هندسه واقعی اصلاح شده است؛ نام اولیه Vector در جدول ۵.۲ حفظ می‌شود. شناسه‌های Figma قابل کلیک هستند. Expand در ستون مبدأ عین فریم روی Canvas است؛ در مدل مفهومی ناوبری، Expand نمای اسکرول کامل صفحه میزبان است.

| # | مبدأ دقیق | Node مبدأ | مقصد دقیق | Node مقصد | Flow ID |
|---:|---|---|---|---|---|
| 1 | Home Page (Expand) | [`23115:55833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-55833) | Mission Page | [`23115:58748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58748) | [`23115:114442`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-114442) |
| 2 | Home Page (Expand) | [`23115:55833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-55833) | Mission Page - Quest | [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) | [`23115:114455`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-114455) |
| 3 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Surveys | [`23115:59027`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59027) | [`23115:69436`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69436) |
| 4 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Apps | [`23115:59110`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59110) | [`23115:69437`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69437) |
| 5 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - QA Testing | [`23115:59260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59260) | [`23115:69438`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69438) |
| 6 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Games | [`23115:59331`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59331) | [`23115:69439`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69439) |
| 7 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Platform | [`23115:60260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60260) | [`23115:69443`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69443) |
| 8 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - History | [`23115:60093`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60093) | [`23115:69442`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69442) |
| 9 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Mission Details Modal | [`23115:59539`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59539) | [`23115:69441`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69441) |
| 10 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Waiting for Confirmation Modal | [`23115:59745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59745) | [`23115:69450`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69450) |
| 11 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Reward Claimed | [`23115:59939`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59939) | [`23115:69451`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69451) |
| 12 | Mission Page (Expand) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | Mission Page - Claim All Result | [`23115:60052`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60052) | [`23115:69440`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69440) |
| 13 | Mission Page - Surveys (Expand) | [`23115:59068`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59068) | Mission Page - Survey Intro | [`23115:60478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60478) | [`23115:69449`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69449) |
| 14 | Mission Page - Survey Intro | [`23115:60478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60478) | Mission Page - Survey Question | [`23115:60562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60562) | [`23115:60894`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60894) |
| 15 | Mission Page - Survey Question | [`23115:60562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60562) | Mission Page - Survey - Leave Modal | [`23115:60646`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60646) | [`23115:60895`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60895) |
| 16 | Mission Page - Survey Question | [`23115:60562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60562) | Mission Page - Survey Completed | [`23115:60780`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60780) | [`23115:60896`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60896) |
| 17 | Mission Page - Survey Question | [`23115:60562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60562) | Mission Page - Survey Screened Out | [`23115:60859`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60859) | [`23115:60897`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60897) |
| 18 | Mission Page - Apps (Expand) | [`23115:59151`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59151) | Mission Page - Apps - Not Confirmed Modal | [`23115:59192`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59192) | [`23115:59258`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59258) |
| 19 | Mission Page - Apps (Expand) | [`23115:59151`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59151) | Mission Page - App Details | [`23115:60899`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60899) | [`23115:69446`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69446) |
| 20 | Mission Page - App Details (Expand) | [`23115:61081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61081) | Mission Page - App Details - Downloading | [`23115:60990`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60990) | [`23115:61264`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61264) |
| 21 | Mission Page - QA Testing (Expand) | [`23115:59295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59295) | Mission Page - QA Test Details | [`23115:61266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61266) | [`23115:69447`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69447) |
| 22 | Mission Page - QA Testing (Expand) | [`23115:59295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59295) | Mission Page - QA - Past Tests | [`23115:62009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62009) | [`23115:69444`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69444) |
| 23 | Mission Page - QA Test Details (Expand) | [`23115:61501`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61501) | Mission Page - QA Test Details - Full | [`23115:61380`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61380) | [`23115:61616`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61616) |
| 24 | Mission Page - QA Test Details - Full | [`23115:61380`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61380) | Mission Page - QA Test - Joined | [`23115:61418`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61418) | [`23115:61617`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61617) |
| 25 | Mission Page - QA Test - Joined | [`23115:61418`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61418) | Mission Page - QA - Report a Bug | [`23115:61619`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61619) | [`23115:69448`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69448) |
| 26 | Mission Page - QA - Report a Bug (Expand) | [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | Mission Page - QA - Known Issues | [`23115:61960`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61960) | [`23115:62097`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62097) |
| 27 | Mission Page - QA - Report a Bug (Expand) | [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | Mission Page - QA - Report Sent | [`23115:61747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61747) | [`23115:62098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62098) |
| 28 | Mission Page - QA - Report Sent | [`23115:61747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61747) | Mission Page - QA - My Reports | [`23115:61826`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61826) | [`23115:62099`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62099) |
| 29 | Mission Page - QA - My Reports | [`23115:61826`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61826) | Mission Page - QA - Report Details | [`23115:61864`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61864) | [`23115:62100`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62100) |
| 30 | Mission Page - Games (Expand) | [`23115:59369`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59369) | Mission Page - Games - Filter Modal | [`23115:59444`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59444) | [`23115:59536`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59536) |
| 31 | Mission Page - Games (Expand) | [`23115:59369`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59369) | Mission Page - Games - All Games | [`23115:59407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59407) | [`23115:59537`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59537) |
| 32 | Mission Page - Games (Expand) | [`23115:59369`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59369) | Mission Page - Quest | [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) | [`23115:69445`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69445) |
| 33 | Mission Page - Quest | [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) | Mission Page - Quest Completed | [`23115:62140`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62140) | [`23115:62220`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62220) |
| 34 | Mission Page - Platform (Expand) | [`23115:60302`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60302) | Mission Page - Platform - Invite Friends Modal | [`23115:60344`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60344) | [`23115:60475`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60475) |
| 35 | Mission Page - Platform (Expand) | [`23115:60302`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60302) | Mission Page - Platform - How It Works Modal | [`23115:60407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60407) | [`23115:60476`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60476) |
| 36 | Mission Page - History | [`23115:60093`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60093) | Mission Page - History - Filter Modal | [`23115:60146`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60146) | [`23115:60258`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60258) |
| 37 | Mission Page - Waiting for Confirmation Modal | [`23115:59745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59745) | Mission Page - Reward Claimed | [`23115:59939`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59939) | [`23115:60091`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60091) |

### ۵.۱. نمودار منطقی مسیرهای رسم‌شده

در نمودار، Expand با صفحه میزبان ادغام شده است، اما شناسه فریم اصلی فلش‌ها در رجیستری بالا محفوظ است. این ادغام تنها برای خوانایی است؛ QA Full، نتیجه‌ها و Modalها ادغام نشده‌اند. تنها یال‌های E1 نمایش داده می‌شوند. Claim Failed در این نمودار یال مستقل ندارد، اما در نمودار معنایی فصل ۵.۴ به خانواده نتیجه Claim تعلق دارد و نباید صفحه رهاشده تلقی شود.

```mermaid
flowchart TD
  Home[Home] --> Hub[Mission Hub]
  Home --> Quest[Quest]
  Hub --> S[Surveys]
  Hub --> A[Apps]
  Hub --> QA[QA Testing]
  Hub --> G[Games]
  Hub --> P[Platform]
  Hub --> H[History]
  Hub --> MD[Mission Details Modal]
  Hub --> W[Waiting for Confirmation Modal]
  Hub --> R[Reward Claimed]
  Hub --> CA[Claim All Result]
  S --> SI[Survey Intro]
  SI --> SQ[Survey Question]
  SQ --> SL[Survey Leave Modal]
  SQ --> SC[Survey Completed]
  SQ --> SO[Survey Screened Out]
  A --> AN[Not Confirmed Modal]
  A --> AD[App Details]
  AD --> DL[App Details Downloading]
  QA --> QD[QA Test Details]
  QA --> PT[Past Tests]
  QD --> QF[QA Test Details Full]
  QF --> QJ[QA Test Joined]
  QJ --> RB[Report a Bug]
  RB --> KI[Known Issues]
  RB --> RS[Report Sent]
  RS --> MR[My Reports]
  MR --> RD[Report Details]
  G --> GF[Games Filter Modal]
  G --> AG[All Games]
  G --> Quest
  Quest --> QC[Quest Completed]
  P --> IF[Invite Friends Modal]
  P --> HI[How It Works Modal]
  H --> HF[History Filter Modal]
  W --> R
  CF[Claim Failed — shared result variant, no dedicated E1]
```

### ۵.۲. اصلاح هندسی و قرارداد فاصله‌گذاری

در ممیزی دوم، ۳۷ Vector با مختصات مطلق رأس‌های ابتدا و انتها و Stroke Cap بررسی شدند: مبدأ CIRCLE_FILLED و مقصد ARROW_LINES. تمام مقصدها با نام Vector مطابق‌اند؛ ۳۲ مبدأ نیز مطابق‌اند. پنج مبدأ هندسی در جدول زیر از نام Vector متفاوت‌اند، اما در سطح صفحه منطقی همان مقصد/مبدأ را حفظ می‌کنند. فاصله رأس مبدأ تا نزدیک‌ترین فریم صحیح ۲۰ یا ۸۰ پیکسل است؛ این فاصله با فاصله میان دو فریم اشتباه نشود.

| Flow ID | مبدأ بر اساس نام Vector | مبدأ هندسی اصلاح‌شده | فاصله تا مبدأ هندسی |
|---|---|---|---:|
| [`23115:114442`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-114442) | [`23115:55710`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-55710) | [`23115:55833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-55833) | 80px |
| [`23115:61264`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61264) | [`23115:60899`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60899) | [`23115:61081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61081) | 20px |
| [`23115:61616`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61616) | [`23115:61266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61266) | [`23115:61501`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61501) | 20px |
| [`23115:62097`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62097) | [`23115:61619`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61619) | [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | 20px |
| [`23115:62098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62098) | [`23115:61619`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61619) | [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | 20px |

قرارداد چیدمان: هر ۱۰ جفت عادی/Expand در یک ردیف با فاصله افقی لبه‌به‌لبه ۲۰px قرار دارند. برای Claim Result نیز x=1042 و x=1464، عرض 402 و فاصله ۲۰px ثبت شد. فاصله ۵۸۰px در بسیاری از گروه‌های مراحل/مقصدها دیده می‌شود (مثلاً میان App Details Expand و Downloading). این یک شاهد طراحی است نه قاعده قطعی: حالت Keyboard ممکن است عمودی قرار گیرد؛ Survey Result نیز عمودی است؛ فلش میان دو وضعیت لزوماً Route جدید نیست. در Report Details فاصله عمودی Keyboard تا فریم پایه ۴۰px و در Report a Bug فاصله عمودی ۳۳۶px است. نزدیکی، نام، Section، ساختار لایه و محتوا باید با هم خوانده شوند.

### ۵.۳. رجیستری جامع خانواده صفحات و وضعیت‌ها (۴۸ فریم محصول)

شناسه‌های M/O در این فصل صرفاً شناسه تحلیلی گزارش‌اند، نه Node یا Route مصوب پروژه. نقطه شروع داخلی Mission، Section [`23115:58747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58747) و فریم [`23115:58748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58748) است؛ Expand آن [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) است. دو ورودی Home از خارج دامنه حفظ می‌شوند. فریم‌های عادی، Expand و Keyboard یک مقصد منطقی را نشان می‌دهند؛ وضعیت‌های محتوایی نیز بسته به خانواده مشترک‌اند. در مدل محافظه‌کارانه زیر ۲۴ گروه غیر Modal و ۸ Overlay مستقل داریم؛ Joined به دلیل داشبورد متفاوت جدا نگه داشته شده، ولی متعلق به خانواده دامنه QA Test است. این شمارش، تعداد Route اجرایی نیست. 

| شناسه تحلیلی | خانواده / نمای منطقی | فریم پایه | Expand پایه | سایر وضعیت‌ها و نمایش‌ها | رابطه / ورودی |
|---|---|---|---|---|---|
| M01 | Mission Hub | [`23115:58748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58748) | [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | — | ورودی Home؛ نقطه شروع داخلی Section 58747 |
| M02 | Surveys | [`23115:59027`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59027) | [`23115:59068`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59068) | — | Hub |
| M03 | Survey Intro | [`23115:60478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60478) | — | — | Surveys |
| M04 | Survey Question | [`23115:60562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60562) | — | — | Intro |
| M05 | Survey Result | [`23115:60780`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60780) | — | [`23115:60859`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60859): Screened Out | Question؛ دو فلش جداگانه، دو نتیجه شرطی |
| M06 | Apps | [`23115:59110`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59110) | [`23115:59151`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59151) | — | Hub |
| M07 | App Details | [`23115:60899`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60899) | [`23115:61081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61081) | [`23115:60990`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60990): Downloading; [`23115:61172`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61172): Downloading Expand | Apps؛ فریم پایه Installed؛ فلش 20 رابطه وضعیت را نشان می‌دهد |
| M08 | QA Testing | [`23115:59260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59260) | [`23115:59295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59295) | — | Hub |
| M09 | QA Test Details | [`23115:61266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61266) | [`23115:61501`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61501) | [`23115:61380`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61380): Full | QA Testing؛ Available / Full |
| M10 | QA Test Joined | [`23115:61418`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61418) | — | — | نمای پس از عضویت همان خانواده دامنه QA Test؛ جدا برای وضوح ناوبری |
| M11 | Report a Bug | [`23115:61619`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61619) | [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | [`23115:61683`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61683): Keyboard | Joined؛ یک فرم |
| M12 | Known Issues | [`23115:61960`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61960) | — | — | Report a Bug |
| M13 | Report Sent | [`23115:61747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61747) | — | — | Report a Bug؛ نتیجه ارسال |
| M14 | My Reports | [`23115:61826`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61826) | — | — | Report Sent |
| M15 | Report Details | [`23115:61864`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61864) | — | [`23115:61912`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61912): Keyboard | My Reports |
| M16 | Past Tests | [`23115:62009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62009) | — | — | QA Testing؛ Empty State |
| M17 | Games | [`23115:59331`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59331) | [`23115:59369`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59369) | — | Hub |
| M18 | All Games | [`23115:59407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59407) | — | — | Games؛ نمای فهرست/Tab جدا؛ قرارداد Route نامشخص |
| M19 | Quest | [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) | — | — | Home Expand و Games Expand |
| M20 | Quest Completed | [`23115:62140`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62140) | — | — | Quest؛ نمای نتیجه مستقل |
| M21 | Platform | [`23115:60260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60260) | [`23115:60302`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60302) | — | Hub |
| M22 | History | [`23115:60093`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60093) | — | — | Hub |
| M23 | Claim Result | [`23115:59939`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59939) | — | [`23115:60018`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60018): Claim Failed | Hub؛ مسیر مشترک موفق/ناموفق؛ فلش 37 نیز به نمونه موفق می‌رسد |
| M24 | Claim All Result | [`23115:60052`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60052) | — | — | Hub؛ نتیجه گروهی، مستقل از نتیجه تکی |

**Overlayها (Modalها)** — وجود لایه Modal و صفحه میزبان در پس‌زمینه بررسی شده است؛ دو Modal صفحه اصلی طبق توضیح کاربر هر دو مستقلاً روی Mission باز می‌شوند. آن‌ها را صرف تشابه قالب یک Modal واحد فرض نمی‌کنیم.

| شناسه تحلیلی | Modal | فریم | میزبان | وضعیت / موضوع |
|---|---|---|---|---|
| O01 | Mission Details Modal | [`23115:59539`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59539) | M01 | Ready to claim |
| O02 | Waiting for Confirmation Modal | [`23115:59745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59745) | M01 | Pending confirmation |
| O03 | Not Confirmed Modal | [`23115:59192`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59192) | M06 | Not confirmed |
| O04 | Games Filter Modal | [`23115:59444`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59444) | M17 | Filter |
| O05 | History Filter Modal | [`23115:60146`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60146) | M22 | Filter |
| O06 | Invite Friends Modal | [`23115:60344`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60344) | M21 | Invite |
| O07 | How It Works Modal | [`23115:60407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60407) | M21 | Explanation |
| O08 | Survey Leave Modal | [`23115:60646`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60646) | M04 | Leave confirmation |

**شواهد خانواده‌های محتوایی:**

| خانواده | شواهد زنده | تفسیر و حد اعتبار |
|---|---|---|
| Claim Result | Reward claimed / Couldn’t claim reward؛ Body: Header, Group, Spacer, CTA Section؛ فاصله ۲۰px | موفقیت و شکست یک مسیر طبق تأیید کاربر؛ E4؛ بدون افزودن Vector فرضی |
| App Details | چهار فریم، Body مشترک Header, Group, About this app, How it works؛ Installed through MyGame / Downloading · 17 / 38 MB | یک خانواده با ۲ وضعیت و ۲ نوع نمایش؛ E4؛ جهت زمانی دانلود از نام فلش استنباط قطعی نمی‌شود |
| QA Test | Join Test / Join Waitlist / You joined 2 days ago | Available و Full دو وضعیت جایگزین؛ Joined نمای بعد از عضویت، دارای داشبورد متفاوت؛ E4؛ شرط عضویت U |
| Survey Result | Thanks for your answers / Not a match this time؛ Body مشترک؛ More Surveys / Done | دو نتیجه جایگزین؛ E4 و دو فلش مستقل E1 |
| Report a Bug | فیلدها و Send Report در هر سه یکسان | یک فرم، عادی / Expand / Keyboard؛ E4 |
| Report Details | Status, Conversation, Chat Composer در دو فریم یکسان | یک صفحه، Keyboard جایگزین؛ E4 |
| Quest Completed / Report Sent / Claim All Result | قالب نتیجه مشابه ولی موجودیت و فرآیند متفاوت | با Claim Result یا فرم/جزئیات میزبان ادغام نشوند |

### ۵.۴. نقشه معنایی ناوبری و وضعیت‌ها

این نمودار از رجیستری E1 فصل ۵ و روابط E4 فصل ۵.۳ ساخته شده است. خط پیوسته مسیر رسم‌شده در سطح خانواده است؛ خط نقطه‌چین فقط عضویت در خانواده/رابطه معنایی است. Modalها مقصد Overlay روی میزبان هستند. یال‌های داخلی خانواده App Details و QA Test به عنوان تغییر نمایش/وضعیت در رجیستری E1 محفوظ‌اند و ترتیب اجباری اجرایی ایجاد نمی‌کنند.

```mermaid
flowchart TD
  Home --> Hub[Mission Hub]
  Home --> Q[Quest]
  Hub --> S[Surveys]
  S --> SI[Survey Intro]
  SI --> SQ[Survey Question]
  SQ --> SL[Leave Modal]
  SQ --> SR[Survey Result]
  SR -.-> SC[Completed]
  SR -.-> SO[Screened Out]
  Hub --> A[Apps]
  A --> AN[Not Confirmed Modal]
  A --> AD[App Details]
  AD -.-> AI[Installed]
  AD -.-> DL[Downloading]
  Hub --> QA[QA Testing]
  QA --> PT[Past Tests]
  QA --> QD[QA Test Details]
  QD -.-> AV[Available]
  QD -.-> FU[Full]
  FU --> QJ[Joined]
  QJ --> RB[Report a Bug]
  RB --> KI[Known Issues]
  RB --> RS[Report Sent]
  RS --> MR[My Reports]
  MR --> RD[Report Details]
  Hub --> G[Games]
  G --> GF[Filter Modal]
  G --> AG[All Games]
  G --> Q
  Q --> QC[Quest Completed]
  Hub --> P[Platform]
  P --> IF[Invite Friends Modal]
  P --> HI[How It Works Modal]
  Hub --> H[History]
  H --> HF[History Filter Modal]
  Hub --> MD[Mission Details Modal]
  Hub --> W[Waiting for Confirmation Modal]
  Hub --> CR[Claim Result]
  W --> CR
  CR -.-> OK[Reward Claimed]
  CR -.-> FAIL[Claim Failed]
  MD -.-> CR
  Hub --> CA[Claim All Result]
```

توضیح: یال MD نقطه‌چین به CR بر اساس CTA و معنای نتیجه است، نه Vector مستقل. یال Waiting به CR از فلش واقعی ۳۷ به نمونه موفق حاصل شده؛ این به معنای تأیید ورود مستقیم به شکست از Waiting نیست. FU → QJ همان فلش ۲۴ است؛ شرط عضویت و گذار مستقیم از Available به Joined مشخص نیست. نمودار همه Expand و Keyboardها را در خانواده میزبان جذب کرده است؛ شناسه‌های دقیق در رجیستری محفوظ‌اند.

## ۶. شناسنامه شاخه‌ها و تحلیل مسیرها

در این فصل ابتدا تمام فریم‌های محصول با نام و اندازه ثبت شده‌اند و سپس شواهد ساختاری و ابهام‌های رفتاری هر شاخه آمده‌اند. جزئیات نمایشی از گزارش اولیه با زبان اصلی حفظ شده تا اصطلاحات دقیق طراحی از بین نروند. هر جا محتوای داخل Instance هنوز خوانده نشده، نباید فهرست بلوک‌ها را کامل تلقی کرد.

### ۶.1. Mission Hub — مرکز مأموریت

Home → Mission Page. From the expanded hub the player can open any of the ten destinations in arrows 3–12.

The viewport [`23115:58748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58748) (402×874) and the expand [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) (402×2188.5) are one screen. Blocks: Hero Carousel Slider, Sponsored quest · AD (card instance "8 Ball Pool"), Mission Categories, Mission and Quest. Copy on the page: title Mission, "Sponsored quest", "Why this ad?". Category cards:

| Card | Counts on the card |
|---|---|
| Games | 4 · 12 missions · 2 quest |
| Apps | 11 apps · 4 steps |
| Platform | 32 missions · 8 quest |
| QA Testing | 1 out of 3 |
| Surveys | 2 · 11 out of 58 |

Section: Mission · Main page [`23115:58747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58747).

#### شواهد تکمیلی صفحه اصلی

| لایه (فریم عادی) | شناسه | اندازه | توضیح |
|---|---|---|---|
| App Bar Container | [`23115:58752`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58752) | 402×64 | Header مشترک |
| Hero Carousel Slider | [`23115:58754`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58754) | 402×279.5 | عنوان، کارت فشرده و Pagination |
| Game Compact Card | [`23115:58759`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58759) | 370×180 | یک کارت Carousel |
| Pagination | [`23115:58760`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58760) | 370×7.5 | یک Active و دو Indicator |
| Sponsored quest · AD | [`23115:58764`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58764) | 402×354 | 8 Ball Pool، AD Badge و Why this ad? |
| Why this ad? — Text Button | [`23115:58769`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58769) | 91×36 | مقصد مشخص نشده |
| Mission Categories | [`23115:58773`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58773) | 402×572 | پنج کارت در سه ردیف |
| Games Category Card | [`23115:58775`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58775) | 179×182 | Badge، Line Progress، Token/Point |
| Apps Category Card | [`23115:58794`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58794) | 179×182 | Pie Progress، Line Progress، Token/Point |
| Platform Category Card | [`23115:58812`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58812) | 370×146 | کارت تمام‌عرض، پاداش و پیشرفت |
| QA Category Card | [`23115:58830`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58830) | 179×188 | شمارش out of، Line Progress، پاداش |
| Surveys Category Card | [`23115:58846`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58846) | 179×188 | Badge، شمارش out of، پاداش |
| Mission and Quest اول | [`23115:58865`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58865) | 402×411.5 | Section Header، Game Card 312px و Pagination |
| Mission and Quest دوم | [`23115:58873`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58873) | 402×373.5 | Section Header، Game Card 274px و Pagination |
| Navigation Bar | [`23115:58882`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58882) | 402×68 | Footer |

دو بلوک مستقل Mission and Quest وجود دارد؛ گزارش اولیه آن‌ها را در یک نام عمومی خلاصه کرده بود. Tour آن‌ها را به عنوان Ready to claim و Waiting for confirmation معرفی می‌کند؛ نگاشت دقیق هر Instance به عنوان UI هنوز نیازمند خواندن داخلی است. پنج دسته به مقصدهای ثبت‌شده در رجیستری وصل‌اند؛ Trigger داخلی هر فلش هنوز دقیقاً احراز نشده است. Sponsored Quest، Why this ad?، Carousel و Navigation Bar مقصدهای قابل تأیید در این رجیستری ندارند. 6 مرحله آموزش Hub در فصل ۷ ثبت شده است.

### ۶.2. Surveys — نظرسنجی‌ها

Hub → Surveys → Survey Intro → Survey Question. From the question, three endings: Leave, Completed, Screened Out. No arrow returns from those three.

| Frame | Node | Size | On the frame |
|---|---|---|---|
| Mission Page - Surveys | [`23115:59027`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59027) | 402×874 | Title Surveys. "5 surveys". Campaign "Your voice counts", 2 days left. "Finish 3 surveys, get +5 platform Tokens extra". Blocks: Campaign Banner, In progress, Waiting for review, New for you, Full. |
| Mission Page - Surveys (Expand) | [`23115:59068`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59068) | 402×2267.5 | Same screen, full scroll. Arrow 13 leaves this frame. |
| Mission Page - Survey Intro | [`23115:60478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60478) | 402×874 | Questions 10. Time about 5 min. "Who gets your answers": Puzzle Partner. Not a match +10. Blocks: Before you start, CTA. |
| Mission Page - Survey Question | [`23115:60562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60562) | 402×874 | "How often do you play puzzle games?" Answers: Every day, A few times a week, A few times a month, Rarely or never. Balance 5,325 pts and 20,000 IRR. |
| Mission Page - Survey - Leave Modal | [`23115:60646`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60646) | 402×874 | "Leave this survey?" Answers saved for 30 minutes. Answered 2 of 8. Spot held until 10:52. The question stays behind the sheet. |
| Mission Page - Survey Completed | [`23115:60780`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60780) | 402×874 | "Thanks for your answers". Survey Gaming habits. Questions 8 / 8. Time 4 min. Tokens +5. |
| Mission Page - Survey Screened Out | [`23115:60859`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60859) | 402×874 | "Not a match this time". The body begins "You still get a small reward for your ti". |

Section of the list: Mission · Surveys [`23115:59026`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59026). Section of the survey: Mission · Surveys › Survey [`23115:60477`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60477).

#### شواهد تکمیلی و مسیرهای نامشخص

| گروه در Surveys Expand | نمونه‌های UI زنده | Nodeهای نمونه |
|---|---|---|
| In progress | Gaming habits | [`23115:59091`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59091) |
| Waiting for review | Shop experience | [`23115:59094`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59094) |
| New for you | Puzzle games / New game ideas / Mobile data habits | [`23115:59097`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59097) / [`23115:59098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59098) / [`23115:59099`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59099) |
| Full | New games feedback | [`23115:59102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59102) |

دکمه کوچک صفحه Expand ([`23115:59078`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59078)) با موضوع Filter در Tour همخوانی دارد (E2/E3)، اما Modal اختصاصی Surveys Filter در فهرست فریم‌ها دیده نشده است. Survey Intro دکمه Medium Fill Button ([`23115:60555`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60555)) دارد؛ مسیر Intro → Question رسم شده، نام دقیق و واکنش دکمه هنوز مستقل تأیید نشده است. سه مقصد Question رسم شده‌اند؛ Leave یک Overlay روی Question است و دو نمای دیگر نتیجه‌های شرطی یک خانواده هستند؛ Leave Modal، Completed و Screened Out یال خروجی ندارند. ادامه نظرسنجی قبلی، Next Question، Resume، خروج قطعی، انقضا و بازگشت به فهرست نیازمند تعیین تکلیف‌اند. وجود یک فریم Question برای تمام سؤالات، مجوز فرض کردن Routeهای مجزا نیست. متن گزارش اولیه درباره 10 سؤال در Intro و 8 سؤال در سایر نماها یک نمونه ناسازگاری ظاهری در داده‌های نمایشی است؛ نباید به عنوان تعداد ثابت سؤال در محصول استفاده شود. 9 فریم آموزشی در دو جریان Surveys و Survey Intro ثبت شده‌اند.

### ۶.3. Apps — اپلیکیشن‌ها

Hub → Apps → App Details family, or Not Confirmed Modal. Arrow 20 connects the Installed example to the Downloading example; it documents a state relationship, not a compulsory navigation order.

| Frame | Node | Size | On the frame |
|---|---|---|---|
| Mission Page - Apps | [`23115:59110`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59110) | 402×874 | Title Apps. "4 apps · 11 steps". Campaign Autumn Boost, ends 7 Nov. "+50% Points on every Partner App step". Blocks: Ready to claim, Your apps, New apps, Already installed. |
| Mission Page - Apps (Expand) | [`23115:59151`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59151) | 402×2375.5 | Same screen, full scroll. Arrows 18 and 19 leave this frame. |
| Mission Page - Apps - Not Confirmed Modal | [`23115:59192`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59192) | 402×874 | "Not confirmed yet". The body begins "Quick Taxi didn’t confirm your sign up". The apps list stays behind the sheet. |
| Mission Page - App Details | [`23115:60899`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60899) | 402×874 | About this app. Developer Partner Co. Version 2.4. Size 38 MB. Steps 4. Blocks: About this app, How it works. Installed through MyGame · 30 Oct; Ready to claim; Claim Reward. |
| Mission Page - App Details (Expand) | [`23115:61081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61081) | 402×1324 | Same installed details, full scroll. Arrow 20 geometrically starts here. |
| Mission Page - App Details - Downloading | [`23115:60990`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60990) | 402×874 | Same details composition, downloading state: Downloading · 17 / 38 MB; Unlocks after install; Cancel Download. Arrow 20 ends here. |
| Mission Page - App Details - Downloading (Expand) | [`23115:61172`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61172) | 402×1324 | Full scroll of the downloading state. No arrow leaves it. |

List section: Mission · Apps [`23115:59109`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59109). Details section: Mission · Apps › App Details [`23115:60898`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60898).

#### شواهد تکمیلی و مسیرهای نامشخص

| گروه در Apps Expand | نمونه‌های UI زنده | Nodeهای نمونه |
|---|---|---|
| Ready to claim | Partner App | [`23115:59174`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59174) |
| Your apps | Partner App / Quick Taxi | [`23115:59177`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59177) / [`23115:59178`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59178) |
| New apps | Book Club Reader / Fit Steps | [`23115:59181`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59181) / [`23115:59182`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59182) |
| Already installed | Music Box | [`23115:59185`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59185) |

Not Confirmed Modal دارای Instanceهای `You have 1 retry left` ([`23115:59216`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59216))، `Still stuck? Send us a ticket` ([`23115:59217`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59217)) و CTA Section ([`23115:59218`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59218)) است. این‌ها شواهد UI برای Retry و پشتیبانی‌اند، نه اتصال رسم‌شده. App Details در How it works شامل `Download right here or open the web app` ([`23115:60981`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60981)) است. بنابراین امکان دانلود یا Web App در محتوای طراحی مطرح است؛ مقصد عملیاتی Web App، شرط پایان دانلود و نصب، خطای دانلود، Claim، Retry و ارسال Ticket رسم نشده است؛ دو حالت Installed و Downloading در خانواده App Details واقعاً وجود دارند. Filter در Tour وجود دارد اما مقصد اختصاصی فیلتر Apps در این Section شناسایی نشده است. در کارت Hub تعداد 11 apps / 4 steps و در Apps عنوان 4 apps / 11 steps دیده می‌شود؛ این اختلاف نمونه UI باید با طراح یا داده سرور روشن شود. آموزش: Apps شش مرحله و App Details سه مرحله.

### ۶.4. QA Testing — تست و گزارش خطا

Hub → QA Testing. From the expanded list: Test Details, or Past Tests.

Drawn: Test Details → Full → Joined → Report a Bug. Semantically, Available and Full are alternative states; Joined is the post-membership view, not a mandatory step after Full. From the report form: Known Issues, or Report Sent → My Reports → Report Details.

| Frame | Node | Size | On the frame |
|---|---|---|---|
| Mission Page - QA Testing | [`23115:59260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59260) | 402×874 | Title QA Testing. "3 tests open". Campaign Bug Hunt week, 4 days left. "Critical bugs pay at least +100 pts this week". Blocks: Open tests, Your tests. |
| Mission Page - QA Testing (Expand) | [`23115:59295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59295) | 402×1759.5 | Same screen, full scroll. Arrows 21 and 22 leave this frame. |
| Mission Page - QA Test Details | [`23115:61266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61266) | 402×874 | How you earn. Minimum reward +40. Each confirmed bug at least +25. Critical or important bug: bonus by developer. Finishing bonus +5. Max confirmed bugs paid 10. Blocks: How you earn, What to test, Rules, Who can join, CTA. |
| Mission Page - QA Test Details (Expand) | [`23115:61501`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61501) | 402×1170 | Same available details, full scroll. Arrow 23 geometrically starts here. |
| Mission Page - QA Test Details - Full | [`23115:61380`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61380) | 402×874 | How you earn, then What to test; Join Waitlist (capacity full). Arrow 23 ends here and arrow 24 leaves it. |
| Mission Page - QA Test - Joined | [`23115:61418`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61418) | 402×874 | Your earnings. Minimum +50 ready. Confirmed bugs 1 × 30 = +30 ready. Critical bug bonus +70 ready. Under review: 1 report. Ready to claim. My reports · 2. |
| Mission Page - QA - Report a Bug | [`23115:61619`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61619) | 402×874 | How bad is it? Added automatically. Blocks: How bad is it?, Added automatically, CTA. |
| Mission Page - QA - Report a Bug (Expand) | [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | 402×1166 | Same form, full scroll. Arrows 26 and 27 geometrically start here. |
| Mission Page - QA - Report a Bug · Keyboard | [`23115:61683`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61683) | 402×874 | Same form with the keyboard open. |
| Mission Page - QA - Known Issues | [`23115:61960`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61960) | 402×874 | Reported by other players. "Don't see your bug?" |
| Mission Page - QA - Report Sent | [`23115:61747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61747) | 402×874 | "Report sent". "Nova Games will review it within 3 days". Report "Level 7 can't be finished". Severity "Blocks progress". Test Grabby Crab beta. Sent 17 Nov 2026 · 10:23. |
| Mission Page - QA - My Reports | [`23115:61826`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61826) | 402×874 | "My reports". Grabby Crab beta · 6 reports. Blocks: Tabs, Group. |
| Mission Page - QA - Report Details | [`23115:61864`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61864) | 402×874 | Blocks: Status, Conversation. |
| Mission Page - QA - Report Details · Keyboard | [`23115:61912`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61912) | 402×874 | Same details with the keyboard open. |
| Mission Page - QA - Past Tests | [`23115:62009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62009) | 402×874 | Past-tests list. Arrow 22 ends here. |

List section: Mission · QA Testing [`23115:59259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59259). Test section: Mission · QA Testing › Test Details [`23115:61265`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61265). Reports section: Mission · QA Testing › Test Details › Reports [`23115:61618`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61618).

#### شواهد تکمیلی — سه زیربخش مستقل

**فهرست:** Open tests شامل Grabby Crab beta ([`23115:59318`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59318))، Partner App checkout ([`23115:59319`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59319)) و Railway Canyon UI refresh ([`23115:59320`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59320)) و Your tests شامل Dome Keeper playtest ([`23115:59323`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59323)) در Expand است. Past Tests در فریم [`23115:62009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62009) دارای Empty State واقعی `No past tests yet` ([`23115:62025`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62025)) است؛ گزارش اولیه فقط آن را فهرست تست گذشته معرفی کرده بود.

**Test Details / Joined:** یال Details → Full → Joined رسم شده؛ متن Join Test در نمای پایه و Join Waitlist در Full، وضعیت ظرفیت را روشن می‌کند؛ شرط دقیق عضویت اثبات نشده و نباید از آن نتیجه گرفت کاربر در ظرفیت تکمیل‌شده می‌تواند عضو شود. Joined داشبورد تست است و علاوه بر درآمد، امکان مدیریت گزارش‌ها دارد. شواهد: Ready to claim ([`23115:61474`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61474))، Small Fill Button ([`23115:61481`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61481))، CTA Section ([`23115:61482`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61482))، My reports · 2 ([`23115:61483`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61483)) و دو گزارش ([`23115:61493`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61493)، [`23115:61494`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61494)). Tour از Claim، Open Build، Report a Bug، My Reports و Known Issues یاد می‌کند. فقط مسیر Joined → Report a Bug از این مجموعه رسم شده است. مقصد Claim، Open Build و دسترسی مستقیم Joined → My Reports / Known Issues نیازمند تأیید است.

**Report a Bug:**

| فیلد/کنترل | Node ID |
|---|---|
| Text Field · Title | [`23115:61635`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61635) |
| Text Field · Where did it happen? | [`23115:61636`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61636) |
| Severity / Filter Tabs | [`23115:61646`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61646) |
| Chip · Crash / Blocks progress / Wrong reward / Visual / Other | [`23115:61647`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61647) / [`23115:61648`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61648) / [`23115:61649`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61649) / [`23115:61650`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61650) / [`23115:61651`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61651) |
| Steps to reproduce | [`23115:61661`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61661) |
| Expected result | [`23115:61662`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61662) |
| Actual result | [`23115:61663`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61663) |
| Screenshot or video | [`23115:61664`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61664) |
| Added automatically / Details Card | [`23115:61668`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61668) / [`23115:61674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61674) |
| Medium Fill Button | [`23115:61676`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61676) |

Report a Bug → Known Issues و Report a Bug → Report Sent هر دو رسم شده‌اند. Known Issues دارای Search ([`23115:61976`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61976)) و CTA ([`23115:62002`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62002)) است؛ برگشت مستقیم به Report a Bug رسم نشده است. اعتبارسنجی فرم و File Picker/Attachment خارج از شواهد قطعی‌اند.

**My Reports:** چهار Chip وضعیت All ([`23115:61838`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61838))، Confirmed ([`23115:61839`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61839))، Under review ([`23115:61840`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61840)) و Needs info ([`23115:61841`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61841)) و شش گزارش نمونه وجود دارند: Crash on level 12 restart، Music keeps playing after quit، Coins not added after ad، Level 7 can’t be finished، Wrong font on settings page و Shop prices overlap on small phones ([`23115:61852`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61852) تا [`23115:61857`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61857)). مسیر My Reports → Report Details رسم شده است.

**Report Details:** Status شامل Sent ([`23115:61891`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61891))، Under review ([`23115:61892`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61892))، Needs more info ([`23115:61893`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61893)) و Confirmed or closed ([`23115:61894`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61894)) است. Conversation شامل Message · Nova Games ([`23115:61904`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61904)) و Chat Composer ([`23115:61905`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61905)) است. ارسال پیام و پیوست، رفتار Keyboard و چرخه بررسی گزارش نیازمند مشخصات عملکردی‌اند. 32 فریم آموزشی در 8 جریان QA وجود دارد؛ این بزرگ‌ترین شاخه آموزشی Mission است.

### ۶.5. Games & Quest — بازی و زنجیره مأموریت

Hub → Games. From the expanded Games list: Filter, All Games, or Quest. Home also opens Quest directly. Quest → Quest Completed.

| Frame | Node | Size | On the frame |
|---|---|---|---|
| Mission Page - Games | [`23115:59331`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59331) | 402×874 | Title Games. "12 missions · 2 quests". Campaign Double Points weekend, 1d 6h left. "2× Points on Railway Canyon and Oh, Snack! missions". Blocks: Tabs, Your games, Suggested for you. |
| Mission Page - Games (Expand) | [`23115:59369`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59369) | 402×2317.5 | Same screen, full scroll. Arrows 30, 31 and 32 leave this frame. |
| Mission Page - Games - Filter Modal | [`23115:59444`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59444) | 402×874 | "Game Missions Filter". "Show only the missions you want." Mission Type, Status, Reward. The Games list stays behind the sheet. |
| Mission Page - Games - All Games | [`23115:59407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59407) | 402×874 | "8 games have missions now". Block: Games with missions. |
| Mission Page - Quest | [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) | 402×874 | Block: Steps. Arrows 2 and 32 end here. Arrow 33 leaves it. |
| Mission Page - Quest Completed | [`23115:62140`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62140) | 402×874 | "Quest completed". Railway Canyon Master, all 5 steps. Steps 5 / 5. Tokens +80. Completed 17 Nov 2026 · 18:20. |

Games section: Mission · Games [`23115:59330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59330). Quest section: Mission · Games › Quest [`23115:62101`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62101).

#### شواهد تکمیلی — Games، All Games و Quest

Your games شامل Railway Canyon ([`23115:59394`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59394))، Letter Burp ([`23115:59395`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59395)) و Oh, Snack! ([`23115:59396`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59396)) است؛ Suggested for you شامل Grabby Crab ([`23115:59399`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59399)) و 8 Ball Pool ([`23115:59400`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59400)) است. All Games هشت Instance ([`23115:59430`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59430) تا [`23115:59437`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59437)) دارد: Backgammon، Chess، Grabby Crab، Letter Burp، Oh, Snack!، Poker، Railway Canyon، 8 Ball Pool. Tabs در Games ([`23115:59391`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59391)) و All Games ([`23115:59419`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59419)) وجود دارند؛ یال Games → All Games رسم شده و بازگشت تب مقابل صریح نیست.

Games Filter Modal گروه‌های Mission Type، Status و Reward دارد؛ CTA Section [`23115:59499`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59499) ثبت شده است. Apply/Reset/Close هنوز در سطح رفتار تأیید نشده‌اند. Tour، Quests، Daily missions و Weekly missions را توضیح می‌دهد، اما این بلوک‌ها در سطح اول Metadata Games به صورت مجزا دیده نشدند؛ احتمال حضور درون کارت‌ها نیازمند بررسی Instance است.

| مرحله Quest Railway Canyon | Node |
|---|---|
| Play Railway Canyon once | [`23115:62129`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62129) |
| Score 300 in one game | [`23115:62130`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62130) |
| Score 1,000 in one game | [`23115:62131`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62131) |
| Play 5 games in one day | [`23115:62132`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62132) |
| Finish in the top 100 this week | [`23115:62133`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62133) |

Quest از Home Expand و Games Expand ورودی دارد و یک مقصد مشترک با شناسه [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) است. Quest → Quest Completed رسم شده؛ مقصد انتخاب بازی در All Games، اجرای بازی برای مرحله Quest، Claim Mission و How it works نامشخص است. 14 فریم آموزشی در سه جریان Games، All Games و Quest وجود دارد.

### ۶.6. Platform — مأموریت‌های پلتفرم

Hub → Platform. From the expanded list: Invite Friends, or How It Works.

| Frame | Node | Size | On the frame |
|---|---|---|---|
| Mission Page - Platform | [`23115:60260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60260) | 402×874 | Title Platform. "MyGame missions and quests". Campaign Autumn Cup, ends 10 Nov. "Buy any Coin pack or invite a friend, get double platform Tokens". Blocks: Quest, Daily (resets in 9 h), Weekly (resets Monday), One-time, Claimed today. |
| Mission Page - Platform (Expand) | [`23115:60302`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60302) | 402×2723.5 | Same screen, full scroll. Arrows 34 and 35 leave this frame. |
| Mission Page - Platform - Invite Friends Modal | [`23115:60344`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60344) | 402×874 | "Invite friends". The body begins "You both get rewards when your friend pl". |
| Mission Page - Platform - How It Works Modal | [`23115:60407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60407) | 402×874 | "How missions work". The body begins "Rewards land in your balance as soon as". |

Section: Mission · Platform [`23115:60259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60259).

#### شواهد تکمیلی

| بلوک Platform Expand | Node | نمونه UI |
|---|---|---|
| Quest | [`23115:60323`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60323) | New player journey ([`23115:60325`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60325)) |
| Daily | [`23115:60326`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60326) | Daily missions ([`23115:60328`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60328)) |
| Weekly | [`23115:60329`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60329) | Login streak ([`23115:60331`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60331)) |
| One-time | [`23115:60332`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60332) | One-time missions ([`23115:60334`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60334)) |
| Claimed today | [`23115:60335`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60335) | Claimed today ([`23115:60337`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60337)) |

Invite Friends Modal دارای Details Card ([`23115:60366`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60366)) و CTA Section ([`23115:60367`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60367)) است. How It Works Modal شامل توضیحات زمان Reset روزانه، بازی‌های داخل MyGame، تأیید شریک در 48 ساعت و Claim پیش از انقضا ([`23115:60430`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60430) تا [`23115:60433`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60433)) و CTA ([`23115:60434`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60434)) است. مسیر انتخاب New player journey، خرید Coin Pack، Share/Copy دعوت، Claim و Filter و مقصدهای خارجی هنوز نامشخص‌اند. Tour دارای مرحله Ready to claim است، ولی چنین بلوک مستقلی در سطح اول Platform Expand پیدا نشده؛ احتمال قرارگیری درون Instance یا اختلاف طراحی وجود دارد. آموزش Platform هشت مرحله است.

### ۶.7. History — تاریخچه

Hub → History → Filter.

| Frame | Node | Size | On the frame |
|---|---|---|---|
| Mission Page - History | [`23115:60093`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60093) | 402×874 | Title History. Segments: All Missions, This Month, Today, Earlier. Blocks: Filter Check Boxes, Today, Earlier. |
| Mission Page - History - Filter Modal | [`23115:60146`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60146) | 402×874 | "Mission History Filter". "You can sort your missions." Status, Category, Date. |

Section: Mission · History [`23115:60092`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60092).

#### شواهد تکمیلی

History دارای Small Button ([`23115:60102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60102)) و Filter Check Boxes ([`23115:60103`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60103)) است. در Filter Modal، گروه‌های Status، Category، Date و CTA Section ([`23115:60206`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60206)) مشاهده شده‌اند. نمونه‌های فهرست شامل Finish 5 Letter Burp levels ([`23115:60124`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60124))، Install Partner App ([`23115:60136`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60136)) و Gaming habits survey ([`23115:60138`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60138)) است. Tour حذف فیلتر فعال با × و وضعیت سوابق را توضیح می‌دهد. تنها یال رسم‌شده History → Filter Modal است؛ اعمال/حذف فیلتر، بازگشت و امکان بازکردن جزئیات سابقه مشخص نشده‌اند. آموزش History چهار مرحله است.

### ۶.8. Details & Claim — جزئیات و دریافت پاداش

The hub has four explicit E1 destinations. Mission Details Modal and Waiting for Confirmation Modal both open over the Mission hub (user-confirmed). Reward Claimed and Claim Failed are two alternative result frames on the same claim path (E4); only the success example has a dedicated E1 arrow. Claim All Result is a distinct bulk result. Arrow 37 from Waiting to Reward Claimed is drawn; its sample entities differ.

| Frame | Node | Size | On the frame | Arrows |
|---|---|---|---|---|
| Mission Page - Mission Details Modal | [`23115:59539`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59539) | 402×874 | "Finish 5 Letter Burp levels". Weekly mission · Letter Burp. Progress 5 / 5 levels. Type Weekly. Claim before Mon 00:00 · 3d 6h left. "Letter Burp games played in MyGame". | 9 arrives. None leaves. |
| Mission Page - Waiting for Confirmation Modal | [`23115:59745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59745) | 402×874 | "Install Partner App". "Partner App is confirming your install". Usually a few minutes. At most 48 hours. | 10 arrives. 37 leaves. |
| Mission Page - Reward Claimed | [`23115:59939`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59939) | 402×874 | "Reward claimed". +60 points and +25 tokens. Mission "Finish 5 Letter Burp levels". Type Weekly. Tokens +25. Claimed 17 Nov 2026 · 10:42. | 11 and 37 arrive. None leaves. |
| Mission Page - Claim Failed | [`23115:60018`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60018) | 402×874 | "Couldn't claim reward". "Nothing was added. Your reward is still waiting for you." Back / Try Again. | No dedicated E1; shares the Claim Result path with Reward Claimed (E4). |
| Mission Page - Claim All Result | [`23115:60052`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60052) | 402×874 | "3 rewards claimed". "1 reward couldn't be claimed." | 12 arrives. None leaves. |

Section: Mission · Details & Claim [`23115:59538`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59538).

#### شواهد تکمیلی

| فریم | کنترل / شاهد UI |
|---|---|
| Mission Details Modal | CTA Section [`23115:59607`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59607) |
| Waiting for Confirmation Modal | Installed through MyGame · 30 Oct [`23115:59768`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59768)؛ CTA [`23115:59801`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59801) |
| Reward Claimed | CTA [`23115:60011`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60011) |
| Claim Failed | CTA [`23115:60045`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60045) |
| Claim All Result | نمونه Claim موفق [`23115:60079`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60079)؛ نمونه Claim ناموفق [`23115:60081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60081)؛ CTA [`23115:60083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60083) |

Mission Hub به چهار فریم یال E1 دارد. دو Modal جزئیات مأموریت و انتظار تأیید، مستقل روی همان صفحه اصلی باز می‌شوند (تأیید کاربر) و Route مستقل نیستند؛ لازم نیست آن‌ها را یک Modal واحد فرض کنیم. Claim Failed و Reward Claimed یک خانواده نتیجه با مسیر ورود مشترک هستند (E4): موفقیت و شکست. فاصله افقی ۲۰px، ابعاد 402×874 و ساختار Body یکسان، این رابطه را تقویت می‌کنند. Reward Claimed دارای Back to Missions و Claim Failed دارای Back / Try Again است. Claim All Result نتیجه جداگانه دریافت گروهی، با Retry Failed / Done است. اتصال مستقیم از دکمه Claim Reward در Mission Details به خانواده نتیجه از نظر معنایی قابل استنباط است (E2/E4)، اما Vector مستقل برای آن ثبت نشده است. فلش ۳۷ از Waiting for Confirmation به Reward Claimed واقعی است؛ مثال مبدأ Partner App و مثال مقصد Letter Burp است، بنابراین استمرار همان داده یا شرط خودکار دریافت پاداش از آن نتیجه نمی‌شود. مقصد دقیق Retry و مسیر Claim از سایر شاخه‌ها همچنان U است. آموزش اختصاصی Details & Claim مشاهده نشده است.

## ۷. سیستم آموزشی Tour — ساختار و اتصال به صفحه میزبان

Tour یک لایه آموزش روی صفحه میزبان است، نه 82 صفحه ناوبری مستقل. در Sectionهای آموزشی 18 سری شماره‌گذاری‌شده وجود دارد. نام مرحله و شواهد Step Wizard ترتیب را مشخص می‌کند؛ فلش Flow Arrow بین مراحل مشاهده نشده است. جمع انتقال‌های ترتیبی مفهومی بین مراحل 64 است (82−18)، اما هیچ‌کدام به‌عنوان یال E1 ثبت نمی‌شوند.

ساختار واقعی لایه‌های آموزشی: `Tour On` (402×874)، `Tour Focus Ring` (Instance)، `Tour-Tip` (Frame)، `Step Wizard` و Instanceهای Step، و `Tour-Tip Arrow` (Vector). در نمونه‌ها تا 13 جایگاه Step تعریف شده و مراحل اضافی مخفی هستند. همه 82 مرحله دارای Focus Ring، Tip و Arrow در Metadata زنده‌اند. جایگاه و ابعاد Focus Ring و Tip در پیوست هندسی آمده است. هندسه Highlight، به تنهایی اتصال به Node دقیق داخل صفحه میزبان را اثبات نمی‌کند. کنترل‌های ورود، Next، Previous، Skip، Finish، اجرای مجدد، اسکرول خودکار، ذخیره وضعیت و نمایش اولین ورود هنوز اجرایی تأیید نشده‌اند.

### ۷.۱. نگاشت آموزشی به فریم میزبان

| جریان | فریم میزبان (نگاشت نام/محتوا) | تعداد | آغاز | پایان |
|---|---|---:|---|---|
| Mission Hub | [`23115:58748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58748) / Expand [`23115:58887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58887) | 6 | [`23115:62222`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62222) | [`23115:63057`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63057) |
| History | [`23115:60093`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60093) | 4 | [`23115:63225`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63225) | [`23115:63468`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63468) |
| Games All Games | [`23115:59407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59407) | 3 | [`23115:63550`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63550) | [`23115:63680`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63680) |
| Games | [`23115:59331`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59331) / Expand [`23115:59369`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59369) | 8 | [`23115:63745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63745) | [`23115:64207`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64207) |
| Quest | [`23115:62102`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62102) | 3 | [`23115:64274`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64274) | [`23115:64406`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64406) |
| App Details | [`23115:60899`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60899) / Expand [`23115:61081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61081) | 3 | [`23115:64473`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64473) | [`23115:64711`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64711) |
| Survey Intro | [`23115:60478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60478) | 3 | [`23115:64831`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64831) | [`23115:65055`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65055) |
| Surveys | [`23115:59027`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59027) / Expand [`23115:59068`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59068) | 6 | [`23115:65168`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65168) | [`23115:65478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65478) |
| Apps | [`23115:59110`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59110) / Expand [`23115:59151`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59151) | 6 | [`23115:65541`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65541) | [`23115:65886`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65886) |
| QA Testing | [`23115:59260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59260) / Expand [`23115:59295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59295) | 5 | [`23115:65956`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65956) | [`23115:66208`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66208) |
| Platform | [`23115:60260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60260) / Expand [`23115:60302`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60302) | 8 | [`23115:66272`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66272) | [`23115:66762`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66762) |
| QA Test Details | [`23115:61266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61266) / Expand [`23115:61501`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61501) | 5 | [`23115:66833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66833) | [`23115:67401`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67401) |
| QA Test Joined | [`23115:61418`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61418) | 5 | [`23115:67543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67543) | [`23115:67987`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67987) |
| Report a Bug | [`23115:61619`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61619) / Expand [`23115:62032`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62032) | 6 | [`23115:68099`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68099) | [`23115:68559`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68559) |
| My Reports | [`23115:61826`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61826) | 3 | [`23115:68651`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68651) | [`23115:68783`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68783) |
| Report Details | [`23115:61864`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61864) | 4 | [`23115:68849`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68849) | [`23115:69077`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69077) |
| Known Issues | [`23115:61960`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61960) | 3 | [`23115:69153`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69153) | [`23115:69307`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69307) |
| Past Tests | [`23115:62009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62009) | 1 | [`23115:69384`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69384) | [`23115:69384`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69384) |
| **جمع** | | **82** | | |

### ۷.۲. رجیستری تمام مراحل آموزشی

عنوان و متن انگلیسی از سند ورودی حفظ شده‌اند. ترتیب و شناسه فریم‌ها از Metadata زنده تطبیق یافته‌اند. هر ردیف نشان‌دهنده یک مرحله است؛ نه یک Route یا Prototype Reaction. شناسه Section در ابتدای هر جریان آمده است.

#### Mission Page — 6 steps

Section Mission · Main page · Tour [`23115:62221`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62221).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/6 | [`23115:62222`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62222) | Quest history | Every quest you finished and every point you claimed, in one list. |
| 2/6 | [`23115:62389`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62389) | Campaigns | Step-by-step campaigns from game studios. Finish every step for the big reward. |
| 3/6 | [`23115:62556`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62556) | Sponsored quest | A studio pays to show this quest here. It earns points like any other quest. |
| 4/6 | [`23115:62723`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62723) | Mission groups | Games, partner apps, platform tasks, bug testing and surveys. Each card shows what it can pay; tap one to see its missions. |
| 5/6 | [`23115:62890`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62890) | Ready to claim | Finished quests wait here. Tap Claim to move the points to your wallet. |
| 6/6 | [`23115:63057`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63057) | Waiting for confirmation | Done, but a partner still has to check it. Once they confirm, it moves to Ready to claim. |

Path: 1/6 → 2/6 → 3/6 → 4/6 → 5/6 → 6/6.

#### History — 4 steps

Section Mission · History · Tour [`23115:63224`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63224).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/4 | [`23115:63225`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63225) | Filter | Choose which missions and which dates to show. |
| 2/4 | [`23115:63306`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63306) | Filters in use | Tap × on a chip to clear that filter. |
| 3/4 | [`23115:63387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63387) | Your missions | Each mission, when you did it, the points and whether they are claimed or still waiting. |
| 4/4 | [`23115:63468`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63468) | Earlier | Older missions, newest first. |

Path: 1/4 → 2/4 → 3/4 → 4/4.

#### Games, All Games — 3 steps

Section Mission · Games · Tour [`23115:63549`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63549).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/3 | [`23115:63550`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63550) | Filter | Narrow the list down. |
| 2/3 | [`23115:63615`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63615) | For you or all | Games picked for you, or every game with missions. |
| 3/3 | [`23115:63680`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63680) | Games | How many missions each game has. Tap one to see them. |

Path: 1/3 → 2/3 → 3/3.

#### Games — 8 steps

Same section, [`23115:63549`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63549).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/8 | [`23115:63745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63745) | Filter | Narrow the missions down. |
| 2/8 | [`23115:63811`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63811) | Campaigns | Limited-time campaigns for this group. Each one boosts the points you earn here. |
| 3/8 | [`23115:63877`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63877) | For you or all | Missions picked for you, or all of them. |
| 4/8 | [`23115:63943`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63943) | Your games | Missions in games you already play, with how far you got. |
| 5/8 | [`23115:64009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64009) | Suggested | New missions in games like the ones you play. |
| 6/8 | [`23115:64075`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64075) | Quests | A chain of steps with one big reward. How it works explains the rules. |
| 7/8 | [`23115:64141`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64141) | Daily missions | They reset every day; the heading shows when. |
| 8/8 | [`23115:64207`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64207) | Weekly missions | They reset every Monday. |

Path: 1/8 → 2/8 → 3/8 → 4/8 → 5/8 → 6/8 → 7/8 → 8/8.

#### Quest — 3 steps

Section Mission · Games › Quest · Tour [`23115:64273`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64273).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/3 | [`23115:64274`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64274) | The quest | Which game it belongs to and how long is left. |
| 2/3 | [`23115:64340`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64340) | Rewards | What each step pays and the trophy at the end. |
| 3/3 | [`23115:64406`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64406) | Steps | Finish them in order. Each step pays as soon as it is done. |

Path: 1/3 → 2/3 → 3/3.

#### App Details — 3 steps

Section Mission · Apps › App Details · Tour [`23115:64472`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64472).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/3 | [`23115:64473`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64473) | Partner app | The app's steps and what each one pays. |
| 2/3 | [`23115:64592`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64592) | About this app | Who makes it, its version and size. |
| 3/3 | [`23115:64711`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64711) | How it works | Install it from here so the steps count toward your points. |

Path: 1/3 → 2/3 → 3/3.

#### Survey Intro — 3 steps

Section Mission · Surveys › Survey · Tour [`23115:64830`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64830).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/3 | [`23115:64831`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64831) | The survey | How many questions, how long it takes, who gets your answers and the reward. |
| 2/3 | [`23115:64943`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64943) | Before you start | Your spot is held for a while. Rushed answers are rejected and don't pay. |
| 3/3 | [`23115:65055`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65055) | Start | Start Survey opens the first question. |

Path: 1/3 → 2/3 → 3/3.

#### Surveys list — 6 steps

Section Mission · Surveys · Tour [`23115:65167`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65167).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/6 | [`23115:65168`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65168) | Filter | Narrow the missions down. |
| 2/6 | [`23115:65230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65230) | Campaigns | Limited-time campaigns for this group. Each one boosts the points you earn here. |
| 3/6 | [`23115:65292`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65292) | In progress | Surveys you started. Finish before the timer runs out. |
| 4/6 | [`23115:65354`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65354) | Waiting for review | Finished surveys being checked for quality before they pay. |
| 5/6 | [`23115:65416`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65416) | New for you | Surveys that match you, with their length and reward. |
| 6/6 | [`23115:65478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65478) | Full | These already have enough answers and can't be joined. |

Path: 1/6 → 2/6 → 3/6 → 4/6 → 5/6 → 6/6.

#### Apps list — 6 steps

Section Mission · Apps · Tour [`23115:65540`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65540).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/6 | [`23115:65541`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65541) | Filter | Narrow the missions down. |
| 2/6 | [`23115:65610`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65610) | Campaigns | Limited-time campaigns for this group. Each one boosts the points you earn here. |
| 3/6 | [`23115:65679`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65679) | Ready to claim | Steps the partner confirmed. Claim moves the points to your wallet. |
| 4/6 | [`23115:65748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65748) | Your apps | Partner apps you installed and the steps left. Pending steps wait for the partner to confirm. |
| 5/6 | [`23115:65817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65817) | New apps | Install one through My Game so its steps count. |
| 6/6 | [`23115:65886`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65886) | Already installed | Apps you had before you joined, kept apart from the new ones. |

Path: 1/6 → 2/6 → 3/6 → 4/6 → 5/6 → 6/6.

#### QA Testing list — 5 steps

Section Mission · QA Testing · Tour [`23115:65955`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65955).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/5 | [`23115:65956`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65956) | Filter | Narrow the missions down. |
| 2/5 | [`23115:66019`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66019) | Campaigns | Limited-time campaigns for this group. Each one boosts the points you earn here. |
| 3/5 | [`23115:66082`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66082) | Open tests | Beta tests you can join now. Each bug the studio confirms pays points. |
| 4/5 | [`23115:66145`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66145) | Your tests | Tests you joined, running or ended, with your reports. |
| 5/5 | [`23115:66208`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66208) | Full | These already have enough answers and can't be joined. |

Path: 1/5 → 2/5 → 3/5 → 4/5 → 5/5.

#### Platform — 8 steps

Section Mission · Platform · Tour [`23115:66271`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66271).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/8 | [`23115:66272`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66272) | Filter | Narrow the missions down. |
| 2/8 | [`23115:66342`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66342) | Campaigns | Limited-time campaigns for this group. Each one boosts the points you earn here. |
| 3/8 | [`23115:66412`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66412) | Ready to claim | Steps the partner confirmed. Claim moves the points to your wallet. |
| 4/8 | [`23115:66482`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66482) | Quests | A chain of steps with one big reward. How it works explains the rules. |
| 5/8 | [`23115:66552`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66552) | Daily missions | They reset every day; the heading shows when. |
| 6/8 | [`23115:66622`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66622) | Weekly missions | They reset every Monday. |
| 7/8 | [`23115:66692`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66692) | One-time missions | Things you do once, like inviting friends. |
| 8/8 | [`23115:66762`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66762) | Claimed today | Missions you already claimed. They come back after the daily reset. |

Path: 1/8 → 2/8 → 3/8 → 4/8 → 5/8 → 6/8 → 7/8 → 8/8.

#### QA Test Details — 5 steps

Section Mission · QA Testing › Test Details · Tour [`23115:66832`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66832).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/5 | [`23115:66833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66833) | How you earn | The minimum reward and what each confirmed bug adds. |
| 2/5 | [`23115:66975`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66975) | What to test | The parts of the game the studio wants checked. |
| 3/5 | [`23115:67117`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67117) | Rules | What gets a report rejected. Read them first. |
| 4/5 | [`23115:67259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67259) | Who can join | Device, account level and the spots left. |
| 5/5 | [`23115:67401`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67401) | Join | Join Test gives you the build and starts the clock. |

Path: 1/5 → 2/5 → 3/5 → 4/5 → 5/5.

#### QA Test, Joined — 5 steps

Same section, [`23115:66832`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66832).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/5 | [`23115:67543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67543) | Your test | When you joined and how long the test still runs. |
| 2/5 | [`23115:67654`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67654) | Your earnings | What you earned so far and what is ready to claim. |
| 3/5 | [`23115:67765`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67765) | Claim | Moves the ready points to your wallet. |
| 4/5 | [`23115:67876`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67876) | Build and reports | Open the test build, or report a bug you found. |
| 5/5 | [`23115:67987`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67987) | Your reports | Bugs you sent and their status. Known issues lists what others already found. |

Path: 1/5 → 2/5 → 3/5 → 4/5 → 5/5.

#### Report a Bug — 6 steps

Section Mission · QA Testing › Test Details › Reports · Tour [`23115:68098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68098).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/6 | [`23115:68099`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68099) | What went wrong | A short title, then where it happened in the game. |
| 2/6 | [`23115:68191`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68191) | How bad is it? | Crashes and blockers pay the most. |
| 3/6 | [`23115:68283`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68283) | Steps | How to make it happen again, what you expected and what happened instead. |
| 4/6 | [`23115:68375`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68375) | Proof | A screenshot or video gets a report confirmed faster. |
| 5/6 | [`23115:68467`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68467) | Added for you | Your device and build are attached on their own. |
| 6/6 | [`23115:68559`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68559) | Send | The studio reviews it and replies in My reports. |

Path: 1/6 → 2/6 → 3/6 → 4/6 → 5/6 → 6/6.

#### My Reports — 3 steps

Same section, [`23115:68098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68098).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/3 | [`23115:68651`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68651) | Filter | Narrow your reports down. |
| 2/3 | [`23115:68717`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68717) | Status | Confirmed, under review or waiting for more info from you. |
| 3/3 | [`23115:68783`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68783) | A report | The bug, when you sent it, its status and the points it pays. Tap it to follow it. |

Path: 1/3 → 2/3 → 3/3.

#### Report Details — 4 steps

Same section, [`23115:68098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68098).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/4 | [`23115:68849`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68849) | The report | The build, how bad it is and your device. |
| 2/4 | [`23115:68925`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68925) | Status | Each stage of the review and when it happened. |
| 3/4 | [`23115:69001`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69001) | Conversation | Questions from the developer. Answer them to keep the report alive. |
| 4/4 | [`23115:69077`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69077) | Write a message | Type to the developer. + adds a photo or a file. |

Path: 1/4 → 2/4 → 3/4 → 4/4.

#### Known Issues — 3 steps

Same section, [`23115:68098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68098).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/3 | [`23115:69153`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69153) | Search | Check whether your bug is already known. |
| 2/3 | [`23115:69230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69230) | Known issues | Bugs others already reported. Reporting them again doesn't pay. |
| 3/3 | [`23115:69307`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69307) | Something new? | Report a bug that isn't on the list. |

Path: 1/3 → 2/3 → 3/3.

#### Past Tests — 1 step

Same section, [`23115:68098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68098).

| Step | Node | Tip | Body |
|---|---|---|---|
| 1/1 | [`23115:69384`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69384) | Past tests | Tests you took part in and what they paid. |

This series has a single frame, so it has no next step.

### ۷.۳. پیوست هندسی هر 82 مرحله — داده زنده Figma

هر مقدار هندسی به شکل `(x, y, width, height)` و در مختصات محلی لایه ثبت شده است. Ring و Tip در Tour On و Arrow در کادر Tip قرار دارند. اعداد معیار مستقیم موقعیت روی دستگاه‌های مختلف نیستند و نباید به‌صورت ثابت در پیاده‌سازی استفاده شوند. شناسه‌های این پیوست همگی دارای پیشوند `23115:` هستند. موضوع هر مرحله با رجیستری ۷.۲ از طریق شناسه فریم قابل تطبیق است. مقدار منفی یا بزرگ‌تر از عرض صفحه (برای نمونه Ring مرحله Write a message) عین داده Metadata است و تصحیح فرضی نشده است.

| فریم Tour | Focus Ring ID | Ring bounds | Tip ID | Tip bounds | Arrow ID | Arrow bounds |
|---|---|---|---|---|---|---|
| [`23115:62222`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62222) | [`23115:62227`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62227) | `(281.5, 53.5, 65, 65)` | [`23115:62228`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62228) | `(86, 136, 300, 136)` | [`23115:62252`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62252) | `(220, -10, 16, 20)` |
| [`23115:62389`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62389) | [`23115:62394`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62394) | `(7.5, 171.5, 387, 197)` | [`23115:62395`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62395) | `(52, 386, 300, 136)` | [`23115:62419`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62419) | `(141, -10, 16, 20)` |
| [`23115:62556`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62556) | [`23115:62561`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62561) | `(7.5, 453, 387, 291)` | [`23115:62562`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62562) | `(52, 300, 300, 136)` | [`23115:62586`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62586) | `(141, 126, 16, 20)` |
| [`23115:62723`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62723) | [`23115:62728`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62728) | `(7.5, 229, 387, 557)` | [`23115:62729`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62729) | `(52, 58, 300, 154)` | [`23115:62753`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62753) | `(141, 144, 16, 20)` |
| [`23115:62890`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62890) | [`23115:62895`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62895) | `(7.5, 173, 387, 329)` | [`23115:62896`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62896) | `(52, 518, 300, 136)` | [`23115:62920`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62920) | `(141, -10, 16, 20)` |
| [`23115:63057`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63057) | [`23115:63062`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63062) | `(7.5, 476, 387, 291)` | [`23115:63063`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63063) | `(52, 324, 300, 136)` | [`23115:63087`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63087) | `(141, 126, 16, 20)` |
| [`23115:63225`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63225) | [`23115:63230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63230) | `(301.5, 117.5, 93, 51)` | [`23115:63231`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63231) | `(86, 186, 300, 118)` | [`23115:63255`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63255) | `(254, -10, 16, 20)` |
| [`23115:63306`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63306) | [`23115:63311`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63311) | `(7.5, 165.5, 240, 53)` | [`23115:63312`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63312) | `(16, 236, 300, 118)` | [`23115:63336`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63336) | `(104, -10, 16, 20)` |
| [`23115:63387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63387) | [`23115:63392`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63392) | `(7.5, 245.5, 387, 179)` | [`23115:63393`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63393) | `(52, 442, 300, 136)` | [`23115:63417`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63417) | `(141, -10, 16, 20)` |
| [`23115:63468`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63468) | [`23115:63473`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63473) | `(7.5, 453.5, 387, 351)` | [`23115:63474`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63474) | `(52, 318, 300, 118)` | [`23115:63498`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63498) | `(141, 108, 16, 20)` |
| [`23115:63550`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63550) | [`23115:63555`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63555) | `(301.5, 126.5, 93, 51)` | [`23115:63556`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63556) | `(86, 194, 300, 118)` | [`23115:63580`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63580) | `(254, -10, 16, 20)` |
| [`23115:63615`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63615) | [`23115:63620`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63620) | `(7.5, 177.5, 387, 61)` | [`23115:63621`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63621) | `(52, 256, 300, 136)` | [`23115:63645`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63645) | `(141, -10, 16, 20)` |
| [`23115:63680`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63680) | [`23115:63685`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63685) | `(7.5, 259.5, 387, 545)` | [`23115:63686`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63686) | `(52, 106, 300, 136)` | [`23115:63710`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63710) | `(141, 126, 16, 20)` |
| [`23115:63745`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63745) | [`23115:63750`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63750) | `(301.5, 126.5, 93, 51)` | [`23115:63751`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63751) | `(16, 194, 370, 118)` | [`23115:63775`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63775) | `(324, -10, 16, 20)` |
| [`23115:63811`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63811) | [`23115:63816`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63816) | `(7.5, 193.5, 387, 197)` | [`23115:63817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63817) | `(16, 408, 370, 136)` | [`23115:63841`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63841) | `(177, -10, 16, 20)` |
| [`23115:63877`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63877) | [`23115:63882`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63882) | `(7.5, 411, 387, 61)` | [`23115:63883`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63883) | `(16, 276, 370, 118)` | [`23115:63907`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63907) | `(177, 108, 16, 20)` |
| [`23115:63943`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63943) | [`23115:63948`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63948) | `(7.5, 125, 387, 567)` | [`23115:63949`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63949) | `(16, 708, 370, 118)` | [`23115:63973`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-63973) | `(177, -10, 16, 20)` |
| [`23115:64009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64009) | [`23115:64014`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64014) | `(7.5, 277.5, 387, 291)` | [`23115:64015`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64015) | `(16, 586, 370, 118)` | [`23115:64039`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64039) | `(177, -10, 16, 20)` |
| [`23115:64075`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64075) | [`23115:64080`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64080) | `(23.5, 597, 355, 145)` | [`23115:64081`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64081) | `(16, 444, 370, 136)` | [`23115:64105`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64105) | `(177, 126, 16, 20)` |
| [`23115:64141`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64141) | [`23115:64146`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64146) | `(23.5, 173, 355, 145)` | [`23115:64147`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64147) | `(16, 334, 370, 118)` | [`23115:64171`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64171) | `(177, -10, 16, 20)` |
| [`23115:64207`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64207) | [`23115:64212`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64212) | `(23.5, 173, 355, 145)` | [`23115:64213`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64213) | `(16, 334, 370, 118)` | [`23115:64237`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64237) | `(177, -10, 16, 20)` |
| [`23115:64274`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64274) | [`23115:64279`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64279) | `(7.5, 111.5, 387, 79)` | [`23115:64280`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64280) | `(52, 208, 300, 118)` | [`23115:64304`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64304) | `(141, -10, 16, 20)` |
| [`23115:64340`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64340) | [`23115:64345`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64345) | `(7.5, 175.5, 387, 329)` | [`23115:64346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64346) | `(52, 522, 300, 118)` | [`23115:64370`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64370) | `(141, -10, 16, 20)` |
| [`23115:64406`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64406) | [`23115:64411`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64411) | `(7.5, 515.5, 387, 347)` | [`23115:64412`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64412) | `(52, 362, 300, 136)` | [`23115:64436`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64436) | `(141, 126, 16, 20)` |
| [`23115:64473`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64473) | [`23115:64478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64478) | `(7.5, 175.5, 387, 361)` | [`23115:64479`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64479) | `(52, 554, 300, 118)` | [`23115:64503`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64503) | `(141, -10, 16, 20)` |
| [`23115:64592`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64592) | [`23115:64597`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64597) | `(7.5, 459.5, 387, 159)` | [`23115:64598`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64598) | `(52, 324, 300, 118)` | [`23115:64622`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64622) | `(141, 108, 16, 20)` |
| [`23115:64711`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64711) | [`23115:64716`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64716) | `(7.5, 647.5, 387, 215)` | [`23115:64717`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64717) | `(52, 494, 300, 136)` | [`23115:64741`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64741) | `(141, 126, 16, 20)` |
| [`23115:64831`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64831) | [`23115:64836`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64836) | `(7.5, 175.5, 387, 207)` | [`23115:64837`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64837) | `(52, 400, 300, 136)` | [`23115:64861`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64861) | `(141, -10, 16, 20)` |
| [`23115:64943`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64943) | [`23115:64948`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64948) | `(7.5, 411.5, 387, 215)` | [`23115:64949`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64949) | `(52, 258, 300, 136)` | [`23115:64973`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-64973) | `(141, 126, 16, 20)` |
| [`23115:65055`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65055) | [`23115:65060`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65060) | `(11.5, 803.5, 379, 63)` | [`23115:65061`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65061) | `(52, 668, 300, 118)` | [`23115:65085`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65085) | `(141, 108, 16, 20)` |
| [`23115:65168`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65168) | [`23115:65173`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65173) | `(301.5, 126.5, 93, 51)` | [`23115:65174`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65174) | `(86, 194, 300, 118)` | [`23115:65191`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65191) | `(254, -10, 16, 20)` |
| [`23115:65230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65230) | [`23115:65235`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65235) | `(7.5, 193.5, 387, 197)` | [`23115:65236`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65236) | `(52, 408, 300, 136)` | [`23115:65253`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65253) | `(141, -10, 16, 20)` |
| [`23115:65292`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65292) | [`23115:65297`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65297) | `(7.5, 475, 387, 291)` | [`23115:65298`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65298) | `(52, 322, 300, 136)` | [`23115:65315`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65315) | `(141, 126, 16, 20)` |
| [`23115:65354`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65354) | [`23115:65359`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65359) | `(7.5, 173, 387, 291)` | [`23115:65360`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65360) | `(52, 480, 300, 136)` | [`23115:65377`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65377) | `(141, -10, 16, 20)` |
| [`23115:65416`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65416) | [`23115:65421`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65421) | `(7.5, 173, 387, 291)` | [`23115:65422`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65422) | `(52, 480, 300, 136)` | [`23115:65439`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65439) | `(141, -10, 16, 20)` |
| [`23115:65478`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65478) | [`23115:65483`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65483) | `(7.5, 693.5, 387, 161)` | [`23115:65484`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65484) | `(52, 540, 300, 136)` | [`23115:65501`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65501) | `(141, 126, 16, 20)` |
| [`23115:65541`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65541) | [`23115:65546`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65546) | `(301.5, 126.5, 93, 51)` | [`23115:65547`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65547) | `(86, 194, 300, 118)` | [`23115:65571`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65571) | `(254, -10, 16, 20)` |
| [`23115:65610`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65610) | [`23115:65615`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65615) | `(7.5, 193.5, 387, 197)` | [`23115:65616`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65616) | `(52, 408, 300, 136)` | [`23115:65640`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65640) | `(141, -10, 16, 20)` |
| [`23115:65679`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65679) | [`23115:65684`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65684) | `(7.5, 475, 387, 291)` | [`23115:65685`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65685) | `(52, 322, 300, 136)` | [`23115:65709`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65709) | `(141, 126, 16, 20)` |
| [`23115:65748`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65748) | [`23115:65753`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65753) | `(7.5, 173, 387, 291)` | [`23115:65754`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65754) | `(52, 480, 300, 136)` | [`23115:65778`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65778) | `(141, -10, 16, 20)` |
| [`23115:65817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65817) | [`23115:65822`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65822) | `(7.5, 173, 387, 291)` | [`23115:65823`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65823) | `(52, 480, 300, 118)` | [`23115:65847`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65847) | `(141, -10, 16, 20)` |
| [`23115:65886`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65886) | [`23115:65891`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65891) | `(7.5, 585.5, 387, 269)` | [`23115:65892`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65892) | `(52, 432, 300, 136)` | [`23115:65916`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65916) | `(141, 126, 16, 20)` |
| [`23115:65956`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65956) | [`23115:65961`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65961) | `(301.5, 126.5, 93, 51)` | [`23115:65962`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65962) | `(86, 194, 300, 118)` | [`23115:65986`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-65986) | `(254, -10, 16, 20)` |
| [`23115:66019`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66019) | [`23115:66024`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66024) | `(7.5, 193.5, 387, 197)` | [`23115:66025`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66025) | `(52, 408, 300, 136)` | [`23115:66049`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66049) | `(141, -10, 16, 20)` |
| [`23115:66082`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66082) | [`23115:66087`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66087) | `(7.5, 173, 387, 429)` | [`23115:66088`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66088) | `(52, 618, 300, 136)` | [`23115:66112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66112) | `(141, -10, 16, 20)` |
| [`23115:66145`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66145) | [`23115:66150`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66150) | `(7.5, 631.5, 387, 223)` | [`23115:66151`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66151) | `(52, 478, 300, 136)` | [`23115:66175`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66175) | `(141, 126, 16, 20)` |
| [`23115:66208`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66208) | [`23115:66213`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66213) | `(7.5, 299.5, 387, 269)` | [`23115:66214`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66214) | `(52, 586, 300, 136)` | [`23115:66238`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66238) | `(141, -10, 16, 20)` |
| [`23115:66272`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66272) | [`23115:66277`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66277) | `(301.5, 126.5, 93, 51)` | [`23115:66278`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66278) | `(16, 194, 370, 118)` | [`23115:66302`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66302) | `(324, -10, 16, 20)` |
| [`23115:66342`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66342) | [`23115:66347`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66347) | `(7.5, 193.5, 387, 197)` | [`23115:66348`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66348) | `(16, 408, 370, 136)` | [`23115:66372`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66372) | `(177, -10, 16, 20)` |
| [`23115:66412`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66412) | [`23115:66417`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66417) | `(23.5, 173, 355, 145)` | [`23115:66418`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66418) | `(16, 334, 370, 136)` | [`23115:66442`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66442) | `(177, -10, 16, 20)` |
| [`23115:66482`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66482) | [`23115:66487`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66487) | `(7.5, 475, 387, 329)` | [`23115:66488`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66488) | `(16, 322, 370, 136)` | [`23115:66512`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66512) | `(177, 126, 16, 20)` |
| [`23115:66552`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66552) | [`23115:66557`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66557) | `(7.5, 125, 387, 567)` | [`23115:66558`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66558) | `(16, 708, 370, 118)` | [`23115:66582`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66582) | `(177, -10, 16, 20)` |
| [`23115:66622`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66622) | [`23115:66627`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66627) | `(7.5, 173, 387, 291)` | [`23115:66628`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66628) | `(16, 480, 370, 118)` | [`23115:66652`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66652) | `(177, -10, 16, 20)` |
| [`23115:66692`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66692) | [`23115:66697`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66697) | `(7.5, 125, 387, 567)` | [`23115:66698`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66698) | `(16, 708, 370, 118)` | [`23115:66722`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66722) | `(177, -10, 16, 20)` |
| [`23115:66762`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66762) | [`23115:66767`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66767) | `(7.5, 631.5, 387, 223)` | [`23115:66768`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66768) | `(16, 478, 370, 136)` | [`23115:66792`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66792) | `(177, 126, 16, 20)` |
| [`23115:66833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66833) | [`23115:66838`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66838) | `(7.5, 205.5, 387, 235)` | [`23115:66839`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66839) | `(52, 458, 300, 136)` | [`23115:66863`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66863) | `(141, -10, 16, 20)` |
| [`23115:66975`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66975) | [`23115:66980`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66980) | `(7.5, 469.5, 387, 215)` | [`23115:66981`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-66981) | `(52, 334, 300, 118)` | [`23115:67005`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67005) | `(141, 108, 16, 20)` |
| [`23115:67117`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67117) | [`23115:67122`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67122) | `(7.5, 417.5, 387, 215)` | [`23115:67123`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67123) | `(52, 282, 300, 118)` | [`23115:67147`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67147) | `(141, 108, 16, 20)` |
| [`23115:67259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67259) | [`23115:67264`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67264) | `(7.5, 661.5, 387, 131)` | [`23115:67265`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67265) | `(52, 526, 300, 118)` | [`23115:67289`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67289) | `(141, 108, 16, 20)` |
| [`23115:67401`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67401) | [`23115:67406`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67406) | `(11.5, 803.5, 379, 63)` | [`23115:67407`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67407) | `(52, 668, 300, 118)` | [`23115:67431`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67431) | `(141, 108, 16, 20)` |
| [`23115:67543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67543) | [`23115:67548`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67548) | `(7.5, 111.5, 387, 79)` | [`23115:67549`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67549) | `(52, 208, 300, 118)` | [`23115:67573`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67573) | `(141, -10, 16, 20)` |
| [`23115:67654`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67654) | [`23115:67659`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67659) | `(7.5, 205.5, 387, 207)` | [`23115:67660`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67660) | `(52, 430, 300, 136)` | [`23115:67684`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67684) | `(141, -10, 16, 20)` |
| [`23115:67765`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67765) | [`23115:67770`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67770) | `(23.5, 423.5, 355, 53)` | [`23115:67771`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67771) | `(52, 288, 300, 118)` | [`23115:67795`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67795) | `(141, 108, 16, 20)` |
| [`23115:67876`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67876) | [`23115:67881`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67881) | `(7.5, 499.5, 387, 63)` | [`23115:67882`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67882) | `(52, 364, 300, 118)` | [`23115:67906`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67906) | `(141, 108, 16, 20)` |
| [`23115:67987`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67987) | [`23115:67992`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67992) | `(7.5, 599.5, 387, 163)` | [`23115:67993`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-67993) | `(52, 446, 300, 136)` | [`23115:68017`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68017) | `(141, 126, 16, 20)` |
| [`23115:68099`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68099) | [`23115:68104`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68104) | `(7.5, 183.5, 387, 197)` | [`23115:68105`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68105) | `(52, 398, 300, 136)` | [`23115:68129`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68129) | `(141, -10, 16, 20)` |
| [`23115:68191`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68191) | [`23115:68196`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68196) | `(7.5, 401.5, 387, 95)` | [`23115:68197`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68197) | `(52, 266, 300, 118)` | [`23115:68221`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68221) | `(141, 108, 16, 20)` |
| [`23115:68283`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68283) | [`23115:68288`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68288) | `(7.5, 487.5, 387, 151)` | [`23115:68289`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68289) | `(52, 334, 300, 136)` | [`23115:68313`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68313) | `(141, 126, 16, 20)` |
| [`23115:68375`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68375) | [`23115:68380`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68380) | `(7.5, 533.5, 387, 99)` | [`23115:68381`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68381) | `(52, 380, 300, 136)` | [`23115:68405`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68405) | `(141, 126, 16, 20)` |
| [`23115:68467`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68467) | [`23115:68472`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68472) | `(7.5, 661.5, 387, 131)` | [`23115:68473`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68473) | `(52, 526, 300, 118)` | [`23115:68497`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68497) | `(141, 108, 16, 20)` |
| [`23115:68559`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68559) | [`23115:68564`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68564) | `(11.5, 803.5, 379, 63)` | [`23115:68565`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68565) | `(52, 668, 300, 118)` | [`23115:68589`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68589) | `(141, 108, 16, 20)` |
| [`23115:68651`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68651) | [`23115:68656`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68656) | `(301.5, 126.5, 93, 51)` | [`23115:68657`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68657) | `(86, 194, 300, 118)` | [`23115:68681`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68681) | `(254, -10, 16, 20)` |
| [`23115:68717`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68717) | [`23115:68722`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68722) | `(7.5, 183.5, 372, 53)` | [`23115:68723`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68723) | `(44, 254, 300, 136)` | [`23115:68747`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68747) | `(142, -10, 16, 20)` |
| [`23115:68783`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68783) | [`23115:68788`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68788) | `(7.5, 225.5, 387, 85)` | [`23115:68789`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68789) | `(52, 328, 300, 136)` | [`23115:68813`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68813) | `(141, -10, 16, 20)` |
| [`23115:68849`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68849) | [`23115:68854`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68854) | `(7.5, 175.5, 387, 131)` | [`23115:68855`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68855) | `(52, 324, 300, 118)` | [`23115:68879`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68879) | `(141, -10, 16, 20)` |
| [`23115:68925`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68925) | [`23115:68930`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68930) | `(7.5, 335.5, 387, 281)` | [`23115:68931`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68931) | `(52, 200, 300, 118)` | [`23115:68955`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-68955) | `(141, 108, 16, 20)` |
| [`23115:69001`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69001) | [`23115:69006`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69006) | `(7.5, 674.5, 387, 99)` | [`23115:69007`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69007) | `(52, 522, 300, 136)` | [`23115:69031`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69031) | `(141, 126, 16, 20)` |
| [`23115:69077`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69077) | [`23115:69082`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69082) | `(-68.5, 789.5, 539, 153)` | [`23115:69083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69083) | `(52, 654, 300, 118)` | [`23115:69107`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69107) | `(141, 108, 16, 20)` |
| [`23115:69153`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69153) | [`23115:69158`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69158) | `(7.5, 175.5, 387, 69)` | [`23115:69159`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69159) | `(52, 262, 300, 118)` | [`23115:69183`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69183) | `(141, -10, 16, 20)` |
| [`23115:69230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69230) | [`23115:69235`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69235) | `(7.5, 273.5, 387, 347)` | [`23115:69236`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69236) | `(52, 120, 300, 136)` | [`23115:69260`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69260) | `(141, 126, 16, 20)` |
| [`23115:69307`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69307) | [`23115:69312`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69312) | `(11.5, 665.5, 379, 63)` | [`23115:69313`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69313) | `(52, 530, 300, 118)` | [`23115:69337`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69337) | `(141, 108, 16, 20)` |
| [`23115:69384`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69384) | [`23115:69389`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69389) | `(7.5, 155.5, 387, 229)` | [`23115:69390`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69390) | `(52, 402, 300, 118)` | [`23115:69414`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69414) | `(141, -10, 16, 20)` |

## ۸. ماتریس موارد نیازمند تعیین تکلیف (خارج از رجیستری قطعی)

جدول زیر برای تکمیل بررسی است، نه تعریف مسیر جدید. وجود شاهد UI یا Tour در ستون شواهد فقط وجود مفهوم را اثبات می‌کند. هیچ‌یک از این موارد بدون تأیید طراح یا خواندن Prototype به 37 یال رسم‌شده اضافه نمی‌شود.

| شاخه | عملیات / اتصال مورد سؤال | شاهد یا علت | وضعیت |
|---|---|---|---|
| Hub | Sponsored Quest → Quest | کارت تبلیغی | U |
| Hub | Why this ad? → توضیح تبلیغ | Text Button [`23115:58769`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-58769) | U |
| Hub | Carousel، History، Navigation Bar | عناصر UI؛ History یال صفحه‌ای دارد | Trigger دقیق U |
| Apps | Filter → Modal | Tour Filter | U |
| Apps | Not Confirmed → Retry / Ticket | [`23115:59216`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59216) / [`23115:59217`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59217) | E2، مقصد U |
| Apps | Downloading → Installed / Failed | Installed و Downloading هر دو E4؛ فریم Failed دانلود مشاهده نشده | شرط و زمان انتقال U |
| Apps | App Details → Web App | [`23115:60981`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60981) | E2، مقصد U |
| Apps | Claim → نتیجه | Ready to claim | U |
| Surveys | Filter → Modal | Tour Filter | U |
| Surveys | In progress → Resume | گروه In progress | U |
| Surveys | Next Question | یک فریم سؤال | U، احتمال State |
| Surveys | Leave → Resume / Exit | Leave Modal | U |
| Surveys | Completed / Screened Out → Return | نتیجه‌ها | U |
| Surveys | Expired / Waiting review | موضوعات Tour | U |
| Games | All Games → مأموریت‌های بازی | هشت کارت و Tour | U |
| Games | Filter Apply / Reset / Close | CTA [`23115:59499`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-59499) | E2، رفتار U |
| Games | Quest step → Game Stage | مراحل بازی | U |
| Games | Claim / How it works | Tour | U |
| QA | Full → Joined | یال رسم‌شده [`23115:61617`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61617) | E1، شرط U |
| QA | Joined → Open Build | Tour | U |
| QA | Joined → My Reports / Known Issues | Tour و UI | U |
| QA | Joined → Claim result | CTA و Ready to claim | U |
| QA | Known Issues → Report a Bug | CTA [`23115:62002`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-62002) | U |
| QA | Report a Bug → Attachment / Validation | فیلد Proof | U |
| QA | Report Details → Send message / Attachment | Chat Composer [`23115:61905`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-61905) | U |
| QA | Past Tests → Test Details | Empty State فعلی | U |
| Platform | Filter / Claim | Tour | U |
| Platform | New player journey → Quest | Instance [`23115:60325`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60325) | U |
| Platform | Coin Pack → Store / Wallet | متن Campaign | U |
| Platform | Invite Friends → Share / Copy | CTA [`23115:60367`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60367) | U |
| History | Filter → Apply / Reset / Close | CTA [`23115:60206`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60206) | U |
| History | History item → Mission Details | فهرست سوابق | U |
| Claim | Mission Details → Claim Result (Success / Failure) | Claim Reward و خانواده نتیجه مشترک | E2/E4؛ Trigger اجرایی و فلش مستقیم U |
| Claim | Claim Failed → Retry | CTA [`23115:60045`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-60045) | U |
| Claim | Claim All Result → Retry failed rewards | نتیجه جزئی | U |
| همه | مسیر Back و Close | نبود یال برگشت صریح | U |
| Tour | Start / Next / Previous / Skip / Finish / Replay | ترتیب مراحل E3 | رفتار U |
| Tour | Focus Ring → Node هدف اصلی | هندسه واقعی؛ بدون نگاشت قطعی Node | U |

### ۸.۱. فریم‌های بدون یال خروجی

بر اساس Vectorهای استخراج‌شده و مبدأ هندسی اصلاح‌شده، موارد زیر در سطح فریم محصول یال خروجی ندارند:

- Mission Details Modal، Claim Failed، Claim All Result، Reward Claimed؛
- Survey Leave Modal، Survey Completed، Survey Screened Out؛
- Apps Not Confirmed Modal، App Details Downloading و Downloading Expand؛
- Games Filter Modal، All Games، Quest Completed؛
- Invite Friends Modal، How It Works Modal، History Filter Modal؛
- Report Details و Keyboard آن، Known Issues، Past Tests؛
- همه نماهای Expand که به عنوان مبدأ فلش ثبت نشده‌اند، هر دو نمای Keyboard، و همه فریم‌های Tour.

همچنین بسیاری از فریم‌های عادی، مبدأ فلش ندارند چون فلش از نسخه Expand رسم شده است؛ این را نباید نقص مستقل ناوبری تلقی کرد. Claim Failed یال اختصاصی ندارد، اما وضعیت شکست خانواده Claim Result است و مسیر ورود مشترک با Reward Claimed دارد (E4)؛ نبود فلش اختصاصی نقص ناوبری نیست. هیچ یال خارجی خروجی از Mission در مجموعه نام‌گذاری‌شده استخراج نشده است؛ دو ورودی Home تأیید شده‌اند. عدم وجود فلش، دلیل قطعی نبود عملکرد در محصول نیست.

## ۹. اختلاف‌های گزارش اولیه با داده زنده و ارزش افزوده ممیزی

| موضوع | نتیجه |
|---|---|
| 48 فریم محصول و 82 فریم Tour | مطابق |
| 37 Flow Arrow | مطابق؛ 35 داخلی، 2 ورودی خارجی |
| 25 Section | شمارش و طبقه‌بندی تکمیل شد |
| تعداد نمای متمایز | 36 پس از حذف 10 Expand و 2 Keyboard؛ Route نیست |
| Nodeهای Home | هر دو فلش ورودی هندساً از [`23115:55833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-55833) آغاز می‌شوند؛ نام Vector 114442 به [`23115:55710`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-55710) اشاره دارد |
| گروه‌های Flow | 11 گروه داخلی و تعداد Vector هر گروه مشخص شد |
| رنگ و الگوی خط | همه 37 فلش خاکستری خط‌چین با Stroke 5؛ معنای رنگ تأیید نشده |
| مسیرهای جدید رسم‌شده | مورد جدید نسبت به گزارش اولیه کشف نشد |
| Hub | دو Mission and Quest، پنج Category Card و کنترل‌های فرعی مستند شدند |
| Apps | گروه‌های آیتم‌ها، Retry/Ticket و Web App روشن‌تر شدند |
| Surveys | گروه‌های نظرسنجی و نمونه‌های هر گروه مشخص شدند |
| QA | Empty State، فرم، وضعیت گزارش، Chat Composer و مسیرهای استنباطی مشخص شدند |
| Games / Platform / History | گروه‌ها، کنترل‌ها، نمونه‌ها و مقصدهای مبهم مشخص شدند |
| Tour | 18 جریان، 82 مرحله، نگاشت میزبان و هندسه هر مرحله استخراج شد |

## ۱۰. وضعیت پوشش و محدودیت‌های نهایی

| قلم ممیزی | وضعیت |
|---|---|
| فهرست 25 Section | کامل |
| فهرست 48 فریم محصول | کامل |
| فهرست 82 فریم آموزشی | کامل |
| مبدأ و مقصد 37 Flow Arrow | کامل در دامنه Mission؛ ۵ اصلاح مبدأ، ۳۷ مقصد مطابق |
| خانواده‌های فریم و وضعیت‌ها | ۴۸ فریم در رجیستری ۵.۳؛ ۱۰ Expand، ۲ Keyboard، ۸ Modal و خانواده‌های نتیجه/وضعیت |
| خواندن Stroke و Dash 37 Vector | کامل |
| رجیستری هندسه Ring، Tip و Arrow در 82 مرحله | کامل در سطح Metadata |
| محتوای متن کامل Tooltip | حفظ‌شده از گزارش اولیه، تطبیق مستقل کامل نشده |
| نگاشت Focus Ring به Node هدف | ناقص؛ نگاشت نام/محتوا و هندسه موجود است |
| تعیین Trigger دقیق هر یال در سطح دکمه | ناقص |
| خواندن Prototype Reactions و تعاملات Component Instance | در سطح ۱۳۰ فریم Reaction مشاهده نشد؛ عناصر داخلی به‌صورت جامع بررسی نشده‌اند |
| بررسی بصری تک‌تک فریم‌ها / Screenshot | انجام نشده به‌صورت جامع |
| Legend رنگ‌ها و معنای سایر رنگ‌ها | پیدا نشده؛ خارج از دامنه حاضر تأیید نشده |
| وضعیت‌های Backend، شرط و خطا | تأیید نشده |
| ویرایش Figma | انجام نشده |

**نتیجه:** سند اولیه از نظر شمارش و شناسایی فلش‌ها صحیح بود؛ پنج مبدأ هندسی اصلاح شدند و برداشت صفحه مستقل از Claim Failed با قرارداد خانواده وضعیت جایگزین شد؛ این نسخه ساختار، زیرشاخه‌ها، Node IDها، ویژگی‌های فلش، شواهد عملیات، Tour و ابهام‌ها را به شکل قابل پیگیری تکمیل می‌کند. سند حاضر برای شناخت Wireframe، نقشه فلش‌ها و خانواده وضعیت‌های مستند قابل استفاده است، اما تا زمان تأیید Triggerها، Prototype، مقصدهای مبهم و وضعیت‌های عملیاتی، نباید به‌عنوان قرارداد کامل Navigation اجرایی یا مبنای قطعی پیاده‌سازی همه رفتارها تلقی شود.
