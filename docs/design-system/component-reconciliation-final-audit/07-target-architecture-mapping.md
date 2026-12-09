# 07 — نگاشت به معماری هدف (L1 / L2 / Local)

قوانین مالک (2026-12-06): L1 بدون وابستگی به L2/Local/فیچر؛ L2 فقط L1؛ Local از L1/L2 و خود فیچر. معیار فقط تعداد مصرف نیست؛ حضور در صفحه DS Figma خودبه‌خود L1 نمی‌سازد؛ Composite همه اجزایش را استخراج نمی‌کند.

## روش تعیین سطح هدف [واقعیت + قضاوت]
1. فهرست صریح L1 (کنترل‌های پایه بدون دامنه: Button، Icon Button، Badge، Text Field، Radio، Switch، Chip، Tabs، Progress، Toast/Notification، Media Thumbnail، Step dot/Focus ring/Pager، App Bar، Navigator، Page/Section Header، Divider).
2. بقیه: اگر در ≥۲ بخش Figma یا ≥۲ فیچر کد استفاده شود → L2؛ وگرنه Local.
3. استثنا: Price Tag (Points/Icon) دامنه‌ای (ارز/امتیاز) است → L2 با وجود استفاده در همه‌جا.

| سطح هدف | کامپوننت |
|---|---|
| L1 | 38 |
| L2 | 33 |
| Local | 86 |

## Canonical و اقدام هر پیاده‌سازی
Canonical با امتیاز ترکیبی انتخاب شد (نه فقط تعداد مصرف): نقش primary (+۴)، سطح L1/L2 (+۳/+۲)، Identity استاندارد (+۲)، سهم Token به Raw (تا +۲)، log مصرف (تا +۲)، Candidate (−۳).
| اقدام | تعداد IMP |
|---|---|
| KEEP_FIX | 73 |
| MERGE_INTO_CANONICAL | 125 |
| KEEP_AS_PART | 38 |
| VERIFY | 32 |
| PROMOTE_TO_L1 | 5 |
| MOVE_TO_L1 | 2 |
| PROMOTE_TO_L2 | 20 |
| KEEP | 2 |

## جابه‌جایی‌های سطح پیشنهادی [پیشنهاد]
| FIG | کامپوننت | Canonical فعلی | سطح فعلی | اقدام | دلیل |
|---|---|---|---|---|---|
| FIG-019 | Media Thumbnail | IMP-025 GameMediaTile | Local | PROMOTE_TO_L1 | domain-free image slot reused by 6+ composites |
| FIG-020 | Toast | IMP-029 ConfirmationToast | L2 | MOVE_TO_L1 | domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class) |
| FIG-028 | Radio Box | IMP-047 SettingsRecoveryOption | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 1 code features |
| FIG-032 | Icon Button | IMP-067 AddressMapIconAction | Local | PROMOTE_TO_L1 | domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class) |
| FIG-034 | Tour Focus Ring | IMP-073 TourSpotlight | Local | PROMOTE_TO_L1 | domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class) |
| FIG-033 | Tour Step Dot | IMP-077 _Progress | Local | PROMOTE_TO_L1 | domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class) |
| FIG-038 | Page Header | IMP-092 ProfilePageHeading | L2 | MOVE_TO_L1 | domain-free base control (owner rule: Button/TextField/Badge/Switch/Radio/Progress/Toast/Divider/IconButton class) |
| FIG-040 | Step Wizard | IMP-100 AddressSteps | Local | PROMOTE_TO_L2 | used in 3 Figma sections / 1 code features |
| FIG-052 | Divider | IMP-113 LabeledDivider | Local | PROMOTE_TO_L1 | Divider is listed as L1 by the owner rule |
| FIG-044 | Settings Row | IMP-102 SettingsRow | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 1 code features |
| FIG-045 | Details Card | IMP-121 _SummaryValue | Local | PROMOTE_TO_L2 | used in 3 Figma sections / 3 code features |
| FIG-046 | Bottom CTA | IMP-126 SettingsActions | Local | PROMOTE_TO_L2 | used in 7 Figma sections / 1 code features |
| FIG-055 | Reel Card | IMP-138 HomeReelTile | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 2 code features |
| FIG-058 | Quest Node | IMP-146 QuestProgress | Local | PROMOTE_TO_L2 | used in 1 Figma sections / 2 code features |
| FIG-059 | Quest Segment | IMP-146 QuestProgress | Local | PROMOTE_TO_L2 | used in 1 Figma sections / 2 code features |
| FIG-060 | Mission Card | IMP-152 QuestCard | Local | PROMOTE_TO_L2 | used in 3 Figma sections / 1 code features |
| FIG-063 | Timer | IMP-160 Countdown | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 1 code features |
| FIG-068 | Game Compact Card | IMP-164 GameCompactCard | Local | PROMOTE_TO_L2 | used in 4 Figma sections / 3 code features |
| FIG-069 | Games Expand Card | IMP-166 GameExpandCard | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 1 code features |
| FIG-078 | Game List Row | IMP-182 DownloadGameRow | Local | PROMOTE_TO_L2 | used in 1 Figma sections / 3 code features |
| FIG-088 | Sponsored Game Card | IMP-196 SponsoredGameCard | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 2 code features |
| FIG-106 | Receipt Card | IMP-217 ShopReceipt | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 2 code features |
| FIG-121 | Chat Message / Long | IMP-222 ShopPhysicalMessageBubble | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 1 code features |
| FIG-122 | Menu Item | IMP-223 AccountMenuItem | Local | PROMOTE_TO_L2 | used in 2 Figma sections / 1 code features |
| FIG-123 | Stat Tile | IMP-224 AccountMenuStat | Local | PROMOTE_TO_L2 | used in 1 Figma sections / 2 code features |
| FIG-127 | Choice Row | IMP-235 IdentityDocumentChoices | Local | PROMOTE_TO_L2 | used in 3 Figma sections / 2 code features |
| FIG-157 | Signed-in Account | IMP-251 PasswordAccountCard | Local | PROMOTE_TO_L2 | used in 1 Figma sections / 2 code features |

## نقض‌های فعلی سطح
| نوع | قانون | تعداد |
|---|---|---|
|  | Local->other feature | 6 |
|  | L1 component depends on a feature-named generated token file (F-003) | 18 |
- [واقعیت] Local→فیچر دیگر: `home_screen.dart` از games و missions import می‌کند؛ `game_events_section.dart` از missions (از طریق API عمومی فیچر، نه src). مطابق قانون Local مجاز نیست؛ [پیشنهاد] کامپوننت‌های مشترک (Mission Card، Game Compact Card) به L2 منتقل شوند.
- [واقعیت] L1→Token فیچری: 18 مورد (08).
- [واقعیت] L2 (`lib/shared/widgets`) هیچ import مستقیم از فیچرها ندارد.

## زیرساخت (پیش از همه)
- Theme: F-002 (Theme collection با Mode) هنوز در Pipeline نیامده. [واقعیت]
- Token Pipeline: 17 فایل Token فیچری از API عمومی DS export می‌شود. [پیشنهاد] تفکیک `core/semantic` (L1) از `feature` Tokenها (انتقال به لایه L2/فیچر یا پکیج جدا).
- Typography: سبک‌ها با نام کامل؛ فارسی معلق (R-003). [واقعیت]
- Identity: fileKey قدیمی در همه‌جا (08).
- ترتیب: زیرساخت → پایه (L1) → Composite (L2) → صفحه‌ها (12).
