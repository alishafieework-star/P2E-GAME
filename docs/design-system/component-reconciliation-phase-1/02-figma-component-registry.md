# 02 — Registry کامپوننت‌های Figma

مأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: `7P9rKyX2Qketzjwwah4peT` (دسترسی فقط خواندنی) · Snapshot کد: 2026-12-06T14:32+01:00 (AST rescan 15:1x)

> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).

منبع: فایل اصلی `7P9rKyX2Qketzjwwah4peT`، ۲۵ صفحه درون محدوده، خوانده‌شده با `use_figma` فقط خواندنی. داده کامل هر Variant (ID، Propertyها) در `data/variant-coverage.csv` و `evidence/figma-detail.js` است.

## خلاصه صفحه‌ها

| صفحه | کامپوننت | Variant |
|---|---|---|
| Button System | 9 | 85 |
| Badge System | 3 | 30 |
| Text Field System | 6 | 62 |
| Media System | 1 | 4 |
| Toast & Notification System | 2 | 27 |
| Tab System | 3 | 13 |
| Selection Control System | 4 | 27 |
| Price Tag System | 2 | 92 |
| Progress Bar System | 1 | 42 |
| Icon Button System | 1 | 4 |
| Tour Guide System | 2 | 7 |
| App Bar | 1 | 14 |
| Navigator Bar | 2 | 16 |
| Common | 16 | 104 |
| Home | 4 | 12 |
| Mission | 10 | 42 |
| Games | 19 | 54 |
| Ads | 4 | 8 |
| Campaign | 3 | 8 |
| Social | 8 | 20 |
| Store | 5 | 70 |
| Support | 15 | 114 |
| Profile | 13 | 45 |
| Wallet | 22 | 121 |
| Auth | 1 | 2 |

## Registry

| FIG | صفحه | نام | Node ID | نوع | Variant | محورها | اندازه | Contract | لینک |
|---|---|---|---|---|---|---|---|---|---|
| FIG-001 | Button System | Small Fill Button | 18436:1611 | Set | 12 | Button\|Language | 330x36 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) |
| FIG-002 | Button System | Medium Fill Button | 18437:1809 | Set | 12 | Button\|Language | 330x46 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1809) |
| FIG-003 | Button System | Large Fill Button | 18437:2005 | Set | 5 | Button | 330x56 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) |
| FIG-004 | Button System | Small Button | 18436:1673 | Set | 12 | Button\|Language | 112x36 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1673) |
| FIG-005 | Button System | Medium Button | 18437:1871 | Set | 12 | Button\|Language | 129x46 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1871) |
| FIG-006 | Button System | Large Button | 18437:2067 | Set | 5 | Button | 150x56 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2067) |
| FIG-007 | Button System | Small Icon Button | 18436:1735 | Set | 5 | Button | 36x36 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1735) |
| FIG-008 | Button System | Medium Icon Button | 18437:1933 | Set | 12 | Button\|Language | 46x46 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1933) |
| FIG-009 | Button System | Large Icon Button | 18437:2129 | Set | 10 | Button\|Language | 56x56 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2129) |
| FIG-010 | Badge System | Small Badge Base | 16448:1663 | Set | 10 | Button\|Language | 65x18 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16448-1663) |
| FIG-011 | Badge System | Medium Badge Base | 18437:2201 | Set | 10 | Button\|Language | 75x20 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2201) |
| FIG-012 | Badge System | Large Badge Base | 18437:2275 | Set | 10 | Button\|Language | 86x22 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2275) |
| FIG-013 | Text Field System | Base Text Field | 18562:5887 | Set | 10 | State\|Language | 370x102 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18562-5887) |
| FIG-014 | Text Field System | Base Label Text Field | 18994:23694 | Set | 12 | State\|Language | 370x164 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23694) |
| FIG-015 | Text Field System | Base Password Field | 18675:14621 | Set | 20 | State\|Language | 370x102 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18675-14621) |
| FIG-016 | Text Field System | OTP Field | 18832:8031 | Set | 10 | State\|Language | 370x104 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18832-8031) |
| FIG-017 | Text Field System | Radio Button | 16481:4815 | Set | 8 | State\|Language | 370x40 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16481-4815) |
| FIG-018 | Text Field System | Chat Composer | 21059:4014 | Set | 2 | Language | 402x64 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-4014) |
| FIG-019 | Media System | Media Thumbnail | 16432:9017 | Set | 4 | Media\|Language | 370x200 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16432-9017) |
| FIG-020 | Toast & Notification System | Toast | 19845:288 | Set | 16 | Status\|Action\|Language | 370x44 | auth_entry_primitives.md settings_linked_instances.md settings_shared_account_patterns.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) |
| FIG-021 | Toast & Notification System | Notification | 19845:289 | Set | 11 | Type\|Status | 370x66 | app_bar.md settings_back_bar_instance.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-289) |
| FIG-022 | Tab System | Tabs | 19875:200 | Set | 8 | Items\|Language | 370x44 | app_segmented_tabs.md settings_legal_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) |
| FIG-023 | Tab System | Tab Item | 19875:44 | Set | 4 | State\|Language | 38x36 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-44) |
| FIG-024 | Tab System | Segmented Control | 19866:51343 | Component | 1 | - | 400x44 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-51343) |
| FIG-025 | Selection Control System | Chip | 19862:42707 | Set | 4 | State\|Language | 135x36 | app_filter_chip.md app_filter_sheet.md app_key_value_row.md app_status_chip.md settings_linked_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-42707) |
| FIG-026 | Selection Control System | Radio | 19875:20 | Set | 3 | State | 24x24 | auth_entry_primitives.md settings_device_inactivity.md settings_linked_instances.md skins.md text_field_system.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-20) |
| FIG-027 | Selection Control System | Switch | 19875:27 | Set | 8 | State\|Disabled\|Language | 48x28 | app_switch.md settings_account_instances.md settings_address_instances.md settings_edit_selection_instances.md settings_identity_verification_flow.md settings_privacy_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-27) |
| FIG-028 | Selection Control System | Radio Box | 20303:76 | Set | 12 | State\|Surface\|Language | 370x64 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20303-76) |
| FIG-029 | Price Tag System | Price Tag / Points | 20078:366 | Set | 72 | Type\|Size\|Style\|Language | 87x24 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-366) |
| FIG-030 | Price Tag System | Price Tag / Icon | 20078:314 | Set | 20 | Type\|Size | 16x16 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-314) |
| FIG-031 | Progress Bar System | Progress Bar | 19882:62 | Set | 42 | Value\|Language | 306x6 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62) |
| FIG-032 | Icon Button System | Icon Button | 19914:240 | Set | 4 | Style\|Language | 32x32 | app_button.spec.json | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-240) |
| FIG-034 | Tour Guide System | Tour Focus Ring | 20047:302 | Component | 1 | - | 215x115 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20047-302) |
| FIG-033 | Tour Guide System | Tour Step Dot | 20027:285 | Set | 6 | State\|Size | 20x0 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20027-285) |
| FIG-035 | App Bar | App Bar Container | 18422:12447 | Set | 14 | Page\|Language | 402x64 | app_bar.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-12447) |
| FIG-036 | Navigator Bar | Navigator Bar Container | 18422:11475 | Set | 10 | Theme\|Language | 402x68 | navigation_bar.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11475) |
| FIG-037 | Navigator Bar | Vertical Navigation Item | 18422:11155 | Set | 6 | State\|Language | 80x68 | navigation_bar.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11155) |
| FIG-038 | Common | Page Header | 21056:26 | Set | 2 | Language | 402x142 | settings_identity_verification_flow.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-26) |
| FIG-039 | Common | Section Header | 21031:373 | Set | 2 | Language | 370x34 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21031-373) |
| FIG-040 | Common | Step Wizard | 20632:203392 | Set | 40 | Steps\|Current\|Language | 354x4 | settings_address_instances.md settings_delivery_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20632-203392) |
| FIG-041 | Common | List Item | 21056:55 | Set | 2 | Language | 370x66 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-55) |
| FIG-042 | Common | List Item / Toggle | 19866:26 | Set | 4 | Toggle\|Language | 328x66 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-26) |
| FIG-043 | Common | List Item / Radio | 19875:449 | Set | 2 | State | 370x66 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-449) |
| FIG-052 | Common | Divider | 20246:140050 | Component | 1 | - | 370x1 | app_key_value_row.md auth_entry_primitives.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20246-140050) |
| FIG-044 | Common | Settings Row | 20686:198749 | Set | 14 | Trailing\|Language | 374x69 | settings_my_games_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20686-198749) |
| FIG-045 | Common | Details Card | 20207:2683 | Set | 4 | Surface\|Language | 370x256 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20207-2683) |
| FIG-046 | Common | Bottom CTA | 21056:320 | Set | 2 | Language | 402x78 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-320) |
| FIG-047 | Common | Theme Option | 19875:292 | Set | 12 | Theme\|State\|Language | 118x128 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-292) |
| FIG-048 | Common | Theme Picker | 19875:431 | Set | 6 | Selected\|Language | 370x128 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-431) |
| FIG-053 | Common | Map | 20606:271 | Component | 1 | - | 402x874 | app_button.md app_progress_bar.md settings_address_backend_raster.md settings_address_instances.md settings_address_map_instances.md settings_address_map_projection.md settings_address_preview_instances.md settings_address_raster_renderer.md settings_delivery_instances.md settings_identity_verification_flow.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20606-271) |
| FIG-049 | Common | Map Marker | 20607:279 | Set | 7 | Type | 40x59 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-279) |
| FIG-050 | Common | Map Control | 20607:296 | Set | 3 | Type | 42x83 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-296) |
| FIG-051 | Common | Map Callout | 21056:621 | Set | 2 | Language | 280x62 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-621) |
| FIG-054 | Home | Story | 20247:142744 | Set | 6 | Segments\|Language | 76x92 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-142744) |
| FIG-055 | Home | Reel Card | 21032:122459 | Set | 2 | Language | 140x248 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-122459) |
| FIG-056 | Home | Event Card | 21035:21184 | Set | 2 | Language | 370x248 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21184) |
| FIG-057 | Home | Daily Streak | 21035:21310 | Set | 2 | Language | 402x270 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21310) |
| FIG-058 | Mission | Quest Node | 19882:108 | Set | 6 | State\|Language | 28x28 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-108) |
| FIG-059 | Mission | Quest Segment | 19882:118 | Set | 4 | State\|Language | 50x12 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-118) |
| FIG-060 | Mission | Mission Card | 19893:55162 | Set | 2 | Style\|Language | 370x784 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19893-55162) |
| FIG-061 | Mission | Mission Item | 19882:242 | Set | 4 | Type\|Language | 338x128 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-242) |
| FIG-062 | Mission | Thumbnail | 20119:661 | Set | 4 | Type\|Language | 46x46 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20119-661) |
| FIG-063 | Mission | Timer | 21032:113452 | Set | 2 | Language | 338x48 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-113452) |
| FIG-064 | Mission | Requirements Card | 20208:297 | Set | 4 | Surface\|Language | 370x252 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-297) |
| FIG-065 | Mission | Requirement Row | 20208:190 | Set | 8 | Status\|Surface\|Language | 354x56 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-190) |
| FIG-066 | Mission | Report Row | 21058:1757 | Set | 2 | Language | 370x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1757) |
| FIG-067 | Mission | Mission History Row | 20247:140425 | Set | 6 | Status\|Language | 370x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-140425) |
| FIG-068 | Games | Game Compact Card | 18457:14096 | Set | 4 | Type\|Language | 120x204 | game_compact_card.md rating_badge.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14096) |
| FIG-069 | Games | Games Expand Card | 18457:14486 | Set | 2 | Theme\|Language | 370x226 | game_expand_card.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14486) |
| FIG-070 | Games | Game Studio Block | 21058:44519 | Set | 2 | Language | 370x352 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44519) |
| FIG-071 | Games | Live Event Card | 21058:44609 | Set | 2 | Language | 300x248 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44609) |
| FIG-072 | Games | Coming Soon Card | 21058:44708 | Set | 2 | Language | 370x316 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44708) |
| FIG-073 | Games | Perk Card | 21058:44622 | Set | 2 | Language | 370x70 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44622) |
| FIG-074 | Games | Game Hero Card | 21059:333 | Set | 2 | Language | 402x422 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-333) |
| FIG-075 | Games | Game Level Card | 21058:44563 | Set | 2 | Language | 370x188 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44563) |
| FIG-076 | Games | Studio Card | 20231:133188 | Set | 6 | Games\|Language | 300x280 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20231-133188) |
| FIG-077 | Games | Game Row | 21058:43878 | Set | 2 | Language | 370x78 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43878) |
| FIG-078 | Games | Game List Row | 19914:397 | Set | 10 | State\|Language | 370x86 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-397) |
| FIG-079 | Games | Studio News Row | 21058:44664 | Set | 2 | Language | 346x88 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44664) |
| FIG-080 | Games | Studio Game Row | 21058:44653 | Set | 2 | Language | 370x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44653) |
| FIG-081 | Games | Top Chart Row | 21058:43911 | Set | 2 | Language | 346x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43911) |
| FIG-082 | Games | Bookmark Row | 21058:44080 | Set | 2 | Language | 346x80 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44080) |
| FIG-083 | Games | Comment | 18526:11914 | Set | 4 | Theme\|Language | 338x190 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11914) |
| FIG-084 | Games | Rating Summary | 21058:44134 | Set | 2 | Language | 370x122 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44134) |
| FIG-085 | Games | AI Review Summary | 21058:44159 | Set | 2 | Language | 370x182 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44159) |
| FIG-086 | Games | Rate This Game | 21058:44190 | Set | 2 | Language | 370x74 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44190) |
| FIG-087 | Ads | Ad Section Header | 21033:135736 | Set | 2 | Language | 370x34 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135736) |
| FIG-088 | Ads | Sponsored Game Card | 21033:135766 | Set | 2 | Language | 276x104 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135766) |
| FIG-089 | Ads | Sponsored Studio Card | 21058:1280 | Set | 2 | Language | 300x234 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1280) |
| FIG-090 | Ads | Sponsored Quest | 21058:1216 | Set | 2 | Language | 402x352 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1216) |
| FIG-091 | Campaign | Mission Campaign Card | 21058:288 | Set | 2 | Language | 370x180 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-288) |
| FIG-092 | Campaign | Campaign List Card | 21058:414 | Set | 2 | Language | 370x298 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-414) |
| FIG-093 | Campaign | Event and Offer Card | 18526:11872 | Set | 4 | Theme\|Language | 370x270 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11872) |
| FIG-094 | Social | Clan Chat Message | 21058:265 | Set | 2 | Language | 370x40 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-265) |
| FIG-095 | Social | Post Card | 21058:171 | Set | 2 | Language | 370x136 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-171) |
| FIG-096 | Social | Channel Row | 21058:134 | Set | 2 | Language | 342x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-134) |
| FIG-097 | Social | Server Item | 20247:141851 | Set | 4 | Type\|Language | 62x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-141851) |
| FIG-098 | Social | Friend Avatar | 21058:274 | Set | 2 | Language | 70x90 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-274) |
| FIG-099 | Social | Clan Card | 21058:236 | Set | 2 | Language | 370x224 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-236) |
| FIG-100 | Social | Member Row | 21058:251 | Set | 2 | Language | 370x66 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-251) |
| FIG-101 | Social | Leaderboard Row | 20247:143755 | Set | 4 | State\|Language | 302x64 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-143755) |
| FIG-102 | Store | Shop Card | 20122:322 | Set | 8 | Type\|Language | 180x344 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20122-322) |
| FIG-103 | Store | Inventory Item | 20366:802 | Set | 48 | Item\|Status\|Language | 370x104 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20366-802) |
| FIG-104 | Store | Payment Method | 19862:43237 | Set | 6 | State\|Language | 370x154 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-43237) |
| FIG-105 | Store | Transaction Card | 18994:23130 | Set | 4 | State\|Language | 370x124 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23130) |
| FIG-106 | Store | Receipt Card | 20278:86 | Set | 4 | Surface\|Language | 370x278 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20278-86) |
| FIG-107 | Support | Help Tab | 20444:31 | Set | 4 | State\|Language | 67x56 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-31) |
| FIG-108 | Support | Help Island | 20444:138 | Set | 6 | Page\|Language | 291x70 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-138) |
| FIG-109 | Support | Help Search Bar | 21058:39353 | Set | 2 | Language | 370x52 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39353) |
| FIG-110 | Support | Help Quick Card | 20444:215 | Set | 8 | Tone\|Language | 179x172 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-215) |
| FIG-111 | Support | Help Message Row | 20446:208 | Set | 16 | Tone\|State\|Language | 370x66 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-208) |
| FIG-112 | Support | Help Step | 20446:270 | Set | 6 | State\|Language | 338x36 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-270) |
| FIG-113 | Support | Help Contact Row | 21058:39709 | Set | 2 | Language | 370x70 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39709) |
| FIG-114 | Support | FAQ Row | 21058:39590 | Set | 2 | Language | 370x98 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39590) |
| FIG-115 | Support | Answer Step | 21058:39600 | Set | 2 | Language | 338x64 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39600) |
| FIG-116 | Support | Helpful Prompt | 20446:339 | Set | 6 | State\|Language | 370x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-339) |
| FIG-117 | Support | Ticket Row | 20446:388 | Set | 6 | State\|Language | 370x70 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-388) |
| FIG-118 | Support | Department Card | 20125:146373 | Set | 48 | State\|Surface\|Tone\|Language | 180x130 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20125-146373) |
| FIG-119 | Support | Topic Row | 21058:40135 | Set | 2 | Language | 370x62 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-40135) |
| FIG-120 | Support | Chat Message / Short | 21058:39267 | Set | 2 | Language | 370x40 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39267) |
| FIG-121 | Support | Chat Message / Long | 21058:39257 | Set | 2 | Language | 370x100 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39257) |
| FIG-122 | Profile | Menu Item | 21058:74580 | Set | 2 | Language | 374x56 | settings_menu_item_instance.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74580) |
| FIG-123 | Profile | Stat Tile | 21058:74563 | Set | 2 | Language | 118x90 | settings_account_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74563) |
| FIG-124 | Profile | Achievement Row | 20213:90 | Set | 4 | State\|Language | 370x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-90) |
| FIG-125 | Profile | My Game Row | 20213:180 | Set | 4 | Status\|Language | 370x88 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-180) |
| FIG-132 | Profile | Device Row | 19864:50301 | Component | 1 | - | 370x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19864-50301) |
| FIG-126 | Profile | Linked Account Row | 20213:135 | Set | 4 | State\|Language | 370x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-135) |
| FIG-133 | Profile | Wallet Card (Legacy) | 19866:54178 | Component | 1 | - | 370x224 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-54178) |
| FIG-134 | Profile | Wallet Row (Legacy) | 20133:210 | Component | 1 | - | 370x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20133-210) |
| FIG-127 | Profile | Choice Row | 20604:175 | Set | 4 | State\|Language | 370x72 | settings_delivery_instances.md | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-175) |
| FIG-128 | Profile | Verify Status | 20604:196 | Set | 8 | Status\|Language | 94x22 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-196) |
| FIG-129 | Profile | Address Card | 20604:268 | Set | 6 | Type\|Language | 370x128 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-268) |
| FIG-130 | Profile | Camera View | 20605:273 | Set | 6 | Type\|Language | 402x874 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20605-273) |
| FIG-131 | Profile | ID Card | 20756:203189 | Set | 2 | Side | 318x200 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20756-203189) |
| FIG-135 | Wallet | Wallet Card | 20502:113 | Set | 6 | State\|Language | 212x336 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-113) |
| FIG-136 | Wallet | Bill Card | 20502:335 | Set | 6 | State\|Language | 212x336 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-335) |
| FIG-137 | Wallet | Card Option | 20506:778 | Set | 12 | State\|Surface\|Language | 370x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-778) |
| FIG-138 | Wallet | Design Tile | 20506:779 | Set | 20 | Access\|State\|Language | 108x199 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-779) |
| FIG-139 | Wallet | Card Editor | 20506:780 | Set | 6 | Content\|Language | 212x336 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-780) |
| FIG-140 | Wallet | Method Option | 20520:1135 | Set | 8 | State\|Surface\|Language | 370x64 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1135) |
| FIG-141 | Wallet | Chip Swatch | 20573:197734 | Set | 2 | State | 64x54 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20573-197734) |
| FIG-142 | Wallet | Wallet Action | 20507:849 | Set | 8 | State\|Language | 56x82 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-849) |
| FIG-143 | Wallet | Wallet Transaction | 20552:900 | Set | 6 | State\|Language | 370x180 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20552-900) |
| FIG-144 | Wallet | Feature Row | 20507:851 | Set | 8 | Trailing\|Language | 370x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-851) |
| FIG-145 | Wallet | Detail Row | 20507:855 | Set | 4 | State\|Language | 370x64 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-855) |
| FIG-146 | Wallet | Balance Split | 21058:76300 | Set | 2 | Language | 370x108 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-76300) |
| FIG-147 | Wallet | Wallet Insight | 20558:1013 | Set | 4 | Direction\|Language | 179x110 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20558-1013) |
| FIG-148 | Wallet | Wallet Promo | 21058:75900 | Set | 2 | Language | 370x72 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-75900) |
| FIG-149 | Wallet | Card Wordmark | 20495:275 | Set | 2 | Brand\|Style | 61x40 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20495-275) |
| FIG-150 | Wallet | Logo Tile | 20502:459 | Set | 3 | Size | 32x32 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-459) |
| FIG-155 | Wallet | Platform Mark | 20509:715 | Component | 1 | - | 24x24 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20509-715) |
| FIG-151 | Wallet | Pager Dots | 20490:43 | Set | 6 | Active\|Language | 44x6 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20490-43) |
| FIG-156 | Wallet | Shetab Tile | 20520:1025 | Component | 1 | - | 40x40 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1025) |
| FIG-152 | Wallet | Tier Badge | 20603:1063 | Set | 10 | Tier\|Language | 58x22 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1063) |
| FIG-153 | Wallet | Catalog Header | 21059:1766 | Set | 2 | Language | 370x46 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-1766) |
| FIG-154 | Wallet | Colour Swatch | 20603:1082 | Set | 2 | State | 44x44 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1082) |
| FIG-157 | Auth | Signed-in Account | 21056:1607 | Set | 2 | Language | 362x68 |  | [node](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-1607) |

## مسیر C: مراجع تاریخی

فایل Copy (`7PGTHT5CQzbTsWZQnPIQce`) از طریق Figma MCP در دسترس نبود (`use_figma` و `get_metadata`: «no edit access»). به‌جای آن 53 Node ID که در کد هست ولی در فایل اصلی نیست، در Snapshotهای مخزن جست‌وجو شد: **24 حل شد و 29 حل نشد.** جدول کامل در `evidence/path-c-bridge.json`.

| Node ID | حل شد | فایل | نام‌ها | منبع |
|---|---|---|---|---|
| 18422:11645 | بله | 7PGTHT5CQzbTsWZQnPIQce |  | docs/snapshots/2026-10-20_development-app-bars/app_bars.json |
| 18457:13272 | بله | ? | Hokm / Backgammon / Poker / Clash Royal | docs/snapshots/2026-10-24_home/evidence/details.json |
| 18526:12060 | خیر | - | - | - |
| 18533:4252 | بله | 7PGTHT5CQzbTsWZQnPIQce | Multiplayer Games / Competition Games / Mission and Quest / Hero Section Banner | docs/snapshots/2026-10-24_home/frames.json |
| 18613:11489 | بله | ? |  | docs/snapshots/2026-10-23_auth-conformance/figma-rect-evidence.json |
| 18613:11491 | بله | ? |  | docs/snapshots/2026-10-23_auth-conformance/figma-rect-evidence.json |
| 19218:25168 | خیر | - | - | - |
| 23115:58752 | خیر | - | - | - |
| 23115:70291 | خیر | - | - | - |
| 23115:71541 | خیر | - | - | - |
| 23115:71639 | خیر | - | - | - |
| 23115:71640 | خیر | - | - | - |
| 23168:176380 | خیر | - | - | - |
| 23168:218173 | خیر | - | - | - |
| 23168:218196 | خیر | - | - | - |
| 23168:218206 | خیر | - | - | - |
| 23168:218207 | خیر | - | - | - |
| 23168:224760 | خیر | - | - | - |
| 23168:224890 | بله | fIJ70UuEUkL93YMFsNeket |  | design/figma/2026-12-01_settings-profile-instances/appearance.json |
| 23168:224892 | خیر | - | - | - |
| 23168:224962 | خیر | - | - | - |
| 23168:226189 | خیر | - | - | - |
| 23168:227061 | خیر | - | - | - |
| 23168:227250 | خیر | - | - | - |
| 23168:227267 | خیر | - | - | - |
| 23168:227323 | بله | fIJ70UuEUkL93YMFsNeket |  | design/figma/2026-12-02_settings-address-instances/artwork.json |
| 23168:227744 | خیر | - | - | - |
| 23168:228016 | خیر | - | - | - |
| 23168:228265 | خیر | - | - | - |
| 23168:228393 | خیر | - | - | - |
| 23168:229199 | خیر | - | - | - |
| 23168:229231 | بله | fIJ70UuEUkL93YMFsNeket | Body / Header / Groups | design/figma/2026-12-04_settings-deletion-instances/facts.json |
| 23168:229252 | بله | fIJ70UuEUkL93YMFsNeket | Body / Header / Form | design/figma/2026-12-04_settings-deletion-instances/facts.json |
| 23168:229430 | خیر | - | - | - |
| 23168:229458 | خیر | - | - | - |
| 23168:229690 | خیر | - | - | - |
| 23168:229716 | خیر | - | - | - |
| 23168:229742 | خیر | - | - | - |
| 18436:1642 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18422:11443 | بله | 7PGTHT5CQzbTsWZQnPIQce | - Navigator Bar / Vertical Navigation Item - Light | docs/snapshots/2026-10-21_development-navigation/evidence/inventory.json |
| 18436:1704 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18436:1756 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18437:1840 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18437:1902 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18437:1954 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18437:2036 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18437:2098 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 18437:2150 | بله | ? |  | docs/snapshots/2026-10-19_development-buttons/calls.json |
| 16448:1712 | بله | 7PGTHT5CQzbTsWZQnPIQce | Small Badge Base - Light Mode / Button=Filled | docs/snapshots/2026-10-20_development-badges/badges.json |
| 18437:2232 | بله | 7PGTHT5CQzbTsWZQnPIQce | Medium Badge Base - Light Mode / Button=Filled | docs/snapshots/2026-10-20_development-badges/badges.json |
| 18437:2306 | بله | 7PGTHT5CQzbTsWZQnPIQce | Large Badge Base - Light Mode / Button=Filled | docs/snapshots/2026-10-20_development-badges/badges.json |
| 18563:6565 | بله | 7PGTHT5CQzbTsWZQnPIQce | State=Success / State=Error / Base Text Field - Light Mode | docs/snapshots/2026-10-20_development-text-fields/evidence/page-inventory.json |
| 16481:5017 | بله | 7PGTHT5CQzbTsWZQnPIQce | State=Selected Hover / Radio Button - Light Mode | docs/snapshots/2026-10-20_development-text-fields/evidence/page-inventory.json |

یافته‌ها:
- Light twinهای قدیمی (مثل `18436:1642`) در فایل اصلی حذف و با Variable Mode ادغام شده‌اند (RF-030).
- Nodeهای `1:xxxx` که AppKeyValueRow، AppStatusChip و AppStickyActionBar به آن‌ها ارجاع می‌دهند از فایل wireframe دیگری‌اند.
- Contractهای Settings (v2، `fIJ70UuEUkL93YMFsNeket`) Main Componentهای فایل اصلی را به نام ذکر می‌کنند و برای پل استفاده شدند.

