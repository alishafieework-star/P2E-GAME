# 01 — اعتبارسنجی مجدد دو ممیزی قبلی

> دسترسی Figma در این مأموریت فقط خواندنی بود (use_figma با کد بدون تغییر، get_metadata، get_screenshot). هیچ کد Flutter، Token، Generator، Asset، ID، گزارش قبلی یا Commit تغییر نکرد.

## آمار Phase 1 در برابر Head فعلی
| شاخص | Phase 1 | Phase 1.5 | توضیح |
|---|---|---|---|
| کامپوننت | 157 | 157 | بدون تغییر در Figma مرجع |
| Variant | 1023 | 1023 | بدون تغییر |
| پیاده‌سازی | 253 | 253 | همه 253 هنوز در کد موجودند (AST جدید) |
| Usage | 1004 | 1004 | 888 محصولی؛ بقیه Viewer/Test |
| موجود (به هر شکل) | 102 | 113 | +11: ۱۰ Candidate تأیید/جزئی، FIG-024 |
| Candidate | 14 | 0 | همه تعیین تکلیف شدند |
| NF | 20 | 23 | −FIG-067 (D-223)، +۴ Candidate رد شده |
| NIY | 21 | 20 | −FIG-024 (کامپوننت در DS هست) |
| OOS با تصمیم | 0 | 1 | FIG-067 |
| پیاده‌سازی موازی | 60 Multi | 121 نقش parallel | Phase 1 «کامپوننت دارای چند پیاده‌سازی» را شمرده بود، نه تعداد پیاده‌سازی موازی؛ هر دو گزارش شد |
| کلاس عمومی بدون Identity | 75 | 129 IMP بدون Identity | معیار جدید روی IMPها؛ شامل خصوصی‌ها |

## تغییر وضعیت‌ها (16 مورد)
| FIG | کامپوننت | Phase 1 | نهایی | اطمینان | شاهد |
|---|---|---|---|---|---|
| FIG-018 | Chat Composer | CANDIDATE_UNVERIFIED | NOT_FOUND_AFTER_DEEP_SEARCH | MEDIUM | Candidate rejected. The only composer-like class is _ReviewComposer (game_review_composer.dart): stars + editor + AppButton. Figma Chat Composer is Outline icon + Base Label Text Field + Fill send icon. Anatomy differs. |
| FIG-021 | Notification | CANDIDATE_UNVERIFIED | EXISTS_PARTIALLY | MEDIUM | ShopPhysicalNotice has Figma anatomy icon + two texts + trailing action for one Type. Figma Type axis (Avatar, Split Buttons, Buttons Below, Actions Below) is not supported. |
| FIG-024 | Segmented Control | NOT_IMPLEMENTED_YET | EXISTS_DS_NONSTANDARD_IDENTITY | MEDIUM | AppSegmentedTabs (DS, componentId tabs.segmented, used in account_destinations.dart:1471) matches the Figma anatomy FH(T*3, FH(T,E), T). Its identity points to file 7BurKbCwclcabEGJ7cLcKz, not the master. Phase 1 NIY described the Social consumer screen, not the component. |
| FIG-041 | List Item | CANDIDATE_UNVERIFIED | EXISTS_NONSTANDARD | MEDIUM | Figma List Item = leading Fill icon + title/subtitle + trailing Fill icon. SettingsRow and ProfileSummaryRow render that anatomy. Belongs to the Settings Row family; no separate class needed. |
| FIG-051 | Map Callout | CANDIDATE_UNVERIFIED | NOT_FOUND_AFTER_DEEP_SEARCH | MEDIUM | Candidate rejected. AddressMapFooter is a bottom footer with AppButton, not a pin callout (Outline icon + 2 texts). No callout over the map was found. |
| FIG-061 | Mission Item | CANDIDATE_UNVERIFIED | EXISTS_EMBEDDED | MEDIUM | QuestPanel (quest_card.dart) contains texts + QuestProgress + RewardBadge, matching Mission Item = texts + Progress Bar + 2× Price Tag / Points. Not a standalone class. |
| FIG-062 | Thumbnail | CANDIDATE_UNVERIFIED | EXISTS_NONSTANDARD | MEDIUM | Figma Thumbnail = F(IMG). GamesItemImage = ClipRRect+Image (same anatomy). Six Mission card implementations rebuild it inline (Image+ClipRRect). |
| FIG-064 | Requirements Card | CANDIDATE_UNVERIFIED | NOT_FOUND_AFTER_DEEP_SEARCH | MEDIUM | Candidate rejected. No class or inline subtree renders Requirement Row ×4; the only "requirements" text is the Shop prize section (shop_prizes_screen.dart). |
| FIG-067 | Mission History Row | NOT_FOUND_AFTER_DEEP_SEARCH | OUT_OF_SCOPE_BY_DECISION | HIGH | D-223: Mission History opens the existing Shop History at /shop/history; no dedicated Mission History route. Row is intentionally not built. |
| FIG-070 | Game Studio Block | CANDIDATE_UNVERIFIED | EXISTS_AS_COMPOSITION | MEDIUM | StudioCard composes GamesItemImage list + AppButton + texts, matching Game Compact Card ×4 + Medium Fill Button. Compact cards are not the canonical GameCompactCard. |
| FIG-092 | Campaign List Card | CANDIDATE_UNVERIFIED | NOT_FOUND_AFTER_DEEP_SEARCH | MEDIUM | Candidate rejected. MissionCampaignBanner has image + text, no Price Tag / Points and no list layout; it maps to FIG-091. |
| FIG-120 | Chat Message / Short | CANDIDATE_UNVERIFIED | EXISTS_AS_LOCAL_COMPONENT | MEDIUM | Bubble renders author/initials + text + time = FH(T), FV(FH(T*2), FH(T)). It is the same family as Chat Message / Long (FIG-121). |
| FIG-134 | Wallet Row (Legacy) | CANDIDATE_UNVERIFIED | EXISTS_EMBEDDED | LOW | AccountWalletBody renders the legacy wallet row content (balance texts, coin) inline. No standalone row. |
| FIG-131 | ID Card | CANDIDATE_UNVERIFIED | EXISTS_PARTIALLY | LOW | _DocumentGuide only positions a guide frame (Stack/PositionedDirectional). The Figma ID Card illustration (rectangles, ellipse, Fill icon) is not drawn. |
| FIG-143 | Wallet Transaction | CANDIDATE_UNVERIFIED | EXISTS_NONSTANDARD | MEDIUM | Wallet Transaction anatomy (Teal Coin, texts, Price Tag / Icon ×2, status rows) is rendered by ShopTransactionCard. Same family as Transaction Card (FIG-105). |
| FIG-153 | Catalog Header | CANDIDATE_UNVERIFIED | EXISTS_PARTIALLY | LOW | ShopCatalogHeaderFrame renders title + subtitle; the nested Tier Badge (→ Large Badge Base) is absent. |

## تمایز «ناموجود»
| دلیل | تعداد | FIGها |
|---|---|---|
| COMPONENT_NOT_FOUND | 6 | 018 051 064 065 066 092 |
| DECISION_D-223 | 1 | 067 |
| FEATURE_PLACEHOLDER (TabPlaceholder, app_router.dart:288) | 7 | 094 095 096 097 098 099 100 |
| FEATURE_NOT_IMPLEMENTED (D-232/D-235) | 13 | 107 108 109 110 111 112 113 114 115 116 117 118 119 |
| FEATURE_ABSENT_NO_SCOPE_DECISION | 17 | 135 136 137 138 139 140 141 142 144 145 147 148 149 150 156 152 154 |

- [واقعیت] Wallet فیچر و Route ندارد (`lib/features`: auth, games, home, legal, missions, onboarding, player_profile, shop, tour). ۱۷ کامپوننت NF والت **نقص DS نیستند**؛ تا تصمیم محدوده Wallet، «فیچر توسعه‌نیافته»اند.
- [واقعیت] Social: تب چهارم `TabPlaceholder` است؛ Support: D-232/D-235. این‌ها هم نقص DS نیستند.
- [واقعیت] واقعاً NF در فیچرهای ساخته‌شده: FIG-018 Chat Composer، FIG-051 Map Callout، FIG-064 Requirements Card، FIG-065 Requirement Row، FIG-066 Report Row، FIG-092 Campaign List Card.

## یافته‌های قبلی (F-### و RF-###)
- F-001/F-002 (Drift فایل و Theme collection): هنوز باز. [واقعیت] کد حتی یک ارجاع به فایل مرجع ندارد (08).
- F-003 (Pipeline تکه‌تکه Token): تأیید و تشدید — 18 وابستگی L1→Token فیچری.
- F-006 (عدم تصمیم سطح): **حل‌شده توسط مالک** (L1/L2/Local). هنوز در `decisions.md` ثبت نشده؛ ثبت آن نیاز به اجازه مالک دارد.
- RF-001…RF-031: معتبر می‌مانند مگر در جدول بالا. شناسه‌های FIG/IMP/USE/VD/RF حفظ شده‌اند.

## محدودیت ممیزی‌های قبلی که اکنون پوشش داده شد
- تشخیص Inline/Embedded در Phase 1 بر اساس نام و Bridge بود؛ اکنون AST کامل (28589 فراخوانی، 4288 زیردرخت) و تجزیه بازگشتی اجزا اضافه شد.
- Identityهای Parent-passed و پویا: 123 ارسال از والد، 243 رشته Interpolated، 32 عبارت پویا (08).
