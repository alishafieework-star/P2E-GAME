# 08 — پوشش Variant و State

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه

هر 1023 Variant یک وضعیت پوشش قابل ردیابی دارد (`data/variant-coverage.csv`، ستون‌های `coverage` و `axisCoverage`). هیچ Variantی رندر نشده است؛ بنابراین «SUPPORTED» یعنی سازوکار در کد هست، نه اینکه ظاهر تأیید شده باشد.

| پوشش | Variant | معنی |
|---|---|---|
| SUPPORTED_UNVERIFIED | 429 | تمام محورها در کد پشتیبانی می‌شوند؛ رندر نشده |
| MECHANISM_EXISTS_UNRENDERED | 259 | Enum/پارامتر وجود دارد ولی محور Language=FA فقط با Directionality پوشش دارد |
| PARTIALLY_COVERED_OR_GAP | 51 | حداقل یک مقدار محور پوشش ندارد |
| COVERED_ELSEWHERE_OR_DIFFERENT | 12 | در ویجت دیگری یا با تفاوت پوشش داده شده |
| CANDIDATE_ONLY | 30 | فقط نامزد تأییدنشده |
| NOT_COVERED_NOT_FOUND | 120 | کامپوننت پس از جست‌وجوی عمیق پیدا نشد |
| NOT_COVERED_NOT_IMPLEMENTED_YET | 122 | Feature هنوز پیاده نشده |

## Theme و زبان

- **Dark/Light:** در فایل اصلی Theme محور Variant نیست و از طریق Variable Mode اعمال می‌شود؛ در کد هم Theme از `Theme.of` خوانده می‌شود و پارامتر نیست (قاعده ۴ AGENTS.md). 32 Variant هنوز محور Theme دارند (F-043). برابری Light/Dark رندر نشده است.
- **EN/FA و RTL:** 936 Variant محور Language دارند؛ نیمی FA است. پوشش FA = `FA_RTL_VIA_DIRECTIONALITY_UNVERIFIED`: کد از ویجت‌های Directional استفاده می‌کند، اما فونت Persian (Vazirmatn در کد، Kalameh در Figma طبق F-028) و چیدمان RTL رندر و مقایسه نشده‌اند.

## وضعیت هر محور (axisCoverage)

| کد | معنی |
|---|---|
| SUPPORTED_BY_ENUM | مقدار در Enum پارامتر کامپوننت وجود دارد |
| SUPPORTED_BY_DATA | با داده (مدل) تعیین می‌شود |
| SUPPORTED_CONTINUOUS | مقدار پیوسته (مثلاً درصد Progress) |
| VIA_THEME | از طریق Theme |
| EN_LTR_DEFAULT | زبان پیش‌فرض محصول |
| FA_RTL_VIA_DIRECTIONALITY_UNVERIFIED | FA فقط از طریق Directionality؛ رندر نشده |
| NOT_COVERED | مقدار پوشش ندارد |
| NOT_IN_ENUM | State/Enum متناظر نیست |
| NOT_IN_DS_LOCAL_PARALLEL | فقط در پیاده‌سازی محلی موازی |
| NO_TYPED_AXIS | محور نوع‌دار ندارد |
| OTHER_WIDGET_* | با ویجت دیگر پوشش دارد |
| UNVERIFIED | نامزد تأییدنشده |

## پوشش هر کامپوننت

| FIG | صفحه | کامپوننت | Variant | SUPPORTED | MECHANISM | GAP | ELSEWHERE | CANDIDATE | NF | NIY |
|---|---|---|---|---|---|---|---|---|---|---|
| FIG-001 | Button System | Small Fill Button | 12 |  | 10 | 2 |  |  |  |  |
| FIG-002 | Button System | Medium Fill Button | 12 |  | 10 | 2 |  |  |  |  |
| FIG-003 | Button System | Large Fill Button | 5 |  | 5 |  |  |  |  |  |
| FIG-004 | Button System | Small Button | 12 |  | 10 | 2 |  |  |  |  |
| FIG-005 | Button System | Medium Button | 12 |  | 10 | 2 |  |  |  |  |
| FIG-006 | Button System | Large Button | 5 |  | 5 |  |  |  |  |  |
| FIG-007 | Button System | Small Icon Button | 5 |  | 5 |  |  |  |  |  |
| FIG-008 | Button System | Medium Icon Button | 12 |  | 10 | 2 |  |  |  |  |
| FIG-009 | Button System | Large Icon Button | 10 |  | 10 |  |  |  |  |  |
| FIG-010 | Badge System | Small Badge Base | 10 |  | 10 |  |  |  |  |  |
| FIG-011 | Badge System | Medium Badge Base | 10 |  | 10 |  |  |  |  |  |
| FIG-012 | Badge System | Large Badge Base | 10 |  | 10 |  |  |  |  |  |
| FIG-013 | Text Field System | Base Text Field | 10 |  | 10 |  |  |  |  |  |
| FIG-014 | Text Field System | Base Label Text Field | 12 | 10 |  | 2 |  |  |  |  |
| FIG-015 | Text Field System | Base Password Field | 20 |  | 20 |  |  |  |  |  |
| FIG-016 | Text Field System | OTP Field | 10 |  | 10 |  |  |  |  |  |
| FIG-017 | Text Field System | Radio Button | 8 |  | 8 |  |  |  |  |  |
| FIG-018 | Text Field System | Chat Composer | 2 |  |  |  |  | 2 |  |  |
| FIG-019 | Media System | Media Thumbnail | 4 | 2 |  |  | 2 |  |  |  |
| FIG-020 | Toast & Notification System | Toast | 16 | 16 |  |  |  |  |  |  |
| FIG-021 | Toast & Notification System | Notification | 11 |  |  | 7 |  | 4 |  |  |
| FIG-022 | Tab System | Tabs | 8 |  | 8 |  |  |  |  |  |
| FIG-023 | Tab System | Tab Item | 4 | 4 |  |  |  |  |  |  |
| FIG-024 | Tab System | Segmented Control | 1 |  |  |  |  | 1 |  |  |
| FIG-025 | Selection Control System | Chip | 4 | 4 |  |  |  |  |  |  |
| FIG-026 | Selection Control System | Radio | 3 | 1 | 2 |  |  |  |  |  |
| FIG-027 | Selection Control System | Switch | 8 | 4 | 4 |  |  |  |  |  |
| FIG-028 | Selection Control System | Radio Box | 12 | 12 |  |  |  |  |  |  |
| FIG-029 | Price Tag System | Price Tag / Points | 72 | 72 |  |  |  |  |  |  |
| FIG-030 | Price Tag System | Price Tag / Icon | 20 | 20 |  |  |  |  |  |  |
| FIG-031 | Progress Bar System | Progress Bar | 42 |  | 42 |  |  |  |  |  |
| FIG-032 | Icon Button System | Icon Button | 4 | 4 |  |  |  |  |  |  |
| FIG-034 | Tour Guide System | Tour Focus Ring | 1 | 1 |  |  |  |  |  |  |
| FIG-033 | Tour Guide System | Tour Step Dot | 6 | 6 |  |  |  |  |  |  |
| FIG-035 | App Bar | App Bar Container | 14 |  | 10 |  | 4 |  |  |  |
| FIG-036 | Navigator Bar | Navigator Bar Container | 10 |  | 8 |  | 2 |  |  |  |
| FIG-037 | Navigator Bar | Vertical Navigation Item | 6 |  | 4 | 2 |  |  |  |  |
| FIG-038 | Common | Page Header | 2 | 2 |  |  |  |  |  |  |
| FIG-039 | Common | Section Header | 2 | 2 |  |  |  |  |  |  |
| FIG-040 | Common | Step Wizard | 40 | 40 |  |  |  |  |  |  |
| FIG-041 | Common | List Item | 2 |  |  |  |  | 2 |  |  |
| FIG-042 | Common | List Item / Toggle | 4 | 4 |  |  |  |  |  |  |
| FIG-043 | Common | List Item / Radio | 2 | 2 |  |  |  |  |  |  |
| FIG-052 | Common | Divider | 1 | 1 |  |  |  |  |  |  |
| FIG-044 | Common | Settings Row | 14 | 14 |  |  |  |  |  |  |
| FIG-045 | Common | Details Card | 4 | 4 |  |  |  |  |  |  |
| FIG-046 | Common | Bottom CTA | 2 | 2 |  |  |  |  |  |  |
| FIG-047 | Common | Theme Option | 12 | 12 |  |  |  |  |  |  |
| FIG-048 | Common | Theme Picker | 6 | 6 |  |  |  |  |  |  |
| FIG-053 | Common | Map | 1 | 1 |  |  |  |  |  |  |
| FIG-049 | Common | Map Marker | 7 | 1 |  | 4 | 2 |  |  |  |
| FIG-050 | Common | Map Control | 3 | 3 |  |  |  |  |  |  |
| FIG-051 | Common | Map Callout | 2 |  |  |  |  | 2 |  |  |
| FIG-054 | Home | Story | 6 |  | 6 |  |  |  |  |  |
| FIG-055 | Home | Reel Card | 2 | 2 |  |  |  |  |  |  |
| FIG-056 | Home | Event Card | 2 | 2 |  |  |  |  |  |  |
| FIG-057 | Home | Daily Streak | 2 | 2 |  |  |  |  |  |  |
| FIG-058 | Mission | Quest Node | 6 | 6 |  |  |  |  |  |  |
| FIG-059 | Mission | Quest Segment | 4 | 4 |  |  |  |  |  |  |
| FIG-060 | Mission | Mission Card | 2 | 2 |  |  |  |  |  |  |
| FIG-061 | Mission | Mission Item | 4 | 4 |  |  |  |  |  |  |
| FIG-062 | Mission | Thumbnail | 4 |  |  |  |  | 4 |  |  |
| FIG-063 | Mission | Timer | 2 | 2 |  |  |  |  |  |  |
| FIG-064 | Mission | Requirements Card | 4 |  |  | 4 |  |  |  |  |
| FIG-065 | Mission | Requirement Row | 8 |  |  |  |  |  | 8 |  |
| FIG-066 | Mission | Report Row | 2 |  |  |  |  |  | 2 |  |
| FIG-067 | Mission | Mission History Row | 6 |  |  |  |  |  | 6 |  |
| FIG-068 | Games | Game Compact Card | 4 | 4 |  |  |  |  |  |  |
| FIG-069 | Games | Games Expand Card | 2 | 2 |  |  |  |  |  |  |
| FIG-070 | Games | Game Studio Block | 2 | 2 |  |  |  |  |  |  |
| FIG-071 | Games | Live Event Card | 2 | 2 |  |  |  |  |  |  |
| FIG-072 | Games | Coming Soon Card | 2 | 2 |  |  |  |  |  |  |
| FIG-073 | Games | Perk Card | 2 | 2 |  |  |  |  |  |  |
| FIG-074 | Games | Game Hero Card | 2 | 2 |  |  |  |  |  |  |
| FIG-075 | Games | Game Level Card | 2 | 2 |  |  |  |  |  |  |
| FIG-076 | Games | Studio Card | 6 |  | 6 |  |  |  |  |  |
| FIG-077 | Games | Game Row | 2 | 2 |  |  |  |  |  |  |
| FIG-078 | Games | Game List Row | 10 |  | 6 | 2 | 2 |  |  |  |
| FIG-079 | Games | Studio News Row | 2 | 2 |  |  |  |  |  |  |
| FIG-080 | Games | Studio Game Row | 2 | 2 |  |  |  |  |  |  |
| FIG-081 | Games | Top Chart Row | 2 | 2 |  |  |  |  |  |  |
| FIG-082 | Games | Bookmark Row | 2 | 2 |  |  |  |  |  |  |
| FIG-083 | Games | Comment | 4 | 4 |  |  |  |  |  |  |
| FIG-084 | Games | Rating Summary | 2 | 2 |  |  |  |  |  |  |
| FIG-085 | Games | AI Review Summary | 2 | 2 |  |  |  |  |  |  |
| FIG-086 | Games | Rate This Game | 2 | 2 |  |  |  |  |  |  |
| FIG-087 | Ads | Ad Section Header | 2 | 2 |  |  |  |  |  |  |
| FIG-088 | Ads | Sponsored Game Card | 2 | 2 |  |  |  |  |  |  |
| FIG-089 | Ads | Sponsored Studio Card | 2 | 2 |  |  |  |  |  |  |
| FIG-090 | Ads | Sponsored Quest | 2 | 2 |  |  |  |  |  |  |
| FIG-091 | Campaign | Mission Campaign Card | 2 | 2 |  |  |  |  |  |  |
| FIG-092 | Campaign | Campaign List Card | 2 |  |  |  |  | 2 |  |  |
| FIG-093 | Campaign | Event and Offer Card | 4 | 4 |  |  |  |  |  |  |
| FIG-094 | Social | Clan Chat Message | 2 |  |  |  |  |  |  | 2 |
| FIG-095 | Social | Post Card | 2 |  |  |  |  |  |  | 2 |
| FIG-096 | Social | Channel Row | 2 |  |  |  |  |  |  | 2 |
| FIG-097 | Social | Server Item | 4 |  |  |  |  |  |  | 4 |
| FIG-098 | Social | Friend Avatar | 2 |  |  |  |  | 2 |  |  |
| FIG-099 | Social | Clan Card | 2 |  |  |  |  |  |  | 2 |
| FIG-100 | Social | Member Row | 2 |  |  |  |  |  |  | 2 |
| FIG-101 | Social | Leaderboard Row | 4 | 4 |  |  |  |  |  |  |
| FIG-102 | Store | Shop Card | 8 | 6 |  | 2 |  |  |  |  |
| FIG-103 | Store | Inventory Item | 48 | 32 |  | 16 |  |  |  |  |
| FIG-104 | Store | Payment Method | 6 | 6 |  |  |  |  |  |  |
| FIG-105 | Store | Transaction Card | 4 | 4 |  |  |  |  |  |  |
| FIG-106 | Store | Receipt Card | 4 |  | 4 |  |  |  |  |  |
| FIG-107 | Support | Help Tab | 4 |  |  |  |  |  |  | 4 |
| FIG-108 | Support | Help Island | 6 |  |  |  |  |  |  | 6 |
| FIG-109 | Support | Help Search Bar | 2 |  |  |  |  | 2 |  |  |
| FIG-110 | Support | Help Quick Card | 8 |  |  |  |  |  |  | 8 |
| FIG-111 | Support | Help Message Row | 16 |  |  |  |  |  |  | 16 |
| FIG-112 | Support | Help Step | 6 |  |  |  |  |  |  | 6 |
| FIG-113 | Support | Help Contact Row | 2 |  |  |  |  |  |  | 2 |
| FIG-114 | Support | FAQ Row | 2 |  |  |  |  |  |  | 2 |
| FIG-115 | Support | Answer Step | 2 |  |  |  |  |  |  | 2 |
| FIG-116 | Support | Helpful Prompt | 6 |  |  |  |  |  |  | 6 |
| FIG-117 | Support | Ticket Row | 6 |  |  |  |  |  |  | 6 |
| FIG-118 | Support | Department Card | 48 |  |  |  |  |  |  | 48 |
| FIG-119 | Support | Topic Row | 2 |  |  |  |  |  |  | 2 |
| FIG-120 | Support | Chat Message / Short | 2 |  |  |  |  | 2 |  |  |
| FIG-121 | Support | Chat Message / Long | 2 | 2 |  |  |  |  |  |  |
| FIG-122 | Profile | Menu Item | 2 | 2 |  |  |  |  |  |  |
| FIG-123 | Profile | Stat Tile | 2 | 2 |  |  |  |  |  |  |
| FIG-124 | Profile | Achievement Row | 4 | 4 |  |  |  |  |  |  |
| FIG-125 | Profile | My Game Row | 4 | 4 |  |  |  |  |  |  |
| FIG-132 | Profile | Device Row | 1 | 1 |  |  |  |  |  |  |
| FIG-126 | Profile | Linked Account Row | 4 | 4 |  |  |  |  |  |  |
| FIG-133 | Profile | Wallet Card (Legacy) | 1 | 1 |  |  |  |  |  |  |
| FIG-134 | Profile | Wallet Row (Legacy) | 1 |  |  |  |  | 1 |  |  |
| FIG-127 | Profile | Choice Row | 4 | 4 |  |  |  |  |  |  |
| FIG-128 | Profile | Verify Status | 8 | 8 |  |  |  |  |  |  |
| FIG-129 | Profile | Address Card | 6 | 6 |  |  |  |  |  |  |
| FIG-130 | Profile | Camera View | 6 | 6 |  |  |  |  |  |  |
| FIG-131 | Profile | ID Card | 2 |  |  |  |  | 2 |  |  |
| FIG-135 | Wallet | Wallet Card | 6 |  |  |  |  |  | 6 |  |
| FIG-136 | Wallet | Bill Card | 6 |  |  |  |  |  | 6 |  |
| FIG-137 | Wallet | Card Option | 12 |  |  |  |  |  | 12 |  |
| FIG-138 | Wallet | Design Tile | 20 |  |  |  |  |  | 20 |  |
| FIG-139 | Wallet | Card Editor | 6 |  |  |  |  |  | 6 |  |
| FIG-140 | Wallet | Method Option | 8 |  |  |  |  |  | 8 |  |
| FIG-141 | Wallet | Chip Swatch | 2 |  |  |  |  |  | 2 |  |
| FIG-142 | Wallet | Wallet Action | 8 |  |  |  |  |  | 8 |  |
| FIG-143 | Wallet | Wallet Transaction | 6 | 4 |  | 2 |  |  |  |  |
| FIG-144 | Wallet | Feature Row | 8 |  |  |  |  |  | 8 |  |
| FIG-145 | Wallet | Detail Row | 4 |  |  |  |  |  | 4 |  |
| FIG-146 | Wallet | Balance Split | 2 |  |  |  |  | 2 |  |  |
| FIG-147 | Wallet | Wallet Insight | 4 |  |  |  |  |  | 4 |  |
| FIG-148 | Wallet | Wallet Promo | 2 |  |  |  |  |  | 2 |  |
| FIG-149 | Wallet | Card Wordmark | 2 |  |  |  |  |  | 2 |  |
| FIG-150 | Wallet | Logo Tile | 3 |  |  |  |  |  | 3 |  |
| FIG-155 | Wallet | Platform Mark | 1 | 1 |  |  |  |  |  |  |
| FIG-151 | Wallet | Pager Dots | 6 |  | 6 |  |  |  |  |  |
| FIG-156 | Wallet | Shetab Tile | 1 |  |  |  |  |  | 1 |  |
| FIG-152 | Wallet | Tier Badge | 10 |  |  |  |  |  | 10 |  |
| FIG-153 | Wallet | Catalog Header | 2 |  |  |  |  | 2 |  |  |
| FIG-154 | Wallet | Colour Swatch | 2 |  |  |  |  |  | 2 |  |
| FIG-157 | Auth | Signed-in Account | 2 | 2 |  |  |  |  |  |  |

