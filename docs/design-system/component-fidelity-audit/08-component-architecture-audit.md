<div dir="rtl">

# 08 — ممیزی معماری کامپوننت‌ها (سطح، مکان، وابستگی، CDD)

## 1. وضعیت قوانین معماری

| قانون (AGENTS.md) | وضعیت | شواهد |
|---|---|---|
| مصرف‌کننده‌ها `src/` پکیج را import نکنند | ✓ رعایت (0 مورد) | scan `dsSrcImport` |
| Featureها `src/` هم را import نکنند | ✓ رعایت (0 مورد) | scan `crossFeatureSrcImport` |
| بدون branch پلتفرمی در ui، shared و features | ✓ (10 مورد فقط در app و core) | scan `platformBranch` |
| Widgetهای Material ممنوع در Screen و shared | ⚠ 84 تطابق Regex: 23 در Viewer، 10 در DS و بقیه عمدتاً `TextButton` مجاز در فولدرهای widgets. استثناها: TextField در 2 فایل Feature، و 1 مورد در shared | F-032، F-033 |
| پارامترهای DS = Enum، بدون Color، TextStyle یا Size | ✗ AppButton (3 پارامتر Color)؛ AppSegmentedTabs (`height`، `padding`) | F-010، F-014 |
| L1 مستقل از محصول | ✗ AppSwitch و AppProgressBar به GamesComponentMetrics وابسته‌اند؛ Presentationهای `shop`، `gamesChart`، `reel`؛ 15 فایل Token با نام Feature | F-017، F-003 |
| shared فقط برای ≥2 Feature | ✗ 8 از 27 ویجت عمومی shared فقط یک مصرف‌کننده دارند | F-038 |
| Checker معماری | ✓ Pass، ولی با 4 شکاف | F-007 |

## 2. سطح نادرست (INCORRECT_LEVEL)

| کامپوننت | سطح فعلی | سطح مورد انتظار | دلیل | یافته |
|---|---|---|---|---|
| AuthIntro، CompleteTapEnvelope، HtmlCoinMark، HtmlDownArrow، RewardPill، SettingsRequestFeedback، AppParallaxCanvas، PlayerPageFrame | L2 | Local | یک مصرف‌کننده | F-038 |
| SettingsRow (38 استفاده) | Local (player_profile) | L2 یا L1، بر اساس صفحه Common در Figma | Figma آن را Common تعریف کرده | F-022 |
| ConfirmationToast | L2 | L1 (Toast System) | صفحه System در Figma | F-013 |
| AppToast در `features/auth` | Local با نام App* | L1 | پیشوند App* مخصوص DS است | F-013 |
| Price Tag (5 پیاده‌سازی) | L2 و Local | L1 | صفحه System در Figma | F-019 |
| Media Thumbnail ↔ GameMediaTile | Local | L1 (Media System) | صفحه System؛ تطابق فقط با نام | mapping |

**هشدار:** این جدول با فرض تعریف مسیری Home PRD ساخته شده است (01 §2). تا تصمیم F-006، هیچ‌کدام از این‌ها «خطای قطعی» نیستند.

## 3. CDD (Component-Driven Development)

- **ترتیب ساخت:** AGENTS.md ترتیب Tokens → Button، TextField، Badge → Pilot → بقیه را تعیین کرده است. در عمل Featureها کامپوننت‌های خودشان را پیش از وجود Main Component در Figma ساخته‌اند. نتیجه این است که 12 الگو موازی پیاده شده‌اند (F-015).
- **Gallery و Spec:** کامپوننت‌های DS در Viewer Gallery دارند (30 ویجت Viewer). کامپوننت‌های Feature این‌طور نیستند. این مطابق قانون است، اما باعث می‌شود کامپوننت‌های Local به‌صورت ایزوله قابل بازبینی نباشند.
- **Golden:** فقط 2 فایل Golden در DS و چند Golden در `test/` وجود دارد. Baselineها رندر Flutter هستند، نه Figma (F-048).
- **فایل‌های بزرگ:** بزرگ‌ترین فایل‌های غیرتولیدی در `evidence/flutter-static-scan.json` → `largestFiles` آمده‌اند. فایل‌هایی با چند ده ویجت خصوصی نشان می‌دهند که کامپوننت‌ها Inline ساخته شده‌اند (INLINE_IMPLEMENTATION). 264 ویجت خصوصی در کل وجود دارد.

## 4. وابستگی کامپوننت‌های DS به Feature (F-017)

| فایل DS | وابستگی |
|---|---|
| `components/fields/app_switch.dart:81-136` | GamesComponentMetrics |
| `components/progress/app_progress_bar.dart:151-160` | GamesComponentMetrics؛ `AppProgressPresentation.reel` |
| `collections/app_section_header.dart:9` | `AppSectionHeaderPresentation.shop` |
| `chips/app_filter_chip.dart:16` | `AppFilterChipPresentation.gamesChart/gamesRecent` |
| `lib/shared/widgets/confirmation_toast.dart` | MissionMotion |

</div>
