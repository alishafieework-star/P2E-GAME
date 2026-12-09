<div dir="rtl">

# 02 — فهرست کامپوننت‌های Figma

فایل Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط‌خواندنی) · تاریخ ممیزی: 2026-12-06 · تولیدشده با `evidence/scripts/reports.js` از `data/`.

## خلاصه

- صفحات در محدوده: **25** صفحه (25 لینک یکتا از 26 لینک ارسالی؛ 16432-8907 دو بار آمده بود).
- Main Component: **157** = 148 Component Set + 9 Component مستقل.
- مجموع Variant: **1023**.
- روش: اسکریپت فقط‌خواندنی `use_figma` روی هر صفحه (findAllWithCriteria COMPONENT_SET/COMPONENT، variantGroupProperties، componentPropertyDefinitions روی Set، اندازه اولین Variant). صفحه‌های `EN - Dark Version` و `Icons` فقط برای بررسی Node IDها خوانده شدند و در این فهرست نیستند.
- الگوهای تکراری که Component نیستند (Frame تکراری در صفحات) در این مرحله شمارش کامل نشدند؛ نمونه‌های شناخته‌شده در گزارش 12 آمده است.

| صفحه | تعداد Set | Variant |
|---|---|---|
| - Button System | 9 | 85 |
| - Badge System | 3 | 30 |
| - Text Field System | 6 | 62 |
| - Media System | 1 | 4 |
| - Toast & Notification System | 2 | 27 |
| - Tab System | 3 | 13 |
| - Selection Control System | 4 | 27 |
| - Price Tag System | 2 | 92 |
| - Progress Bar System | 1 | 42 |
| - Icon Button System | 1 | 4 |
| - Tour Guide System | 2 | 7 |
| - App Bar | 1 | 14 |
| - Navigator Bar | 2 | 16 |
| - Common | 16 | 104 |
| - Home | 4 | 12 |
| - Mission | 10 | 42 |
| - Games | 19 | 54 |
| - Ads | 4 | 8 |
| - Campaign | 3 | 8 |
| - Social | 8 | 20 |
| - Store | 5 | 70 |
| - Support | 15 | 114 |
| - Profile | 13 | 45 |
| - Wallet | 22 | 121 |
| - Auth | 1 | 2 |

## - Button System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-001 | Small Fill Button | [18436:1611](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) | 12 | Button=Filled\|Tonal\|Outlined\|Text\|Disable\|Gradient; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 330x36 |
| FIG-002 | Medium Fill Button | [18437:1809](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1809) | 12 | Button=Filled\|Tonal\|Outlined\|Text\|Disable\|Gradient; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 330x46 |
| FIG-003 | Large Fill Button | [18437:2005](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) | 5 | Button=Filled\|Tonal\|Outlined\|Text\|Disable | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 330x56 |
| FIG-004 | Small Button | [18436:1673](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1673) | 12 | Button=Filled\|Tonal\|Outlined\|Text\|Disable\|Gradient; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 112x36 |
| FIG-005 | Medium Button | [18437:1871](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1871) | 12 | Button=Filled\|Tonal\|Outlined\|Text\|Disable\|Gradient; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 129x46 |
| FIG-006 | Large Button | [18437:2067](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2067) | 5 | Button=Filled\|Tonal\|Outlined\|Text\|Disable | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 150x56 |
| FIG-007 | Small Icon Button | [18436:1735](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1735) | 5 | Button=Filled\|Tonal\|Outlined\|Text\|Disable | Fill Icon:B,Outline Icon:B | 36x36 |
| FIG-008 | Medium Icon Button | [18437:1933](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1933) | 12 | Button=Filled\|Tonal\|Outlined\|Text\|Disable\|Gradient; Language=EN\|FA | Fill Icon:B,Outline Icon:B | 46x46 |
| FIG-009 | Large Icon Button | [18437:2129](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2129) | 10 | Button=Filled\|Tonal\|Outlined\|Text\|Disable; Language=EN\|FA | Fill Icon:B,Outline Icon:B | 56x56 |

## - Badge System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-010 | Small Badge Base | [16448:1663](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16448-1663) | 10 | Button=Filled\|Tonal\|Outlined\|Text\|Disable; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 65x18 |
| FIG-011 | Medium Badge Base | [18437:2201](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2201) | 10 | Button=Filled\|Tonal\|Outlined\|Text\|Disable; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 75x20 |
| FIG-012 | Large Badge Base | [18437:2275](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2275) | 10 | Button=Filled\|Tonal\|Outlined\|Text\|Disable; Language=EN\|FA | Label:T,Fill Icon:B,Outline Icon:B,Icon:B | 86x22 |

## - Text Field System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-013 | Base Text Field | [18562:5887](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18562-5887) | 10 | State=Default\|Focused\|Written\|Success\|Error; Language=EN\|FA | Label Text:T,Required:B,Optional:B,Text Field Place Holder:T,Supporting Text:T,Supporting Text Icon:B,Supporting Field:B,Written Text:T,Status Badge:B,Status Text Label:T | 370x102 |
| FIG-014 | Base Label Text Field | [18994:23694](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23694) | 12 | State=Default\|Focused\|Written\|Success\|Warning\|Error; Language=EN\|FA | Label Text:T,Required:B,Optional:B,Text Field Place Holder:T,Supporting Text:T,Supporting Text Icon:B,Supporting Field:B,Validation Indicator Label:B,Written Text:T,Leading Icon:B,Icon Swap:I,Label:B,Multiline:B | 370x164 |
| FIG-015 | Base Password Field | [18675:14621](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18675-14621) | 20 | State=Default\|Focused\|Written\|Success\|Error x Visibility On\|Off; Language=EN\|FA | Label Text:T,Required:B,Optional:B,Text Field Place Holder:T,Supporting Text:T,Supporting Text Icon:B,Supporting Field:B,Written Text:T,Icon:B | 370x102 |
| FIG-016 | OTP Field | [18832:8031](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18832-8031) | 10 | State=Default\|Focused\|Written\|Success\|Error; Language=EN\|FA | Supporting Text:T,Supporting Text Icon:B,Supporting Field:B | 370x104 |
| FIG-017 | Radio Button | [16481:4815](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16481-4815) | 8 | State=Not Selected\|Selected\|Selected Hover\|Not Selected Hover; Language=EN\|FA | Label Text:T,Required:B,Optional:B | 370x40 |
| FIG-018 | Chat Composer | [21059:4014](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-4014) | 2 | Language=EN\|FA |  | 402x64 |

## - Media System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-019 | Media Thumbnail | [16432:9017](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16432-9017) | 4 | Media=Image\|Video; Language=EN\|FA | Label Title:T,Label:B | 370x200 |

## - Toast & Notification System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-020 | Toast | [19845:288](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) | 16 | Status=Success\|Info\|Warning\|Error; Action=Off\|On; Language=EN\|FA |  | 370x44 |
| FIG-021 | Notification | [19845:289](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-289) | 11 | Type=Simple\|Actions Below\|Avatar\|Split Buttons\|Buttons Below; Status=Success\|Info\|Warning\|Error\|Message (no Language axis) |  | 370x66 |

## - Tab System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-022 | Tabs | [19875:200](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) | 8 | Items=2\|3\|4\|5; Language=EN\|FA |  | 370x44 |
| FIG-023 | Tab Item | [19875:44](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-44) | 4 | State=Selected\|Default; Language=EN\|FA | Label:T,Show Badge:B | 38x36 |
| FIG-024 | Segmented Control (standalone component) | [19866:51343](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-51343) | 1 | - |  | 400x44 |

## - Selection Control System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-025 | Chip | [19862:42707](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-42707) | 4 | State=Selected\|Default; Language=EN\|FA | Label:T,Show Icon:B,Icon:I,Count:T,Show Count:B | 135x36 |
| FIG-026 | Radio | [19875:20](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-20) | 3 | State=Selected\|Default\|Disabled (no Language axis) |  | 24x24 |
| FIG-027 | Switch | [19875:27](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-27) | 8 | State=On\|Off; Disabled=No\|Yes; Language=EN\|FA |  | 48x28 |
| FIG-028 | Radio Box | [20303:76](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20303-76) | 12 | State=Default\|Selected\|Disabled; Surface=Base\|Bright; Language=EN\|FA | Title:T,Description:T,Show Description:B,Show Icon:B,Icon:I | 370x64 |

## - Price Tag System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-029 | Price Tag / Points | [20078:366](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-366) | 72 | Type=Token\|Points\|Coins\|Rial; Size=Small\|Medium\|Large; Style=Pill\|Plain\|Glass; Language=EN\|FA | Amount:T | 87x24 |
| FIG-030 | Price Tag / Icon | [20078:314](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-314) | 20 | Type=Points\|Token\|Coins\|Level\|Rial; Size=Small\|Medium\|Large\|X-Large |  | 16x16 |

## - Progress Bar System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-031 | Progress Bar | [19882:62](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62) | 42 | Value=0..100 step 5; Language=EN\|FA |  | 306x6 |

## - Icon Button System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-032 | Icon Button | [19914:240](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-240) | 4 | Style=Tonal\|Plain; Language=EN\|FA | Icon:I | 32x32 |

## - Tour Guide System

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-033 | Tour Step Dot | [20027:285](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20027-285) | 6 | State=Active\|Next\|Done; Size=Regular\|Compact |  | 20x0 |
| FIG-034 | Tour Focus Ring (standalone component) | [20047:302](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20047-302) | 1 | - |  | 215x115 |

## - App Bar

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-035 | App Bar Container | [18422:12447](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-12447) | 14 | Page=Home\|Mission\|Game\|Store\|Store Sub Page\|Back\|Games; Language=EN\|FA |  | 402x64 |

## - Navigator Bar

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-036 | Navigator Bar Container | [18422:11475](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11475) | 10 | Theme=Home\|Mission\|Games\|Social\|Store; Language=EN\|FA |  | 402x68 |
| FIG-037 | Vertical Navigation Item | [18422:11155](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11155) | 6 | State=Default\|Hover\|Active; Language=EN\|FA | Label Text:T,Large Badge Label:T,Large Badge:B | 80x68 |

## - Common

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-038 | Page Header | [21056:26](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-26) | 2 | Language=EN\|FA | Title:T,Subtitle:T,Show Subtitle:B,Title Note:T,Show Title Note:B,Subtitle Note:T,Show Subtitle Note:B,Subtitle Status:T,Show Subtitle Status:B | 402x142 |
| FIG-039 | Section Header | [21031:373](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21031-373) | 2 | Language=EN\|FA | Title:T,Action:T,Show Action:B,Context:T,Show Context:B,Title Note:T,Show Title Note:B | 370x34 |
| FIG-040 | Step Wizard | [20632:203392](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20632-203392) | 40 | Steps=2..6; Current=1..6; Language=EN\|FA |  | 354x4 |
| FIG-041 | List Item | [21056:55](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-55) | 2 | Language=EN\|FA | Label:T,Show Leading Icon:B,Show Trailing Icon:B,Leading Icon:I,Trailing Icon:I,Detail:T,Show Detail:B,Detail Note:T,Show Detail Note:B | 370x66 |
| FIG-042 | List Item / Toggle | [19866:26](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-26) | 4 | Toggle=On\|Off; Language=EN\|FA | Label:T,Icon:I,Detail:T,Show Detail:B | 328x66 |
| FIG-043 | List Item / Radio | [19875:449](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-449) | 2 | State=Selected\|Default (no Language axis) | Label:T,Description:T,Code:T,Show Description:B | 370x66 |
| FIG-044 | Settings Row | [20686:198749](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20686-198749) | 14 | Trailing=Chevron\|Value\|Toggle On\|Toggle Off\|Radio On\|Radio Off\|Reward; Language=EN\|FA | Label:T,Detail:T,Show Detail:B,Show Icon:B,Icon:I,Value:T,Show Value:B | 374x69 |
| FIG-045 | Details Card | [20207:2683](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20207-2683) | 4 | Surface=Base\|Bright; Language=EN\|FA | 44 boolean/text props (6 fixed rows) | 370x256 |
| FIG-046 | Bottom CTA | [21056:320](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-320) | 2 | Language=EN\|FA | Show Secondary Button:B,Secondary Button:I,Primary Button:I | 402x78 |
| FIG-047 | Theme Option | [19875:292](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-292) | 12 | Theme=System\|Dark\|Light; State=Selected\|Default; Language=EN\|FA |  | 118x128 |
| FIG-048 | Theme Picker | [19875:431](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-431) | 6 | Selected=System\|Dark\|Light; Language=EN\|FA |  | 370x128 |
| FIG-049 | Map Marker | [20607:279](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-279) | 7 | Type=Pin\|Place\|Place Active\|Progress\|Cluster\|Brand\|Me |  | 40x59 |
| FIG-050 | Map Control | [20607:296](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-296) | 3 | Type=Zoom\|Locate\|Fullscreen |  | 42x83 |
| FIG-051 | Map Callout | [21056:621](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-621) | 2 | Language=EN\|FA | Title:T,Subtitle:T,Icon:I | 280x62 |
| FIG-052 | Divider (standalone component) | [20246:140050](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20246-140050) | 1 | - |  | 370x1 |
| FIG-053 | Map (standalone component) | [20606:271](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20606-271) | 1 | - |  | 402x874 |

## - Home

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-054 | Story | [20247:142744](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-142744) | 6 | Segments=1\|2\|3; Language=EN\|FA | Caption:T,Live:B | 76x92 |
| FIG-055 | Reel Card | [21032:122459](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-122459) | 2 | Language=EN\|FA | Views:T,Caption:T,Game:T | 140x248 |
| FIG-056 | Event Card | [21035:21184](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21184) | 2 | Language=EN\|FA | Ends:T,Title:T,Description:T | 370x248 |
| FIG-057 | Daily Streak | [21035:21310](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21310) | 2 | Language=EN\|FA | Description:T,Icon:I,Button:I | 402x270 |

## - Mission

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-058 | Quest Node | [19882:108](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-108) | 6 | State=Start\|Done\|Upcoming; Language=EN\|FA | Reward:T,Show Reward:B,Icon:I | 28x28 |
| FIG-059 | Quest Segment | [19882:118](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-118) | 4 | State=Done\|Pending; Language=EN\|FA |  | 50x12 |
| FIG-060 | Mission Card | [19893:55162](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19893-55162) | 2 | Style=Default; Language=EN\|FA | Title:T,Subtitle:T,Show Verified:B,Show Badge:B,Show Mission 2..4:B,Show CTA:B,Show Header Button:B,Show Timer:B,Status:T,Show Status:B | 370x784 |
| FIG-061 | Mission Item | [19882:242](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-242) | 4 | Type=Progress\|Quest; Language=EN\|FA | 15 text/boolean props | 338x128 |
| FIG-062 | Thumbnail | [20119:661](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20119-661) | 4 | Type=Image\|Icon; Language=EN\|FA | Icon:I | 46x46 |
| FIG-063 | Timer | [21032:113452](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-113452) | 2 | Language=EN\|FA |  | 338x48 |
| FIG-064 | Requirements Card | [20208:297](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-297) | 4 | Surface=Base\|Bright; Language=EN\|FA | Show Requirement 1..4:B | 370x252 |
| FIG-065 | Requirement Row | [20208:190](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-190) | 8 | Status=Met\|Not Met; Surface=Base\|Bright; Language=EN\|FA | Label:T,Value:T,Show Progress:B,Show Status:B,Show Icon:B,Icon:I | 354x56 |
| FIG-066 | Report Row | [21058:1757](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1757) | 2 | Language=EN\|FA | Title:T,Date:T,Date 2:T,Time:T,Show Date:B,Show Time:B,Show Time 2:B,Icon:I,Detail:T,Show Detail:B | 370x68 |
| FIG-067 | Mission History Row | [20247:140425](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-140425) | 6 | Status=Claimed\|Pending\|Failed; Language=EN\|FA | Title:T,Date:T,Time:T,Icon:I,Show Time:B,Show Points:B | 370x72 |

## - Games

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-068 | Game Compact Card | [18457:14096](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14096) | 4 | Type=Detailed\|Default; Language=EN\|FA | Game Creator:T,® Sign:B,Rate:T,Reward:T,Game Name:T | 120x204 |
| FIG-069 | Games Expand Card | [18457:14486](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14486) | 2 | Theme=Dark (single value); Language=EN\|FA | Game Name:T,Game Creator:T,® Sign:B,Rate:T,Reward:T | 370x226 |
| FIG-070 | Game Studio Block | [21058:44519](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44519) | 2 | Language=EN\|FA | Studio Name:T,Mark:T,Studio Meta:T | 370x352 |
| FIG-071 | Live Event Card | [21058:44609](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44609) | 2 | Language=EN\|FA | 10 text/boolean props | 300x248 |
| FIG-072 | Coming Soon Card | [21058:44708](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44708) | 2 | Language=EN\|FA | Badge:T,Title:T,Date:T,Reward:T,Reward Unit:T,Reward Note:T | 370x316 |
| FIG-073 | Perk Card | [21058:44622](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44622) | 2 | Language=EN\|FA | Title:T,Status:T,Action:T,Show Action:B | 370x70 |
| FIG-074 | Game Hero Card | [21059:333](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-333) | 2 | Language=EN\|FA |  | 402x422 |
| FIG-075 | Game Level Card | [21058:44563](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44563) | 2 | Language=EN\|FA | 12 text/boolean props | 370x188 |
| FIG-076 | Studio Card | [20231:133188](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20231-133188) | 6 | Games=Five\|Three\|Single; Language=EN\|FA | 9 text/boolean props | 300x280 |
| FIG-077 | Game Row | [21058:43878](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43878) | 2 | Language=EN\|FA |  | 370x78 |
| FIG-078 | Game List Row | [19914:397](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-397) | 10 | State=Downloading\|Waiting\|Update\|Installed\|Bookmarked; Language=EN\|FA | 9 text/boolean props | 370x86 |
| FIG-079 | Studio News Row | [21058:44664](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44664) | 2 | Language=EN\|FA | Tag:T,Time:T,Headline:T | 346x88 |
| FIG-080 | Studio Game Row | [21058:44653](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44653) | 2 | Language=EN\|FA | 9 text/boolean props | 370x72 |
| FIG-081 | Top Chart Row | [21058:43911](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43911) | 2 | Language=EN\|FA | 8 text/boolean props | 346x72 |
| FIG-082 | Bookmark Row | [21058:44080](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44080) | 2 | Language=EN\|FA | 8 text/boolean props | 346x80 |
| FIG-083 | Comment | [18526:11914](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11914) | 4 | Theme=Dark\|Light; Language=EN\|FA | Author:T,Avatar Label:T,Date of Create:T,Comment:T | 338x190 |
| FIG-084 | Rating Summary | [21058:44134](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44134) | 2 | Language=EN\|FA | 9 text props | 370x122 |
| FIG-085 | AI Review Summary | [21058:44159](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44159) | 2 | Language=EN\|FA | Title:T,Summary:T | 370x182 |
| FIG-086 | Rate This Game | [21058:44190](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44190) | 2 | Language=EN\|FA | Title:T | 370x74 |

## - Ads

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-087 | Ad Section Header | [21033:135736](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135736) | 2 | Language=EN\|FA | Title:T,Link:T,Show AD Badge:B,Show Link:B | 370x34 |
| FIG-088 | Sponsored Game Card | [21033:135766](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135766) | 2 | Language=EN\|FA | Title:T,Publisher:T,Rating:T,Show Rating:B | 276x104 |
| FIG-089 | Sponsored Studio Card | [21058:1280](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1280) | 2 | Language=EN\|FA | 13 text/boolean props | 300x234 |
| FIG-090 | Sponsored Quest | [21058:1216](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1216) | 2 | Language=EN\|FA |  | 402x352 |

## - Campaign

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-091 | Mission Campaign Card | [21058:288](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-288) | 2 | Language=EN\|FA | Eyebrow:T,Title:T,Description:T,Time Left:T,Show Time Left:B | 370x180 |
| FIG-092 | Campaign List Card | [21058:414](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-414) | 2 | Language=EN\|FA | 10 text/boolean props | 370x298 |
| FIG-093 | Event and Offer Card | [18526:11872](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11872) | 4 | Theme=Default\|Light; Language=EN\|FA | Title:T,Description:T,Reward:T | 370x270 |

## - Social

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-094 | Clan Chat Message | [21058:265](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-265) | 2 | Language=EN\|FA | Avatar:T,Header:T,Badge:T,Time:T,Content:T | 370x40 |
| FIG-095 | Post Card | [21058:171](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-171) | 2 | Language=EN\|FA | 7 text/boolean props | 370x136 |
| FIG-096 | Channel Row | [21058:134](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-134) | 2 | Language=EN\|FA | 6 text/boolean/instance props | 342x68 |
| FIG-097 | Server Item | [20247:141851](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-141851) | 4 | Type=Server\|Add; Language=EN\|FA | Label:T,Badge:T,Selected:B,Official:B,Show Badge:B | 62x72 |
| FIG-098 | Friend Avatar | [21058:274](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-274) | 2 | Language=EN\|FA | Avatar:T,Label:T | 70x90 |
| FIG-099 | Clan Card | [21058:236](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-236) | 2 | Language=EN\|FA | 11 text/boolean/instance props | 370x224 |
| FIG-100 | Member Row | [21058:251](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-251) | 2 | Language=EN\|FA | Label:T,Description:T,Trophies:T,Initial:T,Show Initial:B | 370x66 |
| FIG-101 | Leaderboard Row | [20247:143755](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-143755) | 4 | State=Default\|Skeleton; Language=EN\|FA | Rank:T,Avatar Letter:T,Name:T | 302x64 |

## - Store

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-102 | Shop Card | [20122:322](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20122-322) | 8 | Type=Physical Prize\|Coin Pack\|MCI Pack\|Voucher; Language=EN\|FA | 21 text/boolean props | 180x344 |
| FIG-103 | Inventory Item | [20366:802](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20366-802) | 48 | Item=Prize\|Voucher\|Discount\|Package; Status=On the way\|Active\|Expiring\|Used\|Expired\|Activated; Language=EN\|FA | 9 text/boolean props | 370x104 |
| FIG-104 | Payment Method | [19862:43237](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-43237) | 6 | State=Selected\|Default\|Disabled; Language=EN\|FA | 11 text/boolean/instance props | 370x154 |
| FIG-105 | Transaction Card | [18994:23130](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23130) | 4 | State=Default\|Packages; Language=EN\|FA | 11 text/boolean props | 370x124 |
| FIG-106 | Receipt Card | [20278:86](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20278-86) | 4 | Surface=Base\|Bright; Language=EN\|FA | 45 text/boolean props (6 fixed rows) | 370x278 |

## - Support

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-107 | Help Tab | [20444:31](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-31) | 4 | State=Active\|Default; Language=EN\|FA | Label:T,Show Badge:B,Badge Label:T,Icon:I | 67x56 |
| FIG-108 | Help Island | [20444:138](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-138) | 6 | Page=Home\|FAQ\|Tickets; Language=EN\|FA | Show Search:B | 291x70 |
| FIG-109 | Help Search Bar | [21058:39353](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39353) | 2 | Language=EN\|FA | Placeholder:T,Show Button:B | 370x52 |
| FIG-110 | Help Quick Card | [20444:215](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-215) | 8 | Tone=Cyan\|Purple\|Emerald\|Pink; Language=EN\|FA | Title:T,Meta:T,Show Badge:B,Badge Label:T,Icon:I | 179x172 |
| FIG-111 | Help Message Row | [20446:208](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-208) | 16 | Tone=Cyan\|Emerald\|Purple\|Pink; State=Unread\|Read; Language=EN\|FA | 6 text/boolean/instance props | 370x66 |
| FIG-112 | Help Step | [20446:270](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-270) | 6 | State=Done\|Current\|Upcoming; Language=EN\|FA | 5 text/boolean props | 338x36 |
| FIG-113 | Help Contact Row | [21058:39709](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39709) | 2 | Language=EN\|FA | 6 text/boolean/instance props | 370x70 |
| FIG-114 | FAQ Row | [21058:39590](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39590) | 2 | Language=EN\|FA | 5 text/boolean props | 370x98 |
| FIG-115 | Answer Step | [21058:39600](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39600) | 2 | Language=EN\|FA | 4 text/boolean props | 338x64 |
| FIG-116 | Helpful Prompt | [20446:339](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-339) | 6 | State=Ask\|Yes\|No; Language=EN\|FA | Show Call:B | 370x68 |
| FIG-117 | Ticket Row | [20446:388](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-388) | 6 | State=New Reply\|Waiting\|Solved; Language=EN\|FA | Title:T,Time:T,Message:T,Icon:I | 370x70 |
| FIG-118 | Department Card | [20125:146373](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20125-146373) | 48 | State=Focused\|Default; Surface=Base\|Bright; Tone=Pink\|Purple\|Cyan\|Teal\|Emerald\|Neutral; Language=EN\|FA | Label:T,Description:T,Icon:I | 180x130 |
| FIG-119 | Topic Row | [21058:40135](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-40135) | 2 | Language=EN\|FA | Label:T,Description:T,Icon:I | 370x62 |
| FIG-120 | Chat Message / Short | [21058:39267](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39267) | 2 | Language=EN\|FA | Avatar:T,Header:T,Time:T,Content:T | 370x40 |
| FIG-121 | Chat Message / Long | [21058:39257](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39257) | 2 | Language=EN\|FA | Header:T,Badge:T,Time:T,Content:T,Support Agent Icon:I | 370x100 |

## - Profile

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-122 | Menu Item | [21058:74580](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74580) | 2 | Language=EN\|FA | Label:T,Icon:I,Show Badge:B | 374x56 |
| FIG-123 | Stat Tile | [21058:74563](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74563) | 2 | Language=EN\|FA | Value:T,Label:T,Icon:I | 118x90 |
| FIG-124 | Achievement Row | [20213:90](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-90) | 4 | State=Unlocked\|Locked; Language=EN\|FA | 6 text/boolean props | 370x72 |
| FIG-125 | My Game Row | [20213:180](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-180) | 4 | Status=Installed\|Failed; Language=EN\|FA | 6 text/boolean props | 370x88 |
| FIG-126 | Linked Account Row | [20213:135](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-135) | 4 | State=Connected\|Not Connected; Language=EN\|FA | Title:T,Subtitle:T,Icon:I | 370x68 |
| FIG-127 | Choice Row | [20604:175](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-175) | 4 | State=Default\|Selected; Language=EN\|FA | Title:T,Subtitle:T,Show Badge:B,Icon:I | 370x72 |
| FIG-128 | Verify Status | [20604:196](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-196) | 8 | Status=Not verified\|In review\|Verified\|Rejected; Language=EN\|FA |  | 94x22 |
| FIG-129 | Address Card | [20604:268](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-268) | 6 | Type=Saved\|Default\|Selected; Language=EN\|FA | 7 text/boolean/instance props | 370x128 |
| FIG-130 | Camera View | [20605:273](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20605-273) | 6 | Type=Document\|Face\|Document Back; Language=EN\|FA | Title:T,Step:T,Instruction:T,Hint:T | 402x874 |
| FIG-131 | ID Card | [20756:203189](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20756-203189) | 2 | Side=Front\|Back (no Language axis) |  | 318x200 |
| FIG-132 | Device Row (standalone component) | [19864:50301](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19864-50301) | 1 | - |  | 370x68 |
| FIG-133 | Wallet Card (standalone component, Legacy Wallet section) | [19866:54178](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-54178) | 1 | - |  | 370x224 |
| FIG-134 | Wallet Row (standalone component, Legacy Wallet section) | [20133:210](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20133-210) | 1 | - |  | 370x72 |

## - Wallet

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-135 | Wallet Card | [20502:113](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-113) | 6 | State=Front\|Back\|Frozen; Language=EN\|FA | 11 text/boolean/instance props | 212x336 |
| FIG-136 | Bill Card | [20502:335](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-335) | 6 | State=Due\|Paid\|Overdue; Language=EN\|FA | Line:T | 212x336 |
| FIG-137 | Card Option | [20506:778](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-778) | 12 | State=Default\|Selected\|Disabled; Surface=Base\|Bright; Language=EN\|FA | Title:T,Subtitle:T,Balance:T,Design:I | 370x72 |
| FIG-138 | Design Tile | [20506:779](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-779) | 20 | Access=Free\|Rial\|Points & Coins\|Plus\|Owned; State=Default\|Selected; Language=EN\|FA | Name:T | 108x199 |
| FIG-139 | Card Editor | [20506:780](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-780) | 6 | Content=Empty\|Text\|Sticker; Language=EN\|FA | Custom Text:T | 212x336 |
| FIG-140 | Method Option | [20520:1135](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1135) | 8 | State=Default\|Selected; Surface=Base\|Bright; Language=EN\|FA | Title:T,Subtitle:T,Tag:T,Show Tag:B,Logo:I | 370x64 |
| FIG-141 | Chip Swatch | [20573:197734](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20573-197734) | 2 | State=Default\|Selected (no Language axis) | Chip:I | 64x54 |
| FIG-142 | Wallet Action | [20507:849](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-849) | 8 | State=Default\|Active\|Disabled\|Soon; Language=EN\|FA | Icon:I,Label:T | 56x82 |
| FIG-143 | Wallet Transaction | [20552:900](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20552-900) | 6 | State=Default\|Packages\|Logo; Language=EN\|FA | 16 text/boolean/instance props | 370x180 |
| FIG-144 | Feature Row | [20507:851](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-851) | 8 | Trailing=Chevron\|Value\|Switch\|Soon; Language=EN\|FA | Icon:I,Title:T,Subtitle:T,Show Subtitle:B,Value:T | 370x68 |
| FIG-145 | Detail Row | [20507:855](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-855) | 4 | State=Shown\|Hidden; Language=EN\|FA | Label:T,Value:T | 370x64 |
| FIG-146 | Balance Split | [21058:76300](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-76300) | 2 | Language=EN\|FA | Points:T,Coins:T | 370x108 |
| FIG-147 | Wallet Insight | [20558:1013](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20558-1013) | 4 | Direction=In\|Out; Language=EN\|FA | Label:T,Amount:T,Unit:T,Period:T | 179x110 |
| FIG-148 | Wallet Promo | [21058:75900](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-75900) | 2 | Language=EN\|FA | Title:T,Text:T | 370x72 |
| FIG-149 | Card Wordmark | [20495:275](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20495-275) | 2 | Brand=My Game; Style=Color\|Mono |  | 61x40 |
| FIG-150 | Logo Tile | [20502:459](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-459) | 3 | Size=32\|40\|56 |  | 32x32 |
| FIG-151 | Pager Dots | [20490:43](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20490-43) | 6 | Active=1\|2\|3; Language=EN\|FA |  | 44x6 |
| FIG-152 | Tier Badge | [20603:1063](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1063) | 10 | Tier=Free\|Plus\|Metal\|Owned\|In use; Language=EN\|FA |  | 58x22 |
| FIG-153 | Catalog Header | [21059:1766](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-1766) | 2 | Language=EN\|FA | Title:T,Subtitle:T,Show Badge:B,Show Subtitle:B | 370x46 |
| FIG-154 | Colour Swatch | [20603:1082](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1082) | 2 | State=Default\|Selected |  | 44x44 |
| FIG-155 | Platform Mark (standalone component) | [20509:715](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20509-715) | 1 | - |  | 24x24 |
| FIG-156 | Shetab Tile (standalone component) | [20520:1025](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1025) | 1 | - |  | 40x40 |

## - Auth

| شناسه | نام | Node | Variant | محورهای Variant | Propertyهای غیر Variant | اندازه نمونه |
|---|---|---|---|---|---|---|
| FIG-157 | Signed-in Account | [21056:1607](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-1607) | 2 | Language=EN\|FA | Label:T,Phone Number:T | 362x68 |

نسخه ماشینی: `data/figma-component-inventory.json` و `.csv`.

</div>
