# Settings & Menu — Wireframe & Navigation Audit

**پروژه:** MY P2E / My Game  
**نسخه طراحی:** EN - Dark Version - v2  
**تاریخ ممیزی:** 2026-11-29  
**وضعیت:** نسخه بازنگری‌شده (V2)؛ رجیستری کامل فریم‌ها و Flow Arrowها، ممیزی محتوایی و هندسی، خانواده‌های State و Modal و الزامات تکمیلی مالک محصول. موارد واقعاً باز در فصل ۹ باقی مانده‌اند.  
**دامنه:** هویت فریم، ارتباط صفحات، State، Modal، مسیر ورود و خروج؛ به‌همراه الزامات تکمیلی صریح مالک محصول برای مجوزها و وابستگی‌های سیستم؛ نه طراحی کامپوننت یا معماری کامل پیاده‌سازی.

> سند به‌عنوان مرجع ناوبری قابل استفاده است، اما به معنی تکمیل تمام رفتارهای محصول یا تأیید مسیرهای بدون شواهد نیست. تصمیم‌های مالک محصول درباره Switch Account، اجرای مجدد Tour و هفت الزام تکمیلی فصل ۷ قطعی‌اند؛ این تصمیم‌ها الزام محصول هستند، نه فلش یا فریم موجود در Figma. موارد حل‌نشده در فصل پایانی ثبت شده‌اند.

## ۱. منابع و روش اعتبارسنجی

| منبع | شناسه / لینک | کاربرد |
| --- | --- | --- |
| صفحه والد v2 | [`23168:173667`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-173667) | کشف مسیرهای خارجی و نسخه درست طراحی |
| Section اصلی Settings & Menu | [`23168:224048`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224048) | فهرست مستقیم زیربخش‌ها و فریم‌ها |
| Flow Arrows · Settings & Menu | [`23168:229822`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229822) | ۶۹ Vector داخلی |
| Flow Arrows · Between areas | [`23168:238230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238230) | ۹ اتصال مرتبط با محدوده |
| تصمیم مالک محصول | پیام‌های همین ممیزی | اعتبار توکن Switch Account، Tour و هفت الزام تکمیلی |
| ممیزی مستقل زنده | خواندن ۸۹ فریم، ۷۸ Vector و محتوای فریم‌های حساس و دو طرف ۹ اتصال خارجی | هندسه، نوع فریم، شواهد کنترل و خانواده‌ها |

### درجات اعتبار شواهد

- **F-G (Figma + Geometry):** نام Vector و موقعیت دو انتهای آن با فریم‌های نام‌برده تطبیق داده شده است.
- **F-N (Figma Name):** نام Vector و شناسه فریم‌ها مشخص است اما تطبیق هندسی کامل نیست.
- **F-S (Figma Structure):** فریم یا لایه در ساختار زنده مشاهده شده است؛ وجود فریم به‌تنهایی اثبات مسیر نیست.
- **P (Product decision):** رفتار صریحاً توسط مالک محصول تعیین شده است؛ ممکن است در فیگما فلش نداشته باشد.
- **I (Inference):** ارتباط مفهومی بین نسخه‌های یک صفحه یا برداشت از عنوان/محتوا؛ نه Flow مستقل.
- **F-C (Figma Content):** شاهد محتوایی از متن واقعی کنترل یا مقصد؛ سازگاری معنایی است، نه اثبات Trigger یا Prototype.
- **T (Technical note):** ملاحظه پیاده‌سازی بر اساس مستندات فنی یا محدودیت پلتفرم؛ جدا از P و شواهد طراحی.
- **U (Unresolved):** مقصد، شرط انتقال یا معنای یک اتصال هنوز تأیید نشده است.

تمام شناسه‌ها با پیشوند `23168:` به نسخه v2 اشاره می‌کنند. شناسه‌های نسخه قدیمی Authentication/Mission (`23115:`) نباید برای این نسخه جایگزین شوند. بررسی فقط خواندنی بوده و هیچ تغییر در فیگما انجام نشده است. تطبیق هندسی با فاصله Manhattan نقطه انتهایی Vector تا مستطیل فریم انجام شده است؛ فاصله ۴۰px در هر دو انتهای همه ۶۹ فلش داخلی و ۸ فلش خارجی با فریم نام‌گذاری‌شده مشاهده شد؛ برای 238241 نیز مبدأ هندسی Home Expand با فاصله ۴۰px تأیید شد (نام Vector همچنان Home Page است). در 238242، مبدأ با فریم Remembered Email نیز هم‌پوشانی دارد. این روش اتصال فریم‌ها را تأیید می‌کند، نه اینکه کدام دکمه یا رویداد دقیقاً محرک انتقال است.

## ۲. خلاصه ساختار و شمارش

| شاخص | تعداد | ملاحظه |
| --- | --- | --- |
| زیربخش | 28 | Sectionهای مستقیم داخل Settings & Menu |
| فریم موبایل | 89 | عرض ۴۰۲px |
| Expand | 14 | نسخه کامل محتوای همان صفحه |
| Keyboard | 8 | وضعیت نمایش کیبورد |
| باقیمانده پس از حذف Expand و Keyboard | 67 | شامل صفحه، Modal، State، Browser، Camera و Toast؛ نه ۶۷ Route مستقل |
| Tour Guide داخلی | 0 | طبق تصمیم مالک محصول، Settings تور اختصاصی ندارد؛ کنترل اجرای دوباره تور سایر بخش‌ها دارد |
| Flow داخلی | 69 | همه F-G |
| Modal متمایز | 17 | به‌علاوه ۲ Keyboard وابسته به Modal؛ بدون احتساب Permission Dialogهای جدید |
| Flow خارجی | 9 | ۴ ورودی و ۵ خروجی؛ ۸ مطابق نام، ۱ مبدأ هندسی Expand تأییدشده |
| کل Flow Arrow | 78 | بدون احتساب تصمیم‌های محصول یا مسیرهای استنباطی |

## ۳. سلسله‌مراتب Sectionها

نام سلسله‌مراتبی Section الزاماً مسیر ناوبری نیست. برای نمونه Addresses و Invite Friends با پیشوند Profile طراحی شده‌اند ولی فلش ورودی مستقیم از Account Menu دارند. همچنین Profile privacy، Settings، Devices و Two-step verification چند مبدأ دارند.

| Section | Node ID | تعداد فریم |
| --- | --- | --- |
| Main page | [`23168:224049`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224049) | 2 |
| Switch Account | [`23168:224174`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224174) | 1 |
| Profile | [`23168:224266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224266) | 2 |
| Help & Support | [`23168:224479`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224479) | 1 |
| Sign Out | [`23168:224554`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224554) | 1 |
| Profile › Edit Profile | [`23168:224629`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224629) | 3 |
| Profile › Achievements | [`23168:224816`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224816) | 2 |
| Profile › My Games | [`23168:224955`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224955) | 1 |
| Profile › Invite Friends | [`23168:224991`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224991) | 3 |
| Settings › Password & security | [`23168:226182`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226182) | 1 |
| Settings › Linked Accounts | [`23168:226213`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226213) | 6 |
| Settings › Terms & Privacy | [`23168:226456`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226456) | 4 |
| Profile › Identity verification | [`23168:226999`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226999) | 5 |
| Profile › Identity verification › Back, selfie & details | [`23168:227178`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227178) | 7 |
| Profile › Addresses | [`23168:227314`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227314) | 6 |
| Profile › Identity verification › Result | [`23168:227474`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227474) | 4 |
| Settings | [`23168:227673`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227673) | 2 |
| Settings › Sound & haptics | [`23168:227802`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227802) | 2 |
| Settings › Data & storage | [`23168:228009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228009) | 4 |
| Settings › Devices | [`23168:228258`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228258) | 3 |
| Settings › Two-step verification | [`23168:228386`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228386) | 4 |
| Profile › Privacy | [`23168:228567`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228567) | 3 |
| Settings › Responsible play | [`23168:228719`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228719) | 5 |
| Settings › Delete account | [`23168:229192`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229192) | 7 |
| Settings › Appearance | [`23168:229423`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229423) | 1 |
| Settings › Language | [`23168:229451`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229451) | 1 |
| Profile › Identity verification › Date of birth | [`23168:229476`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229476) | 1 |
| Settings › Password & security › Change password | [`23168:229542`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229542) | 7 |

## ۴. شناسنامه کامل ۸۹ فریم

ابعاد هر فریم در واحد پیکسل طراحی ثبت شده‌اند. طبقه‌بندی نوع فریم، برای جلوگیری از اشتباه گرفتن نسخه Expand یا Keyboard با مسیر مستقل است. عنوان فریم عین نام لایه است و شرح فارسی فقط هویت ناوبری را بیان می‌کند. موارد `Page / frame` الزاماً به معنای صفحه مستقل قابل Navigate نیستند؛ Appearance و Language در ساختار زنده Page هستند؛ Modalها با لایه واقعی و میزبانشان در فصل ۷ مشخص شده‌اند.

### ۴.1 — Main page

Section: [`23168:224049`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224049) — 2 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224050`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224050) | Account Menu | Page / frame | 402 × 874 | نمای اصلی منوی حساب |
| [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Account Menu (Expand) | Expand | 402 × 1130 | نمای کامل اسکرول منو |

### ۴.2 — Switch Account

Section: [`23168:224174`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224174) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224175`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224175) | Account Menu - Switch Account | Modal / Sheet | 402 × 874 | Modal انتخاب حساب روی منو |

### ۴.3 — Profile

Section: [`23168:224266`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224266) — 2 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224267`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224267) | Profile Page | Page / frame | 402 × 874 | صفحه پروفایل |
| [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Profile Page (Expand) | Expand | 402 × 1623 | نمای کامل پروفایل |

### ۴.4 — Help & Support

Section: [`23168:224479`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224479) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224480`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224480) | Account Menu - Help & Support | Modal / Sheet | 402 × 874 | Modal راهنمای پشتیبانی روی منو |

### ۴.5 — Sign Out

Section: [`23168:224554`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224554) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224555`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224555) | Account Menu - Sign Out | Modal / Sheet | 402 × 874 | Modal خروج از حساب |

### ۴.6 — Profile › Edit Profile

Section: [`23168:224629`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224629) — 3 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224630`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224630) | Profile - Edit Profile | Page / frame | 402 × 874 | صفحه ویرایش پروفایل |
| [`23168:224692`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224692) | Profile - Edit Profile · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد ویرایش پروفایل |
| [`23168:224754`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224754) | Profile - Edit Profile (Expand) | Expand | 402 × 1148 | نمای کامل ویرایش پروفایل |

### ۴.7 — Profile › Achievements

Section: [`23168:224816`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224816) — 2 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224817) | Profile - Achievements | Page / frame | 402 × 874 | صفحه دستاوردها |
| [`23168:224886`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224886) | Profile - Achievements (Expand) | Expand | 402 × 920 | نمای کامل دستاوردها |

### ۴.8 — Profile › My Games

Section: [`23168:224955`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224955) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224956`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224956) | Profile - My Games | Page / frame | 402 × 874 | صفحه بازی‌های کاربر |

### ۴.9 — Profile › Invite Friends

Section: [`23168:224991`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224991) — 3 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:224992`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224992) | Profile - Invite Friends (Expand) | Expand | 402 × 1645 | نمای کامل دعوت دوستان |
| [`23168:225306`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-225306) | Profile - Invite Friends | Page / frame | 402 × 874 | صفحه دعوت دوستان |
| [`23168:225620`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-225620) | Profile - Invite Friends · QR | Modal / Sheet | 402 × 874 | Modal نمایش QR روی دعوت دوستان |

### ۴.10 — Settings › Password & security

Section: [`23168:226182`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226182) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:226183`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226183) | Password & security | Page / frame | 402 × 874 | صفحه امنیت و رمز عبور |

### ۴.11 — Settings › Linked Accounts

Section: [`23168:226213`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226213) — 6 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:226214`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226214) | Profile - Linked Accounts | Page / frame | 402 × 874 | صفحه حساب‌های متصل |
| [`23168:226241`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226241) | Profile - Linked Accounts · Link Account | Modal / Sheet | 402 × 874 | Modal اتصال حساب |
| [`23168:226283`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226283) | Profile - Linked Accounts · Sign In | Browser Sheet | 402 × 874 | نمای Browser روی Linked Accounts برای ورود سرویس خارجی |
| [`23168:226335`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226335) | Profile - Linked Accounts · Linked | State + Toast | 402 × 874 | همان Linked Accounts پس از اتصال، همراه Toast موفقیت |
| [`23168:226364`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226364) | Profile - Linked Accounts · Disconnect | Modal / Sheet | 402 × 874 | Modal قطع اتصال |
| [`23168:226404`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226404) | Profile - Linked Accounts · Sign In · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد Browser ورود |

### ۴.12 — Settings › Terms & Privacy

Section: [`23168:226456`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226456) — 4 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:226457`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226457) | Profile - Terms & Privacy | Page / frame | 402 × 874 | صفحه شرایط و حریم خصوصی |
| [`23168:226598`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226598) | Profile - Terms & Privacy (Expand) | Expand | 402 × 2430 | نمای کامل شرایط و حریم خصوصی |
| [`23168:226739`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226739) | Profile - Terms & Privacy · Privacy Policy | Tab state | 402 × 874 | محتوای Privacy Policy در خانواده Legal با Tabs مشترک |
| [`23168:226869`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226869) | Profile - Terms & Privacy · Privacy Policy (Expand) | Expand | 402 × 2172 | نمای کامل سیاست حریم خصوصی |

### ۴.13 — Profile › Identity verification

Section: [`23168:226999`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226999) — 5 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:227000`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227000) | Profile - Identity verification · Intro | Page / frame | 402 × 874 | صفحه آغاز احراز هویت تکمیلی |
| [`23168:227053`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227053) | Profile - Identity verification · Document | Page / frame | 402 × 874 | صفحه انتخاب مدرک |
| [`23168:227083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227083) | Profile - Identity verification · Front tips | Page / frame | 402 × 874 | راهنمای تصویربرداری روی مدرک |
| [`23168:227129`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227129) | Profile - Identity verification · Camera · Front | Camera | 402 × 874 | نمای دوربین روی مدرک |
| [`23168:227131`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227131) | Profile - Identity verification · Check front | Page / frame | 402 × 874 | صفحه بازبینی تصویر روی مدرک |

### ۴.14 — Profile › Identity verification › Back, selfie & details

Section: [`23168:227178`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227178) — 7 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:227179`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227179) | Profile - Identity verification · Camera · Back | Camera | 402 × 874 | نمای دوربین پشت مدرک |
| [`23168:227181`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227181) | Profile - Identity verification · Selfie tips | Page / frame | 402 × 874 | صفحه راهنمای عکس چهره |
| [`23168:227240`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227240) | Profile - Identity verification · Camera · Face | Camera | 402 × 874 | نمای دوربین چهره |
| [`23168:227242`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227242) | Profile - Identity verification · Your name | Page / frame | 402 × 874 | صفحه ورود نام |
| [`23168:227259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227259) | Profile - Identity verification · ID details | Page / frame | 402 × 874 | صفحه مشخصات هویتی |
| [`23168:227276`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227276) | Profile - Identity verification · Your name · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد صفحه نام |
| [`23168:227295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227295) | Profile - Identity verification · ID details · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد مشخصات |

### ۴.15 — Profile › Addresses

Section: [`23168:227314`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227314) — 6 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:227315`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227315) | Profile - Addresses | Page / frame | 402 × 874 | صفحه فهرست آدرس‌ها |
| [`23168:227330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330) | Profile - Addresses · Pick on map | Page / frame | 402 × 874 | صفحه انتخاب موقعیت روی نقشه |
| [`23168:227356`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227356) | Profile - Addresses · Details | Page / frame | 402 × 874 | صفحه جزئیات آدرس |
| [`23168:227388`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227388) | Profile - Addresses · Manual | Page / frame | 402 × 874 | صفحه ورود دستی آدرس |
| [`23168:227413`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227413) | Profile - Addresses · Details · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد جزئیات |
| [`23168:227447`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227447) | Profile - Addresses · Manual · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد ورود دستی |

### ۴.16 — Profile › Identity verification › Result

Section: [`23168:227474`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227474) — 4 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:227475`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227475) | Profile - Identity verification · Checking | State | 402 × 874 | وضعیت در حال بررسی |
| [`23168:227524`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227524) | Profile - Identity verification · Verified | State | 402 × 874 | نتیجه تأیید شده |
| [`23168:227575`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227575) | Profile - Identity verification · In review | State | 402 × 874 | نتیجه در انتظار بررسی |
| [`23168:227624`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227624) | Profile - Identity verification · Rejected | State | 402 × 874 | نتیجه رد شده |

### ۴.17 — Settings

Section: [`23168:227673`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227673) — 2 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Settings (Expand) | Expand | 402 × 1468 | نمای کامل تنظیمات |
| [`23168:227738`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227738) | Settings | Page / frame | 402 × 874 | صفحه تنظیمات |

### ۴.18 — Settings › Sound & haptics

Section: [`23168:227802`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227802) — 2 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:227803`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227803) | Sound & haptics (Expand) | Expand | 402 × 1748 | نمای کامل صدا و لرزش |
| [`23168:227906`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227906) | Sound & haptics | Page / frame | 402 × 874 | صفحه صدا و لرزش |

### ۴.19 — Settings › Data & storage

Section: [`23168:228009`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228009) — 4 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:228010`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228010) | Data & storage (Expand) | Expand | 402 × 1103 | نمای کامل داده و حافظه |
| [`23168:228054`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228054) | Data & storage | Page / frame | 402 × 874 | صفحه داده و حافظه |
| [`23168:228098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228098) | Storage usage (Expand) | Expand | 402 × 1096 | نمای کامل مصرف حافظه |
| [`23168:228178`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228178) | Storage usage | Page / frame | 402 × 874 | صفحه مصرف حافظه |

### ۴.20 — Settings › Devices

Section: [`23168:228258`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228258) — 3 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:228259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228259) | Devices (Expand) | Expand | 402 × 958 | نمای کامل دستگاه‌ها |
| [`23168:228297`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228297) | Devices | Page / frame | 402 × 874 | صفحه دستگاه‌ها |
| [`23168:228335`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228335) | Devices · Sign out session | Modal / Sheet | 402 × 874 | Modal خروج از نشست دستگاه |

### ۴.21 — Settings › Two-step verification

Section: [`23168:228386`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228386) — 4 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:228387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228387) | Two-step verification | Page / frame | 402 × 874 | صفحه تأیید دومرحله‌ای |
| [`23168:228419`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228419) | Two-step verification · Turn off | Modal / Sheet | 402 × 874 | Modal غیرفعال‌سازی تأیید دومرحله‌ای |
| [`23168:228464`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228464) | Two-step verification · Change password | Modal / Sheet | 402 × 874 | Modal تغییر رمز تأیید دومرحله‌ای |
| [`23168:228515`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228515) | Two-step verification · Change password · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد همان Modal |

### ۴.22 — Profile › Privacy

Section: [`23168:228567`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228567) — 3 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:228568`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228568) | Profile privacy (Expand) | Expand | 402 × 1052 | نمای کامل حریم خصوصی پروفایل |
| [`23168:228612`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228612) | Profile privacy | Page / frame | 402 × 874 | صفحه حریم خصوصی پروفایل |
| [`23168:228656`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228656) | Profile privacy · Points & level | Modal / Sheet | 402 × 874 | Modal امتیاز و سطح |

### ۴.23 — Settings › Responsible play

Section: [`23168:228719`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228719) — 5 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:228720`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228720) | Responsible play (Expand) | Expand | 402 × 1482 | نمای کامل بازی مسئولانه |
| [`23168:228799`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228799) | Responsible play | Page / frame | 402 × 874 | صفحه بازی مسئولانه |
| [`23168:228878`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228878) | Responsible play · Daily limit | Modal / Sheet | 402 × 874 | Modal محدودیت روزانه |
| [`23168:228996`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228996) | Responsible play · Limit reached | Modal / Sheet | 402 × 874 | Modal رسیدن به محدودیت |
| [`23168:229090`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229090) | Responsible play · Take a break | Modal / Sheet | 402 × 874 | Modal استراحت |

### ۴.24 — Settings › Delete account

Section: [`23168:229192`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229192) — 7 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:229193`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229193) | Settings · Delete account · Reason | Page / frame | 402 × 874 | صفحه علت حذف |
| [`23168:229225`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229225) | Settings · Delete account · Confirm it’s you | Page / frame | 402 × 874 | صفحه تأیید هویت |
| [`23168:229247`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229247) | Settings · Delete account · Code · Empty | State | 402 × 874 | وضعیت کد خالی |
| [`23168:229273`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229273) | Settings · Delete account · Code · Filled | State | 402 × 874 | وضعیت کد واردشده |
| [`23168:229299`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229299) | Settings · Delete account · Code · Error | State | 402 × 874 | وضعیت خطای کد |
| [`23168:229325`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229325) | Settings · Delete account · Deleted | State | 402 × 874 | صفحه نتیجه حذف |
| [`23168:229349`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229349) | Settings · Delete account | Modal / Sheet | 402 × 874 | Modal آغاز حذف حساب روی Settings |

### ۴.25 — Settings › Appearance

Section: [`23168:229423`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229423) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:229424`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229424) | Settings · Appearance | Page / frame | 402 × 874 | فریم تنظیم ظاهر |

### ۴.26 — Settings › Language

Section: [`23168:229451`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229451) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:229452`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229452) | Settings · Language | Page / frame | 402 × 874 | فریم تنظیم زبان |

### ۴.27 — Profile › Identity verification › Date of birth

Section: [`23168:229476`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229476) — 1 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:229477`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229477) | Profile - Identity verification · ID details · Date of birth · Sheet | Modal / Sheet | 402 × 874 | Sheet انتخاب تاریخ تولد روی مشخصات |

### ۴.28 — Settings › Password & security › Change password

Section: [`23168:229542`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229542) — 7 فریم

| Node ID | نام واقعی فریم | نوع | ابعاد | هویت |
| --- | --- | --- | --- | --- |
| [`23168:229543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229543) | Profile - Password & Security · Change Password | Modal / Sheet | 402 × 874 | Modal ورود رمز فعلی روی Password & security |
| [`23168:229592`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229592) | Profile - Password & Security · Change Password · Keyboard | Keyboard | 402 × 874 | وضعیت کیبورد همان Modal تغییر رمز حساب |
| [`23168:229642`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229642) | Profile - Password & Security · Reset Password | Modal / Sheet | 402 × 874 | Modal انتخاب کانال بازیابی رمز روی Password & security |
| [`23168:229685`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229685) | Profile - Password & Security · Verify Email | Page / frame | 402 × 874 | صفحه تأیید ایمیل برای بازیابی |
| [`23168:229711`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229711) | Profile - Password & Security · Verify Phone | Page / frame | 402 × 874 | صفحه تأیید تلفن برای بازیابی |
| [`23168:229737`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229737) | Profile - Password & Security · Set New Password | Page / frame | 402 × 874 | صفحه تعیین رمز جدید |
| [`23168:229791`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229791) | Profile - Password & Security · Toast · Password Changed | Toast | 402 × 874 | صفحه Password & security همراه پیام تغییر رمز |

## ۵. رجیستری کامل Flow Arrowها

### ۵.۱. مشخصات بصری مشترک

هر ۷۸ Vector نام‌گذاری‌شده دارای Stroke خاکستری `#A1A1AB` (RGB تقریبی 161,161,171)، ضخامت ۵px، Opacity ۱۰۰٪، الگوی خط‌چین `[16, 12]` و Solid paint هستند. رنگ دیگری در این مجموعه مشاهده نشده است. معنی رسمی رنگ یا Legend طراح تأیید نشده است. رنگ‌های نمودارهای این سند صرفاً برای تمایز شواهد هستند و رنگ واقعی جدیدی را به فیگما نسبت نمی‌دهند.

### ۵.۲. تمام ۶۹ اتصال داخلی

گروه اصلی: [`23168:229822`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229822). در تمام ردیف‌ها فاصله هندسی نقطه ابتدا تا فریم مبدأ و انتها تا فریم مقصد ۴۰ / ۴۰px است. اتصال `229853` از آخرین فریم خانواده Code رسم شده است؛ هندسه معتبر است اما به‌تنهایی شرط موفقیت یا شکست را اثبات نمی‌کند. تفسیر معنایی در ۶.۱۴ ثبت شده است.

| Flow ID | مبدأ دقیق | مقصد دقیق | اعتبار |
| --- | --- | --- | --- |
| [`23168:229823`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229823) | Profile - Invite Friends (Expand) — [`23168:224992`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224992) | Profile - Invite Friends · QR — [`23168:225620`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-225620) | F-G |
| [`23168:229824`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229824) | Profile - Linked Accounts · Link Account — [`23168:226241`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226241) | Profile - Linked Accounts · Sign In — [`23168:226283`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226283) | F-G |
| [`23168:229825`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229825) | Profile - Linked Accounts · Sign In — [`23168:226283`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226283) | Profile - Linked Accounts · Linked — [`23168:226335`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226335) | F-G |
| [`23168:229826`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229826) | Profile - Linked Accounts — [`23168:226214`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226214) | Profile - Linked Accounts · Link Account — [`23168:226241`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226241) | F-G |
| [`23168:229827`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229827) | Profile - Linked Accounts · Linked — [`23168:226335`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226335) | Profile - Linked Accounts · Disconnect — [`23168:226364`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226364) | F-G |
| [`23168:229828`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229828) | Profile - Terms & Privacy (Expand) — [`23168:226598`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226598) | Profile - Terms & Privacy · Privacy Policy — [`23168:226739`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226739) | F-G |
| [`23168:229829`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229829) | Profile - Identity verification · Intro — [`23168:227000`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227000) | Profile - Identity verification · Document — [`23168:227053`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227053) | F-G |
| [`23168:229830`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229830) | Profile - Identity verification · Document — [`23168:227053`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227053) | Profile - Identity verification · Front tips — [`23168:227083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227083) | F-G |
| [`23168:229831`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229831) | Profile - Identity verification · Camera · Front — [`23168:227129`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227129) | Profile - Identity verification · Check front — [`23168:227131`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227131) | F-G |
| [`23168:229832`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229832) | Profile - Identity verification · Front tips — [`23168:227083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227083) | Profile - Identity verification · Camera · Front — [`23168:227129`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227129) | F-G |
| [`23168:229833`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229833) | Profile - Identity verification · Selfie tips — [`23168:227181`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227181) | Profile - Identity verification · Camera · Face — [`23168:227240`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227240) | F-G |
| [`23168:229834`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229834) | Profile - Identity verification · Your name — [`23168:227242`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227242) | Profile - Identity verification · ID details — [`23168:227259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227259) | F-G |
| [`23168:229835`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229835) | Profile - Identity verification · Camera · Back — [`23168:227179`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227179) | Profile - Identity verification · Selfie tips — [`23168:227181`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227181) | F-G |
| [`23168:229836`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229836) | Profile - Identity verification · Camera · Face — [`23168:227240`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227240) | Profile - Identity verification · Your name — [`23168:227242`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227242) | F-G |
| [`23168:229837`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229837) | Profile - Addresses — [`23168:227315`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227315) | Profile - Addresses · Pick on map — [`23168:227330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330) | F-G |
| [`23168:229838`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229838) | Profile - Addresses · Pick on map — [`23168:227330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330) | Profile - Addresses · Manual — [`23168:227388`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227388) | F-G |
| [`23168:229839`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229839) | Profile - Addresses · Pick on map — [`23168:227330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330) | Profile - Addresses · Details — [`23168:227356`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227356) | F-G |
| [`23168:229840`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229840) | Profile - Identity verification · Checking — [`23168:227475`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227475) | Profile - Identity verification · Verified — [`23168:227524`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227524) | F-G |
| [`23168:229841`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229841) | Profile - Identity verification · Checking — [`23168:227475`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227475) | Profile - Identity verification · In review — [`23168:227575`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227575) | F-G |
| [`23168:229842`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229842) | Profile - Identity verification · Checking — [`23168:227475`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227475) | Profile - Identity verification · Rejected — [`23168:227624`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227624) | F-G |
| [`23168:229843`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229843) | Data & storage (Expand) — [`23168:228010`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228010) | Storage usage — [`23168:228178`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228178) | F-G |
| [`23168:229844`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229844) | Devices (Expand) — [`23168:228259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228259) | Devices · Sign out session — [`23168:228335`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228335) | F-G |
| [`23168:229845`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229845) | Two-step verification — [`23168:228387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228387) | Two-step verification · Turn off — [`23168:228419`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228419) | F-G |
| [`23168:229846`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229846) | Two-step verification — [`23168:228387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228387) | Two-step verification · Change password — [`23168:228464`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228464) | F-G |
| [`23168:229847`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229847) | Profile privacy (Expand) — [`23168:228568`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228568) | Profile privacy · Points & level — [`23168:228656`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228656) | F-G |
| [`23168:229848`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229848) | Responsible play (Expand) — [`23168:228720`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228720) | Responsible play · Take a break — [`23168:229090`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229090) | F-G |
| [`23168:229849`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229849) | Responsible play (Expand) — [`23168:228720`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228720) | Responsible play · Daily limit — [`23168:228878`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228878) | F-G |
| [`23168:229850`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229850) | Responsible play · Daily limit — [`23168:228878`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228878) | Responsible play · Limit reached — [`23168:228996`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228996) | F-G |
| [`23168:229851`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229851) | Settings · Delete account · Reason — [`23168:229193`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229193) | Settings · Delete account · Confirm it’s you — [`23168:229225`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229225) | F-G |
| [`23168:229852`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229852) | Settings · Delete account · Confirm it’s you — [`23168:229225`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229225) | Settings · Delete account · Code · Empty — [`23168:229247`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229247) | F-G |
| [`23168:229853`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229853) | Settings · Delete account · Code · Error — [`23168:229299`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229299) | Settings · Delete account · Deleted — [`23168:229325`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229325) | F-G؛ خروج از نمای انتهایی خانواده Code، شرط اجرایی U |
| [`23168:229854`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229854) | Settings · Delete account — [`23168:229349`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229349) | Settings · Delete account · Reason — [`23168:229193`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229193) | F-G |
| [`23168:229855`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229855) | Profile - Password & Security · Reset Password — [`23168:229642`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229642) | Profile - Password & Security · Verify Email — [`23168:229685`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229685) | F-G |
| [`23168:229856`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229856) | Profile - Password & Security · Reset Password — [`23168:229642`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229642) | Profile - Password & Security · Verify Phone — [`23168:229711`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229711) | F-G |
| [`23168:229857`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229857) | Profile - Password & Security · Verify Email — [`23168:229685`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229685) | Profile - Password & Security · Set New Password — [`23168:229737`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229737) | F-G |
| [`23168:229858`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229858) | Profile - Password & Security · Verify Phone — [`23168:229711`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229711) | Profile - Password & Security · Set New Password — [`23168:229737`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229737) | F-G |
| [`23168:229859`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229859) | Profile - Password & Security · Change Password — [`23168:229543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229543) | Profile - Password & Security · Reset Password — [`23168:229642`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229642) | F-G |
| [`23168:229860`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229860) | Profile - Password & Security · Set New Password — [`23168:229737`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229737) | Profile - Password & Security · Toast · Password Changed — [`23168:229791`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229791) | F-G |
| [`23168:229861`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229861) | Profile - Password & Security · Change Password — [`23168:229543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229543) | Profile - Password & Security · Set New Password — [`23168:229737`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229737) | F-G |
| [`23168:229862`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229862) | Password & security — [`23168:226183`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226183) | Profile - Password & Security · Change Password — [`23168:229543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229543) | F-G |
| [`23168:229863`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229863) | Password & security — [`23168:226183`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226183) | Devices — [`23168:228297`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228297) | F-G |
| [`23168:229864`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229864) | Password & security — [`23168:226183`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226183) | Two-step verification — [`23168:228387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228387) | F-G |
| [`23168:229865`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229865) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Settings · Appearance — [`23168:229424`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229424) | F-G |
| [`23168:229866`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229866) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Settings · Delete account — [`23168:229349`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229349) | F-G |
| [`23168:229867`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229867) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Profile - Terms & Privacy — [`23168:226457`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226457) | F-G |
| [`23168:229868`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229868) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Data & storage — [`23168:228054`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228054) | F-G |
| [`23168:229869`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229869) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Profile - Linked Accounts — [`23168:226214`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226214) | F-G |
| [`23168:229870`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229870) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Profile privacy — [`23168:228612`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228612) | F-G |
| [`23168:229871`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229871) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Password & security — [`23168:226183`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226183) | F-G |
| [`23168:229872`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229872) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Responsible play — [`23168:228799`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228799) | F-G |
| [`23168:229873`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229873) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Settings · Language — [`23168:229452`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229452) | F-G |
| [`23168:229874`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229874) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Sound & haptics — [`23168:227906`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227906) | F-G |
| [`23168:229875`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229875) | Profile - Identity verification · ID details — [`23168:227259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227259) | Profile - Identity verification · ID details · Date of birth · Sheet — [`23168:229477`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229477) | F-G |
| [`23168:229876`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229876) | Profile - Identity verification · ID details — [`23168:227259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227259) | Profile - Identity verification · Checking — [`23168:227475`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227475) | F-G |
| [`23168:229877`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229877) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Account Menu - Sign Out — [`23168:224555`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224555) | F-G |
| [`23168:229878`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229878) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Settings — [`23168:227738`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227738) | F-G |
| [`23168:229879`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229879) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Profile - Invite Friends — [`23168:225306`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-225306) | F-G |
| [`23168:229880`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229880) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Profile - Addresses — [`23168:227315`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227315) | F-G |
| [`23168:229881`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229881) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Profile - Identity verification · Intro — [`23168:227000`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227000) | F-G |
| [`23168:229882`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229882) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Profile Page — [`23168:224267`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224267) | F-G |
| [`23168:229883`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229883) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Account Menu - Switch Account — [`23168:224175`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224175) | F-G |
| [`23168:229884`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229884) | Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Profile - My Games — [`23168:224956`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224956) | F-G |
| [`23168:229885`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229885) | Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Profile - Achievements — [`23168:224817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224817) | F-G |
| [`23168:229886`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229886) | Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Profile - Edit Profile — [`23168:224630`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224630) | F-G |
| [`23168:229887`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229887) | Profile - Identity verification · Check front — [`23168:227131`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227131) | Profile - Identity verification · Camera · Back — [`23168:227179`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227179) | F-G |
| [`23168:229888`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229888) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Devices — [`23168:228297`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228297) | F-G |
| [`23168:229889`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229889) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Two-step verification — [`23168:228387`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228387) | F-G |
| [`23168:229890`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229890) | Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Settings — [`23168:227738`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227738) | F-G |
| [`23168:229891`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229891) | Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Profile privacy — [`23168:228612`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228612) | F-G |

### ۵.۳. تمام ۹ اتصال خارجی

گروه: [`23168:238230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238230). فریم‌های خارجی از صفحه والد v2 استخراج شده‌اند و در ۸۹ فریم داخلی شمارش نشده‌اند.

| Flow ID | مبدأ | مقصد | فاصله مبدأ / مقصد | اعتبار |
| --- | --- | --- | --- | --- |
| [`23168:238231`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238231) | Shop Page - Physical Prizes - Verify first — [`23168:218167`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-218167) | Profile - Identity verification · Intro — [`23168:227000`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227000) | 40 / 40 px | F-G |
| [`23168:238234`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238234) | Shop Page - Physical Prizes - Delivery — [`23168:218188`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-218188) | Profile - Addresses · Pick on map — [`23168:227330`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330) | 40 / 40 px | F-G |
| [`23168:238241`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238241) | Home Page — [`23168:184627`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184627) | Account Menu — [`23168:224050`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224050) | 462 / 40 px (نام)؛ 40 / 40 px (Expand) | F-N برای نام؛ F-G برای هندسه واقعی Home Expand |
| [`23168:238242`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238242) | Authentication — [`23168:229893`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229893) | Profile - Terms & Privacy — [`23168:226457`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226457) | 40 / 40 px | F-G |
| [`23168:238243`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238243) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Help Center - Home — [`23168:230083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-230083) | 40 / 40 px | F-G |
| [`23168:238245`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238245) | Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Wallet - Home · Rial — [`23168:233228`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-233228) | 40 / 40 px | F-G |
| [`23168:238246`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238246) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Notification settings — [`23168:237888`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-237888) | 40 / 40 px | F-G |
| [`23168:238247`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238247) | Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Help Center - Home — [`23168:230083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-230083) | 40 / 40 px | F-G |
| [`23168:238250`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238250) | Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Wallet - Home · Rial — [`23168:233228`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-233228) | 40 / 40 px | F-G |

**ملاحظه Home:** نام Vector `238241` از Home Page به Account Menu است. فاصله شروع فلش با فریم Home معمولی ۴۶۲px و فاصله انتها با Account Menu برابر ۴۰px است. فریم Home Expand با شناسه [`23168:184701`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184701) نیز در صفحه والد وجود دارد. در ممیزی مستقل، فاصله مبدأ تا Home Expand برابر ۴۰px و تا Home عادی ۴۶۲px تأیید شد. بنابراین مبدأ هندسی قطعی `184701` است؛ نام اصلی Vector حفظ می‌شود و مبدأ معنایی خانواده Home است. در `238242` فاصله مبدأ از Authentication اصلی ۴۰px و از Remembered Email Address (`229948`) صفر است؛ هر دو دارای متن حقوقی مشترک‌اند، ولی Trigger دقیق اثبات نشده است.

### ۵.۴. شناسه فریم‌های خارجی

| Node ID | نام فریم | نقش |
| --- | --- | --- |
| [`23168:218167`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-218167) | Shop Page - Physical Prizes - Verify first | فریم خارجی مرتبط |
| [`23168:218188`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-218188) | Shop Page - Physical Prizes - Delivery | فریم خارجی مرتبط |
| [`23168:184627`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184627) | Home Page | فریم خارجی مرتبط |
| [`23168:184701`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184701) | Home Page (Expand) | مبدأ هندسی تأییدشده 238241 |
| [`23168:229893`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229893) | Authentication | فریم خارجی مرتبط |
| [`23168:230083`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-230083) | Help Center - Home | فریم خارجی مرتبط |
| [`23168:233228`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-233228) | Wallet - Home · Rial | فریم خارجی مرتبط |
| [`23168:237888`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-237888) | Notification settings | فریم خارجی مرتبط |

### ۵.۵. تطبیق محتوایی اتصالات خارجی (F-C)

چهار ورودی و پنج خروجی؛ تمام ۹ اتصال از نظر محتوا سازگارند. جدول زیر مکمل رجیستری هندسی است، نه مجموعه فلش جدید.

| Flow | مبدأ / کنترل قابل مشاهده | مقصد / شاهد محتوا | نتیجه |
| --- | --- | --- | --- |
| 238231 | Shop Verify first `218167`؛ الزام احراز هویت برای جایزه فیزیکی | Intro `227000`؛ احراز هویت برای کارت و جایزه فیزیکی | فرایند مشترک، بازگشت نامشخص |
| 238234 | Shop Delivery `218188`؛ Add new address `218208` | Pick on map `227330`؛ Confirm location / Enter address manually | ورود مستقیم افزودن آدرس؛ نه فهرست آدرس‌ها |
| 238241 | Home `184627` / Expand `184701`؛ حساب در App Bar | Account Menu `224050` | مبدأ هندسی Expand؛ کنترل دقیق کلیک U |
| 238242 | Authentication `229893` و Remembered Email `229948`؛ Terms & Conditions / Privacy Policy | Legal `226457`؛ دو Tab حقوقی | خانواده مشترک؛ Tab آغازین و رفتار بازگشت U |
| 238243 | Account Menu Expand `224112`؛ Help & FAQ `224162` | Help Center Home `230083` | مسیر مستقیم رسم‌شده؛ رابطه با Modal پشتیبانی U |
| 238245 | Account Menu Expand؛ Wallet `224152` | Wallet Rial `233228` | مقصد مشترک |
| 238246 | Settings Expand `227674`؛ Notifications `227685` | Notification settings `237888` | مقصد بخش Notifications |
| 238247 | Settings Expand؛ Help & support `227717` | Help Center Home `230083` | مقصد مشترک |
| 238250 | Profile Expand `224346`؛ Wallet `224470` | Wallet Rial `233228` | مقصد مشترک |

تمام IDها پیشوند `23168:` دارند. مسیرهای بازگشت پس از KYC، افزودن آدرس و Legal وابسته به زمینه ورود هستند؛ مقصد نهایی در طراحی صریح نیست و نباید بدون تصمیم محصول قطعی فرض شود.

## ۶. تحلیل شاخه‌ها و نقشه‌های ناوبری

**راهنمای نمودار:** پیکان پیوسته نماینده Flow رسم‌شده در فیگما (در نمودار، نه رنگ/الگوی واقعی Stroke) است. پیکان نقطه‌چین با عنوان `same page / state` فقط ارتباط مفهومی نمایش‌های یک خانواده است. پیکان نقطه‌چین با عنوان `P` تصمیم مالک محصول است. مسیر بازگشت فرضی به نمودارها افزوده نشده است. برای جلوگیری از دوباره‌شماری، جداول فصل ۵ مرجع نهایی Flow IDها هستند.

### ۶.۱. Account Menu و مبدأهای اصلی

Account Menu با شناسه `224050` و Expand با `224112` نمای یک منو هستند. تمام ۷ فلش داخلی خروجی از Expand شروع می‌شوند. دو فلش خارجی از Expand به Help Center و Wallet وجود دارند. فریم Help & Support با شناسه `224480` وجود دارد، اما در فهرست فلش‌ها ورودی مستقیم به آن دیده نشد. Switch Account و Sign Out دو Modal روی Account Menu هستند.

```mermaid
flowchart TD
H[Home Expand 184701 - Home family] -->|238241 geometry| M[Account Menu 224050]
M -. same page .-> MX[Account Menu Expand 224112]
MX -->|229883| SW[Switch Account 224175]
MX -->|229882| P[Profile Page 224267]
MX -->|229881| K[Identity verification Intro 227000]
MX -->|229880| A[Addresses 227315]
MX -->|229879| I[Invite Friends 225306]
MX -->|229878| S[Settings 227738]
MX -->|229877| O[Sign Out 224555]
MX -->|238243| HC[Help Center Home 230083]
MX -->|238245| W[Wallet Rial 233228]
M -. host relation only .-> HM[Help & Support Modal 224480]
```

**عناصر دارای مقصد نامشخص:** در ساختار Account Menu Expand، گزینه‌های Manage your My Game account (`224137`)، Get My Game Plus (`224141`)، Inventory (`224154`)، My games (`224156`)، Terms of Use (`224167`) و Privacy (`224171`) وجود دارند؛ برای این نقاط، در مجموعه ۷۸ Flow نام‌گذاری‌شده اتصال مستقیم متناظر از Account Menu به مقصد مشخص نشده است. با شواهد محتوایی، My games → `224956`، Terms of Use → Legal Terms `226457` و Privacy → Legal Privacy `226739` نامزدهای قوی (F-C / I) هستند؛ این سه اتصال فلش مستقل ندارند و Trigger اجرایی تأیید نشده است. مقصد Manage account، Plus و Inventory همچنان U است. مسیر Close و خروج نهایی Sign Out نیز با فلش مستقل در این مجموعه مشخص نشده‌اند.

### ۶.۲. Switch Account — تصمیم قطعی مالک محصول

مبدأ: Account Menu Expand (`224112`)؛ مقصد اولیه: Switch Account Modal (`224175`)؛ فلش واقعی: `229883`. در Modal لایه عنوان Switch account (`224245`) و Add another account (`224263`) مشاهده شد.

پس از انتخاب حساب، تعیین مقصد **براساس پاسخ سرور درباره اعتبار توکن احراز هویت همان حساب** انجام می‌شود:

- توکن معتبر: انتقال به Home Page (`184627`).
- توکن نامعتبر: انتقال به Authentication (`229893`).

این دو مسیر از نوع P هستند و نباید به‌عنوان دو Vector جدید یا جزو ۷۸ فلش واقعی شمارش شوند. این تصمیم جایگزین برداشت قبلی مبنی بر تفکیک صرفاً براساس حساب موجود یا جدید است. مقصد دقیق Add another account و رفتار در خطای ارتباط با سرور جداگانه تأیید نشده‌اند.

```mermaid
flowchart TD
M[Account Menu Expand 224112] -->|229883 F-G| SW[Switch Account Modal 224175]
SW -. P .-> C{اعتبار توکن حساب انتخاب‌شده براساس پاسخ سرور}
C -. معتبر P .-> H[Home Page 184627]
C -. نامعتبر P .-> A[Authentication 229893]
```

### ۶.۳. Profile و مسیرهای مشترک

Profile Page از Account Menu قابل دسترسی است. از نسخه Expand پروفایل شش مسیر خروجی داریم: Edit Profile، Achievements، My Games، Settings، Profile privacy و Wallet. سه مقصد آخر مشترک با سایر بخش‌ها هستند. Edit Profile دارای Expand و Keyboard است و Achievements دارای Expand؛ برای این نسخه‌ها Route جداگانه فرض نمی‌شود.

```mermaid
flowchart TD
P[Profile Page 224267] -. same page .-> PX[Profile Expand 224346]
PX -->|229886| E[Edit Profile 224630]
PX -->|229885| A[Achievements 224817]
PX -->|229884| G[My Games 224956]
PX -->|229890| S[Settings 227738]
PX -->|229891| PP[Profile privacy 228612]
PX -->|238250| W[Wallet Rial 233228]
```

### ۶.۴. Invite Friends

با وجود نام Profile در عنوان فریم، ورودی ثبت‌شده از Account Menu Expand است (`229879`). مقصد QR از Invite Friends Expand باز می‌شود (`229823`). فریم QR دارای Modal روی صفحه میزبان است؛ مسیر بازگشت آن مستقل ثبت نشده است.

```mermaid
flowchart TD
M[Account Menu Expand 224112] -->|229879| I[Invite Friends 225306]
I -. same page .-> IX[Invite Friends Expand 224992]
IX -->|229823| QR[QR Modal 225620]
```

### ۶.۵. Identity verification — فرایند مستقل احراز هویت تکمیلی

۱۷ فریم در چهار Section و ۱۶ Flow مرتبط (۱۵ داخلی و یک خارجی) دارد. دو نقطه ورود به Intro ثبت شده‌اند: Account Menu Expand و Shop Physical Prizes Verify first. Camera Front، Camera Back و Camera Face فریم‌های دوربین متمایز هستند. Front tips و Selfie tips صفحات راهنمای مرحله‌ای همین فرایند هستند، نه Tour Guide عمومی. Your name و ID details نسخه Keyboard دارند. Date of birth یک Sheet روی ID details است، نه یک مرحله الزامی مستقل در زنجیره اصلی.

سه نتیجه جایگزین از یک خانواده Result با ساختار مشترک Header/Checklist از Checking رسم شده‌اند؛ هیچ‌یک به معنای عبور الزامی از نتیجه قبلی نیست. مبدأ اصلی ممکن است Shop یا Account Menu باشد؛ مقصد خروج از هر سه نتیجه هنوز تعیین نشده است. محتوای Verified باز شدن امکان سفارش کارت فیزیکی و دریافت جایزه را نشان می‌دهد؛ In review بررسی انسانی و اطلاع‌رسانی، Rejected امکان تلاش مجدد را نشان می‌دهد. الزام مجوز دوربین P در ۷.۵ ثبت شده است.

```mermaid
flowchart TD
M[Account Menu Expand 224112] -->|229881| I[Intro 227000]
SHOP[Shop Verify first 218167] -->|238231| I
I -->|229829| D[Document 227053]
D -->|229830| FT[Front tips 227083]
FT -->|229832| CF[Camera Front 227129]
CF -->|229831| CK[Check front 227131]
CK -->|229887| CB[Camera Back 227179]
CB -->|229835| ST[Selfie tips 227181]
ST -->|229833| CFace[Camera Face 227240]
CFace -->|229836| N[Your name 227242]
N -->|229834| ID[ID details 227259]
ID -->|229875| DOB[Date of birth Sheet 229477]
ID -->|229876| CH[Checking 227475]
CH -->|229840| V[Verified 227524]
CH -->|229841| R[In review 227575]
CH -->|229842| RJ[Rejected 227624]
```

### ۶.۶. Addresses

شش فریم؛ فهرست آدرس‌ها، انتخاب روی نقشه، دو شاخه Details و Manual، و Keyboard برای هر دو شاخه. ورودی مستقیم Shop به Pick on map است و از Addresses عبور نمی‌کند. مسیر پس از ذخیره آدرس، تفاوت مقصد براساس مبدأ و مسیر ویرایش یا حذف آدرس با فلش مستقل تأیید نشده‌اند. کنترل Confirm location به Details و Enter address manually به Manual از نظر محتوا سازگار است. الزام Location و نقشه نشان یا بلد در ۷.۵ آمده است.

```mermaid
flowchart TD
M[Account Menu Expand 224112] -->|229880| A[Addresses 227315]
A -->|229837| MAP[Pick on map 227330]
SHOP[Shop Delivery 218188] -->|238234| MAP
MAP -->|229839| D[Details 227356]
MAP -->|229838| MAN[Manual 227388]
D -. same page .-> DK[Details Keyboard 227413]
MAN -. same page .-> MK[Manual Keyboard 227447]
```

### ۶.۷. Settings Hub

دو ورودی داخلی از Account Menu Expand و Profile Expand دارد. نسخه Expand تنظیمات ۱۲ مقصد داخلی و ۲ مقصد خارجی دارد. تمام این اتصالات به‌صورت مستقیم در فیگما رسم شده‌اند؛ Delete account یک Modal روی Settings است. Log Out نیز در Settings وجود دارد (F-C)؛ استفاده از همان Modal خروج یا نمایش تأیید معادل هنوز U است. کنترل Show page tours again طبق تصمیم P در فصل ۸ مستند شده است؛ Devices و Two-step verification علاوه بر Settings از Password & security نیز ورودی دارند.

```mermaid
flowchart TD
M[Account Menu Expand 224112] -->|229878| S[Settings 227738]
P[Profile Expand 224346] -->|229890| S
S -. same page .-> SX[Settings Expand 227674]
SX -->|229865| AP[Appearance 229424]
SX -->|229873| LA[Language 229452]
SX -->|229874| SO[Sound & haptics 227906]
SX -->|229871| PS[Password & security 226183]
SX -->|229888| DE[Devices 228297]
SX -->|229889| TW[Two-step verification 228387]
SX -->|229870| PP[Profile privacy 228612]
SX -->|229869| LI[Linked Accounts 226214]
SX -->|229868| DS[Data & storage 228054]
SX -->|229872| RP[Responsible play 228799]
SX -->|229867| TP[Terms & Privacy 226457]
SX -->|229866| DL[Delete account 229349]
SX -->|238246| NO[Notification settings 237888]
SX -->|238247| HC[Help Center Home 230083]
```

### ۶.۸. Password & security / Change Password

Password & security (`226183`) سه خروجی دارد. مسیر Change Password حساب با Modal تغییر رمز در Two-step verification فرق دارد. در خانواده تغییر رمز هفت فریم وجود دارد؛ Modal Change Password پس از اعتبارسنجی رمز فعلی به Set New Password می‌رسد (شرط موفقیت استنباطی) و مسیر جایگزین از Modal Reset Password و Verify Email یا Verify Phone نیز وجود دارد. دو نمای Verify خانواده تأیید با کانال‌های جایگزین‌اند. الزام دریافت SMS فقط در شاخه Phone در ۷.۵ آمده است. Toast نهایی `229791` یک وضعیت نمایش پیام روی ساختار Password & security است؛ نباید به‌عنوان یک صفحه مستقل موفقیت جدید فرض شود.

```mermaid
flowchart TD
PS[Password & security 226183] -->|229862| CP[Change Password Modal 229543]
PS -->|229863| D[Devices 228297]
PS -->|229864| TW[Two-step verification 228387]
CP -->|229859| RP[Reset Password Modal 229642]
CP -->|229861| NP[Set New Password 229737]
RP -->|229855| VE[Verify Email 229685]
RP -->|229856| VP[Verify Phone 229711]
VE -->|229857| NP
VP -->|229858| NP
NP -->|229860| T[Password Changed Toast 229791]
```

### ۶.۹. Devices / Two-step verification

هر دو از Settings Expand و Password & security قابل دسترسی هستند. Devices Expand به Modal خروج از نشست متصل است. Two-step verification دو Modal مستقل Turn off و Change password دارد؛ نسخه Keyboard فقط برای Modal دوم طراحی شده است.

```mermaid
flowchart TD
SX[Settings Expand 227674] -->|229888| D[Devices 228297]
PS[Password & security 226183] -->|229863| D
D -. same page .-> DX[Devices Expand 228259]
DX -->|229844| DS[Sign out session Modal 228335]
SX -->|229889| T[Two-step verification 228387]
PS -->|229864| T
T -->|229845| OFF[Turn off Modal 228419]
T -->|229846| CH[Change password Modal 228464]
CH -. same page .-> CHK[Keyboard 228515]
```

### ۶.۱۰. Linked Accounts

شش فریم شامل صفحه اصلی، Modal Link Account، Browser Sign In، وضعیت Keyboard، State Linked همراه Toast و Modal Disconnect. این خانواده از Settings Expand وارد می‌شود. Sign In Browser بخشی از مسیر اتصال حساب است و نباید با Authentication اصلی یکی فرض شود. Sign In از نظر ساختاری Browser Sheet روی Linked Accounts است و متن آن بازگشت خودکار پس از ورود موفق را تصریح می‌کند. Linked `226335` همان خانواده صفحه پایه `226214` با State متصل و Toast است. مقصد پس از Disconnect مشخص نشده است.

```mermaid
flowchart TD
SX[Settings Expand 227674] -->|229869| L[Linked Accounts 226214]
L -->|229826| M[Link Account Modal 226241]
M -->|229824| B[Sign In Browser 226283]
B -. same page .-> BK[Sign In Keyboard 226404]
B -->|229825| OK[Linked state + Toast 226335]
OK -->|229827| DC[Disconnect Modal 226364]
```

### ۶.۱۱. Profile privacy / Data & storage

Profile privacy از دو مبدأ به یک فریم `228612` متصل است. Modal Points & level از نسخه Expand باز می‌شود. Data & storage نیز یک زیرصفحه Storage usage دارد که هر دو دارای نسخه Expand هستند. پاک‌سازی فقط داده‌های قابل حذف و کش متعلق به My Game است؛ الزام P و قیود محتوایی در ۷.۵.

```mermaid
flowchart TD
SX[Settings Expand 227674] -->|229870| P[Profile privacy 228612]
PX[Profile Expand 224346] -->|229891| P
P -. same page .-> PE[Profile privacy Expand 228568]
PE -->|229847| M[Points & level Modal 228656]
SX -->|229868| D[Data & storage 228054]
D -. same page .-> DX[Data & storage Expand 228010]
DX -->|229843| U[Storage usage 228178]
U -. same page .-> UX[Storage usage Expand 228098]
```

### ۶.۱۲. Responsible play

پنج فریم در یک Section: صفحه، Expand و سه Modal. فلش Daily limit → Limit reached در فیگما موجود است؛ این فلش به‌تنهایی شرط دقیق زمان نمایش Limit reached یا بازگشت از آن را تعیین نمی‌کند. متن Limit reached رسیدن به سقف روزانه را بیان می‌کند، نه نمایش فوری پس از تنظیم سقف. دریافت زمان استفاده از Android Settings الزام P است (۷.۵).

```mermaid
flowchart TD
SX[Settings Expand 227674] -->|229872| R[Responsible play 228799]
R -. same page .-> RX[Responsible play Expand 228720]
RX -->|229849| D[Daily limit 228878]
RX -->|229848| T[Take a break 229090]
D -->|229850| L[Limit reached 228996]
```

### ۶.۱۳. Terms & Privacy

خانواده Legal مشترک میان Authentication و Settings، دارای دو Tab واقعی Terms & Conditions و Privacy Policy با عنوان و ساختار مشترک؛ فلش 229828 از Terms Expand به Privacy Policy رسم شده ولی از نظر معنایی تغییر Tab است، نه الزام به Route جداگانه. لینک‌های Terms of Use و Privacy در Account Menu نیز شواهد محتوایی قوی برای همین خانواده دارند (F-C / I)، بدون فلش مستقل.

```mermaid
flowchart TD
A[Authentication 229893] -->|238242| T[Terms & Privacy 226457]
SX[Settings Expand 227674] -->|229867| T
T -. same page .-> TX[Terms & Privacy Expand 226598]
TX -->|229828| P[Privacy Policy 226739]
P -. same page .-> PX[Privacy Policy Expand 226869]
```

### ۶.۱۴. Delete account — خانواده وضعیت ورود کد و خروج مشترک

هفت فریم: Modal آغاز روی Settings، علت، تأیید هویت، سه State کد و نتیجه حذف. سه State با فاصله افقی ۲۰px و ساختار یکسان کنار هم هستند؛ یک خانواده ورود کد، نه سه Route یا ترتیب الزامی. مسیر رسم‌شده بعد از Code Error به Deleted می‌رسد. در بررسی مجدد هندسی، نقطه شروع فلش `229853` در مختصات مطلق `(34506, 36024)` و نقطه پایان `(35006, 36024)` بود. فاصله شروع از Code Empty برابر ۸۸۴px، از Code Filled برابر ۴۶۲px و از Code Error برابر ۴۰px است. پس این مورد فقط خطای نام‌گذاری احتمالی نیست؛ در هندسه نیز اتصال از فریم Error آغاز می‌شود.

**تفسیر اصلاح‌شده (I):** طبق قرارداد چیدمان این فایل، فلش از نمای انتهایی خانواده Code می‌تواند خروج مشترک خانواده را نشان دهد؛ نباید خطای کد را به‌عنوان شرط حذف تلقی کرد. فقط پس از اعتبارسنجی موفق کد و موفقیت عملیات حذف، نتیجه Deleted مجاز است؛ خطا در همان خانواده باقی می‌ماند. جزئیات اجرایی تأیید سرور و مقصد بعد از Deleted هنوز U است. متن واقعی فریم Deleted بازخوانی شد: `Your account is deleted` و `We are sorry to see you go. You can create a new account anytime.`؛ احتمال محتوای نامرتبط در متن قابل مشاهده رفع شد.

```mermaid
flowchart TD
SX[Settings Expand 227674] -->|229866| D[Delete account Modal 229349]
D -->|229854| R[Reason 229193]
R -->|229851| C[Confirm its you 229225]
C -->|229852| E[Code Empty 229247]
E -. state family only .-> F[Code Filled 229273]
F -. state family only .-> X[Code Error 229299]
X -->|229853 physical arrow - family exit| OK[Deleted 229325]
```

نقشه معنایی (I، مستقل از رجیستری فلش):

```mermaid
flowchart TD
C[Code family - Empty / Filled / Error] --> V{Verification and deletion successful?}
V -->|No| E[Remain in code family / show error]
V -->|Yes| D[Deleted 229325]
```

این نمودار بیان شرط ایمنی فرایند است و Flow جدید Figma محسوب نمی‌شود.

### ۶.۱۵. Appearance، Language و Sound & haptics

Appearance (`229424`) و Language (`229452`) هر کدام یک فریم دارند. Sound & haptics (`227906`) دارای Expand (`227803`) است. هر سه از Settings Expand ورودی مستقیم دارند؛ مسیر خروجی یا زیرصفحه دیگری در Flow Arrowهای مرتبط دیده نشده است. ساختار زنده Appearance و Language شامل Header/Body/Footer و فاقد Modal است؛ نوع Page تأیید شد. گروه Volume `227813` زیرلایه Sound & haptics Expand است و الزام کنترل صوت HTML5 در ۷.۵ مستند شده است.

## ۷. نسخه‌های نمایشی و خانواده‌های State

### ۷.۱. نگاشت Expand به فریم معمولی

| Expand | فریم معمولی | اعتبار |
| --- | --- | --- |
| Account Menu (Expand) — [`23168:224112`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224112) | Account Menu — [`23168:224050`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224050) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile Page (Expand) — [`23168:224346`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224346) | Profile Page — [`23168:224267`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224267) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile - Edit Profile (Expand) — [`23168:224754`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224754) | Profile - Edit Profile — [`23168:224630`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224630) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile - Achievements (Expand) — [`23168:224886`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224886) | Profile - Achievements — [`23168:224817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224817) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile - Invite Friends (Expand) — [`23168:224992`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224992) | Profile - Invite Friends — [`23168:225306`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-225306) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile - Terms & Privacy (Expand) — [`23168:226598`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226598) | Profile - Terms & Privacy — [`23168:226457`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226457) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile - Terms & Privacy · Privacy Policy (Expand) — [`23168:226869`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226869) | Profile - Terms & Privacy · Privacy Policy — [`23168:226739`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226739) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Settings (Expand) — [`23168:227674`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227674) | Settings — [`23168:227738`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227738) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Sound & haptics (Expand) — [`23168:227803`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227803) | Sound & haptics — [`23168:227906`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227906) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Data & storage (Expand) — [`23168:228010`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228010) | Data & storage — [`23168:228054`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228054) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Storage usage (Expand) — [`23168:228098`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228098) | Storage usage — [`23168:228178`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228178) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Devices (Expand) — [`23168:228259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228259) | Devices — [`23168:228297`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228297) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Profile privacy (Expand) — [`23168:228568`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228568) | Profile privacy — [`23168:228612`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228612) | F-S / I؛ هم‌خانواده، نه فلش مستقل |
| Responsible play (Expand) — [`23168:228720`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228720) | Responsible play — [`23168:228799`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228799) | F-S / I؛ هم‌خانواده، نه فلش مستقل |

**شاهد هندسی:** ۱۳ جفت Expand با فاصله افقی ۲۰px، Privacy Policy Expand `226869` با فاصله عمودی ۲۰px از `226739` قرار دارد. همه ۸ Keyboard با فاصله عمودی ۲۰px از فریم پایه متناظر قرار گرفته‌اند. فاصله رایج میان مراحل مستقل ۵۸۰px است؛ مجاورت به‌تنهایی اثبات یکی بودن Route نیست.

### ۷.۲. نگاشت Keyboard به فریم پایه

| Keyboard | فریم پایه | اعتبار |
| --- | --- | --- |
| Profile - Edit Profile · Keyboard — [`23168:224692`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224692) | Profile - Edit Profile — [`23168:224630`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224630) | F-S / I؛ وضعیت کیبورد |
| Profile - Linked Accounts · Sign In · Keyboard — [`23168:226404`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226404) | Profile - Linked Accounts · Sign In — [`23168:226283`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-226283) | F-S / I؛ وضعیت کیبورد |
| Profile - Identity verification · Your name · Keyboard — [`23168:227276`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227276) | Profile - Identity verification · Your name — [`23168:227242`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227242) | F-S / I؛ وضعیت کیبورد |
| Profile - Identity verification · ID details · Keyboard — [`23168:227295`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227295) | Profile - Identity verification · ID details — [`23168:227259`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227259) | F-S / I؛ وضعیت کیبورد |
| Profile - Addresses · Details · Keyboard — [`23168:227413`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227413) | Profile - Addresses · Details — [`23168:227356`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227356) | F-S / I؛ وضعیت کیبورد |
| Profile - Addresses · Manual · Keyboard — [`23168:227447`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227447) | Profile - Addresses · Manual — [`23168:227388`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227388) | F-S / I؛ وضعیت کیبورد |
| Two-step verification · Change password · Keyboard — [`23168:228515`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228515) | Two-step verification · Change password — [`23168:228464`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228464) | F-S / I؛ وضعیت کیبورد |
| Profile - Password & Security · Change Password · Keyboard — [`23168:229592`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229592) | Profile - Password & Security · Change Password — [`23168:229543`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229543) | F-S / I؛ وضعیت کیبورد |

### ۷.۳. سایر حالت‌های غیرمستقل یا وابسته

- Account Menu: Switch Account، Help & Support، Sign Out (Modalهای روی منو).
- Invite Friends: QR Modal.
- Linked Accounts: Link Account و Disconnect (Modal)، Linked (State + Toast روی همان صفحه)، Sign In (Browser Sheet روی میزبان).
- Identity verification: Date of birth Sheet، Checking و سه نتیجه جایگزین یک خانواده Result.
- Devices: Sign out session Modal.
- Two-step verification: Turn off و Change password Modal.
- Profile privacy: Points & level Modal.
- Responsible play: Daily limit، Limit reached و Take a break Modal.
- Delete account: Modal آغاز روی Settings، Code Empty / Filled / Error به‌عنوان خانواده ورود کد، Deleted به‌عنوان نتیجه.
- Change Password: Change Password و Reset Password دو Modal روی Password & security؛ Password Changed Toast روی همان صفحه.
- Legal: Terms & Conditions و Privacy Policy دو Tab در خانواده مشترک، هرکدام با نمای عادی و Expand.
- Password recovery: Verify Email و Verify Phone دو کانال جایگزین، بدون فرض Route اجرایی مشترک قطعی.

این طبقه‌بندی، شمارش Route مستقل یا تعریف Navigation Stack نیست. رفتار باز و بسته شدن، Back، Dismiss و زمان انتقال State باید با شواهد یا تصمیم محصول تعیین شود.

### ۷.۴. رجیستری Modal و میزبان (F-S)

| میزبان پایه | Modal | Keyboard وابسته |
| --- | --- | --- |
| Account Menu `224050` | Switch Account `224175` | — |
| Account Menu `224050` | Help & Support `224480` | — |
| Account Menu `224050` | Sign Out `224555` | — |
| Invite Friends `225306` | QR `225620` | — |
| Linked Accounts `226214` | Link Account `226241` | — |
| Linked Accounts `226214` / Connected `226335` | Disconnect `226364` | — |
| Devices `228297` | Sign out session `228335` | — |
| Two-step verification `228387` | Turn off `228419` | — |
| Two-step verification `228387` | Change password `228464` | `228515` |
| Profile privacy `228612` | Points & level `228656` | — |
| Responsible play `228799` | Daily limit `228878` | — |
| Responsible play `228799` | Limit reached `228996` | — |
| Responsible play `228799` | Take a break `229090` | — |
| ID details `227259` | Date of birth `229477` | — |
| Settings `227738` | Delete account `229349` | — |
| Password & security `226183` | Change Password `229543` | `229592` |
| Password & security `226183` | Reset Password `229642` | — |

۱۷ Modal متمایز و دو Keyboard وابسته؛ Browser Sheet و Toast جداگانه طبقه‌بندی می‌شوند. این شمارش شامل مجوزهای سیستمی جدید زیر نیست. تمام شناسه‌ها پیشوند `23168:` دارند.

### ۷.۵. الزامات تکمیلی مالک محصول (P) و ملاحظات فنی (T)

این هفت مورد الزام صریح محصول هستند، نه فریم/Vector موجود. در پیاده‌سازی، مجوزها در زمان نیاز و تنها در صورت نبود دسترسی بررسی/درخواست شوند؛ وضعیت رد، لغو یا سلب دسترسی باید مدیریت شود. افزودن پنجره درخواست مجوز به جریان اجرایی به معنی افزایش شمارش ۸۹ فریم یا ۷۸ فلش طراحی نیست.

#### P-01 — مجوز دوربین در Identity verification

- مرجع مالک محصول: [Check front — 23168:227131](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227131). پیش از استفاده از دوربین، Modal توضیح/درخواست دسترسی و درخواست واقعی سیستم‌عامل در صورت نیاز در نظر گرفته شود.
- شاهد F-S: این فریم بازبینی عکس روی مدرک است؛ دوربین Front `227129` پیش از آن و دوربین Back `227179` بعد از آن قرار دارند؛ دوربین Face `227240` نیز در ادامه است. برای جلوگیری از باز شدن دوربین بدون مجوز، کنترل اولیه قبل از اولین Camera Front انجام شود؛ در Check front نیز پیش از Retake یا ادامه به Camera Back اعتبار مجوز بررسی شود. این تنظیم زمان، ملاحظه T برای تحقق الزام P است؛ نه تغییر فلش.
- در صورت رد، دوربین بدون مجوز باز نشود؛ امکان درخواست مجدد در صورت مجاز بودن و بازگشت/رفتن به تنظیمات دستگاه فراهم باشد. مجوز دوربین معتبر برای هر سه مرحله دوباره درخواست نشود.

#### P-02 — عکس پروفایل و دسترسی تصویر/دوربین

- مرجع: [Avatar — 23168:224638](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224638). این Node زیرلایه Avatar Block در Edit Profile `224630` است، نه فریم مستقل. الزام در خانواده Edit Profile شامل Expand `224754` و Keyboard `224692` اعمال شود.
- هنگام انتخاب عکس پروفایل، امکان انتخاب تصویر موجود یا گرفتن عکس با دوربین فراهم و دسترسی لازم برای همان انتخاب اخذ شود؛ انتخاب کاربر به معنی اجازه دسترسی گسترده به همه تصاویر نیست. در صورت لغو/رد، تصویر فعلی حفظ شود.
- T: در Android انتخاب‌گر سیستمی Photo Picker یا انتخاب فایل سازگار با نسخه‌های پایین‌تر، دسترسی انتخابی به تصویر می‌دهد و معمولاً مجوز عمومی گالری لازم ندارد. برای استفاده مستقیم از دوربین، مجوز لازم سیستم درخواست شود. [راهنمای رسمی Android درباره حداقل‌سازی مجوزها](https://developer.android.com/privacy-and-security/minimize-permission-requests).

#### P-03 — Location و اتصال به نقشه نشان یا بلد

- مرجع: [Pick on map — 23168:227330](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330). هنگام استفاده از موقعیت فعلی، دسترسی Location در صورت نیاز گرفته شود؛ نقشه باید در پیاده‌سازی از سرویس **نشان یا بلد** استفاده کند. انتخاب نهایی ارائه‌دهنده، کلید سرویس، قرارداد API/SDK و شرایط دسترسی هنوز تعیین نشده است.
- این الزام در هر دو ورودی Addresses `227315` و Shop Delivery `218188` مشترک است؛ نتیجه انتخاب نقشه به Details `227356` و ورود دستی به Manual `227388` می‌رود.
- T: دسترسی مکانی در زمان استفاده کافی است؛ در صورت رد مجوز، جست‌وجو و انتخاب دستی روی نقشه یا ورود دستی آدرس در صورت امکان باقی بماند. دسترسی پس‌زمینه بدون نیاز مشخص درخواست نشود.

#### P-04 — اثر Sound & haptics بر بازی‌های HTML5

- مرجع: [Group · Volume — 23168:227813](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227813)، زیرلایه Sound & haptics Expand `227803`؛ فریم پایه `227906`.
- مقادیر و کنترل‌های واقعی نمونه: Master volume، Music، Game effects، Voice chat و Menu sounds. تنظیمات صوتی مرتبط باید بر بازی‌های HTML5 داخل اپلیکیشن نیز اثر بگذارند؛ صرفاً تغییر صدا در منوی اپ کافی نیست.
- T: اعمال تنظیمات به بازی‌ها از طریق لایه مشترک ارتباط با محیط اجرای HTML5 و قرارداد کنترل صدای بازی انجام شود؛ کنترل تفکیکی Music / Effects / Voice فقط برای بازی‌هایی که آن کانال‌ها را پشتیبانی می‌کنند قابل تضمین است. کنترل صوت بازی native مستقل از این الزام است و ادعای کنترل سراسری صدای سایر برنامه‌ها نشود. نحوه رفتار بازی‌های فاقد API صوتی هنوز نیازمند تصمیم فنی است.

#### P-05 — Responsible play و Android Usage Access

- مرجع: [Responsible play Expand — 23168:228720](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228720) و پایه `228799`. اتصال به تنظیمات Android برای دریافت زمان استفاده کاربر از اپلیکیشن لازم است؛ داده‌های واقعی جایگزین اعداد نمونه طراحی شوند.
- T: Android `UsageStatsManager` و دسترسی ویژه `PACKAGE_USAGE_STATS`؛ در صورت نیاز هدایت کاربر به `Settings.ACTION_USAGE_ACCESS_SETTINGS` و بررسی نتیجه پس از بازگشت. این مجوز یک Runtime Permission معمولی نیست. تنها اطلاعات لازم برای Responsible play پردازش شود؛ [مستندات رسمی UsageStatsManager](https://developer.android.com/reference/android/app/usage/UsageStatsManager).
- زمان foreground اپ با زمان واقعی هر بازی HTML5 یکسان نیست؛ برای آمار per-game داخل اپ و سقف دقیق بازی، ثبت زمان نشست بازی نیز لازم است. دامنه آمار native خارجی و رفتار عدم اعطای Usage Access نیازمند تصمیم فنی/محصول است؛ از نمایش آمار ساختگی یا صفر به جای داده ناموجود خودداری شود. راهکار iOS جداگانه تعیین شود.

#### P-06 — دسترسی دریافت کد SMS در Reset Password

- مرجع: [Reset Password — 23168:229642](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-229642)، Modal انتخاب کانال. بعد از انتخاب مسیر تلفن و در صورت نداشتن دسترسی لازم، امکان دریافت/خواندن کد پیامک با رضایت کاربر فراهم شود. شاخه Verify Phone `229711` مشمول است؛ شاخه Verify Email `229685` به مجوز SMS نیاز ندارد.
- T: برای دریافت OTP، اولویت SMS Retriever API (بدون مجوز گسترده خواندن SMS، در صورت سازگاری پیام سرور و Google Play services) یا SMS User Consent API (رضایت برای یک پیام) است، نه `READ_SMS` عمومی. درخواست دسترسی به تمام پیام‌ها صرفاً برای OTP لازم نیست. در نبود این قابلیت یا رد رضایت، ورود دستی کد و Resend همچنان کار کنند. [راهنمای SMS Retriever](https://developers.google.com/identity/sms-retriever/overview) و [SMS User Consent](https://developers.google.com/identity/sms-retriever/user-consent/overview).
- این بند هدف مالک محصول (دریافت کد پیامکی) را حفظ می‌کند ولی انتخاب مجوز گسترده را الزام قطعی نمی‌داند؛ سازگاری با توزیع اپ و نسخه دستگاه باید در طراحی فنی بررسی شود.

#### P-07 — مدیریت کش و داده‌های متعلق به اپلیکیشن

- مرجع: [Data & storage Section — 23168:228009](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-228009)، فریم‌های `228054` / `228010` و Storage usage `228178` / `228098`. این Node یک Section است نه صفحه مستقل.
- فقط کش، فایل‌های موقت و داده‌های قابل حذف متعلق به My Game مدیریت شوند؛ گزارش حجم واقعی و پاک‌سازی موارد مجاز مطابق انتخاب کاربر. متن Figma تصریح می‌کند پاک‌سازی کش بازی‌ها، پیشرفت و Wallet را حذف نمی‌کند و رسانه پاک‌شده در صورت نیاز دوباره دانلود می‌شود.
- حذف کش نباید به حذف حساب، توکن ورود، اطلاعات ضروری، داده‌های ذخیره بازی، بسته نصب‌شده یا Wallet منجر شود. پاک‌سازی داده برنامه‌های دیگر یا کل داده اپ خارج از دامنه این قابلیت است. تفکیک کش رسانه، تصاویر، فایل‌های موقت و سایر دسته‌های قابل پاک‌سازی و به‌روزرسانی حجم بعد از عملیات لازم است؛ امکان پاک‌سازی هر دسته به نوع و مالکیت داده بستگی دارد.

### ۷.۶. وابستگی‌های مشترک بدون فلش مستقل

| کنترل / فرایند | رابطه | اعتبار |
| --- | --- | --- |
| Account Menu My games `224156` | My Games `224956` | F-C / I |
| Account Menu Terms / Privacy | Legal با Tab متناظر | F-C / I |
| Settings Log Out | عملیات خروج مشابه Account Menu؛ میزبان و مقصد پس از خروج U | F-C / I |
| Settings Show page tours again `227697` | فعال‌سازی دوباره تور بخش‌های دارای Tour | P / F-C |
| Profile Avatar | مجوز/انتخاب رسانه و Camera | P / T |
| KYC | Camera permission، دوربین Front/Back/Face و بازبینی | P / T |
| Addresses | Location و نقشه نشان یا بلد؛ دو زمینه ورود | P |
| Sound & haptics | صدای بازی‌های HTML5 | P |
| Responsible play | آمار زمان استفاده Android | P |
| Reset Password Phone | دریافت کد SMS | P / T |
| Data & storage | کش و داده قابل حذف خود اپ | P |

این جدول هیچ Flow Arrow تازه‌ای به ۷۸ فلش اضافه نمی‌کند.

## ۸. Tour و Prototype

هیچ فریم نام‌گذاری‌شده Tour Guide در ۸۹ فریم داخلی یافت نشد و مالک محصول تصریح کرد Settings تور اختصاصی ندارد. طبق تصمیم P، تور هر بخش دارای Tour به‌طور پیش‌فرض فقط در اولین ورود کاربر به همان بخش نمایش داده می‌شود. کنترل `Show page tours again` ([23168:227697](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227697)) در Settings Expand `227674` امکان اجرای مجدد تورها را فعال می‌کند. متن طراحی: `Each page shows its tour once, then this turns itself off`. مدل منطقی: فعال‌سازی مجدد اجازه یک نوبت نمایش در ورود بعدی به هر بخش دارای Tour را می‌دهد؛ بعد از نمایش، وضعیت همان بخش مصرف می‌شود. جزئیات ذخیره‌سازی و زمان بازگشت سوییچ کلی به Off تصمیم فنی باقی می‌ماند؛ هیچ Tour جدید برای Settings و هیچ Route مستقیم به یک Tour خاص فرض نشود. Front tips و Selfie tips دو فریم مرحله‌ای KYC هستند و مسیرهایشان در فصل ۶ ثبت شده است. عدم وجود Tour Guide در این Section، نبود مطلق آموزش در بخش‌های خارجی یا در سایر نسخه‌های فایل را ثابت نمی‌کند.

در تلاش‌های اولیه برای استخراج سراسری Prototype Reactions، ابزار فیگما خطای داخلی برگرداند. بنابراین تعداد و نوع Prototype Actionها برای Settings تأیید نشده است و نباید صفر اعلام شود. بررسی نام و هندسه ۷۸ فلش، جایگزین تأیید کلیک‌پذیری واقعی یا Transitionهای Prototype نیست.

## ۹. موارد باز و پرسش‌های پیش از تأیید نهایی

| شناسه | موضوع | شواهد فعلی | وضعیت / تصمیم لازم |
| --- | --- | --- | --- |
| OPEN-01 | Help & Support | فریم `224480` وجود دارد؛ `238243` مستقیم از Account Menu Expand به Help Center می‌رود. | آیا Modal واسط است، مسیر مستقل است، یا نمونه‌ای بدون اتصال؟ |
| OPEN-02 | Delete Account | نام و هندسه `229853` واقعاً Error → Deleted است. | تفسیر خانواده Code اصلاح شد؛ جزئیات شرط موفقیت و پاسخ سرور U؛ حذف با کد نامعتبر مجاز نیست. |
| OPEN-03 | Identity Verification | دو مبدأ، سه نتیجه؛ فلش خروج نتیجه‌ها ثبت نشده است. | مقصد Verified / In review / Rejected و رفتار بازگشت به Shop یا Account Menu تعیین شود. |
| OPEN-04 | Addresses | دو نقطه ورود به خانواده؛ Details و Manual مقصدهای رسم‌شده هستند. | مقصد پس از ثبت آدرس و بازگشت به جریان Shop در صورت ورود از Shop تعیین شود. |
| OPEN-05 | Switch Account | مالک محصول مقصد را براساس اعتبار توکن در پاسخ سرور تعیین کرد. | **حل‌شده برای انتخاب حساب**؛ مسیر Add another account و خطای شبکه هنوز خارج از تصمیم صریح است. |
| OPEN-06 | Home → Account Menu | نام `238241` مبدأ Home Page را ثبت می‌کند؛ فاصله شروع با فریم معمولی 462px است. | **حل‌شده:** مبدأ هندسی Home Expand `184701` با فاصله 40px؛ نام Vector حفظ شود. |
| OPEN-07 | Account Menu items | Manage account، Plus، Inventory، My games، Terms و Privacy در فریم Expand مشاهده شدند. | My games، Terms و Privacy مقصد محتوایی قوی دارند؛ Trigger مستقل U. Manage account، Plus، Inventory، Close/Sign Out نهایی همچنان U. |
| OPEN-08 | مسیرهای برگشت | Back / Dismiss / Cancel / Save در رجیستری فلش‌ها کامل نیستند. | تعیین مقصد و رفتار دقیق در هر خانواده، بدون فرض بازگشت همگانی. |
| OPEN-09 | Prototype | خواندن کامل Reactions با خطا مواجه شد. | بررسی جداگانه و تأیید تعاملات واقعی. |
| OPEN-10 | رنگ Flow | هر ۷۸ Vector خاکستری خط‌چین است. | معنای قراردادی خط و رنگ از Legend یا طراح تأیید شود. |
| OPEN-11 | Delete account copy | نام لایه متن نامرتبط احتمالی در فریم Deleted. | **حل‌شده:** متن واقعی Deleted بازخوانی و سازگار تأیید شد؛ نام لایه به‌تنهایی ملاک نیست. |

### موارد باز تکمیلی پس از تصمیم‌های جدید

| شناسه | موضوع | وضعیت باقی‌مانده |
| --- | --- | --- |
| OPEN-12 | نقشه | انتخاب نهایی نشان یا بلد و بررسی SDK/API و کلید سرویس |
| OPEN-13 | HTML5 sound | قرارداد کنترل کانال‌های صوت و رفتار بازی فاقد پشتیبانی |
| OPEN-14 | Responsible play | دامنه آمار native، تفکیک foreground و زمان بازی، رفتار عدم مجوز و iOS |
| OPEN-15 | OTP | انتخاب Retriever / Consent و سازگاری Backend و دستگاه؛ ورود دستی fallback |
| OPEN-16 | Permissions | طراحی متن توضیح مجوز، وضعیت رد/لغو و بازگشت؛ بدون افزودن فریم فرضی به رجیستری |
| OPEN-17 | Settings Log Out | میزبان تأیید خروج و مقصد پس از خروج |
| OPEN-18 | Tour | جزئیات فنی ذخیره وضعیت و زمان خاموش شدن کنترل کلی؛ سیاست نمایش یک‌باره قطعی است |
| OPEN-19 | Linked Accounts / Two-step | مقصد بعد از Disconnect و ادامه تغییر رمز دومرحله‌ای |

تصمیم‌های P-01 تا P-07 و سیاست Tour از سوی مالک محصول تعیین شده‌اند؛ این موارد باز به معنی نامشخص بودن اصل الزام نیستند.

## ۱۰. وضعیت پوشش و نتیجه

| قلم بررسی | وضعیت |
| --- | --- |
| ۲۸ زیربخش و ۸۹ فریم | کامل در محدوده metadata خوانده‌شده |
| نام و شناسه همه فریم‌ها | ثبت شده |
| ۱۴ Expand و ۸ Keyboard | ثبت و به فریم پایه نگاشت شده |
| ۶۹ Flow داخلی | نام، شناسه، مبدأ و مقصد، هندسه کامل |
| ۹ Flow خارجی | تمام ۹ مورد از نظر محتوا سازگار؛ ۸ مطابق نام و هندسه، ۱ مبدأ هندسی Expand تأیید شده؛ هم‌پوشانی Authentication ثبت شده |
| خصوصیات Stroke همه ۷۸ Flow | ثبت شده |
| مسیر شرطی Switch Account | تأیید مالک محصول، جدا از فلش‌ها |
| خانواده Code Delete account | هندسه Error → Deleted حفظ؛ تفسیر معنایی خروج مشترک خانواده؛ شرط اجرایی U |
| ۱۷ Modal و دو Keyboard وابسته | میزبان‌ها ثبت و سه طبقه‌بندی غلط اصلاح شد |
| تصمیم‌های تکمیلی P | ۷ الزام و سیاست Tour ثبت؛ بدون افزایش شمارش فریم/فلش |
| Content Navigation / Cross-Section | شواهد محتوایی ۹ اتصال خارجی و کنترل‌های حساس داخلی ثبت شد |
| Prototype، رفتار بازگشت و Trigger دکمه‌ها | تأیید نشده به‌صورت جامع |
| بررسی بصری تمام ۸۹ فریم | کامل نشده؛ هویت عمدتاً از نام و ساختار خوانده شده |
| تغییر فایل اصلی فیگما | انجام نشده |

**نتیجه:** این سند، موجودی کامل فریم‌های موبایل و رجیستری Flow Arrowهای نام‌گذاری‌شده مرتبط با Settings & Menu v2 را ارائه می‌کند. ۷۷ فلش از ۷۸ فلش در سطح نام و هندسه دو انتها تطبیق داده شده‌اند. اتصال هفتادوهشتم نیز از نظر هندسی با Home Expand تطبیق قطعی دارد؛ اختلاف نام اصلی و هندسه حفظ شده است. تمام ۹ اتصال خارجی از نظر محتوایی سازگارند. خانواده‌ها، Modalها، وضعیت‌ها و الزامات مالک محصول تکمیل شده‌اند. هیچ مسیر فرضی به‌عنوان Flow واقعی شمارش نشده است. برای تأیید نهایی تمام رفتارهای ناوبری، موارد باز فصل ۹ باید تعیین تکلیف شوند. ممیزی جامع Prototype و تطبیق پیکسلی تمام فریم‌ها انجام نشده است؛ سند حاضر مرجع وایرفریم و الزامات تکمیلی است، نه تأیید نهایی پیاده‌سازی.

