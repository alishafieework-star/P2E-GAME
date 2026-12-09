# 01 — بازاعتبارسنجی ممیزی قبلی

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

ممیزی قبلی در `docs/design-system/component-fidelity-audit/` بدون تغییر باقی ماند و فقط خوانده شد.

## نتیجه

ارقام ساختاری Figma تأیید شدند (۱۵۷ کامپوننت، ۱۴۸ Set، ۹ مستقل، 1023 Variant، ۲۵ صفحه). ارقام «مفقود» و «تأییدنشده» ممیزی قبلی **رد یا اصلاح** شدند: ۵۲ MISSING به 41 مورد واقعاً بدون پیاده‌سازی و 14 نامزد رسید؛ ۵۳ UNVERIFIED اکنون هرکدام وضعیت مشخص دارند.

## مقایسه ارقام

| شاخص | ممیزی قبلی | فاز ۱ | نتیجه |
|---|---|---|---|
| Main Component | 157 | 157 | تأیید |
| Variant | 1023 | 1023 | تأیید |
| فایل Dart | 866 | 867 | یک فایل بیشتر (تغییرات هم‌زمان در درخت کاری) |
| کلاس Widget | 838 | 977 (شامل 207 کلاس State و CustomPainter/Clipper) | روش متفاوت: AST به‌جای regex؛ قابل مقایسه مستقیم نیست |
| Widget عمومی | 574 | 574 | تأیید (شامل Viewer) |
| MISSING_IN_FLUTTER | 52 | 41 (NF 20 + NIY 21) | بیش‌برآورد بود |
| UNVERIFIED (وضعیت اصلی) | 53 | 14 CANDIDATE_UNVERIFIED | بیشتر حل شد |
| DUPLICATE_IMPLEMENTATION | 22 | 60 MULTIPLE_IMPLEMENTATIONS | گسترش یافت |
| نگاشت فقط با نام (NAME_ONLY) | 55 | 55 بازبینی شد | همه بازبینی شدند |
| Variant در Setهای مفقود | 332 | 242 | اصلاح شد |

## مشکلات روش‌شناختی ممیزی قبلی

1. جست‌وجو عمدتاً بر اساس نام کلاس و Node ID بود؛ Private Widget، Helper، Inline و Composition جست‌وجو نشده بودند.
2. 55 نگاشت فقط بر شباهت نام تکیه داشت.
3. کلاس‌های `StatelessWidget` به‌دلیل تطبیق پیشوند «State» در شمارش State اشتباه شمرده می‌شدند (در اسکنر فاز ۱ اصلاح شد).
4. وضعیت دوگانه «هست/نیست» استفاده شده بود؛ فاز ۱ از ۱۴ وضعیت و ۶ نوع نگاشت استفاده می‌کند.

## حکم برای هر کامپوننت

| حکم | کامپوننت |
|---|---|
| RESOLVED_FOUND | 43 |
| CONFIRMED_EXISTS | 26 |
| CONFIRMED_REFINED_TO_NIY | 21 |
| CONFIRMED_NOT_FOUND | 17 |
| CONFIRMED_MULTIPLE | 16 |
| REFUTED_FOUND | 7 |
| PARTIALLY_REFUTED_CANDIDATE | 7 |
| STILL_CANDIDATE | 7 |
| RECHECKED_SEE_07 | 4 |
| NOT_RE_RENDERED_SEE_09 | 3 |
| RESOLVED_ABSENT | 3 |
| LEVEL_ISSUE_SEE_10 | 2 |
| REFUTED_STATE_EXISTS | 1 |

| FIG | صفحه | کامپوننت | وضعیت قبلی | شاهد قبلی | وضعیت فاز ۱ | اطمینان | حکم |
|---|---|---|---|---|---|---|---|
| FIG-001 | Button System | Small Fill Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-002 | Button System | Medium Fill Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-003 | Button System | Large Fill Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-004 | Button System | Small Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-005 | Button System | Medium Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-006 | Button System | Large Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-007 | Button System | Small Icon Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-008 | Button System | Medium Icon Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-009 | Button System | Large Icon Button | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-010 | Badge System | Small Badge Base | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-011 | Badge System | Medium Badge Base | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-012 | Badge System | Large Badge Base | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-013 | Text Field System | Base Text Field | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-014 | Text Field System | Base Label Text Field | MISSING_IN_FLUTTER | NONE | EXISTS_PARTIALLY | MEDIUM | REFUTED_FOUND |
| FIG-015 | Text Field System | Base Password Field | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-016 | Text Field System | OTP Field | PARTIAL_MATCH | CONTRACT | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-017 | Text Field System | Radio Button | UNUSED_COMPONENT | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | RECHECKED_SEE_07 |
| FIG-018 | Text Field System | Chat Composer | MISSING_IN_FLUTTER | NONE | CANDIDATE_UNVERIFIED | LOW | PARTIALLY_REFUTED_CANDIDATE |
| FIG-019 | Media System | Media Thumbnail | INCORRECT_LEVEL | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | LEVEL_ISSUE_SEE_10 |
| FIG-020 | Toast & Notification System | Toast | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_SHARED_COMPONENT | MEDIUM | CONFIRMED_MULTIPLE |
| FIG-021 | Toast & Notification System | Notification | MISSING_IN_FLUTTER | NONE | CANDIDATE_UNVERIFIED | LOW | PARTIALLY_REFUTED_CANDIDATE |
| FIG-022 | Tab System | Tabs | VISUAL_MISMATCH | CONTRACT | EXISTS_AS_DS_COMPONENT | HIGH | NOT_RE_RENDERED_SEE_09 |
| FIG-023 | Tab System | Tab Item | VISUAL_MISMATCH | CONTRACT | EXISTS_EMBEDDED | MEDIUM | NOT_RE_RENDERED_SEE_09 |
| FIG-024 | Tab System | Segmented Control | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | LOW | CONFIRMED_REFINED_TO_NIY |
| FIG-025 | Selection Control System | Chip | DUPLICATE_IMPLEMENTATION | CONTRACT | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-026 | Selection Control System | Radio | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-027 | Selection Control System | Switch | PARTIAL_MATCH | CONTRACT | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-028 | Selection Control System | Radio Box | MISSING_IN_FLUTTER | NONE | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | REFUTED_FOUND |
| FIG-029 | Price Tag System | Price Tag / Points | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_SHARED_COMPONENT | MEDIUM | CONFIRMED_MULTIPLE |
| FIG-030 | Price Tag System | Price Tag / Icon | UNVERIFIED | NAME_ONLY | EXISTS_AS_SHARED_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-031 | Progress Bar System | Progress Bar | VISUAL_MISMATCH | CONTRACT | EXISTS_AS_DS_COMPONENT | HIGH | NOT_RE_RENDERED_SEE_09 |
| FIG-032 | Icon Button System | Icon Button | MISSING_IN_FLUTTER | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | REFUTED_FOUND |
| FIG-034 | Tour Guide System | Tour Focus Ring | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-033 | Tour Guide System | Tour Step Dot | UNVERIFIED | NAME_ONLY | EXISTS_AS_PRIVATE_WIDGET | MEDIUM | RESOLVED_FOUND |
| FIG-035 | App Bar | App Bar Container | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-036 | Navigator Bar | Navigator Bar Container | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-037 | Navigator Bar | Vertical Navigation Item | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-038 | Common | Page Header | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_SHARED_COMPONENT | MEDIUM | CONFIRMED_MULTIPLE |
| FIG-039 | Common | Section Header | PARTIAL_MATCH | CONTRACT | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-040 | Common | Step Wizard | MISSING_IN_FLUTTER | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | REFUTED_FOUND |
| FIG-041 | Common | List Item | MISSING_IN_FLUTTER | NONE | CANDIDATE_UNVERIFIED | LOW | PARTIALLY_REFUTED_CANDIDATE |
| FIG-042 | Common | List Item / Toggle | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | CONFIRMED_MULTIPLE |
| FIG-043 | Common | List Item / Radio | UNVERIFIED | NAME_ONLY | EXISTS_INLINE | MEDIUM | RESOLVED_FOUND |
| FIG-052 | Common | Divider | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-044 | Common | Settings Row | INCORRECT_LEVEL | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | LEVEL_ISSUE_SEE_10 |
| FIG-045 | Common | Details Card | UNUSED_COMPONENT | NAME_ONLY | EXISTS_AS_DS_COMPONENT | MEDIUM | RECHECKED_SEE_07 |
| FIG-046 | Common | Bottom CTA | UNUSED_COMPONENT | CONTRACT | EXISTS_AS_DS_COMPONENT | MEDIUM | RECHECKED_SEE_07 |
| FIG-047 | Common | Theme Option | UNVERIFIED | NAME_ONLY | EXISTS_EMBEDDED | MEDIUM | RESOLVED_FOUND |
| FIG-048 | Common | Theme Picker | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-053 | Common | Map | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-049 | Common | Map Marker | PARTIAL_MATCH | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | CONFIRMED_EXISTS |
| FIG-050 | Common | Map Control | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-051 | Common | Map Callout | MISSING_IN_FLUTTER | NONE | CANDIDATE_UNVERIFIED | LOW | PARTIALLY_REFUTED_CANDIDATE |
| FIG-054 | Home | Story | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-055 | Home | Reel Card | DUPLICATE_IMPLEMENTATION | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-056 | Home | Event Card | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-057 | Home | Daily Streak | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-058 | Mission | Quest Node | UNVERIFIED | CONTRACT | EXISTS_EMBEDDED | MEDIUM | RESOLVED_FOUND |
| FIG-059 | Mission | Quest Segment | UNVERIFIED | CONTRACT | EXISTS_EMBEDDED | MEDIUM | RESOLVED_FOUND |
| FIG-060 | Mission | Mission Card | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-061 | Mission | Mission Item | UNVERIFIED | NAME_ONLY | CANDIDATE_UNVERIFIED | MEDIUM | STILL_CANDIDATE |
| FIG-062 | Mission | Thumbnail | UNVERIFIED | NONE | CANDIDATE_UNVERIFIED | LOW | STILL_CANDIDATE |
| FIG-063 | Mission | Timer | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-064 | Mission | Requirements Card | UNVERIFIED | NAME_ONLY | CANDIDATE_UNVERIFIED | LOW | STILL_CANDIDATE |
| FIG-065 | Mission | Requirement Row | UNVERIFIED | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | RESOLVED_ABSENT |
| FIG-066 | Mission | Report Row | UNVERIFIED | NAME_ONLY | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | RESOLVED_ABSENT |
| FIG-067 | Mission | Mission History Row | UNVERIFIED | NAME_ONLY | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | RESOLVED_ABSENT |
| FIG-068 | Games | Game Compact Card | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-069 | Games | Games Expand Card | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-070 | Games | Game Studio Block | UNVERIFIED | NAME_ONLY | CANDIDATE_UNVERIFIED | MEDIUM | STILL_CANDIDATE |
| FIG-071 | Games | Live Event Card | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-072 | Games | Coming Soon Card | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-073 | Games | Perk Card | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-074 | Games | Game Hero Card | UNUSED_COMPONENT | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RECHECKED_SEE_07 |
| FIG-075 | Games | Game Level Card | UNVERIFIED | NAME_ONLY | EXISTS_AS_PRIVATE_WIDGET | MEDIUM | RESOLVED_FOUND |
| FIG-076 | Games | Studio Card | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-077 | Games | Game Row | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-078 | Games | Game List Row | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | CONFIRMED_MULTIPLE |
| FIG-079 | Games | Studio News Row | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-080 | Games | Studio Game Row | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-081 | Games | Top Chart Row | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-082 | Games | Bookmark Row | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-083 | Games | Comment | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-084 | Games | Rating Summary | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-085 | Games | AI Review Summary | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-086 | Games | Rate This Game | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-087 | Ads | Ad Section Header | UNVERIFIED | NAME_ONLY | EXISTS_AS_COMPOSITION | MEDIUM | RESOLVED_FOUND |
| FIG-088 | Ads | Sponsored Game Card | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-089 | Ads | Sponsored Studio Card | MISSING_IN_FLUTTER | NONE | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | REFUTED_FOUND |
| FIG-090 | Ads | Sponsored Quest | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-091 | Campaign | Mission Campaign Card | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-092 | Campaign | Campaign List Card | UNVERIFIED | NAME_ONLY | CANDIDATE_UNVERIFIED | LOW | STILL_CANDIDATE |
| FIG-093 | Campaign | Event and Offer Card | PARTIAL_MATCH | NODE_ID_IN_CODE | EXISTS_AS_SHARED_COMPONENT | HIGH | CONFIRMED_EXISTS |
| FIG-094 | Social | Clan Chat Message | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-095 | Social | Post Card | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-096 | Social | Channel Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-097 | Social | Server Item | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-098 | Social | Friend Avatar | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | LOW | CONFIRMED_REFINED_TO_NIY |
| FIG-099 | Social | Clan Card | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-100 | Social | Member Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-101 | Social | Leaderboard Row | MISSING_STATE | NAME_ONLY | EXISTS_AS_SHARED_COMPONENT | HIGH | REFUTED_STATE_EXISTS |
| FIG-102 | Store | Shop Card | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-103 | Store | Inventory Item | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-104 | Store | Payment Method | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-105 | Store | Transaction Card | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-106 | Store | Receipt Card | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-107 | Support | Help Tab | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-108 | Support | Help Island | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-109 | Support | Help Search Bar | MISSING_IN_FLUTTER | NAME_ONLY | NOT_IMPLEMENTED_YET | LOW | CONFIRMED_REFINED_TO_NIY |
| FIG-110 | Support | Help Quick Card | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-111 | Support | Help Message Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-112 | Support | Help Step | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-113 | Support | Help Contact Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-114 | Support | FAQ Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-115 | Support | Answer Step | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-116 | Support | Helpful Prompt | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-117 | Support | Ticket Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-118 | Support | Department Card | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-119 | Support | Topic Row | MISSING_IN_FLUTTER | NONE | NOT_IMPLEMENTED_YET | HIGH | CONFIRMED_REFINED_TO_NIY |
| FIG-120 | Support | Chat Message / Short | MISSING_IN_FLUTTER | NAME_ONLY | CANDIDATE_UNVERIFIED | LOW | PARTIALLY_REFUTED_CANDIDATE |
| FIG-121 | Support | Chat Message / Long | MISSING_IN_FLUTTER | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | REFUTED_FOUND |
| FIG-122 | Profile | Menu Item | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-123 | Profile | Stat Tile | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-124 | Profile | Achievement Row | DUPLICATE_IMPLEMENTATION | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-125 | Profile | My Game Row | DUPLICATE_IMPLEMENTATION | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | CONFIRMED_MULTIPLE |
| FIG-132 | Profile | Device Row | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-126 | Profile | Linked Account Row | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-133 | Profile | Wallet Card (Legacy) | UNVERIFIED | NAME_ONLY | EXISTS_INLINE | MEDIUM | RESOLVED_FOUND |
| FIG-134 | Profile | Wallet Row (Legacy) | UNVERIFIED | NAME_ONLY | CANDIDATE_UNVERIFIED | LOW | STILL_CANDIDATE |
| FIG-127 | Profile | Choice Row | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-128 | Profile | Verify Status | UNVERIFIED | NAME_ONLY | EXISTS_AS_PRIVATE_WIDGET | MEDIUM | RESOLVED_FOUND |
| FIG-129 | Profile | Address Card | UNVERIFIED | CONTRACT | EXISTS_AS_SHARED_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-130 | Profile | Camera View | UNVERIFIED | CONTRACT | EXISTS_AS_LOCAL_COMPONENT | HIGH | RESOLVED_FOUND |
| FIG-131 | Profile | ID Card | UNVERIFIED | NONE | CANDIDATE_UNVERIFIED | LOW | STILL_CANDIDATE |
| FIG-135 | Wallet | Wallet Card | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-136 | Wallet | Bill Card | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-137 | Wallet | Card Option | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-138 | Wallet | Design Tile | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-139 | Wallet | Card Editor | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-140 | Wallet | Method Option | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-141 | Wallet | Chip Swatch | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-142 | Wallet | Wallet Action | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-143 | Wallet | Wallet Transaction | MISSING_IN_FLUTTER | NAME_ONLY | CANDIDATE_UNVERIFIED | MEDIUM | PARTIALLY_REFUTED_CANDIDATE |
| FIG-144 | Wallet | Feature Row | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-145 | Wallet | Detail Row | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-146 | Wallet | Balance Split | MISSING_IN_FLUTTER | NONE | EXISTS_PARTIALLY | LOW | REFUTED_FOUND |
| FIG-147 | Wallet | Wallet Insight | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-148 | Wallet | Wallet Promo | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-149 | Wallet | Card Wordmark | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-150 | Wallet | Logo Tile | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-155 | Wallet | Platform Mark | UNVERIFIED | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | RESOLVED_FOUND |
| FIG-151 | Wallet | Pager Dots | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_DS_COMPONENT | HIGH | CONFIRMED_MULTIPLE |
| FIG-156 | Wallet | Shetab Tile | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-152 | Wallet | Tier Badge | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-153 | Wallet | Catalog Header | MISSING_IN_FLUTTER | NONE | CANDIDATE_UNVERIFIED | LOW | PARTIALLY_REFUTED_CANDIDATE |
| FIG-154 | Wallet | Colour Swatch | MISSING_IN_FLUTTER | NONE | NOT_FOUND_AFTER_DEEP_SEARCH | UNVERIFIED | CONFIRMED_NOT_FOUND |
| FIG-157 | Auth | Signed-in Account | DUPLICATE_IMPLEMENTATION | NAME_ONLY | EXISTS_AS_LOCAL_COMPONENT | HIGH | CONFIRMED_MULTIPLE |

## نگاشت‌های قبلی مبتنی بر نام (معیار پذیرش ۴)

| FIG | کامپوننت | نامزد قبلی | وضعیت فاز ۱ | شواهد فاز ۱ | اطمینان |
|---|---|---|---|---|---|
| FIG-019 | Media Thumbnail | GameMediaTile | EXISTS_AS_LOCAL_COMPONENT | NAME ENUM READ | MEDIUM |
| FIG-020 | Toast | ConfirmationToast, AppToast, SettingsPasswordToast | EXISTS_AS_SHARED_COMPONENT | NAME DOC READ | MEDIUM |
| FIG-026 | Radio | AppRadio, SettingsChoiceMark, ShopSelectionMark | EXISTS_AS_DS_COMPONENT | BRIDGE DOC READ | HIGH |
| FIG-029 | Price Tag / Points | RewardBadge, RewardPill, LeaderboardPointsTag, MissionRewardRow, ShopPriceLine | EXISTS_AS_SHARED_COMPONENT | NAME READ | MEDIUM |
| FIG-030 | Price Tag / Icon | AppIcon artwork (coin/points marks), HtmlCoinMark | EXISTS_AS_SHARED_COMPONENT | NAME READ | MEDIUM |
| FIG-032 | Icon Button | ProfileBackBar (plate), AddressMapIconAction, AccountMenuClose | EXISTS_AS_LOCAL_COMPONENT | NAME READ | MEDIUM |
| FIG-034 | Tour Focus Ring | TourSpotlight | EXISTS_AS_LOCAL_COMPONENT | READ | MEDIUM |
| FIG-033 | Tour Step Dot | TourSpotlight, GamesTourSpotlight, GuidedPageTour | EXISTS_AS_PRIVATE_WIDGET | DOC ENUM READ | MEDIUM |
| FIG-038 | Page Header | ProfilePageHeading, GamesPageIntro, MissionHeading | EXISTS_AS_SHARED_COMPONENT | ARB BRIDGE READ | MEDIUM |
| FIG-040 | Step Wizard | AddressSteps, IdentityFlowForm steps | EXISTS_AS_LOCAL_COMPONENT | BRIDGE READ | MEDIUM |
| FIG-042 | List Item / Toggle | AccountToggleRow, ProfilePreferenceRow | EXISTS_AS_LOCAL_COMPONENT | ARB READ | MEDIUM |
| FIG-043 | List Item / Radio | SettingsChoiceMark rows | EXISTS_INLINE | ARB READ | MEDIUM |
| FIG-052 | Divider | ShopHairline, ShopPackDivider, LabeledDivider | EXISTS_AS_LOCAL_COMPONENT | NAME DOC READ | HIGH |
| FIG-045 | Details Card | AppKeyValueRow (unused), ShopReceipt | EXISTS_AS_DS_COMPONENT | NAME READ | MEDIUM |
| FIG-047 | Theme Option | SettingsThemePicker | EXISTS_EMBEDDED | ARB DOC READ | MEDIUM |
| FIG-048 | Theme Picker | SettingsThemePicker | EXISTS_AS_LOCAL_COMPONENT | ARB READ | HIGH |
| FIG-050 | Map Control | AddressMapControls | EXISTS_AS_LOCAL_COMPONENT | NAME READ | MEDIUM |
| FIG-061 | Mission Item | MissionPanelCard, MissionSurfaceCard | CANDIDATE_UNVERIFIED | ARB FIX | MEDIUM |
| FIG-064 | Requirements Card | MissionInstructions? | CANDIDATE_UNVERIFIED | ARB | LOW |
| FIG-066 | Report Row | MissionReceipt | NOT_FOUND_AFTER_DEEP_SEARCH |  | UNVERIFIED |
| FIG-067 | Mission History Row | MissionReceipt | NOT_FOUND_AFTER_DEEP_SEARCH |  | UNVERIFIED |
| FIG-070 | Game Studio Block | StudioHero | CANDIDATE_UNVERIFIED | ENUM FIX | MEDIUM |
| FIG-071 | Live Event Card | StudioEventCard | EXISTS_AS_LOCAL_COMPONENT | ENUM FIX | MEDIUM |
| FIG-072 | Coming Soon Card | ComingSoonCard | EXISTS_AS_LOCAL_COMPONENT | ARB FIX NAME | HIGH |
| FIG-073 | Perk Card | FollowerPerk | EXISTS_AS_LOCAL_COMPONENT | ARB FIX ENUM | HIGH |
| FIG-074 | Game Hero Card | HomeHeroBanner, FeaturedGameHero (unused) | EXISTS_AS_LOCAL_COMPONENT | ARB BRIDGE | MEDIUM |
| FIG-075 | Game Level Card | GamePlayProgressSection | EXISTS_AS_PRIVATE_WIDGET | ARB FIX | MEDIUM |
| FIG-077 | Game Row | DownloadGameRow, GameActionRow | EXISTS_AS_LOCAL_COMPONENT | ARB ENUM READ | MEDIUM |
| FIG-078 | Game List Row | DownloadGameRow, ProfileGameRow, PlayerHubInstalledGame | EXISTS_AS_LOCAL_COMPONENT | ENUM READ | MEDIUM |
| FIG-079 | Studio News Row | StudioNewsRow | EXISTS_AS_LOCAL_COMPONENT | ENUM FIX NAME | HIGH |
| FIG-080 | Studio Game Row | StudioListedGame | EXISTS_AS_LOCAL_COMPONENT | FIX ENUM | MEDIUM |
| FIG-081 | Top Chart Row | GamesChartList | EXISTS_AS_LOCAL_COMPONENT | ENUM FIX READ | MEDIUM |
| FIG-082 | Bookmark Row | GamesBookmarksScreen rows | EXISTS_AS_LOCAL_COMPONENT | ENUM FIX READ | MEDIUM |
| FIG-084 | Rating Summary | RatingSummary | EXISTS_AS_LOCAL_COMPONENT | ARB NAME | HIGH |
| FIG-085 | AI Review Summary | AiSummaryCard | EXISTS_AS_LOCAL_COMPONENT | ARB NAME | HIGH |
| FIG-086 | Rate This Game | GameReviewAction | EXISTS_AS_LOCAL_COMPONENT | ARB | HIGH |
| FIG-087 | Ad Section Header | AppSectionHeader (Why this ad action) | EXISTS_AS_COMPOSITION | ARB | MEDIUM |
| FIG-088 | Sponsored Game Card | SponsoredGameCard, HomeSponsoredCard | EXISTS_AS_LOCAL_COMPONENT | ARB FIX NAME | HIGH |
| FIG-090 | Sponsored Quest | MissionSponsoredQuest | EXISTS_AS_LOCAL_COMPONENT | ARB FIX NAME | HIGH |
| FIG-091 | Mission Campaign Card | MissionCampaignBanner | EXISTS_AS_LOCAL_COMPONENT | ARB FIX NAME | HIGH |
| FIG-092 | Campaign List Card | CampaignScreen cards | CANDIDATE_UNVERIFIED | FIX | LOW |
| FIG-101 | Leaderboard Row | LeaderboardRankRow | EXISTS_AS_SHARED_COMPONENT | DOC BRIDGE READ | HIGH |
| FIG-109 | Help Search Bar | AppSearchField (generic) | NOT_IMPLEMENTED_YET | NAME | LOW |
| FIG-120 | Chat Message / Short | ShopPhysicalMessageBubble | CANDIDATE_UNVERIFIED | READ | LOW |
| FIG-121 | Chat Message / Long | ShopPhysicalMessageBubble | EXISTS_AS_LOCAL_COMPONENT | FIX READ | MEDIUM |
| FIG-123 | Stat Tile | AccountMenuStat, ProfileStatsCard | EXISTS_AS_LOCAL_COMPONENT | BRIDGE ARB | HIGH |
| FIG-132 | Device Row | SettingsDeviceCard | EXISTS_AS_LOCAL_COMPONENT | NAME ENUM | MEDIUM |
| FIG-133 | Wallet Card (Legacy) | AccountWalletBody | EXISTS_INLINE | ARB READ | MEDIUM |
| FIG-134 | Wallet Row (Legacy) | AccountWalletBody | CANDIDATE_UNVERIFIED | ARB | LOW |
| FIG-127 | Choice Row | IdentityDocumentChoices, AccountLimitOption | EXISTS_AS_LOCAL_COMPONENT | ARB DOC BRIDGE | HIGH |
| FIG-128 | Verify Status | AppStatusChip?, IdentityResultHero | EXISTS_AS_PRIVATE_WIDGET | ARB FIX | MEDIUM |
| FIG-143 | Wallet Transaction | ShopTransactionCard | CANDIDATE_UNVERIFIED | FIX READ | MEDIUM |
| FIG-155 | Platform Mark | PlatformGlyph | EXISTS_AS_LOCAL_COMPONENT | DOC | MEDIUM |
| FIG-151 | Pager Dots | AppPageIndicator | EXISTS_AS_DS_COMPONENT | BRIDGE NAME | HIGH |
| FIG-157 | Signed-in Account | AccountSwitcherRow, ContinueAsCard, PasswordAccountCard | EXISTS_AS_LOCAL_COMPONENT | ARB DOC NODE | HIGH |

## یافته‌های قبلی (F-###)

| F | شدت | عنوان | حکم فاز ۱ | ارجاع |
|---|---|---|---|---|
| F-001 | P0 | منبع Figma در کد و مستندات به فایل ممیزی‌شده وصل نیست | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-002 | P0 | مدل Theme در Figma عوض شده اما Pipeline و قوانین Token هنوز مدل قدیم را فرض می‌کنند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-003 | P0 | Pipeline توکن چندمنبعی است و توکن‌های اختصاصی Feature داخل پکیج Design System تولید می‌شوند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-004 | P1 | Contractهای v2 (Home، Mission، Settings، Shop) به Nodeهای فایل‌های دیگر وصل‌اند؛ تطابق با صفحات Components فایل فعلی تأیید نمی‌شود | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-005 | P2 | Node مرجع OTP Field در کد قدیمی است | NOT_RETESTED | Node ID شناسه OTP در فاز ۱ دوباره بررسی نشد؛ نگاشت OTP Field با NODE/BRIDGE تأیید شد. |
| F-006 | P0 | تعریف سه سطح (Global L1 / Global L2 / Local) در مستندات متناقض است و تصمیم ثبت‌شده ندارد | CONFIRMED_OPEN | RF-028 |
| F-007 | P1 | tool/check_architecture.dart چند قانون مهم را پوشش نمی‌دهد | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-008 | P1 | Variant «Gradient» دکمه در AppButton وجود ندارد | CONFIRMED_REFINED | RF-011: محل Gradient = ShopGradientButton |
| F-009 | P2 | محور Language=EN\|FA در تقریباً همه Setهای جدید Figma؛ معادل یا تصمیم در Flutter ندارد | CONFIRMED | RF-027 |
| F-010 | P1 | AppButton پارامترهای Color (backgroundColor/foregroundColor/borderColor) دارد | NOT_RETESTED | پارامترهای Color موضوع فاز بعد است |
| F-011 | P1 | Set «Base Label Text Field» (Warning، Leading Icon، Multiline) پیاده نشده است | CORRECTED_PARTIAL | RF-003 |
| F-012 | P1 | خانواده‌های Figma بدون پیاده‌سازی Flutter | LARGELY_REFUTED | RF-002 و گزارش ۱۴ |
| F-013 | P1 | Toast سه پیاده‌سازی مستقل دارد و هیچ‌کدام با Toast System فعلی منطبق نیست | CONFIRMED | FIG-020: ConfirmationToast، AppToast، SettingsPasswordToast |
| F-014 | P1 | AppSegmentedTabs با Tabs System فعلی Figma تطابق ندارد | NOT_RE_RENDERED | VD با منبع F-014؛ ۱۲ مقدار خام در AppSegmentedTabs (RF-021) |
| F-015 | P1 | پیاده‌سازی‌های موازی برای یک الگوی Figma | CONFIRMED_EXPANDED | RF-026: 60 کامپوننت |
| F-016 | P2 | کامپوننت‌های عمومی بلااستفاده و بازپیاده‌سازی همان نقش | PARTIALLY_REFUTED | RF-009 و RF-019/RF-020 |
| F-017 | P1 | کامپوننت‌های DS به توکن‌ها و Presentationهای با نام Feature وابسته‌اند | NOT_RETESTED | وابستگی DS به Feature در گزارش ۱۳ فقط در سطح Call site دیده شد |
| F-018 | P2 | AppProgressBar با Progress Bar System تفاوت هندسی و رنگی دارد | NOT_RE_RENDERED | VD با منبع F-018 |
| F-019 | P1 | Price Tag System (72 Variant) معادل واحد ندارد | CONFIRMED | RF-018 |
| F-020 | P2 | Binding رنگ Tonal بین اندازه‌های دکمه در Figma ناهمسان است | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-021 | P2 | محورهای App Bar و Navigator با Figma فعلی هم‌خوان نیستند | CONFIRMED_REFINED | RF-012 و RF-013 |
| F-022 | P2 | SettingsRow در Feature است ولی در Figma کامپوننت Common (سراسری) است | CONFIRMED | گزارش ۱۰ |
| F-024 | P2 | ویجت‌های عمومی پرمصرف بدون ElementIdentity در فایل | CONFIRMED_EXPANDED | RF-022 |
| F-025 | P2 | actionOnAccent در Light با Palette/On Primary فرق دارد | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-026 | P1 | نام‌های Supporting Colors در Figma تغییر کرده و کد هنوز با نام قدیم (String) resolve می‌کند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-027 | P1 | Collection «Base Color» از 2 به 27 متغیر رسیده؛ کد بخشی را دارد و نقش‌های بدون معادل Figma هم دارد | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-028 | P1 | Typography: Token مرکزی وجود ندارد؛ Persian در Figma Kalameh است و در کد Vazirmatn | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-029 | P2 | Effect، Spacing و Radius در Figma متغیر/Style ندارند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-030 | P1 | ۳۰٪ فراخوانی‌های AppButton رنگ را Override می‌کنند | NOT_RETESTED | rawValueArgs در component-usage.csv ثبت شده است |
| F-031 | P2 | Durationهای خام در Featureها | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-032 | P2 | TextField خام در ویجت‌های Feature | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-033 | P2 | سطح لمسی با TextButton.styleFrom در حدود 40 جای Feature بازسازی شده | NOT_RETESTED | سطوح لمسی TextButton خارج از ۱۵۷ کامپوننت |
| F-034 | P3 | جهت گرادیان فیزیکی بدون برچسب PHYSICAL | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-035 | P3 | elementId تکراری در Literalها | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-036 | P2 | designRef/componentId به فایل کپی اشاره دارد و رجیستری componentId↔Figma Set وجود ندارد | CONFIRMED | گزارش ۱۱ |
| F-038 | P2 | ویجت‌های lib/shared/widgets با فقط یک مصرف‌کننده Feature | RECHECKED | گزارش ۱۰ |
| F-039 | P2 | مستندات و قوانین Agent با وضعیت فعلی همگام نیستند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-040 | P3 | ماتریس مرجع لایه‌ها کامپوننت‌هایی را «تصویب‌شده» می‌داند که وجود ندارند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-041 | P2 | محورهای Button System ناقص و ناهمسان‌اند | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-042 | P3 | Badge: نام محور «Button» و Stroke ناهمسان | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-043 | P2 | باقی‌مانده محور Theme در کامپوننت‌ها با وجود Variable Mode | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-044 | P2 | خانواده‌های تکراری Wallet/Transaction در Figma | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-045 | P3 | چند خانواده مستقل برای نشانگر صفحه/گام | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-046 | P2 | استفاده مستقیم از Primitive palette در کامپوننت‌های Figma | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-047 | P3 | نام‌گذاری ناهمسان در Figma | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-048 | P1 | هیچ اعتبارسنجی رندر خودکار در برابر Figma فعلی وجود ندارد | CONFIRMED | RF-029 |
| F-049 | P2 | برابری Light/Dark برای ویجت‌های Settings شکسته است | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-050 | P3 | Override O-001 را می‌توان با Status/Warning جایگزین کرد | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |
| F-051 | P3 | رنگ خام در لوگوی Startup | NOT_RETESTED_OUT_OF_PHASE1_SCOPE | Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱ |

