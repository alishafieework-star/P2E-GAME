# 14 — کامپوننت‌های واقعاً مفقود

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

## نتیجه

- **NOT_IMPLEMENTED_YET (21):** واقعاً پیاده نشده‌اند و دلیل مستند دارند (Support: D-232/D-235؛ Social: TabPlaceholder).
- **NOT_FOUND_AFTER_DEEP_SEARCH (20):** پس از ۱۶ مرحله پیدا نشدند و تصمیم دامنه‌ای ندارند (۱۷ Wallet، ۳ Mission). «ممیزی نتوانست پیدا کند» با «واقعاً پیاده نشده» یکی نیست؛ این‌ها تا تصمیم مالک در دسته اول می‌مانند.
- **CANDIDATE_UNVERIFIED (14):** نامزد دارند ولی تطابق تأیید نشد. مفقود اعلام نمی‌شوند.
- مرحله ۱۵ (فایل Copy) به‌دلیل محدودیت دسترسی MCP فقط از طریق Snapshot انجام شد؛ این محدودیت در هر ردیف ثبت است.

## تفکیک «مفقود» از «فاقد ساختار استاندارد»

کامپوننت‌هایی که ساختار استاندارد ندارند ولی وجود دارند (Inline، Embedded، Private، Partial و Multi) مفقود نیستند و در گزارش‌های ۰۵ و ۰۶ آمده‌اند. فهرست زیر فقط NF، NIY و CANDIDATE است.

| FIG | صفحه | کامپوننت | Variant | وضعیت | نامزد |
|---|---|---|---|---|---|
| FIG-018 | Text Field System | Chat Composer | 2 | CANDIDATE_UNVERIFIED | _AccountFollowupsState._support |
| FIG-021 | Toast & Notification System | Notification | 11 | CANDIDATE_UNVERIFIED | ShopPhysicalNotice |
| FIG-024 | Tab System | Segmented Control | 1 | NOT_IMPLEMENTED_YET | AppSegmentedTabs |
| FIG-041 | Common | List Item | 2 | CANDIDATE_UNVERIFIED | SettingsRow, ProfileSummaryRow, _AccountFollowupsState._row |
| FIG-051 | Common | Map Callout | 2 | CANDIDATE_UNVERIFIED | AddressMapFooter |
| FIG-061 | Mission | Mission Item | 4 | CANDIDATE_UNVERIFIED | MissionPanelCard, MissionSurfaceCard, MissionTaskCard |
| FIG-062 | Mission | Thumbnail | 4 | CANDIDATE_UNVERIFIED | GamesItemImage |
| FIG-064 | Mission | Requirements Card | 4 | CANDIDATE_UNVERIFIED | inline@shop_prizes_screen.dart:142 |
| FIG-065 | Mission | Requirement Row | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-066 | Mission | Report Row | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-067 | Mission | Mission History Row | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-070 | Games | Game Studio Block | 2 | CANDIDATE_UNVERIFIED | StudioCard, _GamesSection |
| FIG-092 | Campaign | Campaign List Card | 2 | CANDIDATE_UNVERIFIED | CampaignScreen |
| FIG-094 | Social | Clan Chat Message | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-095 | Social | Post Card | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-096 | Social | Channel Row | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-097 | Social | Server Item | 4 | NOT_IMPLEMENTED_YET | - |
| FIG-098 | Social | Friend Avatar | 2 | NOT_IMPLEMENTED_YET | PlayerAvatar |
| FIG-099 | Social | Clan Card | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-100 | Social | Member Row | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-107 | Support | Help Tab | 4 | NOT_IMPLEMENTED_YET | - |
| FIG-108 | Support | Help Island | 6 | NOT_IMPLEMENTED_YET | - |
| FIG-109 | Support | Help Search Bar | 2 | NOT_IMPLEMENTED_YET | AppSearchField |
| FIG-110 | Support | Help Quick Card | 8 | NOT_IMPLEMENTED_YET | - |
| FIG-111 | Support | Help Message Row | 16 | NOT_IMPLEMENTED_YET | - |
| FIG-112 | Support | Help Step | 6 | NOT_IMPLEMENTED_YET | - |
| FIG-113 | Support | Help Contact Row | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-114 | Support | FAQ Row | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-115 | Support | Answer Step | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-116 | Support | Helpful Prompt | 6 | NOT_IMPLEMENTED_YET | - |
| FIG-117 | Support | Ticket Row | 6 | NOT_IMPLEMENTED_YET | - |
| FIG-118 | Support | Department Card | 48 | NOT_IMPLEMENTED_YET | - |
| FIG-119 | Support | Topic Row | 2 | NOT_IMPLEMENTED_YET | - |
| FIG-120 | Support | Chat Message / Short | 2 | CANDIDATE_UNVERIFIED | ShopPhysicalMessageBubble |
| FIG-134 | Profile | Wallet Row (Legacy) | 1 | CANDIDATE_UNVERIFIED | AccountWalletBody |
| FIG-131 | Profile | ID Card | 2 | CANDIDATE_UNVERIFIED | _DocumentGuide |
| FIG-135 | Wallet | Wallet Card | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-136 | Wallet | Bill Card | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-137 | Wallet | Card Option | 12 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-138 | Wallet | Design Tile | 20 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-139 | Wallet | Card Editor | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-140 | Wallet | Method Option | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-141 | Wallet | Chip Swatch | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-142 | Wallet | Wallet Action | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-143 | Wallet | Wallet Transaction | 6 | CANDIDATE_UNVERIFIED | ShopTransactionCard |
| FIG-144 | Wallet | Feature Row | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-145 | Wallet | Detail Row | 4 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-147 | Wallet | Wallet Insight | 4 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-148 | Wallet | Wallet Promo | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-149 | Wallet | Card Wordmark | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-150 | Wallet | Logo Tile | 3 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-156 | Wallet | Shetab Tile | 1 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-152 | Wallet | Tier Badge | 10 | NOT_FOUND_AFTER_DEEP_SEARCH | - |
| FIG-153 | Wallet | Catalog Header | 2 | CANDIDATE_UNVERIFIED | ShopCatalogHeaderFrame |
| FIG-154 | Wallet | Colour Swatch | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | - |

## گزارش جست‌وجوی ۱۶ مرحله‌ای

### FIG-018 Text Field System / Chat Composer — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | یافت شد |
| 12 | ساختار بصری مشابه | _AccountFollowupsState._support |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. فقط معادل عملکردی: AppTextField و دکمه Send داخل Support chat. آناتومی Figma (Field با Icon ارسال) پیاده نشده است.

### FIG-021 Toast & Notification System / Notification — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 3 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 3 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | app_bar.md settings_back_bar_instance.md |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 2 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 2 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | ShopPhysicalNotice |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. کارت Notification درون‌برنامه‌ای پیدا نشد. ShopPhysicalNotice یک ردیف اطلاع‌رسانی ساده است و تطابقش اثبات نشده.

### FIG-024 Tab System / Segmented Control — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 4 کلید ARB؛ 2 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | AppSegmentedTabs |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). Tabهای صفحه Social. تب چهارم Shell هنوز TabPlaceholder است (app_router.dart:288).

### FIG-041 Common / List Item — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 2 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | SettingsRow, ProfileSummaryRow, _AccountFollowupsState._row |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. متن Change password در account_destinations و account_followups پیدا شد، ولی ردیف دقیق رندرشده تأیید نشد.

### FIG-051 Common / Map Callout — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | AddressMapFooter |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. متن نمونه «Sheikh Bahaei St.» در fixture آدرس هست؛ Callout روی نقشه پیدا نشد.

### FIG-061 Mission / Mission Item — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 14 نامزد توکنی؛ قبلی: MissionPanelCard, MissionSurfaceCard |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 2 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 9 |
| 8 | Featureها و صفحات | 10 کلید ARB؛ 3 رشته Fixture |
| 9 | Private Widget | 3 |
| 10 | Helper/Builder | 7 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | MissionPanelCard, MissionSurfaceCard, MissionTaskCard |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. متن Log in today و Ready to claim در fixture و ARB هست.

### FIG-062 Mission / Thumbnail — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | GamesItemImage |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. Thumbnail مستقل 46px پیدا نشد؛ اسلات تصویر درون کارت‌ها است.

### FIG-064 Mission / Requirements Card — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی؛ قبلی: MissionInstructions? |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | inline@shop_prizes_screen.dart:142 |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. فقط بخش Requirements جایزه در Shop؛ ردیف Met/Not Met با Progress پیدا نشد.

### FIG-065 Mission / Requirement Row — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 1 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 1 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. FieldRequirementLabels مربوط به Field است و تطابق ندارد.

### FIG-066 Mission / Report Row — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی؛ قبلی: MissionReceipt |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 8 کلید ARB؛ 3 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 1 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. متن‌های Google و Connected در account_linked_screen هستند ولی آناتومی Report Row (مبلغ سکه) پیدا نشد.

### FIG-067 Mission / Mission History Row — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی؛ قبلی: MissionReceipt |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 3 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. صفحه History در missions وجود ندارد. متن نمونه در fixture توضیح Task است، نه ردیف History.

### FIG-070 Games / Game Studio Block — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 2 نامزد توکنی؛ قبلی: StudioHero |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 6 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 2 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | StudioCard, _GamesSection |
| 13 | ترکیب | یافت شد |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. CatalogStudioVariant.labeledRow یا iconRow. ترکیب StudioCard و GameCompactCard.

### FIG-092 Campaign / Campaign List Card — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 5 نامزد توکنی؛ قبلی: CampaignScreen cards |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 6 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 5 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 4 رشته Fixture |
| 9 | Private Widget | 2 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | یافت شد |
| 12 | ساختار بصری مشابه | CampaignScreen |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. کارت لیست کمپین مستقل پیدا نشد.

### FIG-094 Social / Clan Chat Message — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). صفحه Social پیاده نشده (TabPlaceholder).

### FIG-095 Social / Post Card — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 2 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). صفحه Social پیاده نشده.

### FIG-096 Social / Channel Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 4 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). صفحه Social پیاده نشده.

### FIG-097 Social / Server Item — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 2 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 1 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). صفحه Social پیاده نشده. My Game Mark هم در کد نیست.

### FIG-098 Social / Friend Avatar — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | PlayerAvatar |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). فقط Avatar مشترک وجود دارد؛ کامپوننت Friend Avatar نه.

### FIG-099 Social / Clan Card — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 3 کلید ARB؛ 2 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). صفحه Social پیاده نشده.

### FIG-100 Social / Member Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | تب Social در Shell یک TabPlaceholder است (app_router.dart) |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). صفحه Social پیاده نشده.

### FIG-107 Support / Help Tab — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 2 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235: مقصد Help Center پیاده نشده و لینک آن عمداً غیرفعال است.

### FIG-108 Support / Help Island — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 2 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-109 Support / Help Search Bar — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی؛ قبلی: AppSearchField (generic) |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | AppSearchField |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). AppSearchField عمومی DS ممکن است پایه آن باشد.

### FIG-110 Support / Help Quick Card — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-111 Support / Help Message Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-112 Support / Help Step — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 1 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-113 Support / Help Contact Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-114 Support / FAQ Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-115 Support / Answer Step — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-116 Support / Helpful Prompt — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-117 Support / Ticket Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 1 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 1 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235. ShopTicketDivider نامش شبیه است ولی ربطی ندارد.

### FIG-118 Support / Department Card — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 3 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-119 Support / Topic Row — NOT_IMPLEMENTED_YET

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** واقعاً پیاده نشده (دلیل مستند). D-232/D-235.

### FIG-120 Support / Chat Message / Short — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی؛ قبلی: ShopPhysicalMessageBubble |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | ShopPhysicalMessageBubble |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. حباب پیام در جریان پشتیبانی جایزه فیزیکی (author, initials, time, text).

### FIG-134 Profile / Wallet Row (Legacy) — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 7 نامزد توکنی؛ قبلی: AccountWalletBody |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 3 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 3 |
| 6 | Global L2 | 0 |
| 7 | Local | 4 |
| 8 | Featureها و صفحات | 9 کلید ARB؛ 3 رشته Fixture |
| 9 | Private Widget | 2 |
| 10 | Helper/Builder | 1 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | AccountWalletBody |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. 

### FIG-131 Profile / ID Card — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 10 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | _DocumentGuide |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | Feature وجود دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. راهنمای کارت درون Camera surface؛ تصویر Front/Back کارت ملی تأیید نشد.

### FIG-135 Wallet / Wallet Card — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 7 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 3 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 3 |
| 6 | Global L2 | 0 |
| 7 | Local | 4 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 2 |
| 10 | Helper/Builder | 1 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. Wallet جدید. هیچ تصمیم دامنه‌ای ثبت نشده است.

### FIG-136 Wallet / Bill Card — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 5 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 7 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 5 |
| 8 | Featureها و صفحات | 6 کلید ARB؛ 2 رشته Fixture |
| 9 | Private Widget | 2 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. ShopBillVerification جریان OTP است، نه کارت قبض.

### FIG-137 Wallet / Card Option — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 6 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 10 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 1 |
| 6 | Global L2 | 0 |
| 7 | Local | 5 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-138 Wallet / Design Tile — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 1 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-139 Wallet / Card Editor — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 1 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 1 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 1 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-140 Wallet / Method Option — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. Ewano/BNPL در کد نیست.

### FIG-141 Wallet / Chip Swatch — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-142 Wallet / Wallet Action — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 1 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. Top up در AccountWalletBody یک AppButton است و آناتومی Wallet Action (کاشی Icon) را ندارد.

### FIG-143 Wallet / Wallet Transaction — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی؛ قبلی: ShopTransactionCard |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 1 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 4 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | ShopTransactionCard |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. متن‌های نمونه با Transaction Card یکی است.

### FIG-144 Wallet / Feature Row — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 1 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. شبیه Settings Row است ولی مورد Wallet آن پیدا نشد.

### FIG-145 Wallet / Detail Row — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 1 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 14 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 3 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 10 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 3 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. MissionDetailRow مدل داده است و ربطی ندارد.

### FIG-147 Wallet / Wallet Insight — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 2 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-148 Wallet / Wallet Promo — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-149 Wallet / Card Wordmark — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. AnimatedLogo لوگوی Splash است.

### FIG-150 Wallet / Logo Tile — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 1 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-156 Wallet / Shetab Tile — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-152 Wallet / Tier Badge — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

### FIG-153 Wallet / Catalog Header — CANDIDATE_UNVERIFIED

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 1 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 1 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 2 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 1 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 1 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | محل‌های متن بررسی شد |
| 12 | ساختار بصری مشابه | ShopCatalogHeaderFrame |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** نامزد تأییدنشده؛ نیازمند مقایسه بصری. فقط شباهت نام. Catalog Header در Figma شامل Tier Badge است.

### FIG-154 Wallet / Colour Swatch — NOT_FOUND_AFTER_DEEP_SEARCH

| # | مرحله | نتیجه |
|---|---|---|
| 1 | نام دقیق | 0 کلاس |
| 2 | نام‌های جایگزین و تاریخی | 0 نامزد توکنی |
| 3 | Node ID و Design Reference | 0 Node ID در Dart؛ 0 elementId |
| 4 | Component Contract | ۰ |
| 5 | Global L1 | 0 |
| 6 | Global L2 | 0 |
| 7 | Local | 0 |
| 8 | Featureها و صفحات | 0 کلید ARB؛ 0 رشته Fixture |
| 9 | Private Widget | 0 |
| 10 | Helper/Builder | 0 |
| 11 | Inline | چیزی نبود |
| 12 | ساختار بصری مشابه | چیزی نبود |
| 13 | ترکیب | بررسی شد؛ نبود |
| 14 | کامپوننت والد | بررسی شد؛ نبود |
| 15 | Figma Copy و مستندات تاریخی | MCP: مسدود؛ Snapshot و Doc comment: 0 نتیجه |
| 16 | وضعیت توسعه Feature | هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد |

**نتیجه:** پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه. 

