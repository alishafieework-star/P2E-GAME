# 08 — Token و Identity

## Identity
### fileKey در کد [واقعیت]
| fileKey | فایل مرجع؟ | ارجاع | فایل‌ها | نمونه |
|---|---|---|---|---|
| `7PGTHT5CQzbTsWZQnPIQce` | خیر | 416 | 24 | lib/features/auth/src/presentation/auth_entry_screen.dart lib/features/games/src/presentation/details/widgets/game_about_card.dart lib/features/games/src/presentation/details/widgets/game_media_tile.dart lib/features/games/src/presentation/details/widgets/game_primary_data.dart lib/features/games/src/presentation/details/widgets/game_ratings.dart |
| `fIJ70UuEUkL93YMFsNeket` | خیر | 13 | 12 | lib/features/games/src/presentation/widgets/games_component_identity.dart lib/features/player_profile/src/presentation/widgets/account_choice_sheet_surface.dart lib/features/player_profile/src/presentation/widgets/account_menu_item.dart lib/features/player_profile/src/presentation/widgets/address_map_attribution.dart lib/features/tour/src/presentation/widgets/games_tour_message.dart |
| `6j6P4U7CuCpb2veyJfXKoW` | خیر | 1 | 1 | lib/features/missions/src/presentation/widgets/mission_reward_button.dart |
| `7BurKbCwclcabEGJ7cLcKz` | خیر | 5 | 5 | packages/design_system/lib/src/components/badges/app_status_chip.dart packages/design_system/lib/src/components/chips/app_filter_chip.dart packages/design_system/lib/src/components/collections/app_key_value_row.dart packages/design_system/lib/src/components/navigation/app_sticky_action_bar.dart packages/design_system/lib/src/components/tabs/app_segmented_tabs.dart |
| `zfeAauxjuQsZW3ymibOIFi` | خیر | 2 | 1 | packages/design_system/lib/src/icons/generated/icon_registry.g.dart |

- [واقعیت] فایل مرجع `7P9rKyX2Qketzjwwah4peT` در هیچ فایل کد/Tool/Design ارجاع ندارد. ۳۹۶ ارجاع `7PGTHT5…` در Specهای تولیدشده (JSON داخل Dart) است.
- [واقعیت] `7BurKbCwclcabEGJ7cLcKz` (AppSegmentedTabs و ۴ مورد دیگر) و `zfeAauxjuQsZW3ymibOIFi` در هیچ سند قبلی ذکر نشده بودند. [فرضیه] فایل‌های کاری دیگر طراح.

### وضعیت Identity پیاده‌سازی‌ها
| وضعیت | IMP |
|---|---|
| STANDARD_DYNAMIC_FILEKEY | 6 |
| NONE | 129 |
| STANDARD_LEGACY_FILEKEY | 24 |
| PARTIAL_ELEMENTID_ONLY | 94 |

### شکل‌های Identity در فراخوانی‌ها (AST)
| نوع:شکل | تعداد |
|---|---|
| arg:literal | 881 |
| param:identity | 3 |
| arg:interpolated | 243 |
| param:elementId | 167 |
| arg:forwarded | 114 |
| arg:expression | 32 |
| arg:forwarded-property | 9 |
| param:componentId | 2 |
- forwarded/forwarded-property = Identity از والد عبور داده شده (Parent-passed)؛ interpolated = ID پویا با متغیر؛ literal = ثابت.

## Token
### L1 وابسته به Token فیچری [واقعیت]
| فایل DS | Token وارد شده |
|---|---|
| packages/design_system/lib/src/adaptive/page_motion.dart | html_journey_tokens |
| packages/design_system/lib/src/components/app_bars/app_bar_content.dart | games_components |
| packages/design_system/lib/src/components/buttons/app_button.dart | html_journey_tokens |
| packages/design_system/lib/src/components/chips/app_filter_chip.dart | games_components |
| packages/design_system/lib/src/components/fields/app_checkbox.dart | html_journey_tokens |
| packages/design_system/lib/src/components/fields/app_otp_field.dart | html_journey_tokens |
| packages/design_system/lib/src/components/fields/app_search_field.dart | game_details_tokens |
| packages/design_system/lib/src/components/fields/app_search_field.dart | games_components |
| packages/design_system/lib/src/components/fields/app_switch.dart | games_components |
| packages/design_system/lib/src/components/fields/app_text_field.dart | auth_entry_tokens |
| packages/design_system/lib/src/components/fields/app_text_field.dart | shop_components_tokens |
| packages/design_system/lib/src/components/progress/app_progress_bar.dart | games_components |
| packages/design_system/lib/src/components/sheets/app_dialog.dart | mission_motion |
| packages/design_system/lib/src/components/sheets/app_filter_sheet.dart | mission_components |
| packages/design_system/lib/src/components/sheets/app_filter_sheet.dart | mission_motion |
| packages/design_system/lib/src/components/sheets/app_filter_sheet.dart | shop_components_tokens |
| packages/design_system/lib/src/components/sheets/app_sheet.dart | html_journey_tokens |
| packages/design_system/lib/src/components/sheets/app_sheet.dart | shop_components_tokens |

### پیاده‌سازی‌ها با بیشترین مقدار Raw (ایستا) [واقعیت]
| IMP | نام | سطح | Token | Raw | نمونه |
|---|---|---|---|---|---|
| IMP-033 | AppSegmentedTabs | L1 | 0 | 12 | "duration=const Duration(milliseconds: 200)@139 / decoration=BoxDecoration(color: isSelected ? _SegmentedTabsRoles.activ |
| IMP-120 | AppKeyValueRow | L1 | 0 | 8 | width=8@214 / width=8@231 / width=6@235 / width=8@249 / height=1@275 / height=6@276 |
| IMP-133 | AddressMapPin | Local | 2 | 6 | "decoration=BoxDecoration(color: SettingsProfileInstanceColors.mapSearch, borderRadius: BorderRadiusDirectional.circular |
| IMP-134 | AddressMapControls | Local | 0 | 5 | "decoration=BoxDecoration(color: SettingsProfileInstanceColors.mapControl, borderRadius: BorderRadiusDirectional.circula |
| IMP-067 | AddressMapIconAction | Local | 0 | 4 | "decoration=round ? BoxDecoration(color: SettingsProfileInstanceColors.mapSearch, borderRadius: BorderRadiusDirectional. |
| IMP-124 | AppStickyActionBar | L1 | 0 | 4 | width=16@146 / width=8@149 / width=12@159 / width=1.0@174 |
| IMP-183 | ProfileGameRow | Local | 4 | 4 | "color=SettingsProfileInstanceColors.star@318 / decoration=BoxDecoration(color: SettingsProfileInstanceColors.installedC |
| IMP-232 | SettingsDeviceCard | Local | 4 | 4 | "decoration=BoxDecoration(color: SettingsAccountInstanceColors.primaryContainer, borderRadius: BorderRadiusDirectional.c |
| IMP-004 | AppStatusChip | L1 | 0 | 3 | width=1.0@160 / minHeight=48@227 / minWidth=48@227 |
| IMP-061 | AppProgressBar | L1 | 0 | 3 | duration=const Duration(milliseconds: 300)@219 / padding=const EdgeInsetsDirectional.only(bottom: 6.0)@232 / padding=con |
| IMP-230 | ProfileAchievementRow | Local | 6 | 3 | "decoration=BoxDecoration(color: SettingsProfileInstanceColors.installedContainer, borderRadius: BorderRadiusDirectional |
| IMP-233 | SettingsLinkedCard | Local | 11 | 3 | "decoration=BoxDecoration(color: SettingsProfileInstanceColors.linkedConnectedContainer, borderRadius: BorderRadiusDirec |
| IMP-238 | _VerificationStatus | Local | 0 | 3 | "decoration=BoxDecoration(color: _Colors.shopGateWarningContainer, borderRadius: BorderRadiusDirectional.circular(_Metri |
| IMP-007 | AccountMenuBadge | Local | 0 | 2 | "decoration=BoxDecoration(color: SettingsAccountInstanceColors.primaryContainer, borderRadius: const BorderRadiusDirecti |
| IMP-040 | AppFilterChip | L1 | 0 | 2 | width=1.0@227 / width=1.0@238 |
| IMP-057 | _PointsPill | Local | 5 | 2 | "padding=const EdgeInsetsDirectional.only(start: 4, end: 8)@658 / spacing=6@661" |
| IMP-125 | IdentityActionFooter | Local | 1 | 2 | backgroundColor=busy // onPrimary == null ? null : SettingsAccountInstanceColors.primary@168 / foregroundColor=busy // o |
| IMP-132 | AddressMapPreview | Local | 3 | 2 | "decoration=BoxDecoration(color: SettingsProfileInstanceColors.mapControl, borderRadius: BorderRadiusDirectional.circula |
| IMP-135 | AddressMapFooter | Local | 6 | 2 | backgroundColor=SettingsAccountInstanceColors.primary@423 / foregroundColor=SettingsAccountInstanceColors.onPrimary@424 |
| IMP-235 | IdentityDocumentChoices | Local | 11 | 2 | "border=document == option.kind ? Border.all(color: SettingsAccountInstanceColors.primary, width: _M.kycDocumentStroke)  |

[واقعیت] شمارش از آرگومان‌های بصری AST (28589 فراخوانی). «Raw» = عدد، Color(0x…)، Colors.* یا EdgeInsets/Radius عددی؛ «Token» = ارجاع به Tokens/Skin/Theme/Spec. Tokenهای محلی const در فایل (مثلاً `AuthEntryTokens.pillRadius`) Token حساب شده‌اند حتی اگر فیچری باشند. جدول کامل: `data/token-usage-by-implementation.csv`.
