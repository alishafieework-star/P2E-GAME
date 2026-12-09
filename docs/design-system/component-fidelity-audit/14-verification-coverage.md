<div dir="rtl">

# 14 — پوشش اعتبارسنجی، محدودیت‌ها و Self-audit

## 1. چه چیزی و با چه روشی بررسی شد

| حوزه | روش | پوشش | مخرج |
|---|---|---|---|
| صفحات Figma | `use_figma` فقط‌خواندنی، هر صفحه جدا | 25 صفحه | 25 لینک یکتا |
| Main Component Figma | استخراج محور، Property و اندازه | 157 | 157 |
| مقادیر بصری Figma (Padding، Radius، Fill و غیره) | استخراج عمیق | Button (9 Set)، Badge (3)، Text Field (2)، Toast، Tabs، Tab Item، Progress، Switch، Navigator، App Bar | حدود 22 از 157 |
| Variable و Style Figma | `getLocalVariableCollectionsAsync`، `getLocalTextStylesAsync` | همه (293 متغیر، 126 Style) | — |
| Node IDهای کد در Figma فعلی | `getNodeByIdAsync` | 95 نمونه (42 پیدا شد، 53 نشد) | `evidence/figma-node-id-check.json` |
| کلاس‌های Flutter | `scan.dart` | 838 کلاس در 866 فایل | همه |
| شمارش استفاده | Regex سازنده | ویجت‌های عمومی | تقریبی |
| آرگومان‌های فراخوانی | `calls.js` | AppButton | 211 فراخوانی |
| Tokenها | خواندن فایل‌های تولیدی و مقایسه با Figma | Surface، On Surface، Outline، Base Color، Supporting | نقش‌های معنایی اصلی |
| Checker معماری | `dart run tool/check_architecture.dart` | اجرا شد: Pass | — |

## 2. چه چیزی بررسی نشد (محدودیت‌ها)

1. **رندر، Golden و مقایسه پیکسلی اجرا نشد.** `flutter test` در فولدرهای `.dart_tool` و `failures/` بیرون از فولدر ممیزی می‌نویسد و این با قید «فقط نوشتن در فولدر ممیزی» در تعارض بود. در نتیجه FULL_MATCH قابل اعلام نبود.
2. **سه فایل Figma دیگری که کد به آن‌ها ارجاع می‌دهد خوانده نشدند** (`7PGTHT5…`، `fIJ70…`، `6j6P4…`)، چون در لینک‌های داده‌شده نبودند. نگاشت‌های CONTRACT (30 مورد) به همین دلیل UNVERIFIED هستند.
3. **نگاشت‌های NAME_ONLY (55 مورد) تأیید نشده‌اند.** طبق قید مأموریت، شباهت نام دلیل تطابق نیست.
4. **Variantهای FA مقایسه نشدند** (F-009).
5. **صفحه `EN - Dark Version` (Screenها) با Screenهای Flutter مقایسه نشد.** فقط IDهای آن بررسی شد.
6. **Frameهای تکراری غیر Component** به‌طور کامل شمارش نشدند.
7. **مقادیر عددی Switch، Badge stroke و Toast radius و padding** در کد با Figma مقایسه عددی نشدند (06 §3، §5، §6).
8. **شمارش استفاده** tear-off، ارجاع نوع و تست را نمی‌بیند؛ عدد «0 استفاده» ممکن است False positive باشد (مثل AppIcon).
9. **Identity در سطح فایل** بررسی شد، نه در سطح نمونه.
10. **elementIdهای پویا** (با interpolation) از نظر تکرار بررسی نشدند.

## 3. Self-audit

| سؤال | پاسخ |
|---|---|
| آیا چیزی بیرون از فولدر ممیزی تغییر کرد؟ | خیر. `git status` در پایان کار فقط فولدر ممیزی را Untracked نشان داد (§4) |
| آیا Figma تغییر کرد؟ | خیر. فقط `get_metadata` و `use_figma` با اسکریپت‌های بدون Mutation (find، get، read) استفاده شد |
| آیا تطابقی فقط بر اساس نام تأیید شد؟ | خیر. همه NAME_ONLYها UNVERIFIED هستند |
| آیا FULL_MATCH بدون شواهد اعلام شد؟ | خیر. FULL_MATCH = 0 |
| آیا درصد سلامت کلی داده شد؟ | خیر. هر عدد مخرج خودش را دارد |
| آیا یافته‌ها فیلدهای لازم را دارند؟ | بله، 49 یافته با 26 فیلد (`data/findings-registry.csv`)؛ بعضی فیلدها برای یافته‌های سراسری «-» هستند |
| آیا همه IDهای ارجاع‌شده در mapping تعریف شده‌اند؟ | بله. `build.js` در صورت ارجاع تعریف‌نشده خطا می‌دهد و خطا نداد |
| خطاهای پیدا و اصلاح‌شده در طول ممیزی | در mapping، Radio Button به F-018 (Progress) ارجاع داشت که اصلاح شد. شمارش shared با یک مصرف‌کننده از 7 به 8 اصلاح شد (PlayerPageFrame) |
| شماره‌های خالی | F-023 و F-037 در جریان کار ادغام شدند و عمداً خالی‌اند |
| Confidence | 40 یافته High و 9 یافته Medium؛ هیچ یافته‌ای Low نیست، چون استنباط محض به‌عنوان یافته ثبت نشد |

## 4. بررسی git status

پیش از ممیزی `git status` تمیز بود (بدون خروجی). فولدر ممیزی در همین جلسه ساخته شد و قبلاً وجود نداشت. خروجی نهایی در گزارش پایانی جلسه آمده است.

</div>
