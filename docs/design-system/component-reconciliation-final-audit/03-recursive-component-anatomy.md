# 03 — تجزیه بازگشتی Composite ها

روش: [واقعیت] درخت تودرتوی هر Component Set از Figma (`evidence/figma-anatomy.json`، کدگذاری F/FH/FV=Frame، T=Text، V=Vector، I<Set>=Instance) × گراف کلاس‌های Flutter (State ادغام‌شده با Widget، Private resolve شده در همان فایل، بستار تا عمق ۸) × Heuristic کلیدواژه منبع. وضعیت‌ها:

- **USES_CANONICAL_CHILD**: والد (مستقیم/غیرمستقیم) پیاده‌سازی اصلی فرزند را صدا می‌زند.
- **USES_NON_CANONICAL_CHILD**: یک پیاده‌سازی دیگرِ نگاشت‌شده به همان فرزند.
- **REBUILT_AS_OTHER_CLASS / REBUILT_INLINE**: کلاس دیگر یا Primitive/متن منبع معادل (بازسازی).
- **NOT_FOUND_IN_SUBTREE / NOT_IN_SUBTREE_SLOT_POSSIBLE**: ردی نیست؛ در حالت دوم ممکن است از طریق پارامتر Widget/Slot داده شود.
- **PARENT_NOT_IMPLEMENTED / PARENT_HAS_NO_CLASS_IMPL / LIBRARY_ASSET**.

| وضعیت | تعداد |
|---|---|
| USES_CANONICAL_CHILD | 33 |
| REBUILT_AS_OTHER_CLASS | 28 |
| PARENT_HAS_NO_CLASS_IMPL | 16 |
| USES_NON_CANONICAL_CHILD | 29 |
| REBUILT_INLINE | 47 |
| NOT_FOUND_IN_SUBTREE | 58 |
| NOT_IN_SUBTREE_SLOT_POSSIBLE | 11 |
| PARENT_NOT_IMPLEMENTED | 25 |
| LIBRARY_ASSET | 9 |

## جزء‌های داخلی پرتکرار (در چند Composite)
| جزء | تعداد والد Figma | ردیف‌ها | Canonical | غیر Canonical | بازسازی | بدون رد | نتیجه |
|---|---|---|---|---|---|---|---|
| Price Tag / Points | 11 | 27 | 0 | 9 | 6 | 12 | [پیشنهاد] Extraction/یکسان‌سازی توجیه دارد |
| Large Badge Base | 11 | 27 | 0 | 0 | 18 | 9 | [پیشنهاد] Extraction/یکسان‌سازی توجیه دارد |
| Small Button | 11 | 30 | 10 | 0 | 14 | 6 | [پیشنهاد] Extraction/یکسان‌سازی توجیه دارد |
| Radio | 7 | 17 | 3 | 7 | 1 | 6 | [پیشنهاد] Extraction/یکسان‌سازی توجیه دارد |
| Price Tag / Icon | 6 | 25 | 1 | 0 | 15 | 9 | [پیشنهاد] Extraction/یکسان‌سازی توجیه دارد |
| Small Fill Button | 3 | 12 | 3 | 2 | 2 | 5 | [پیشنهاد] Extraction/یکسان‌سازی توجیه دارد |
| Small Badge Base | 3 | 5 | 4 | 0 | 1 | 0 | عمدتاً استاندارد |
| Switch | 2 | 7 | 3 | 0 | 0 | 4 | ارزیابی موردی |
| Medium Fill Button | 2 | 4 | 3 | 0 | 1 | 0 | عمدتاً استاندارد |
| Progress Bar | 2 | 6 | 2 | 1 | 0 | 3 | ارزیابی موردی |
| Teal Coin | 2 | 4 | 0 | 0 | 0 | 0 | ارزیابی موردی |
| Medium Badge Base | 2 | 4 | 1 | 0 | 2 | 1 | ارزیابی موردی |
| Tab Item | 1 | 5 | 1 | 2 | 2 | 0 | ارزیابی موردی |
| Vertical Navigation Item | 1 | 2 | 0 | 1 | 0 | 1 | ارزیابی موردی |
| Tour Step Dot | 1 | 1 | 0 | 0 | 0 | 1 | ارزیابی موردی |
| Theme Option | 1 | 1 | 1 | 0 | 0 | 0 | عمدتاً استاندارد |
| Logo Tile | 1 | 1 | 0 | 0 | 0 | 1 | ارزیابی موردی |
| Thumbnail | 1 | 6 | 0 | 0 | 6 | 0 | ارزیابی موردی |
| Mission Item | 1 | 6 | 0 | 3 | 1 | 2 | ارزیابی موردی |
| Timer | 1 | 6 | 1 | 0 | 1 | 4 | ارزیابی موردی |
| Game Row | 1 | 2 | 0 | 1 | 0 | 1 | ارزیابی موردی |
| Icon Button | 1 | 4 | 0 | 0 | 4 | 0 | ارزیابی موردی |
| Ad Section Header | 1 | 2 | 0 | 1 | 0 | 1 | ارزیابی موردی |
| Mission Card | 1 | 2 | 0 | 1 | 0 | 1 | ارزیابی موردی |
| Small Fill Button - Dark Mode | 1 | 2 | 0 | 0 | 0 | 0 | ارزیابی موردی |

## نمونه شاخص: Mission Card (FIG-060)
[واقعیت] Figma: `Mission Card` → Thumbnail، Large Badge Base، Small Button، Mission Item ×4 (→ Progress Bar، Price Tag / Points ×2 → Price Tag / Icon)، Timer، Small Fill Button.
| IMP والد | جزء | وضعیت | از طریق |
|---|---|---|---|
| IMP-152 QuestCard | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-153 MissionTaskCard | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-154 MissionReadyQuestCard | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-155 MissionPanel | Thumbnail | REBUILT_INLINE | ClipRRect |
| IMP-156 MissionStoryCard | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-157 MissionSurfaceCard | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-152 QuestCard | Large Badge Base | REBUILT_AS_OTHER_CLASS | RewardBadge@lib/shared/widgets/reward_badge.dart |
| IMP-153 MissionTaskCard | Large Badge Base | REBUILT_AS_OTHER_CLASS | _RewardPill@lib/features/missions/src/presentation/widgets/mission_panel.dart |
| IMP-154 MissionReadyQuestCard | Large Badge Base | REBUILT_AS_OTHER_CLASS | RewardBadge@lib/shared/widgets/reward_badge.dart |
| IMP-155 MissionPanel | Large Badge Base | REBUILT_AS_OTHER_CLASS | _RewardPill@lib/features/missions/src/presentation/widgets/mission_panel.dart |
| IMP-156 MissionStoryCard | Large Badge Base | NOT_FOUND_IN_SUBTREE |  |
| IMP-157 MissionSurfaceCard | Large Badge Base | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| IMP-152 QuestCard | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton |
| IMP-153 MissionTaskCard | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton |
| IMP-154 MissionReadyQuestCard | Small Button | REBUILT_AS_OTHER_CLASS | MissionRewardButton@lib/features/missions/src/presentation/widgets/mission_reward_button.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart MissionInactiveAction@lib/features/missions/src/presentation/widgets/mission_reward_button.dart |
| IMP-155 MissionPanel | Small Button | NOT_FOUND_IN_SUBTREE |  |
| IMP-156 MissionStoryCard | Small Button | NOT_FOUND_IN_SUBTREE |  |
| IMP-157 MissionSurfaceCard | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |
| IMP-152 QuestCard | Mission Item | REBUILT_AS_OTHER_CLASS | QuestEntrance@lib/features/missions/src/presentation/widgets/quest_entrance.dart QuestPanel@lib/features/missions/src/presentation/widgets/quest_card.dart QuestProgress@lib/features/missions/src/presentation/widgets/quest_progress.dart |
| IMP-153 MissionTaskCard | Mission Item | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| IMP-154 MissionReadyQuestCard | Mission Item | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| IMP-155 MissionPanel | Mission Item | NOT_FOUND_IN_SUBTREE |  |
| IMP-156 MissionStoryCard | Mission Item | NOT_FOUND_IN_SUBTREE |  |
| IMP-157 MissionSurfaceCard | Mission Item | USES_NON_CANONICAL_CHILD |  |
| IMP-152 QuestCard | Timer | USES_CANONICAL_CHILD | IMP-160:Countdown IMP-161:_FlipDigit |
| IMP-153 MissionTaskCard | Timer | NOT_FOUND_IN_SUBTREE |  |
| IMP-154 MissionReadyQuestCard | Timer | REBUILT_INLINE | src:MissionReadyQuestCard:countdown |
| IMP-155 MissionPanel | Timer | NOT_FOUND_IN_SUBTREE |  |
| IMP-156 MissionStoryCard | Timer | NOT_FOUND_IN_SUBTREE |  |
| IMP-157 MissionSurfaceCard | Timer | NOT_IN_SUBTREE_SLOT_POSSIBLE |  |
| IMP-152 QuestCard | Small Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton |
| IMP-153 MissionTaskCard | Small Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton |
| IMP-154 MissionReadyQuestCard | Small Fill Button | REBUILT_AS_OTHER_CLASS | MissionRewardButton@lib/features/missions/src/presentation/widgets/mission_reward_button.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart MissionInactiveAction@lib/features/missions/src/presentation/widgets/mission_reward_button.dart |
| IMP-155 MissionPanel | Small Fill Button | NOT_FOUND_IN_SUBTREE |  |
| IMP-156 MissionStoryCard | Small Fill Button | NOT_FOUND_IN_SUBTREE |  |
| IMP-157 MissionSurfaceCard | Small Fill Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart |

[فرضیه] شش پیاده‌سازی Mission Card تصویر را Inline (Image+ClipRRect) بازسازی می‌کنند و فقط QuestCard به Countdown (Timer) می‌رسد. [پیشنهاد] Thumbnail (FIG-062، L1) و Timer (FIG-063، L2) استخراج شوند؛ Mission Item لازم نیست کلاس مستقل شود مگر Mission Card یکپارچه شود.

## همه Compositeها
### FIG-017 Radio Button
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-021 AppRadio (primary) | Radio | USES_CANONICAL_CHILD | IMP-023:AppRadioPresentation · canon: IMP-023:AppRadioPresentation |
| IMP-022 AppRadioGroup (part) | Radio | REBUILT_AS_OTHER_CLASS | _RadioPolicy@packages/design_system/lib/src/components/fields/app_radio.dart · canon: IMP-023:AppRadioPresentation |
| IMP-023 AppRadioPresentation (part) | Radio | USES_CANONICAL_CHILD |  · canon: IMP-023:AppRadioPresentation |

### FIG-018 Chat Composer
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Base Label Text Field | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-021 Notification
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Small Button | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-022 Tabs
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-033 AppSegmentedTabs (primary) | Tab Item | USES_CANONICAL_CHILD |  · canon: IMP-033:AppSegmentedTabs |
| IMP-034 MissionGamesTabs (parallel) | Tab Item | USES_NON_CANONICAL_CHILD |  · canon: IMP-033:AppSegmentedTabs |
| IMP-035 ShopInventoryTabs (parallel) | Tab Item | REBUILT_INLINE | src:ShopInventoryTabs:Tabs · canon: IMP-033:AppSegmentedTabs |
| IMP-036 SourceLegalTabs (parallel) | Tab Item | REBUILT_INLINE | src:SourceLegalTabs:Tabs · canon: IMP-033:AppSegmentedTabs |
| IMP-037 _Tabs (parallel) | Tab Item | USES_NON_CANONICAL_CHILD | IMP-038:_Tab · canon: IMP-033:AppSegmentedTabs |

### FIG-028 Radio Box
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-047 SettingsRecoveryOption (primary) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |
| IMP-048 AccountLimitOption (parallel) | Radio | NOT_FOUND_IN_SUBTREE |  · canon: IMP-023:AppRadioPresentation |
| IMP-049 LinkedServiceChoice (parallel) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |

### FIG-029 Price Tag / Points
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-050 RewardPill (primary) | Price Tag / Icon | REBUILT_INLINE | src:RewardPill:AppIconId.crown · canon: IMP-058:HtmlCoinMark |
| IMP-051 RewardBadge (parallel) | Price Tag / Icon | REBUILT_INLINE | src:_Crown:AppIconId.crown · canon: IMP-058:HtmlCoinMark |
| IMP-052 LeaderboardPointsTag (parallel) | Price Tag / Icon | REBUILT_INLINE | src:LeaderboardPointsTag:AppIconId.crown · canon: IMP-058:HtmlCoinMark |
| IMP-053 MissionRewardRow (parallel) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-054 _RewardPill (parallel) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-055 ShopPriceLine (parallel) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-056 _CoinTag (parallel) | Price Tag / Icon | USES_CANONICAL_CHILD | IMP-058:HtmlCoinMark · canon: IMP-058:HtmlCoinMark |
| IMP-057 _PointsPill (parallel) | Price Tag / Icon | REBUILT_INLINE | src:_PointsPill:AppIconId.crown · canon: IMP-058:HtmlCoinMark |

### FIG-035 App Bar Container
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-079 AppBarContent (primary) | Price Tag / Icon | REBUILT_INLINE | src:_AppBarPresentation:Coins · canon: IMP-058:HtmlCoinMark |
| IMP-080 HomeAppBarContent (parallel) | Price Tag / Icon | REBUILT_INLINE | src:HomeAppBarContent:coins · canon: IMP-058:HtmlCoinMark |
| IMP-081 _ShopAppBar (parallel) | Price Tag / Icon | REBUILT_INLINE | src:_ShopAppBar:coins · canon: IMP-058:HtmlCoinMark |
| IMP-082 ProfileBackBar (parallel) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-083 GamesBackBar (parallel) | Price Tag / Icon | REBUILT_INLINE | src:_AppBarPresentation:Coins · canon: IMP-058:HtmlCoinMark |
| IMP-084 AccountSubpageBar (parallel) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-085 _GameDetailsBar (parallel) | Price Tag / Icon | REBUILT_INLINE | src:_AppBarPresentation:Coins · canon: IMP-058:HtmlCoinMark |
| IMP-086 _GamesBar (parallel) | Price Tag / Icon | REBUILT_INLINE | src:_GamesBar:Coins · canon: IMP-058:HtmlCoinMark |
| IMP-087 _Bar (parallel) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |

### FIG-036 Navigator Bar Container
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-088 AppNavigationBar (primary) | Vertical Navigation Item | USES_NON_CANONICAL_CHILD | IMP-091:NavigationItemPresentation · canon: IMP-090:AppNavigationItem |
| IMP-089 AppNavigationBarHost (part) | Vertical Navigation Item | NOT_FOUND_IN_SUBTREE |  · canon: IMP-090:AppNavigationItem |

### FIG-040 Step Wizard
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-100 AddressSteps (primary) | Tour Step Dot | NOT_FOUND_IN_SUBTREE |  · canon: IMP-077:_Progress |

### FIG-042 List Item / Toggle
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-102 SettingsRow (parallel) | Switch | USES_CANONICAL_CHILD | IMP-046:AppSwitch · canon: IMP-046:AppSwitch |
| IMP-105 AccountToggleRow (primary) | Switch | NOT_FOUND_IN_SUBTREE |  · canon: IMP-046:AppSwitch |
| IMP-106 ProfilePreferenceRow (parallel) | Switch | USES_CANONICAL_CHILD | IMP-046:AppSwitch · canon: IMP-046:AppSwitch |

### FIG-043 List Item / Radio
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-021 AppRadio (part) | Radio | USES_CANONICAL_CHILD | IMP-023:AppRadioPresentation · canon: IMP-023:AppRadioPresentation |

### FIG-044 Settings Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-102 SettingsRow (primary) | Switch | USES_CANONICAL_CHILD | IMP-046:AppSwitch · canon: IMP-046:AppSwitch |
| IMP-117 _DestinationState._settingsRow (parallel) | Switch | NOT_FOUND_IN_SUBTREE |  · canon: IMP-046:AppSwitch |
| IMP-118 SettingsVolumeRow (parallel) | Switch | NOT_FOUND_IN_SUBTREE |  · canon: IMP-046:AppSwitch |
| IMP-119 _MenuRow (parallel) | Switch | NOT_FOUND_IN_SUBTREE |  · canon: IMP-046:AppSwitch |
| IMP-102 SettingsRow (primary) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |
| IMP-117 _DestinationState._settingsRow (parallel) | Radio | NOT_FOUND_IN_SUBTREE |  · canon: IMP-023:AppRadioPresentation |
| IMP-118 SettingsVolumeRow (parallel) | Radio | NOT_FOUND_IN_SUBTREE |  · canon: IMP-023:AppRadioPresentation |
| IMP-119 _MenuRow (parallel) | Radio | NOT_FOUND_IN_SUBTREE |  · canon: IMP-023:AppRadioPresentation |
| IMP-102 SettingsRow (primary) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-117 _DestinationState._settingsRow (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-118 SettingsVolumeRow (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-119 _MenuRow (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |

### FIG-045 Details Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-121 _SummaryValue (parallel) | Price Tag / Points | REBUILT_INLINE | src:_SummaryValue:reward · canon: IMP-050:RewardPill |
| IMP-122 _ReceiptValue (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-123 _AboutFact (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |

### FIG-046 Bottom CTA
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-125 IdentityActionFooter (parallel) | Medium Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-126 SettingsActions (parallel) | Medium Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-127 _DestinationState._sheetActions (parallel) | Medium Fill Button | REBUILT_INLINE | src:_DestinationState:PressAction · canon: IMP-001:AppButton |

### FIG-047 Theme Option
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-128 SettingsThemePicker (primary) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |
| IMP-129 _ThemePreview (part) | Radio | NOT_FOUND_IN_SUBTREE |  · canon: IMP-023:AppRadioPresentation |

### FIG-048 Theme Picker
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-128 SettingsThemePicker (primary) | Theme Option | USES_CANONICAL_CHILD | IMP-129:_ThemePreview · canon: IMP-128:SettingsThemePicker |

### FIG-049 Map Marker
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-133 AddressMapPin (primary) | Logo Tile | NOT_FOUND_IN_SUBTREE |  |

### FIG-056 Event Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-140 HomeEventBanner (primary) | Large Badge Base | NOT_FOUND_IN_SUBTREE |  · canon: IMP-003:AppBadge |
| IMP-140 HomeEventBanner (primary) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

### FIG-057 Daily Streak
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-142 HomeStreakCard (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-056:_CoinTag · canon: IMP-050:RewardPill |
| IMP-143 _Week (part) | Price Tag / Points | REBUILT_INLINE | src:_Day:rewardTotal · canon: IMP-050:RewardPill |
| IMP-144 _Day (part) | Price Tag / Points | REBUILT_INLINE | src:_Day:rewardTotal · canon: IMP-050:RewardPill |
| IMP-145 _ClaimBar (part) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-142 HomeStreakCard (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-143 _Week (part) | Small Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-144 _Day (part) | Small Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-145 _ClaimBar (part) | Small Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-142 HomeStreakCard (primary) | Small Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-143 _Week (part) | Small Fill Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-144 _Day (part) | Small Fill Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-145 _ClaimBar (part) | Small Fill Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |

### FIG-060 Mission Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-152 QuestCard (primary) | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-153 MissionTaskCard (parallel) | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-154 MissionReadyQuestCard (parallel) | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-155 MissionPanel (parallel) | Thumbnail | REBUILT_INLINE | ClipRRect |
| IMP-156 MissionStoryCard (parallel) | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-157 MissionSurfaceCard (part) | Thumbnail | REBUILT_INLINE | Image ClipRRect |
| IMP-152 QuestCard (primary) | Large Badge Base | REBUILT_AS_OTHER_CLASS | RewardBadge@lib/shared/widgets/reward_badge.dart · canon: IMP-003:AppBadge |
| IMP-153 MissionTaskCard (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | _RewardPill@lib/features/missions/src/presentation/widgets/mission_panel.dart · canon: IMP-003:AppBadge |
| IMP-154 MissionReadyQuestCard (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | RewardBadge@lib/shared/widgets/reward_badge.dart · canon: IMP-003:AppBadge |
| IMP-155 MissionPanel (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | _RewardPill@lib/features/missions/src/presentation/widgets/mission_panel.dart · canon: IMP-003:AppBadge |
| IMP-156 MissionStoryCard (parallel) | Large Badge Base | NOT_FOUND_IN_SUBTREE |  · canon: IMP-003:AppBadge |
| IMP-157 MissionSurfaceCard (part) | Large Badge Base | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-003:AppBadge |
| IMP-152 QuestCard (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-153 MissionTaskCard (parallel) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-154 MissionReadyQuestCard (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | MissionRewardButton@lib/features/missions/src/presentation/widgets/mission_reward_button.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart MissionInactiveAction@lib/features/missions/src/presentation/widgets/mission_reward_button.dart · canon: IMP-001:AppButton |
| IMP-155 MissionPanel (parallel) | Small Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-156 MissionStoryCard (parallel) | Small Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-157 MissionSurfaceCard (part) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |
| IMP-152 QuestCard (primary) | Mission Item | REBUILT_AS_OTHER_CLASS | QuestEntrance@lib/features/missions/src/presentation/widgets/quest_entrance.dart QuestPanel@lib/features/missions/src/presentation/widgets/quest_card.dart QuestProgress@lib/features/missions/src/presentation/widgets/quest_progress.dart |
| IMP-153 MissionTaskCard (parallel) | Mission Item | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| IMP-154 MissionReadyQuestCard (parallel) | Mission Item | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard |
| IMP-155 MissionPanel (parallel) | Mission Item | NOT_FOUND_IN_SUBTREE |  |
| IMP-156 MissionStoryCard (parallel) | Mission Item | NOT_FOUND_IN_SUBTREE |  |
| IMP-157 MissionSurfaceCard (part) | Mission Item | USES_NON_CANONICAL_CHILD |  |
| IMP-152 QuestCard (primary) | Timer | USES_CANONICAL_CHILD | IMP-160:Countdown IMP-161:_FlipDigit · canon: IMP-160:Countdown |
| IMP-153 MissionTaskCard (parallel) | Timer | NOT_FOUND_IN_SUBTREE |  · canon: IMP-160:Countdown |
| IMP-154 MissionReadyQuestCard (parallel) | Timer | REBUILT_INLINE | src:MissionReadyQuestCard:countdown · canon: IMP-160:Countdown |
| IMP-155 MissionPanel (parallel) | Timer | NOT_FOUND_IN_SUBTREE |  · canon: IMP-160:Countdown |
| IMP-156 MissionStoryCard (parallel) | Timer | NOT_FOUND_IN_SUBTREE |  · canon: IMP-160:Countdown |
| IMP-157 MissionSurfaceCard (part) | Timer | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-160:Countdown |
| IMP-152 QuestCard (primary) | Small Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-153 MissionTaskCard (parallel) | Small Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-154 MissionReadyQuestCard (parallel) | Small Fill Button | REBUILT_AS_OTHER_CLASS | MissionRewardButton@lib/features/missions/src/presentation/widgets/mission_reward_button.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart MissionInactiveAction@lib/features/missions/src/presentation/widgets/mission_reward_button.dart · canon: IMP-001:AppButton |
| IMP-155 MissionPanel (parallel) | Small Fill Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-156 MissionStoryCard (parallel) | Small Fill Button | NOT_FOUND_IN_SUBTREE |  · canon: IMP-001:AppButton |
| IMP-157 MissionSurfaceCard (part) | Small Fill Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

### FIG-061 Mission Item
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Progress Bar | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Price Tag / Points | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Price Tag / Icon | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Quest Node | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Quest Segment | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-064 Requirements Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Requirement Row | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-065 Requirement Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Progress Bar | PARENT_NOT_IMPLEMENTED |  |

### FIG-066 Report Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Large Badge Base | PARENT_NOT_IMPLEMENTED |  |

### FIG-067 Mission History Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Large Badge Base | PARENT_NOT_IMPLEMENTED |  |
| — | Price Tag / Points | PARENT_NOT_IMPLEMENTED |  |

### FIG-068 Game Compact Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-164 GameCompactCard (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge · canon: IMP-050:RewardPill |
| IMP-165 _GameCard (parallel) | Price Tag / Points | REBUILT_INLINE | src:_GameCard:reward · canon: IMP-050:RewardPill |

### FIG-069 Games Expand Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-166 GameExpandCard (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge · canon: IMP-050:RewardPill |
| IMP-166 GameExpandCard (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |

### FIG-070 Game Studio Block
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Game Compact Card | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Medium Fill Button | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-071 Live Event Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-169 StudioEventCard (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge · canon: IMP-050:RewardPill |

### FIG-072 Coming Soon Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-170 ComingSoonCard (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge · canon: IMP-050:RewardPill |
| IMP-170 ComingSoonCard (primary) | Medium Fill Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |

### FIG-074 Game Hero Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-173 HomeHeroBanner (primary) | Game Row | NOT_FOUND_IN_SUBTREE |  · canon: IMP-179:GameActionRow |
| IMP-174 FeaturedGameHero (parallel) | Game Row | USES_NON_CANONICAL_CHILD | IMP-180:GameInfoRow · canon: IMP-179:GameActionRow |

### FIG-075 Game Level Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-175 GamePlayProgressSection (primary) | Price Tag / Icon | REBUILT_INLINE | src:GamePlayProgressSection:AppIconId.star · canon: IMP-058:HtmlCoinMark |
| IMP-176 _ProgressCard (part) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-177 _ProgressRing (part) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |

### FIG-076 Studio Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-167 StudioCard (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-178 StudioListedGame (part) | Small Button | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-001:AppButton |

### FIG-077 Game Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-179 GameActionRow (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-180 GameInfoRow (parallel) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-181 MissionGameRow (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

### FIG-078 Game List Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-182 DownloadGameRow (primary) | Progress Bar | USES_CANONICAL_CHILD | IMP-061:AppProgressBar · canon: IMP-061:AppProgressBar |
| IMP-183 ProfileGameRow (parallel) | Progress Bar | NOT_FOUND_IN_SUBTREE |  · canon: IMP-061:AppProgressBar |
| IMP-184 PlayerHubInstalledGame (parallel) | Progress Bar | NOT_FOUND_IN_SUBTREE |  · canon: IMP-061:AppProgressBar |
| IMP-185 _AppRow (parallel) | Progress Bar | USES_CANONICAL_CHILD | IMP-061:AppProgressBar · canon: IMP-061:AppProgressBar |
| IMP-182 DownloadGameRow (primary) | Icon Button | REBUILT_INLINE | src:AppButton:PressAction · canon: IMP-067:AddressMapIconAction |
| IMP-183 ProfileGameRow (parallel) | Icon Button | REBUILT_INLINE | src:ProfileGameRow:PressAction · canon: IMP-067:AddressMapIconAction |
| IMP-184 PlayerHubInstalledGame (parallel) | Icon Button | REBUILT_INLINE | src:PlayerHubPillAction:PressAction · canon: IMP-067:AddressMapIconAction |
| IMP-185 _AppRow (parallel) | Icon Button | REBUILT_INLINE | src:MissionSurfaceCard:PressAction · canon: IMP-067:AddressMapIconAction |
| IMP-182 DownloadGameRow (primary) | Large Badge Base | NOT_FOUND_IN_SUBTREE |  · canon: IMP-003:AppBadge |
| IMP-183 ProfileGameRow (parallel) | Large Badge Base | REBUILT_INLINE | src:ProfileGameRow:Badge · canon: IMP-003:AppBadge |
| IMP-184 PlayerHubInstalledGame (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart · canon: IMP-003:AppBadge |
| IMP-185 _AppRow (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | MissionCardBadge@lib/features/missions/src/presentation/widgets/mission_card_badge.dart · canon: IMP-003:AppBadge |
| IMP-182 DownloadGameRow (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-183 ProfileGameRow (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |
| IMP-184 PlayerHubInstalledGame (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |
| IMP-185 _AppRow (parallel) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |

### FIG-086 Rate This Game
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-193 GameReviewAction (primary) | Small Button | USES_CANONICAL_CHILD | IMP-001:AppButton · canon: IMP-001:AppButton |
| IMP-194 _ReviewStars (part) | Small Button | REBUILT_AS_OTHER_CLASS | GamesItemAction@lib/features/games/src/presentation/widgets/games_item_parts.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

### FIG-087 Ad Section Header
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-098 AppSectionHeader (part) | Small Badge Base | REBUILT_INLINE | src:AppSectionHeader:badge · canon: IMP-003:AppBadge |
| IMP-195 HomeDiscoverSection (primary) | Small Badge Base | USES_CANONICAL_CHILD | IMP-003:AppBadge · canon: IMP-003:AppBadge |

### FIG-088 Sponsored Game Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-196 SponsoredGameCard (primary) | Small Badge Base | USES_CANONICAL_CHILD | IMP-003:AppBadge · canon: IMP-003:AppBadge |
| IMP-197 HomeSponsoredCard (parallel) | Small Badge Base | USES_CANONICAL_CHILD | IMP-003:AppBadge · canon: IMP-003:AppBadge |

### FIG-089 Sponsored Studio Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-167 StudioCard (primary) | Small Badge Base | USES_CANONICAL_CHILD | IMP-003:AppBadge · canon: IMP-003:AppBadge |

### FIG-090 Sponsored Quest
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-198 MissionSponsoredQuest (primary) | Ad Section Header | USES_NON_CANONICAL_CHILD | IMP-098:AppSectionHeader · canon: IMP-195:HomeDiscoverSection |
| IMP-199 SponsoredQuestReward (part) | Ad Section Header | NOT_FOUND_IN_SUBTREE |  · canon: IMP-195:HomeDiscoverSection |
| IMP-198 MissionSponsoredQuest (primary) | Mission Card | USES_NON_CANONICAL_CHILD | IMP-157:MissionSurfaceCard · canon: IMP-152:QuestCard |
| IMP-199 SponsoredQuestReward (part) | Mission Card | NOT_FOUND_IN_SUBTREE |  · canon: IMP-152:QuestCard |

### FIG-092 Campaign List Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Price Tag / Points | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-093 Event and Offer Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-202 EventOfferCard (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-051:RewardBadge · canon: IMP-050:RewardPill |

### FIG-097 Server Item
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | My Game Mark | PARENT_NOT_IMPLEMENTED |  |

### FIG-101 Leaderboard Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-204 LeaderboardRankRow (primary) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-052:LeaderboardPointsTag · canon: IMP-050:RewardPill |
| IMP-205 _NameSkeleton (part) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-206 _RankingRows (parallel) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-052:LeaderboardPointsTag · canon: IMP-050:RewardPill |
| IMP-207 _RaisedRank (parallel) | Price Tag / Points | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-050:RewardPill |

### FIG-102 Shop Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-208 ShopPackCard (primary) | Teal Coin | LIBRARY_ASSET |  |
| IMP-209 ShopPhysicalPrizeCard (parallel) | Teal Coin | LIBRARY_ASSET |  |
| IMP-208 ShopPackCard (primary) | Price Tag / Icon | REBUILT_AS_OTHER_CLASS | _CoinPackContents@lib/features/shop/src/presentation/widgets/shop_pack_card.dart _CoinArt@lib/features/shop/src/presentation/widgets/shop_pack_card.dart _InlineCoinValue@lib/features/shop/src/presentation/widgets/shop_pack_card.dart _CoinValue@lib/features/shop/src/presentation/widgets/shop_pack_card.dart · canon: IMP-058:HtmlCoinMark |
| IMP-209 ShopPhysicalPrizeCard (parallel) | Price Tag / Icon | REBUILT_INLINE | src:ShopGradientButton:coinCompactCtaHeight · canon: IMP-058:HtmlCoinMark |
| IMP-208 ShopPackCard (primary) | Small Fill Button - Dark Mode | LIBRARY_ASSET |  |
| IMP-209 ShopPhysicalPrizeCard (parallel) | Small Fill Button - Dark Mode | LIBRARY_ASSET |  |
| IMP-208 ShopPackCard (primary) | Small Fill Button | USES_NON_CANONICAL_CHILD | IMP-002:ShopGradientButton · canon: IMP-001:AppButton |
| IMP-209 ShopPhysicalPrizeCard (parallel) | Small Fill Button | USES_NON_CANONICAL_CHILD | IMP-002:ShopGradientButton · canon: IMP-001:AppButton |

### FIG-103 Inventory Item
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-211 ShopOwnedItemCard (primary) | Large Badge Base | REBUILT_INLINE | src:ShopOwnedItemCard:badge · canon: IMP-003:AppBadge |
| IMP-212 ShopInventoryItems (part) | Large Badge Base | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-003:AppBadge |
| IMP-213 ShopPointsInventory (parallel) | Large Badge Base | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-003:AppBadge |

### FIG-104 Payment Method
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-045 ShopSelectionMark (part) | Large Badge Base | REBUILT_INLINE | src:ShopSelectionMark:chip · canon: IMP-003:AppBadge |
| IMP-214 ShopPaymentMethodRow (primary) | Large Badge Base | REBUILT_AS_OTHER_CLASS | ShopMethodBadge@lib/features/shop/src/presentation/widgets/shop_marks.dart · canon: IMP-003:AppBadge |

### FIG-105 Transaction Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-215 ShopTransactionCard (primary) | Teal Coin | LIBRARY_ASSET |  |
| IMP-216 _TransactionStatus (part) | Teal Coin | LIBRARY_ASSET |  |
| IMP-215 ShopTransactionCard (primary) | Price Tag / Icon | REBUILT_INLINE | src:ShopTransactionCard:coinArtwork · canon: IMP-058:HtmlCoinMark |
| IMP-216 _TransactionStatus (part) | Price Tag / Icon | NOT_FOUND_IN_SUBTREE |  · canon: IMP-058:HtmlCoinMark |
| IMP-215 ShopTransactionCard (primary) | Large Badge Base | REBUILT_AS_OTHER_CLASS | _TransactionStatus@lib/features/shop/src/presentation/widgets/shop_transaction_card.dart · canon: IMP-003:AppBadge |
| IMP-216 _TransactionStatus (part) | Large Badge Base | NOT_FOUND_IN_SUBTREE |  · canon: IMP-003:AppBadge |

### FIG-106 Receipt Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-217 ShopReceipt (primary) | Price Tag / Points | REBUILT_INLINE | src:ShopReceipt:pointsAmount · canon: IMP-050:RewardPill |
| IMP-218 ShopReceiptPaper (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-219 ShopPhysicalReceipt (parallel) | Price Tag / Points | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-050:RewardPill |
| IMP-220 MissionReceipt (parallel) | Price Tag / Points | USES_NON_CANONICAL_CHILD | IMP-053:MissionRewardRow IMP-054:_RewardPill · canon: IMP-050:RewardPill |

### FIG-108 Help Island
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Help Tab | PARENT_NOT_IMPLEMENTED |  |

### FIG-112 Help Step
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Small Button | PARENT_NOT_IMPLEMENTED |  |

### FIG-116 Helpful Prompt
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Small Button | PARENT_NOT_IMPLEMENTED |  |

### FIG-122 Menu Item
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-119 _MenuRow (parallel) | Large Badge Base | REBUILT_INLINE | src:_MenuRow:badge · canon: IMP-003:AppBadge |
| IMP-223 AccountMenuItem (primary) | Large Badge Base | REBUILT_INLINE | src:AccountMenuItem:badge · canon: IMP-003:AppBadge |

### FIG-124 Achievement Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-230 ProfileAchievementRow (primary) | Large Badge Base | REBUILT_INLINE | src:ProfileAchievementRow:Badge · canon: IMP-003:AppBadge |
| IMP-231 PlayerHubAchievement (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | _BadgeDecor@lib/features/player_profile/src/presentation/widgets/player_hub_achievement.dart · canon: IMP-003:AppBadge |
| IMP-230 ProfileAchievementRow (primary) | Price Tag / Points | REBUILT_AS_OTHER_CLASS | ProfileAchievementReward@lib/features/player_profile/src/presentation/widgets/profile_achievements_list.dart · canon: IMP-050:RewardPill |
| IMP-231 PlayerHubAchievement (parallel) | Price Tag / Points | NOT_FOUND_IN_SUBTREE |  · canon: IMP-050:RewardPill |
| IMP-230 ProfileAchievementRow (primary) | Progress Bar | USES_NON_CANONICAL_CHILD | IMP-063:ProfileProgressTrack · canon: IMP-061:AppProgressBar |
| IMP-231 PlayerHubAchievement (parallel) | Progress Bar | NOT_FOUND_IN_SUBTREE |  · canon: IMP-061:AppProgressBar |

### FIG-125 My Game Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-183 ProfileGameRow (primary) | Large Badge Base | REBUILT_INLINE | src:ProfileGameRow:Badge · canon: IMP-003:AppBadge |
| IMP-184 PlayerHubInstalledGame (parallel) | Large Badge Base | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart · canon: IMP-003:AppBadge |
| IMP-183 ProfileGameRow (primary) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |
| IMP-184 PlayerHubInstalledGame (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | PlayerHubPillAction@lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

### FIG-132 Device Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-232 SettingsDeviceCard (primary) | Large Badge Base | NOT_FOUND_IN_SUBTREE |  · canon: IMP-003:AppBadge |

### FIG-126 Linked Account Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-049 LinkedServiceChoice (parallel) | Large Badge Base | NOT_FOUND_IN_SUBTREE |  · canon: IMP-003:AppBadge |
| IMP-233 SettingsLinkedCard (primary) | Large Badge Base | REBUILT_INLINE | src:SettingsLinkedCard:Badge · canon: IMP-003:AppBadge |
| IMP-049 LinkedServiceChoice (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |
| IMP-233 SettingsLinkedCard (primary) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

### FIG-133 Wallet Card (Legacy)
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-234 AccountWalletBody (primary) | Price Tag / Icon | REBUILT_INLINE | src:AccountWalletBody:AppIconId.crown · canon: IMP-058:HtmlCoinMark |

### FIG-134 Wallet Row (Legacy)
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Price Tag / Points | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-127 Choice Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-235 IdentityDocumentChoices (primary) | Medium Badge Base | USES_CANONICAL_CHILD | IMP-003:AppBadge · canon: IMP-003:AppBadge |
| IMP-236 _IdentityChoice (part) | Medium Badge Base | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-003:AppBadge |
| IMP-237 ShopDeliveryRecipient (parallel) | Medium Badge Base | REBUILT_INLINE | src:ShopDeliveryRecipient:badge · canon: IMP-003:AppBadge |
| IMP-235 IdentityDocumentChoices (primary) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |
| IMP-236 _IdentityChoice (part) | Radio | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-023:AppRadioPresentation |
| IMP-237 ShopDeliveryRecipient (parallel) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |

### FIG-129 Address Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-241 AddressSavedCard (primary) | Medium Badge Base | REBUILT_INLINE | src:AddressSavedCard:badge · canon: IMP-003:AppBadge |
| IMP-241 AddressSavedCard (primary) | Radio | USES_NON_CANONICAL_CHILD | IMP-044:SettingsChoiceMark · canon: IMP-023:AppRadioPresentation |

### FIG-130 Camera View
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-242 IdentityDocumentCameraSurface (primary) | iPhone - Status Bar | LIBRARY_ASSET |  |
| IMP-243 IdentityFaceCameraSurface (parallel) | iPhone - Status Bar | LIBRARY_ASSET |  |
| IMP-242 IdentityDocumentCameraSurface (primary) | Step Wizard | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-100:AddressSteps |
| IMP-243 IdentityFaceCameraSurface (parallel) | Step Wizard | NOT_IN_SUBTREE_SLOT_POSSIBLE |  · canon: IMP-100:AddressSteps |
| IMP-242 IdentityDocumentCameraSurface (primary) | ID Card | USES_NON_CANONICAL_CHILD | IMP-244:_DocumentGuide |
| IMP-243 IdentityFaceCameraSurface (parallel) | ID Card | REBUILT_INLINE | src:IdentityFaceCameraSurface:Guide |

### FIG-135 Wallet Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Card Finish | PARENT_NOT_IMPLEMENTED |  |
| — | Card Wordmark | PARENT_NOT_IMPLEMENTED |  |
| — | Card Chip | PARENT_NOT_IMPLEMENTED |  |
| — | Platform Icons | PARENT_NOT_IMPLEMENTED |  |

### FIG-136 Bill Card
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Logo Tile | PARENT_NOT_IMPLEMENTED |  |

### FIG-137 Card Option
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Card Finish | PARENT_NOT_IMPLEMENTED |  |
| — | Radio | PARENT_NOT_IMPLEMENTED |  |

### FIG-138 Design Tile
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Wallet Card | PARENT_NOT_IMPLEMENTED |  |

### FIG-139 Card Editor
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Wallet Card | PARENT_NOT_IMPLEMENTED |  |

### FIG-140 Method Option
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Logo Tile | PARENT_NOT_IMPLEMENTED |  |
| — | Radio | PARENT_NOT_IMPLEMENTED |  |

### FIG-141 Chip Swatch
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Card Chip | PARENT_NOT_IMPLEMENTED |  |

### FIG-143 Wallet Transaction
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Teal Coin | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Price Tag / Icon | PARENT_HAS_NO_CLASS_IMPL |  |
| — | Logo Tile | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-144 Feature Row
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Switch | PARENT_NOT_IMPLEMENTED |  |

### FIG-148 Wallet Promo
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Logo Tile | PARENT_NOT_IMPLEMENTED |  |

### FIG-150 Logo Tile
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Companies Logo | PARENT_NOT_IMPLEMENTED |  |

### FIG-155 Platform Mark
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-245 PlatformGlyph (primary) | Platform Icons | LIBRARY_ASSET |  |

### FIG-156 Shetab Tile
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Platform Icons | PARENT_NOT_IMPLEMENTED |  |

### FIG-152 Tier Badge
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Large Badge Base | PARENT_NOT_IMPLEMENTED |  |

### FIG-153 Catalog Header
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| — | Tier Badge | PARENT_HAS_NO_CLASS_IMPL |  |

### FIG-157 Signed-in Account
| IMP | جزء | وضعیت | از طریق / Canonical |
|---|---|---|---|
| IMP-251 PasswordAccountCard (primary) | Small Button | REBUILT_INLINE | TextButton · canon: IMP-001:AppButton |
| IMP-252 ContinueAsCard (parallel) | Small Button | REBUILT_INLINE | TextButton InkWell · canon: IMP-001:AppButton |
| IMP-253 AccountSwitcherRow (parallel) | Small Button | REBUILT_AS_OTHER_CLASS | PressAction@packages/design_system/lib/src/interaction/press_action.dart · canon: IMP-001:AppButton |

## محدودیت
[واقعیت] Heuristicها می‌توانند مثبت/منفی کاذب داشته باشند (مثلاً «badge» در نام یک متغیر). همه ردیف‌ها در `data/inner-part-coverage.csv` با ستون `via` قابل بازبینی‌اند. هیچ ردیفی بدون شاهد «موجود» اعلام نشده است.
