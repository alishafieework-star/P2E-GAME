<div dir="rtl">

# 01 — معماری Design System و تعریف سطوح

## 1. لایه‌های فیزیکی موجود (از کد)

| لایه | مسیر | نقش | منبع تعریف |
|---|---|---|---|
| پکیج DS | `packages/design_system/lib/src/**` | Token، Theme، کامپوننت عمومی، Identity، Icon | D-019، AGENTS.md قانون 11 |
| Shared widgets | `lib/shared/widgets/**` | ترکیب‌های محصول با بیش از یک مصرف‌کننده | D-067، rules/features-screens.md |
| Feature-local | `lib/features/<f>/src/presentation/**/widgets/` | ویجت تک‌مالک | D-067 |
| Viewer | `apps/design_system_viewer` | Gallery و ابزار توسعه (هرگز در محصول) | D-019 |

بررسی وابستگی: هیچ import از `package:p2e_design_system/src/` و هیچ import متقاطع `features/<other>/src/` پیدا نشد (اسکن `dsSrcImport=0`، `crossFeatureSrcImport=0`). `dart run tool/check_architecture.dart` هم در این ممیزی اجرا شد: «Architecture checks passed». با این حال، Checker شکاف دارد (F-007).

## 2. تعاریف سطح در مستندات

| منبع | Global L1 | Global L2 | Local | وضعیت |
|---|---|---|---|---|
| `docs/reports/home/home-implementation-prd-v2.md` §2 | پکیج DS | `lib/shared/widgets`، فقط با ≥2 Feature مصرف‌کننده | تک‌مالک در Feature | PRD فاز Home |
| `docs/reports/setting/settings-implementation-prd-v2.md` §4 | Product-agnostic DS | «Product composition»؛ شامل ویجت‌های تک‌مالک player_profile | (مشخص نیست) | PRD فاز Settings |
| 10 Contract تنظیمات (`contracts/settings_*`) | — | ویجت‌های تک‌مالک را «Level2» می‌نامند | — | مستند کامپوننت |
| `docs/reference/components/global_component_layer_matrix.md` | لایه 1 با فهرست بلند (AppSelectionTile، AppBanner و غیره) | لایه 2 با فهرست (mission_card و غیره) | لایه 3 | **گزارش مرجع است، نه تصمیم** (AGENTS.md) |
| `docs/agents/registers/decisions.md` | — | — | — | **هیچ D-### برای «Level»** |

**نتیجه (F-006، P0):** سه تعریف ناسازگار وجود دارد و هیچ‌کدام در register ثبت نشده است. طبق قوانین مأموریت، تعریف جدیدی ساخته نشد. این ممیزی برای طبقه‌بندی از **تعریف مسیری Home PRD** استفاده کرد، چون تنها تعریفی است که با D-067 (قانون ثبت‌شده) سازگار است:

- **Global L1** = هر چیزی در `packages/design_system`
- **Global L2** = هر چیزی در `lib/shared/widgets`
- **Local** = هر چیزی در `lib/features/**`

این یک فرض ممیزی است، نه تصمیم. هر جا Settings PRD نتیجه دیگری می‌دهد (مثلاً SettingsRow)، در یافته‌ها با برچسب INCORRECT_LEVEL و وابستگی به F-006 آمده است.

## 3. پیشنهاد نگاشت برای تصمیم مالک (اعمال‌نشده)

| معیار | L1 | L2 | Local |
|---|---|---|---|
| وابستگی به Domain محصول | ندارد | دارد | دارد |
| تعداد مصرف‌کننده Feature | هر تعداد | ≥2 | 1 |
| منبع ظاهر | صفحات «- * System» در Figma | صفحات Common و الگوهای مشترک | صفحات Feature در Figma |
| Token مجاز | فقط نقش معنایی | معنایی + Component token | معنایی + Component token |
| ElementIdentity | اجباری | اجباری برای نمونه‌های قابل انتخاب | اجباری برای نمونه‌های قابل انتخاب |

صفحات Figma خودشان یک لایه‌بندی ضمنی دارند: صفحه‌های «System» مثل Button و Badge متناظر L1 هستند، Common متناظر L2، و صفحه‌های Feature متناظر Local. ثبت این نگاشت می‌تواند F-006، F-022 و F-038 را با هم حل کند.

## 4. منبع حقیقت

| حوزه | مرجع مستند | واقعیت مشاهده‌شده |
|---|---|---|
| ظاهر | Figma؛ `docs/agents/figma-map.md` | figma-map به فایل کپی `7PGTHT5…` اشاره می‌کند (آخرین تأیید 2026-10-19)؛ کد به 3 فایل مختلف ارجاع دارد و صفر ارجاع به فایل فعلی (F-001) |
| ساختار | Architecture v1.3 + Addendum v1.4 | سازگار؛ Checker پاس می‌شود |
| تصمیم‌ها | decisions.md (364 خط) | D-207 (Kalameh) هنوز فعال نشده؛ تصمیمی برای Level و فایل مرجع Figma وجود ندارد |
| Token | Snapshot در `design/figma/LATEST` | Snapshot مربوط به 2026-10-19 است؛ ساختار Figma از آن زمان تغییر کرده (F-002) |

## 5. تعداد ارجاع به هر فایل Figma در repo

| fileKey | توضیح | تعداد فایل حاوی ارجاع |
|---|---|---|
| `7PGTHT5CQzbTsWZQnPIQce` | فایل کپی (figma-map) | 423 |
| `fIJ70UuEUkL93YMFsNeket` | فایل v2 (Home/Mission/Settings) | 176 |
| `6j6P4U7CuCpb2veyJfXKoW` | فایل Shop | 41 |
| `7P9rKyX2Qketzjwwah4peT` | **فایل ممیزی‌شده** | 0 |

نکته درباره Node IDهای «سیستمی» که در فایل فعلی پیدا شدند (42 از 95): Setهای Button، Badge، Text Field، App Bar و Navigator در فایل فعلی همان IDهایی را دارند که کد به آن‌ها ارجاع می‌دهد. پس فایل فعلی احتمالاً از نسل همان فایل کپی است. اما این رابطه در هیچ سندی ثبت نشده است (UNVERIFIED).

</div>
