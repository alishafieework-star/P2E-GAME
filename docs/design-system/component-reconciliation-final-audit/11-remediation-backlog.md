# 11 — Backlog اصلاح

[پیشنهاد] همه موارد پیشنهادند و هیچ‌کدام اجرا نشده‌اند. 79 مورد؛ CSV: `data/remediation-backlog.csv`.

| ID | اولویت | مرحله | حوزه | عنوان | شاهد | معیار پذیرش | ریسک |
|---|---|---|---|---|---|---|---|
| BL-001 | P0 | Infrastructure | Identity | تصمیم مالک: fileKey مرجع برای Identity و Spec ها (7P9rK…) و نگاشت nodeIdهای قدیمی | 437 ارجاع به فایل‌های قدیمی؛ ۰ به مرجع (08) | یک fileKey مرجع ثبت در decisions.md؛ نقشه node قدیم→جدید | HIGH: کل Inspector |
| BL-002 | P0 | Infrastructure | Architecture | ثبت قانون سطوح L1/L2/Local در decisions.md (با اجازه مالک) | F-006 حل شده در پیام مالک؛ در رجیستر نیست | D-### جدید | LOW |
| BL-003 | P0 | Infrastructure | Token | جدا کردن Token فیچری از L1 (F-003) | 18 import L1→Token فیچری؛ 17 export | هیچ فایل components/ در DS Token با نام فیچر import نکند | HIGH: AppTextField/AppSheet/AppSwitch |
| BL-004 | P0 | Infrastructure | Theme | پیاده‌سازی Theme collection با Mode (F-002) | Phase 0 | Generator از Theme collection می‌خواند | HIGH |
| BL-005 | P1 | Infrastructure | Visual | Harness ایزوله Render↔Figma برای L1 و تأیید Baselineهای D-047 | ۷۰ Golden پاس ولی pending review | Diff پیکسلی مستند برای ۹ L1 | LOW |
| BL-006 | P1 | Base (L1) | Buttons | یکسان‌سازی Small Fill Button روی IMP-001 AppButton | 1 موازی، 5 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-007 | P1 | Base (L1) | Buttons | یکسان‌سازی Medium Fill Button روی IMP-001 AppButton | 1 موازی، 5 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-008 | P1 | Base (L1) | Buttons | یکسان‌سازی Small Button روی IMP-001 AppButton | 1 موازی، 5 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-009 | P1 | Base (L1) | Buttons | یکسان‌سازی Medium Button روی IMP-001 AppButton | 1 موازی، 5 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-010 | P1 | Base (L1) | Badges | یکسان‌سازی Small Badge Base روی IMP-003 AppBadge | 5 موازی، 8 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-011 | P1 | Base (L1) | Badges | یکسان‌سازی Medium Badge Base روی IMP-003 AppBadge | 1 موازی، 1 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-012 | P1 | Base (L1) | Badges | یکسان‌سازی Large Badge Base روی IMP-003 AppBadge | 1 موازی، 3 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-013 | P1 | Base (L1) | Text Fields | یکسان‌سازی Base Label Text Field روی IMP-010 AppTextField | 4 موازی، 7 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-014 | P1 | Base (L1) | Text Fields | یکسان‌سازی Base Password Field روی IMP-016 AppPasswordField | 1 موازی، 4 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | MEDIUM |
| BL-015 | P1 | Base (L1) | Text Fields | یکسان‌سازی OTP Field روی IMP-018 AppOtpField | 1 موازی، 2 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-016 | P1 | Base (L1) | Media Thumbnail | یکسان‌سازی Media Thumbnail روی IMP-025 GameMediaTile | 2 موازی، 3 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | MEDIUM |
| BL-017 | P1 | Base (L1) | Toast and Notification | یکسان‌سازی Toast روی IMP-029 ConfirmationToast | 2 موازی، 6 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-018 | P1 | Base (L1) | Tabs and Segmented Control | یکسان‌سازی Tabs روی IMP-033 AppSegmentedTabs | 4 موازی، 4 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-019 | P1 | Base (L1) | Tabs and Segmented Control | یکسان‌سازی Tab Item روی IMP-033 AppSegmentedTabs | 2 موازی، 2 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | MEDIUM |
| BL-020 | P1 | Base (L1) | Chips | یکسان‌سازی Chip روی IMP-040 AppFilterChip | 3 موازی، 7 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-021 | P1 | Base (L1) | Radio, Choice and Theme selection | یکسان‌سازی Radio روی IMP-023 AppRadioPresentation | 2 موازی، 10 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-022 | P1 | Base (L1) | Progress Bar | یکسان‌سازی Progress Bar روی IMP-061 AppProgressBar | 5 موازی، 9 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-023 | P1 | Base (L1) | Icon Buttons | یکسان‌سازی Icon Button روی IMP-067 AddressMapIconAction | 5 موازی، 22 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-024 | P1 | Base (L1) | Steps, Tour and Pager | یکسان‌سازی Tour Focus Ring روی IMP-073 TourSpotlight | 1 موازی، 1 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | LOW |
| BL-025 | P1 | Base (L1) | Steps, Tour and Pager | یکسان‌سازی Tour Step Dot روی IMP-077 _Progress | 1 موازی، 1 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | LOW |
| BL-026 | P1 | Base (L1) | App Bar | یکسان‌سازی App Bar Container روی IMP-079 AppBarContent | 8 موازی، 22 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-027 | P1 | Base (L1) | Page and Section Headers | یکسان‌سازی Page Header روی IMP-092 ProfilePageHeading | 5 موازی، 21 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-028 | P1 | Base (L1) | Page and Section Headers | یکسان‌سازی Section Header روی IMP-098 AppSectionHeader | 1 موازی، 10 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-029 | P1 | Base (L1) | List, Settings and Menu rows | یکسان‌سازی Divider روی IMP-113 LabeledDivider | 8 موازی، 10 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-030 | P1 | Base (L1) | Steps, Tour and Pager | یکسان‌سازی Pager Dots روی IMP-246 AppPageIndicator | 3 موازی، 3 call site | همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده | HIGH |
| BL-031 | P1 | Base (L1) | Media Thumbnail | ارتقا/ساخت Media Thumbnail در L1 از IMP-025 GameMediaTile | Canonical فعلی محلی است | کامپوننت L1 با Enum محورهای Figma | MEDIUM |
| BL-032 | P1 | Base (L1) | Icon Buttons | ارتقا/ساخت Icon Button در L1 از IMP-067 AddressMapIconAction | Canonical فعلی محلی است | کامپوننت L1 با Enum محورهای Figma | HIGH |
| BL-033 | P1 | Base (L1) | Steps, Tour and Pager | ارتقا/ساخت Tour Focus Ring در L1 از IMP-073 TourSpotlight | Canonical فعلی محلی است | کامپوننت L1 با Enum محورهای Figma | LOW |
| BL-034 | P1 | Base (L1) | Steps, Tour and Pager | ارتقا/ساخت Tour Step Dot در L1 از IMP-077 _Progress | Canonical فعلی محلی است | کامپوننت L1 با Enum محورهای Figma | LOW |
| BL-035 | P1 | Base (L1) | List, Settings and Menu rows | ارتقا/ساخت Divider در L1 از IMP-113 LabeledDivider | Canonical فعلی محلی است | کامپوننت L1 با Enum محورهای Figma | HIGH |
| BL-036 | P2 | Composite (L2) | Radio, Choice and Theme selection | انتقال به L2 و یکسان‌سازی Radio Box | 2 موازی، 3 call site، بخش‌های Figma: Settings Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | LOW |
| BL-037 | P2 | Composite (L2) | Price Tag (Points / Icon) | یکسان‌سازی Price Tag / Points | 7 موازی، 20 call site، بخش‌های Figma: Onboarding Authentication Home Mission Games Social Shop Settings Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | HIGH |
| BL-038 | P2 | Composite (L2) | Price Tag (Points / Icon) | یکسان‌سازی Price Tag / Icon | 1 موازی، 17 call site، بخش‌های Figma: Onboarding Authentication Home First Mission Games Social Shop Settings Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-039 | P2 | Composite (L2) | Steps, Tour and Pager | انتقال به L2 و یکسان‌سازی Step Wizard | 0 موازی، 0 call site، بخش‌های Figma: Shop Settings Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | LOW |
| BL-040 | P2 | Composite (L2) | List, Settings and Menu rows | انتقال به L2 و یکسان‌سازی Settings Row | 3 موازی، 13 call site، بخش‌های Figma: Settings Notifications | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-041 | P2 | Composite (L2) | Details, Receipt and Bottom CTA | انتقال به L2 و یکسان‌سازی Details Card | 2 موازی، 8 call site، بخش‌های Figma: Mission Games Shop | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | HIGH |
| BL-042 | P2 | Composite (L2) | Details, Receipt and Bottom CTA | انتقال به L2 و یکسان‌سازی Bottom CTA | 2 موازی، 5 call site، بخش‌های Figma: Mission Games Social Shop Settings Help Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | LOW |
| BL-043 | P2 | Composite (L2) | Home modules | انتقال به L2 و یکسان‌سازی Reel Card | 1 موازی، 1 call site، بخش‌های Figma: Home Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-044 | P2 | Composite (L2) | Mission Card and Quest | انتقال به L2 و یکسان‌سازی Quest Node | 2 موازی، 3 call site، بخش‌های Figma: Home | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-045 | P2 | Composite (L2) | Mission Card and Quest | انتقال به L2 و یکسان‌سازی Quest Segment | 1 موازی، 2 call site، بخش‌های Figma: Home | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-046 | P2 | Composite (L2) | Mission Card and Quest | انتقال به L2 و یکسان‌سازی Mission Card | 4 موازی، 7 call site، بخش‌های Figma: Home Mission Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-047 | P2 | Composite (L2) | Mission Card and Quest | انتقال به L2 و یکسان‌سازی Timer | 1 موازی، 1 call site، بخش‌های Figma: Home Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | LOW |
| BL-048 | P2 | Composite (L2) | Game cards | انتقال به L2 و یکسان‌سازی Game Compact Card | 1 موازی، 1 call site، بخش‌های Figma: Onboarding Home Games Settings | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | HIGH |
| BL-049 | P2 | Composite (L2) | Game cards | انتقال به L2 و یکسان‌سازی Games Expand Card | 0 موازی، 0 call site، بخش‌های Figma: Home Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | LOW |
| BL-050 | P2 | Composite (L2) | Game rows | یکسان‌سازی Game Row | 1 موازی، 1 call site، بخش‌های Figma: Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | HIGH |
| BL-051 | P2 | Composite (L2) | Game rows | انتقال به L2 و یکسان‌سازی Game List Row | 3 موازی، 4 call site، بخش‌های Figma: Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | HIGH |
| BL-052 | P2 | Composite (L2) | Game cards | انتقال به L2 و یکسان‌سازی Sponsored Game Card | 1 موازی، 1 call site، بخش‌های Figma: Home Games | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-053 | P2 | Composite (L2) | Leaderboard | یکسان‌سازی Leaderboard Row | 2 موازی، 4 call site، بخش‌های Figma: Onboarding Games Social | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | HIGH |
| BL-054 | P2 | Composite (L2) | Details, Receipt and Bottom CTA | انتقال به L2 و یکسان‌سازی Receipt Card | 3 موازی، 7 call site، بخش‌های Figma: Shop Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-055 | P2 | Composite (L2) | Support and Chat | انتقال به L2 و یکسان‌سازی Chat Message / Long | 0 موازی، 0 call site، بخش‌های Figma: Mission Social | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | LOW |
| BL-056 | P2 | Composite (L2) | List, Settings and Menu rows | انتقال به L2 و یکسان‌سازی Menu Item | 1 موازی، 11 call site، بخش‌های Figma: Settings Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-057 | P2 | Composite (L2) | Profile, Stats and Identity verification | انتقال به L2 و یکسان‌سازی Stat Tile | 4 موازی، 7 call site، بخش‌های Figma: Settings | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-058 | P2 | Composite (L2) | Radio, Choice and Theme selection | انتقال به L2 و یکسان‌سازی Choice Row | 1 موازی، 2 call site، بخش‌های Figma: Shop Settings Wallet | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-059 | P2 | Composite (L2) | Signed-in Account | انتقال به L2 و یکسان‌سازی Signed-in Account | 2 موازی، 2 call site، بخش‌های Figma: Authentication First | یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1 | MEDIUM |
| BL-060 | P2 | Composite (L2) | Inner parts | استفاده از Price Tag / Points استاندارد در Composite ها | 11 والد، 6 بازسازی، 9 غیر Canonical | جزء داخلی از Canonical | MEDIUM |
| BL-061 | P2 | Composite (L2) | Inner parts | استفاده از Large Badge Base استاندارد در Composite ها | 11 والد، 18 بازسازی، 0 غیر Canonical | جزء داخلی از Canonical | MEDIUM |
| BL-062 | P2 | Composite (L2) | Inner parts | استفاده از Small Button استاندارد در Composite ها | 11 والد، 14 بازسازی، 0 غیر Canonical | جزء داخلی از Canonical | MEDIUM |
| BL-063 | P2 | Composite (L2) | Inner parts | استفاده از Radio استاندارد در Composite ها | 7 والد، 1 بازسازی، 7 غیر Canonical | جزء داخلی از Canonical | MEDIUM |
| BL-064 | P2 | Composite (L2) | Inner parts | استفاده از Price Tag / Icon استاندارد در Composite ها | 6 والد، 15 بازسازی، 0 غیر Canonical | جزء داخلی از Canonical | MEDIUM |
| BL-065 | P2 | Composite (L2) | Inner parts | استفاده از Small Fill Button استاندارد در Composite ها | 3 والد، 2 بازسازی، 2 غیر Canonical | جزء داخلی از Canonical | MEDIUM |
| BL-066 | P2 | Composite (L2) | Hidden | Canonical برای Sheet، Avatar، Reward/Coin | 140 کلاس پنهان (04) | تصمیم Canonical برای هر الگو | MEDIUM |
| BL-067 | P3 | Screens / Local | Switch and Toggle rows | ادغام List Item / Toggle | 2 موازی | یک پیاده‌سازی محلی | HIGH |
| BL-068 | P3 | Screens / Local | Map and Address | ادغام Map | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-069 | P3 | Screens / Local | Game cards | ادغام Game Hero Card | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-070 | P3 | Screens / Local | Game rows | ادغام Studio Game Row | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-071 | P3 | Screens / Local | Shop cards and transactions | ادغام Shop Card | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-072 | P3 | Screens / Local | Shop cards and transactions | ادغام Inventory Item | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-073 | P3 | Screens / Local | Profile, Stats and Identity verification | ادغام Achievement Row | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-074 | P3 | Screens / Local | Game rows | ادغام My Game Row | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-075 | P3 | Screens / Local | List, Settings and Menu rows | ادغام Linked Account Row | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-076 | P3 | Screens / Local | Profile, Stats and Identity verification | ادغام Camera View | 1 موازی | یک پیاده‌سازی محلی | LOW |
| BL-077 | P3 | Screens / Local | Architecture | حذف import بین فیچری (home→games/missions، games→missions) | 3 import | از طریق L2 | MEDIUM |
| BL-078 | P3 | Scope | Wallet | تصمیم محدوده Wallet (۱۷ کامپوننت NF) | فیچر وجود ندارد | تصمیم ثبت‌شده | N/A |
| BL-079 | P3 | Scope | NF | تصمیم برای NF واقعی: Chat Composer، Map Callout، Requirements Card/Row، Report Row، Campaign List Card | 01 | ساخت یا OOS | N/A |
