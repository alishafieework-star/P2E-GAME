# 09 — گراف وابستگی کامپوننت‌ها

[واقعیت] 1838 یال کلاس→کلاس ویجت (`data/class-dependency-edges.csv`، با لایه مبدأ/مقصد). در زیر، یال‌های بین خانواده‌ها (از نگاشت IMP→FIG):

```mermaid
graph LR
  FAM22["FAM-22 Game cards"] -->|7| FAM02["FAM-02 Icon Buttons"]
  FAM23["FAM-23 Game rows"] -->|6| FAM02["FAM-02 Icon Buttons"]
  FAM24["FAM-24 Ratings and Reviews"] -->|4| FAM02["FAM-02 Icon Buttons"]
  FAM22["FAM-22 Game cards"] -->|4| FAM01["FAM-01 Buttons"]
  FAM22["FAM-22 Game cards"] -->|4| FAM11["FAM-11 Price Tag (Points / Icon)"]
  FAM23["FAM-23 Game rows"] -->|4| FAM01["FAM-01 Buttons"]
  FAM22["FAM-22 Game cards"] -->|3| FAM03["FAM-03 Badges"]
  FAM14["FAM-14 App Bar"] -->|3| FAM26["FAM-26 Social"]
  FAM19["FAM-19 Map and Address"] -->|3| FAM02["FAM-02 Icon Buttons"]
  FAM22["FAM-22 Game cards"] -->|2| FAM23["FAM-23 Game rows"]
  FAM23["FAM-23 Game rows"] -->|2| FAM12["FAM-12 Progress Bar"]
  FAM23["FAM-23 Game rows"] -->|2| FAM03["FAM-03 Badges"]
  FAM20["FAM-20 Home modules"] -->|2| FAM02["FAM-02 Icon Buttons"]
  FAM21["FAM-21 Mission Card and Quest"] -->|2| FAM11["FAM-11 Price Tag (Points / Icon)"]
  FAM21["FAM-21 Mission Card and Quest"] -->|2| FAM03["FAM-03 Badges"]
  FAM21["FAM-21 Mission Card and Quest"] -->|2| FAM01["FAM-01 Buttons"]
  FAM21["FAM-21 Mission Card and Quest"] -->|2| FAM02["FAM-02 Icon Buttons"]
  FAM19["FAM-19 Map and Address"] -->|2| FAM01["FAM-01 Buttons"]
  FAM18["FAM-18 Details, Receipt and Bottom CTA"] -->|2| FAM01["FAM-01 Buttons"]
  FAM18["FAM-18 Details, Receipt and Bottom CTA"] -->|2| FAM02["FAM-02 Icon Buttons"]
  FAM17["FAM-17 List, Settings and Menu rows"] -->|2| FAM05["FAM-05 Radio, Choice and Theme selection"]
  FAM32["FAM-32 Signed-in Account"] -->|1| FAM26["FAM-26 Social"]
  FAM22["FAM-22 Game cards"] -->|1| FAM16["FAM-16 Page and Section Headers"]
  FAM22["FAM-22 Game cards"] -->|1| FAM12["FAM-12 Progress Bar"]
  FAM24["FAM-24 Ratings and Reviews"] -->|1| FAM01["FAM-01 Buttons"]
  FAM16["FAM-16 Page and Section Headers"] -->|1| FAM03["FAM-03 Badges"]
  FAM16["FAM-16 Page and Section Headers"] -->|1| FAM22["FAM-22 Game cards"]
  FAM20["FAM-20 Home modules"] -->|1| FAM13["FAM-13 Steps, Tour and Pager"]
  FAM20["FAM-20 Home modules"] -->|1| FAM11["FAM-11 Price Tag (Points / Icon)"]
  FAM20["FAM-20 Home modules"] -->|1| FAM01["FAM-01 Buttons"]
  FAM14["FAM-14 App Bar"] -->|1| FAM01["FAM-01 Buttons"]
  FAM14["FAM-14 App Bar"] -->|1| FAM02["FAM-02 Icon Buttons"]
  FAM23["FAM-23 Game rows"] -->|1| FAM21["FAM-21 Mission Card and Quest"]
  FAM21["FAM-21 Mission Card and Quest"] -->|1| FAM13["FAM-13 Steps, Tour and Pager"]
  FAM21["FAM-21 Mission Card and Quest"] -->|1| FAM12["FAM-12 Progress Bar"]
  FAM21["FAM-21 Mission Card and Quest"] -->|1| FAM16["FAM-16 Page and Section Headers"]
  FAM21["FAM-21 Mission Card and Quest"] -->|1| FAM23["FAM-23 Game rows"]
  FAM19["FAM-19 Map and Address"] -->|1| FAM06["FAM-06 Switch and Toggle rows"]
  FAM19["FAM-19 Map and Address"] -->|1| FAM17["FAM-17 List, Settings and Menu rows"]
  FAM31["FAM-31 Wallet and Payment cards"] -->|1| FAM13["FAM-13 Steps, Tour and Pager"]
  FAM31["FAM-31 Wallet and Payment cards"] -->|1| FAM01["FAM-01 Buttons"]
  FAM31["FAM-31 Wallet and Payment cards"] -->|1| FAM02["FAM-02 Icon Buttons"]
  FAM05["FAM-05 Radio, Choice and Theme selection"] -->|1| FAM07["FAM-07 Chips"]
  FAM05["FAM-05 Radio, Choice and Theme selection"] -->|1| FAM03["FAM-03 Badges"]
  FAM23["FAM-23 Game rows"] -->|1| FAM30["FAM-30 Profile, Stats and Identity verification"]
  FAM30["FAM-30 Profile, Stats and Identity verification"] -->|1| FAM12["FAM-12 Progress Bar"]
  FAM17["FAM-17 List, Settings and Menu rows"] -->|1| FAM01["FAM-01 Buttons"]
  FAM17["FAM-17 List, Settings and Menu rows"] -->|1| FAM02["FAM-02 Icon Buttons"]
  FAM06["FAM-06 Switch and Toggle rows"] -->|1| FAM05["FAM-05 Radio, Choice and Theme selection"]
  FAM17["FAM-17 List, Settings and Menu rows"] -->|1| FAM06["FAM-06 Switch and Toggle rows"]
  FAM10["FAM-10 Tabs and Segmented Control"] -->|1| FAM07["FAM-07 Chips"]
  FAM28["FAM-28 Shop cards and transactions"] -->|1| FAM03["FAM-03 Badges"]
  FAM28["FAM-28 Shop cards and transactions"] -->|1| FAM05["FAM-05 Radio, Choice and Theme selection"]
  FAM28["FAM-28 Shop cards and transactions"] -->|1| FAM17["FAM-17 List, Settings and Menu rows"]
  FAM28["FAM-28 Shop cards and transactions"] -->|1| FAM01["FAM-01 Buttons"]
  FAM28["FAM-28 Shop cards and transactions"] -->|1| FAM12["FAM-12 Progress Bar"]
  FAM08["FAM-08 Media Thumbnail"] -->|1| FAM13["FAM-13 Steps, Tour and Pager"]
  FAM18["FAM-18 Details, Receipt and Bottom CTA"] -->|1| FAM17["FAM-17 List, Settings and Menu rows"]
  FAM13["FAM-13 Steps, Tour and Pager"] -->|1| FAM01["FAM-01 Buttons"]
  FAM13["FAM-13 Steps, Tour and Pager"] -->|1| FAM02["FAM-02 Icon Buttons"]
```

## وابستگی Figma (Instance تودرتو) در برابر کد
| جزء Figma | Composite های والد در Figma |
|---|---|
| Price Tag / Points | 15: Settings Row، Details Card، Daily Streak، Mission Item، Mission History Row، Game Compact Card، Games Expand Card، Live Event Card، Coming Soon Card، Campaign List Card، Event and Offer Card، Leaderboard Row، Receipt Card، Achievement Row، Wallet Row (Legacy) |
| Small Button | 14: Notification، Event Card، Daily Streak، Mission Card، Games Expand Card، Studio Card، Game Row، Game List Row، Rate This Game، Help Step، Helpful Prompt، My Game Row، Linked Account Row، Signed-in Account |
| Large Badge Base | 14: Event Card، Mission Card، Report Row، Mission History Row، Game List Row، Inventory Item، Payment Method، Transaction Card، Menu Item، Achievement Row، My Game Row، Device Row، Linked Account Row، Tier Badge |
| Radio | 9: Radio Button، Radio Box، List Item / Radio، Settings Row، Theme Option، Choice Row، Address Card، Card Option، Method Option |
| Price Tag / Icon | 8: Price Tag / Points، App Bar Container، Mission Item، Game Level Card، Shop Card، Transaction Card، Wallet Card (Legacy)، Wallet Transaction |
| Logo Tile | 5: Map Marker، Bill Card، Method Option، Wallet Transaction، Wallet Promo |
| Progress Bar | 4: Mission Item، Requirement Row، Game List Row، Achievement Row |
| Switch | 3: List Item / Toggle، Settings Row، Feature Row |
| Medium Fill Button | 3: Bottom CTA، Game Studio Block، Coming Soon Card |
| Small Fill Button | 3: Daily Streak، Mission Card، Shop Card |
| Small Badge Base | 3: Ad Section Header، Sponsored Game Card، Sponsored Studio Card |
| Teal Coin | 3: Shop Card، Transaction Card، Wallet Transaction |
| Platform Icons | 3: Wallet Card، Platform Mark، Shetab Tile |
| Medium Badge Base | 2: Choice Row، Address Card |
| Card Finish | 2: Wallet Card، Card Option |
| Card Chip | 2: Wallet Card، Chip Swatch |
| Wallet Card | 2: Design Tile، Card Editor |
| Base Label Text Field | 1: Chat Composer |
| Tab Item | 1: Tabs |
| Vertical Navigation Item | 1: Navigator Bar Container |

## یال‌های بین سطحی نامعتبر
| نوع | فایل | از | به | جزئیات |
|---|---|---|---|---|
| IMPORT | lib/features/games/src/presentation/details/game_events_section.dart | feature:games | feature:missions | ../../../../missions/missions.dart |
| IMPORT | lib/features/home/src/presentation/home_screen.dart | feature:home | feature:games | package:mygame_p2e/features/games/games.dart |
| IMPORT | lib/features/home/src/presentation/home_screen.dart | feature:home | feature:missions | package:mygame_p2e/features/missions/missions.dart |
| WIDGET_EDGE | lib/features/games/src/presentation/details/game_events_section.dart | Local:games | Local:missions | GameMissionsSection → QuestBoardEntry (lib/features/missions/src/presentation/quest_home_section.dart) |
| WIDGET_EDGE | lib/features/home/src/presentation/home_screen.dart | Local:home | Local:games | HomeScreen → GameShelfSection (lib/features/games/src/presentation/game_shelf_section.dart) |
| WIDGET_EDGE | lib/features/home/src/presentation/home_screen.dart | Local:home | Local:missions | HomeScreen → QuestHomeSection (lib/features/missions/src/presentation/quest_home_section.dart) |
| TOKEN_COUPLING | packages/design_system/lib/src/adaptive/page_motion.dart | L1 | feature tokens:html_journey | html_journey_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/app_bars/app_bar_content.dart | L1 | feature tokens:games | games_components |
| TOKEN_COUPLING | packages/design_system/lib/src/components/buttons/app_button.dart | L1 | feature tokens:html_journey | html_journey_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/chips/app_filter_chip.dart | L1 | feature tokens:games | games_components |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_checkbox.dart | L1 | feature tokens:html_journey | html_journey_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_otp_field.dart | L1 | feature tokens:html_journey | html_journey_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_search_field.dart | L1 | feature tokens:game_details | game_details_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_search_field.dart | L1 | feature tokens:games | games_components |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_switch.dart | L1 | feature tokens:games | games_components |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_text_field.dart | L1 | feature tokens:auth | auth_entry_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/fields/app_text_field.dart | L1 | feature tokens:shop | shop_components_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/progress/app_progress_bar.dart | L1 | feature tokens:games | games_components |
| TOKEN_COUPLING | packages/design_system/lib/src/components/sheets/app_dialog.dart | L1 | feature tokens:mission | mission_motion |
| TOKEN_COUPLING | packages/design_system/lib/src/components/sheets/app_filter_sheet.dart | L1 | feature tokens:mission | mission_components |
| TOKEN_COUPLING | packages/design_system/lib/src/components/sheets/app_filter_sheet.dart | L1 | feature tokens:mission | mission_motion |
| TOKEN_COUPLING | packages/design_system/lib/src/components/sheets/app_filter_sheet.dart | L1 | feature tokens:shop | shop_components_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/sheets/app_sheet.dart | L1 | feature tokens:html_journey | html_journey_tokens |
| TOKEN_COUPLING | packages/design_system/lib/src/components/sheets/app_sheet.dart | L1 | feature tokens:shop | shop_components_tokens |
