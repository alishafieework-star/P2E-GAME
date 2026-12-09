# 02 — رجیستری اصلی کامپوننت‌ها

منبع واحد: `data/component-master-registry.json` (CSVهای `data/` از آن مشتق شده‌اند). ستون‌ها: وضعیت نهایی، سطح فعلی/هدف، Canonical، موازی‌ها، Call siteهای مهاجرت، ریسک.

## FAM-01 — Buttons

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-001](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1611) | Small Fill Button | 12 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-001 AppButton | 1 | 5 | HIGH | HIGH |
| [FIG-002](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1809) | Medium Fill Button | 12 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-001 AppButton | 1 | 5 | HIGH | HIGH |
| [FIG-003](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2005) | Large Fill Button | 5 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-001 AppButton | 0 | 0 | HIGH | HIGH |
| [FIG-004](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1673) | Small Button | 12 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-001 AppButton | 1 | 5 | HIGH | HIGH |
| [FIG-005](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1871) | Medium Button | 12 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-001 AppButton | 1 | 5 | HIGH | HIGH |
| [FIG-006](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2067) | Large Button | 5 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-001 AppButton | 0 | 0 | HIGH | HIGH |

## FAM-02 — Icon Buttons

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-007](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18436-1735) | Small Icon Button | 5 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-001 AppButton | 0 | 0 | HIGH | HIGH |
| [FIG-008](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-1933) | Medium Icon Button | 12 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-001 AppButton | 0 | 0 | HIGH | HIGH |
| [FIG-009](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2129) | Large Icon Button | 10 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-001 AppButton | 0 | 0 | HIGH | HIGH |
| [FIG-032](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-240) | Icon Button | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → L1 | IMP-067 AddressMapIconAction | 5 | 22 | HIGH | MEDIUM |

## FAM-03 — Badges

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-010](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16448-1663) | Small Badge Base | 10 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-003 AppBadge | 5 | 8 | HIGH | HIGH |
| [FIG-011](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2201) | Medium Badge Base | 10 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-003 AppBadge | 1 | 1 | HIGH | HIGH |
| [FIG-012](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18437-2275) | Large Badge Base | 10 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-003 AppBadge | 1 | 3 | HIGH | HIGH |

## FAM-04 — Text Fields

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-013](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18562-5887) | Base Text Field | 10 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-010 AppTextField | 0 | 0 | HIGH | HIGH |
| [FIG-014](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23694) | Base Label Text Field | 12 | EXISTS_PARTIALLY | L1/Local → L1 | IMP-010 AppTextField | 4 | 7 | HIGH | MEDIUM |
| [FIG-015](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18675-14621) | Base Password Field | 20 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-016 AppPasswordField | 1 | 4 | MEDIUM | HIGH |
| [FIG-016](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18832-8031) | OTP Field | 10 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-018 AppOtpField | 1 | 2 | HIGH | HIGH |
| [FIG-018](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-4014) | Chat Composer | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → L2 | — | 0 | 0 | N/A | MEDIUM |

## FAM-05 — Radio, Choice and Theme selection

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-017](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16481-4815) | Radio Button | 8 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-021 AppRadio | 0 | 0 | HIGH | HIGH |
| [FIG-026](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-20) | Radio | 3 | EXISTS_AS_DS_COMPONENT | L1/L2/Local → L1 | IMP-023 AppRadioPresentation | 2 | 10 | HIGH | HIGH |
| [FIG-028](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20303-76) | Radio Box | 12 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-047 SettingsRecoveryOption | 2 | 3 | LOW | MEDIUM |
| [FIG-043](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-449) | List Item / Radio | 2 | EXISTS_INLINE | L1 → Local | IMP-021 AppRadio | 0 | 0 | LOW | MEDIUM |
| [FIG-047](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-292) | Theme Option | 12 | EXISTS_EMBEDDED | Local → Local | IMP-128 SettingsThemePicker | 0 | 0 | LOW | MEDIUM |
| [FIG-048](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-431) | Theme Picker | 6 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-128 SettingsThemePicker | 0 | 0 | LOW | HIGH |
| [FIG-127](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-175) | Choice Row | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-235 IdentityDocumentChoices | 1 | 2 | MEDIUM | HIGH |

## FAM-06 — Switch and Toggle rows

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-027](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-27) | Switch | 8 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-046 AppSwitch | 0 | 0 | MEDIUM | HIGH |
| [FIG-042](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-26) | List Item / Toggle | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-105 AccountToggleRow | 2 | 40 | HIGH | MEDIUM |

## FAM-07 — Chips

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-025](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-42707) | Chip | 4 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-040 AppFilterChip | 3 | 7 | HIGH | HIGH |

## FAM-08 — Media Thumbnail

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-019](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=16432-9017) | Media Thumbnail | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → L1 | IMP-025 GameMediaTile | 2 | 3 | MEDIUM | MEDIUM |
| [FIG-062](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20119-661) | Thumbnail | 4 | EXISTS_NONSTANDARD | — → L1 | — | 0 | 0 | LOW | MEDIUM |

## FAM-09 — Toast and Notification

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-020](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-288) | Toast | 16 | EXISTS_AS_SHARED_COMPONENT | L2/Local → L1 | IMP-029 ConfirmationToast | 2 | 6 | HIGH | MEDIUM |
| [FIG-021](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19845-289) | Notification | 11 | EXISTS_PARTIALLY | — → L1 | — | 0 | 0 | LOW | MEDIUM |

## FAM-10 — Tabs and Segmented Control

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-022](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-200) | Tabs | 8 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-033 AppSegmentedTabs | 4 | 4 | HIGH | HIGH |
| [FIG-023](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19875-44) | Tab Item | 4 | EXISTS_EMBEDDED | L1/Local → L1 | IMP-033 AppSegmentedTabs | 2 | 2 | MEDIUM | MEDIUM |
| [FIG-024](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-51343) | Segmented Control | 1 | EXISTS_DS_NONSTANDARD_IDENTITY | — → L1 | — | 0 | 0 | LOW | MEDIUM |

## FAM-11 — Price Tag (Points / Icon)

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-029](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-366) | Price Tag / Points | 72 | EXISTS_AS_SHARED_COMPONENT | L2/Local → L2 | IMP-050 RewardPill | 7 | 20 | HIGH | MEDIUM |
| [FIG-030](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20078-314) | Price Tag / Icon | 20 | EXISTS_AS_SHARED_COMPONENT | L2/Local/L1 → L2 | IMP-058 HtmlCoinMark | 1 | 17 | MEDIUM | MEDIUM |

## FAM-12 — Progress Bar

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-031](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-62) | Progress Bar | 42 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-061 AppProgressBar | 5 | 9 | HIGH | HIGH |

## FAM-13 — Steps, Tour and Pager

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-034](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20047-302) | Tour Focus Ring | 1 | EXISTS_AS_LOCAL_COMPONENT | Local → L1 | IMP-073 TourSpotlight | 1 | 1 | LOW | MEDIUM |
| [FIG-033](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20027-285) | Tour Step Dot | 6 | EXISTS_AS_PRIVATE_WIDGET | Local → L1 | IMP-077 _Progress | 1 | 1 | LOW | MEDIUM |
| [FIG-040](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20632-203392) | Step Wizard | 40 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-100 AddressSteps | 0 | 0 | LOW | MEDIUM |
| [FIG-151](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20490-43) | Pager Dots | 6 | EXISTS_AS_DS_COMPONENT | L1/Local → L1 | IMP-246 AppPageIndicator | 3 | 3 | HIGH | HIGH |

## FAM-14 — App Bar

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-035](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-12447) | App Bar Container | 14 | EXISTS_AS_DS_COMPONENT | L1/Local/L2 → L1 | IMP-079 AppBarContent | 8 | 22 | HIGH | HIGH |

## FAM-15 — Navigator Bar

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-036](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11475) | Navigator Bar Container | 10 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-088 AppNavigationBar | 0 | 0 | LOW | HIGH |
| [FIG-037](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18422-11155) | Vertical Navigation Item | 6 | EXISTS_AS_DS_COMPONENT | L1 → L1 | IMP-090 AppNavigationItem | 0 | 0 | LOW | HIGH |

## FAM-16 — Page and Section Headers

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-038](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-26) | Page Header | 2 | EXISTS_AS_SHARED_COMPONENT | L2/Local → L1 | IMP-092 ProfilePageHeading | 5 | 21 | HIGH | MEDIUM |
| [FIG-039](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21031-373) | Section Header | 2 | EXISTS_AS_DS_COMPONENT | Local/L1/L2 → L1 | IMP-098 AppSectionHeader | 1 | 10 | HIGH | HIGH |
| [FIG-087](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135736) | Ad Section Header | 2 | EXISTS_AS_COMPOSITION | L1/Local → L2 | IMP-098 AppSectionHeader | 0 | 0 | HIGH | MEDIUM |

## FAM-17 — List, Settings and Menu rows

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-041](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-55) | List Item | 2 | EXISTS_NONSTANDARD | — → L2 | — | 0 | 0 | LOW | MEDIUM |
| [FIG-052](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20246-140050) | Divider | 1 | EXISTS_AS_LOCAL_COMPONENT | Local → L1 | IMP-113 LabeledDivider | 8 | 10 | HIGH | HIGH |
| [FIG-044](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20686-198749) | Settings Row | 14 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-102 SettingsRow | 3 | 13 | MEDIUM | HIGH |
| [FIG-122](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74580) | Menu Item | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-223 AccountMenuItem | 1 | 11 | MEDIUM | HIGH |
| [FIG-132](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19864-50301) | Device Row | 1 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-232 SettingsDeviceCard | 0 | 0 | LOW | MEDIUM |
| [FIG-126](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-135) | Linked Account Row | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-233 SettingsLinkedCard | 1 | 1 | LOW | HIGH |

## FAM-18 — Details, Receipt and Bottom CTA

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-045](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20207-2683) | Details Card | 4 | EXISTS_AS_DS_COMPONENT | Local → L2 | IMP-121 _SummaryValue | 2 | 8 | HIGH | MEDIUM |
| [FIG-046](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-320) | Bottom CTA | 2 | EXISTS_AS_DS_COMPONENT | Local → L2 | IMP-126 SettingsActions | 2 | 5 | LOW | MEDIUM |
| [FIG-106](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20278-86) | Receipt Card | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-217 ShopReceipt | 3 | 7 | MEDIUM | MEDIUM |

## FAM-19 — Map and Address

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-053](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20606-271) | Map | 1 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-130 AccountAddressMapScreen | 1 | 1 | LOW | MEDIUM |
| [FIG-049](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-279) | Map Marker | 7 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-133 AddressMapPin | 0 | 0 | LOW | MEDIUM |
| [FIG-050](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20607-296) | Map Control | 3 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-134 AddressMapControls | 0 | 0 | LOW | MEDIUM |
| [FIG-051](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-621) | Map Callout | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | MEDIUM |
| [FIG-129](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-268) | Address Card | 6 | EXISTS_AS_SHARED_COMPONENT | L2 → L2 | IMP-241 AddressSavedCard | 0 | 0 | MEDIUM | HIGH |

## FAM-20 — Home modules

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-054](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-142744) | Story | 6 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-136 HomeStoryTile | 0 | 0 | LOW | HIGH |
| [FIG-055](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-122459) | Reel Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-138 HomeReelTile | 1 | 1 | MEDIUM | HIGH |
| [FIG-056](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21184) | Event Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-140 HomeEventBanner | 0 | 0 | LOW | MEDIUM |
| [FIG-057](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21035-21310) | Daily Streak | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-142 HomeStreakCard | 0 | 0 | LOW | HIGH |

## FAM-21 — Mission Card and Quest

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-058](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-108) | Quest Node | 6 | EXISTS_EMBEDDED | Local → L2 | IMP-146 QuestProgress | 2 | 3 | MEDIUM | MEDIUM |
| [FIG-059](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-118) | Quest Segment | 4 | EXISTS_EMBEDDED | Local → L2 | IMP-146 QuestProgress | 1 | 2 | MEDIUM | MEDIUM |
| [FIG-060](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19893-55162) | Mission Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-152 QuestCard | 4 | 7 | MEDIUM | MEDIUM |
| [FIG-061](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19882-242) | Mission Item | 4 | EXISTS_EMBEDDED | — → L2 | — | 0 | 0 | LOW | MEDIUM |
| [FIG-063](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21032-113452) | Timer | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-160 Countdown | 1 | 1 | LOW | HIGH |
| [FIG-064](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-297) | Requirements Card | 4 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | MEDIUM |
| [FIG-065](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20208-190) | Requirement Row | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-066](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1757) | Report Row | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-067](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-140425) | Mission History Row | 6 | OUT_OF_SCOPE_BY_DECISION | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-090](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1216) | Sponsored Quest | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-198 MissionSponsoredQuest | 0 | 0 | LOW | HIGH |

## FAM-22 — Game cards

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-068](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14096) | Game Compact Card | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-164 GameCompactCard | 1 | 1 | HIGH | HIGH |
| [FIG-069](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18457-14486) | Games Expand Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-166 GameExpandCard | 0 | 0 | LOW | HIGH |
| [FIG-070](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44519) | Game Studio Block | 2 | EXISTS_AS_COMPOSITION | — → Local | — | 0 | 0 | LOW | MEDIUM |
| [FIG-071](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44609) | Live Event Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-169 StudioEventCard | 0 | 0 | LOW | MEDIUM |
| [FIG-072](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44708) | Coming Soon Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-170 ComingSoonCard | 0 | 0 | LOW | HIGH |
| [FIG-073](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44622) | Perk Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-171 FollowerPerk | 0 | 0 | LOW | HIGH |
| [FIG-074](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-333) | Game Hero Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-173 HomeHeroBanner | 1 | 0 | LOW | MEDIUM |
| [FIG-075](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44563) | Game Level Card | 2 | EXISTS_AS_PRIVATE_WIDGET | Local → Local | IMP-175 GamePlayProgressSection | 0 | 0 | LOW | MEDIUM |
| [FIG-076](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20231-133188) | Studio Card | 6 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-167 StudioCard | 0 | 0 | LOW | HIGH |
| [FIG-088](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21033-135766) | Sponsored Game Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-196 SponsoredGameCard | 1 | 1 | MEDIUM | HIGH |
| [FIG-089](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-1280) | Sponsored Studio Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-167 StudioCard | 0 | 0 | LOW | MEDIUM |

## FAM-23 — Game rows

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-077](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43878) | Game Row | 2 | EXISTS_AS_LOCAL_COMPONENT | Local/L2 → L2 | IMP-180 GameInfoRow | 1 | 1 | HIGH | MEDIUM |
| [FIG-078](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19914-397) | Game List Row | 10 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-182 DownloadGameRow | 3 | 4 | HIGH | MEDIUM |
| [FIG-079](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44664) | Studio News Row | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-186 StudioNewsRow | 0 | 0 | LOW | HIGH |
| [FIG-080](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44653) | Studio Game Row | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-178 StudioListedGame | 1 | 1 | LOW | MEDIUM |
| [FIG-081](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-43911) | Top Chart Row | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-179 GameActionRow | 0 | 0 | LOW | MEDIUM |
| [FIG-082](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44080) | Bookmark Row | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-179 GameActionRow | 0 | 0 | LOW | MEDIUM |
| [FIG-125](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-180) | My Game Row | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-183 ProfileGameRow | 1 | 1 | LOW | MEDIUM |

## FAM-24 — Ratings and Reviews

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-083](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11914) | Comment | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-189 ReviewTile | 0 | 0 | LOW | HIGH |
| [FIG-084](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44134) | Rating Summary | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-190 RatingSummary | 0 | 0 | LOW | HIGH |
| [FIG-085](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44159) | AI Review Summary | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-192 AiSummaryCard | 0 | 0 | LOW | HIGH |
| [FIG-086](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-44190) | Rate This Game | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-193 GameReviewAction | 0 | 0 | LOW | HIGH |

## FAM-25 — Campaign cards

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-091](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-288) | Mission Campaign Card | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-200 MissionCampaignBanner | 0 | 0 | LOW | HIGH |
| [FIG-092](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-414) | Campaign List Card | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | MEDIUM |
| [FIG-093](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18526-11872) | Event and Offer Card | 4 | EXISTS_AS_SHARED_COMPONENT | L2 → L2 | IMP-202 EventOfferCard | 0 | 0 | MEDIUM | HIGH |

## FAM-26 — Social

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-094](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-265) | Clan Chat Message | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-095](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-171) | Post Card | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-096](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-134) | Channel Row | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-097](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-141851) | Server Item | 4 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-098](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-274) | Friend Avatar | 2 | NOT_IMPLEMENTED_YET | L2 → L2 | — | 0 | 0 | N/A | LOW |
| [FIG-099](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-236) | Clan Card | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-100](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-251) | Member Row | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |

## FAM-27 — Leaderboard

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-101](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20247-143755) | Leaderboard Row | 4 | EXISTS_AS_SHARED_COMPONENT | L2/Local → L2 | IMP-204 LeaderboardRankRow | 2 | 4 | HIGH | HIGH |

## FAM-28 — Shop cards and transactions

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-102](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20122-322) | Shop Card | 8 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-208 ShopPackCard | 1 | 3 | LOW | MEDIUM |
| [FIG-103](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20366-802) | Inventory Item | 48 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-211 ShopOwnedItemCard | 1 | 1 | LOW | MEDIUM |
| [FIG-104](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19862-43237) | Payment Method | 6 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-214 ShopPaymentMethodRow | 0 | 0 | LOW | HIGH |
| [FIG-105](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=18994-23130) | Transaction Card | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-215 ShopTransactionCard | 0 | 0 | LOW | MEDIUM |
| [FIG-143](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20552-900) | Wallet Transaction | 6 | EXISTS_NONSTANDARD | — → Local | — | 0 | 0 | LOW | MEDIUM |

## FAM-29 — Support and Chat

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-107](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-31) | Help Tab | 4 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-108](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-138) | Help Island | 6 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-109](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39353) | Help Search Bar | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | LOW |
| [FIG-110](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20444-215) | Help Quick Card | 8 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-111](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-208) | Help Message Row | 16 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-112](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-270) | Help Step | 6 | NOT_IMPLEMENTED_YET | — → L2 | — | 0 | 0 | N/A | HIGH |
| [FIG-113](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39709) | Help Contact Row | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-114](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39590) | FAQ Row | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-115](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39600) | Answer Step | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-116](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-339) | Helpful Prompt | 6 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-117](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20446-388) | Ticket Row | 6 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-118](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20125-146373) | Department Card | 48 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-119](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-40135) | Topic Row | 2 | NOT_IMPLEMENTED_YET | — → Local | — | 0 | 0 | N/A | HIGH |
| [FIG-120](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39267) | Chat Message / Short | 2 | EXISTS_AS_LOCAL_COMPONENT | — → Local | — | 0 | 0 | LOW | MEDIUM |
| [FIG-121](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-39257) | Chat Message / Long | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-222 ShopPhysicalMessageBubble | 0 | 0 | LOW | MEDIUM |

## FAM-30 — Profile, Stats and Identity verification

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-123](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-74563) | Stat Tile | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-224 AccountMenuStat | 4 | 7 | MEDIUM | HIGH |
| [FIG-124](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20213-90) | Achievement Row | 4 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-230 ProfileAchievementRow | 1 | 1 | LOW | HIGH |
| [FIG-128](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20604-196) | Verify Status | 8 | EXISTS_AS_PRIVATE_WIDGET | — → L2 | — | 0 | 0 | MEDIUM | MEDIUM |
| [FIG-130](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20605-273) | Camera View | 6 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-242 IdentityDocumentCameraSurface | 1 | 1 | LOW | HIGH |
| [FIG-131](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20756-203189) | ID Card | 2 | EXISTS_PARTIALLY | — → Local | — | 0 | 0 | LOW | LOW |

## FAM-31 — Wallet and Payment cards

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-133](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=19866-54178) | Wallet Card (Legacy) | 1 | EXISTS_INLINE | Local → Local | IMP-234 AccountWalletBody | 0 | 0 | LOW | MEDIUM |
| [FIG-134](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20133-210) | Wallet Row (Legacy) | 1 | EXISTS_EMBEDDED | — → Local | — | 0 | 0 | LOW | LOW |
| [FIG-135](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-113) | Wallet Card | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-136](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-335) | Bill Card | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-137](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-778) | Card Option | 12 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-138](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-779) | Design Tile | 20 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-139](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20506-780) | Card Editor | 6 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-140](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1135) | Method Option | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-141](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20573-197734) | Chip Swatch | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-142](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-849) | Wallet Action | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-144](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-851) | Feature Row | 8 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-145](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20507-855) | Detail Row | 4 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-146](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-76300) | Balance Split | 2 | EXISTS_PARTIALLY | — → Local | — | 0 | 0 | LOW | LOW |
| [FIG-147](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20558-1013) | Wallet Insight | 4 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-148](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21058-75900) | Wallet Promo | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-149](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20495-275) | Card Wordmark | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-150](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20502-459) | Logo Tile | 3 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-155](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20509-715) | Platform Mark | 1 | EXISTS_AS_LOCAL_COMPONENT | Local → Local | IMP-245 PlatformGlyph | 0 | 0 | LOW | MEDIUM |
| [FIG-156](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20520-1025) | Shetab Tile | 1 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-152](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1063) | Tier Badge | 10 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |
| [FIG-153](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21059-1766) | Catalog Header | 2 | EXISTS_PARTIALLY | — → Local | — | 0 | 0 | LOW | LOW |
| [FIG-154](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=20603-1082) | Colour Swatch | 2 | NOT_FOUND_AFTER_DEEP_SEARCH | — → Local | — | 0 | 0 | N/A | UNVERIFIED |

## FAM-32 — Signed-in Account

| FIG | کامپوننت | Var | وضعیت | سطح فعلی → هدف | Canonical | موازی | مهاجرت | ریسک | اطمینان |
|---|---|---|---|---|---|---|---|---|---|
| [FIG-157](https://www.figma.com/design/7P9rKyX2Qketzjwwah4peT/?node-id=21056-1607) | Signed-in Account | 2 | EXISTS_AS_LOCAL_COMPONENT | Local → L2 | IMP-251 PasswordAccountCard | 2 | 2 | MEDIUM | HIGH |
