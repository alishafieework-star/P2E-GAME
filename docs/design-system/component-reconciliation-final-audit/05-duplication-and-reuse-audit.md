# 05 — تکرار چندسطحی و استفاده مجدد

هر سطح جداگانه شمرده شده تا شمارش دوگانه نشود: یک پیاده‌سازی موازی کامل در سطح ۱ شمرده می‌شود و زیردرخت‌های داخل آن دوباره در سطح ۴ شمرده نمی‌شوند (گروه‌هایی که کاملاً داخل گروه بزرگ‌تر بودند حذف شدند).

| سطح | معنا | تعداد | منبع |
|---|---|---|---|
| ۱. Full parallel | پیاده‌سازی مستقل کامل یک کامپوننت Figma | 121 | implementation-registry-final.csv (roleKinds=parallel) |
| ۲. Partial / Part | بخشی از کامپوننت در کلاس دیگر | 41 | master registry |
| ۳. Inner part rebuilt | جزء داخلی بازسازی‌شده به‌جای کامپوننت | 75 | inner-part-coverage.csv |
| ۳b. Inner part non-canonical | جزء داخلی از نسخه غیر Canonical | 29 | inner-part-coverage.csv |
| ۴. Subtree/Layout | زیردرخت ≥۶ گره با اسکلت یکسان در ≥۲ کلاس | 41 | duplicate-subtrees.csv |
| ۴b. Cross-feature | همان، بین فیچرها/لایه‌ها | 17 | duplicate-subtrees.csv |
| ۵. Token | Token فیچری مصرف‌شده در L1 | 18 | layer-violations.csv |
| ۶. Hidden by name | کلاس بدون نگاشت منطبق با الگوی Figma | 140 | hidden-patterns.csv |

## خانواده‌ها: پیاده‌سازی مستقل و موازی
| خانواده | IMP | مستقل (primary+parallel) | موازی | جزء بازسازی‌شده | Call site مهاجرت |
|---|---|---|---|---|---|
| FAM-01 Buttons | 2 | 2 | 1 | 0 | 20 |
| FAM-02 Icon Buttons | 7 | 7 | 5 | 0 | 22 |
| FAM-03 Badges | 7 | 7 | 6 | 0 | 12 |
| FAM-04 Text Fields | 11 | 8 | 6 | 0 | 13 |
| FAM-05 Radio, Choice and Theme selection | 13 | 9 | 5 | 2 | 15 |
| FAM-06 Switch and Toggle rows | 4 | 4 | 2 | 0 | 40 |
| FAM-07 Chips | 4 | 4 | 3 | 0 | 7 |
| FAM-08 Media Thumbnail | 4 | 3 | 2 | 0 | 3 |
| FAM-09 Toast and Notification | 3 | 3 | 2 | 0 | 6 |
| FAM-10 Tabs and Segmented Control | 7 | 7 | 6 | 2 | 6 |
| FAM-11 Price Tag (Points / Icon) | 11 | 10 | 8 | 4 | 37 |
| FAM-12 Progress Bar | 6 | 6 | 5 | 0 | 9 |
| FAM-13 Steps, Tour and Pager | 11 | 9 | 5 | 0 | 5 |
| FAM-14 App Bar | 9 | 9 | 8 | 6 | 22 |
| FAM-15 Navigator Bar | 4 | 2 | 0 | 0 | 0 |
| FAM-16 Page and Section Headers | 9 | 7 | 5 | 1 | 31 |
| FAM-17 List, Settings and Menu rows | 17 | 17 | 13 | 5 | 35 |
| FAM-18 Details, Receipt and Bottom CTA | 10 | 10 | 9 | 3 | 20 |
| FAM-19 Map and Address | 7 | 5 | 1 | 1 | 1 |
| FAM-20 Home modules | 9 | 5 | 1 | 3 | 1 |
| FAM-21 Mission Card and Quest | 17 | 12 | 8 | 16 | 13 |
| FAM-22 Game cards | 16 | 12 | 3 | 2 | 2 |
| FAM-23 Game rows | 11 | 9 | 4 | 14 | 7 |
| FAM-24 Ratings and Reviews | 6 | 4 | 0 | 1 | 0 |
| FAM-25 Campaign cards | 2 | 2 | 0 | 0 | 0 |
| FAM-26 Social | 1 | 0 | 0 | 0 | 0 |
| FAM-27 Leaderboard | 4 | 3 | 2 | 0 | 4 |
| FAM-28 Shop cards and transactions | 9 | 6 | 2 | 7 | 4 |
| FAM-29 Support and Chat | 1 | 1 | 0 | 0 | 0 |
| FAM-30 Profile, Stats and Identity verification | 10 | 9 | 6 | 4 | 9 |
| FAM-31 Wallet and Payment cards | 2 | 2 | 0 | 1 | 0 |
| FAM-32 Signed-in Account | 3 | 3 | 2 | 3 | 2 |

## تمایز موازی واقعی از Wrapper/Variant/Composition معتبر
- [واقعیت] نقش‌ها از Phase 1 (`adjudication.js`) حفظ شده‌اند: `primary`، `parallel` (موازی واقعی)، `part`/`embedded` (جزء معتبر Composite)، `candidate`.
- [فرضیه] برخی «parallel»ها Wrapper معتبرند (مثلاً AccountSubpageBar روی AppBarContent). در Dossier هر خانواده، این موارد «MERGE_INTO_CANONICAL» علامت خورده‌اند ولی ریسک و نوع (Wrapper یا بازنویسی) باید در گام اجرا بررسی شود.

## گروه‌های تکرار زیردرخت (۲۰ بزرگ‌ترین)
| DUP | اندازه | تکرار | لایه‌ها | اسکلت | محل‌ها |
|---|---|---|---|---|---|
| DUP-001 | 14 | 2 | feature:player_profile | `Material(Padding(EdgeInsetsDirectional.fromSTEB();Column(Center(Container(BoxDecoration(BorderRadiusDirectiona` | lib/features/player_profile/src/presentation/widgets/account_choice_sheet_surface.dart:43 (AccountChoiceSheetSurface.build)<br>lib/features/player_profile/src/presentation/widgets/settings_confirmation_surface.dart:49 (SettingsConfirmationSurface.build) |
| DUP-002 | 14 | 2 | feature:player_profile | `ColoredBox(SafeArea(ConstrainedBox(BoxConstraints();Padding(symmetric();Row(IdentityCameraSourceAction();Expan` | lib/features/player_profile/src/presentation/widgets/identity_document_camera_surface.dart:77 (IdentityDocumentCameraSurface.build)<br>lib/features/player_profile/src/presentation/widgets/identity_face_camera_surface.dart:80 (IdentityFaceCameraSurface.build) |
| DUP-003 | 13 | 2 | feature:player_profile | `ButtonHitTarget(Semantics(PressAction(ButtonStyle(WidgetStatePropertyAll();WidgetStatePropertyAll();WidgetStat` | lib/features/player_profile/src/presentation/widgets/account_menu_close.dart:30 (AccountMenuClose.build)<br>lib/features/player_profile/src/presentation/widgets/account_menu_identity_card.dart:170 (AccountMenuIdentityCard.build) |
| DUP-004 | 10 | 2 | feature:shop | `DecoratedBox(BoxDecoration(BorderRadiusDirectional.all(Radius.circular()));ConstrainedBox(BoxConstraints();Pad` | lib/features/shop/src/presentation/widgets/shop_promo_banner.dart:145 (ShopPromoBanner.build)<br>lib/features/shop/src/presentation/widgets/shop_rewards_pass_card.dart:241 (_PassSeason.build) |
| DUP-005 | 10 | 2 | feature:player_profile | `DecoratedBox(BoxDecoration(Border.all();BorderRadiusDirectional.circular());ConstrainedBox(BoxConstraints();Pa` | lib/features/player_profile/src/presentation/widgets/player_hub_installed_game.dart:18 (PlayerHubPillAction.build)<br>lib/features/player_profile/src/presentation/widgets/settings_linked_card.dart:84 (SettingsLinkedCard.build) |
| DUP-006 | 10 | 2 | feature:shop | `Row(Flexible(Text());SizedBox();Flexible(Padding(EdgeInsetsDirectional.only();Text.rich(TextSpan(TextSpan())))` | lib/features/shop/src/presentation/widgets/shop_physical_content.dart:436 (ShopPhysicalDetails.build)<br>lib/features/shop/src/presentation/widgets/shop_prize_detail_content.dart:133 (ShopPrizeDetailContent.build) |
| DUP-007 | 10 | 2 | feature:player_profile | `ButtonStyle(WidgetStatePropertyAll(Size());WidgetStatePropertyAll(EdgeInsetsDirectional.only());WidgetStatePro` | lib/features/player_profile/src/presentation/widgets/address_kind_choices.dart:42 (AddressKindChoices.build)<br>lib/features/player_profile/src/presentation/widgets/profile_favourite_games.dart:58 (ProfileFavouriteGames.build) |
| DUP-008 | 8 | 2 | feature:player_profile shared/other | `Padding(symmetric();Column(Semantics(Text());Text();Column(AppButton())))` | lib/features/player_profile/src/presentation/account_take_break_sheet.dart:174 (_AccountTakeBreakSheetState.build)<br>lib/shared/navigation/daily_limit_reached_sheet.dart:34 (-.showDailyLimitReached) |
| DUP-009 | 8 | 2 | feature:player_profile | `ConstrainedBox(BoxConstraints();Padding(symmetric();Row(Expanded(Text());SettingsChoiceMark())))` | lib/features/player_profile/src/presentation/account_deletion_reason_screen.dart:188 (_ReasonRow.build)<br>lib/features/player_profile/src/presentation/account_take_break_sheet.dart:297 (_BreakChoice.build) |
| DUP-010 | 8 | 2 | feature:games feature:home | `Semantics(DecoratedBox(BoxDecoration(all(Radius.circular()));SizedBox.square(Center(AssetAppIcon()))))` | lib/features/games/src/presentation/widgets/reel_chrome.dart:80 (ReelHeader.build)<br>lib/features/home/src/presentation/widgets/home_viewer_chrome.dart:314 (HomeReelHeader.build) |
| DUP-011 | 8 | 2 | feature:legal feature:missions | `Column(Padding(symmetric();Text());ClipRRect(BorderRadiusDirectional.circular();ColoredBox(Column())))` | lib/features/legal/src/presentation/widgets/source_legal_document.dart:98 (_SourceLegalDocumentState.build)<br>lib/features/missions/src/presentation/widgets/mission_survey_instructions.dart:57 (MissionInstructions.build) |
| DUP-012 | 7 | 2 | feature:shop | `DecoratedBox(BoxDecoration(BorderRadiusDirectional.all(Radius.circular()));Padding(EdgeInsetsDirectional.symme` | lib/features/shop/src/presentation/widgets/shop_pack_card.dart:939 (_DataProgress.build)<br>lib/features/shop/src/presentation/widgets/shop_promo_banner.dart:105 (ShopPromoBanner.build) |
| DUP-013 | 7 | 3 | feature:player_profile | `SettingsGroup(SettingsRow(AccountSourceArtwork());SettingsRow(AccountSourceArtwork());SettingsRow(AccountSourc` | lib/features/player_profile/src/presentation/account_appearance_body.dart:38 (AccountAppearanceBody.build)<br>lib/features/player_profile/src/presentation/account_followups.dart:669 (_AccountFollowupsState._reportWarnings)<br>lib/features/player_profile/src/presentation/account_two_step_body.dart:38 (AccountTwoStepBody.build) |
| DUP-014 | 7 | 2 | feature:legal feature:player_profile | `DecoratedBox(BoxDecoration(BorderRadiusDirectional.circular());Padding(all();Column(Text())))` | lib/features/legal/src/presentation/widgets/source_legal_document.dart:66 (_SourceLegalDocumentState.build)<br>lib/features/player_profile/src/presentation/widgets/profile_invite_groups.dart:238 (ProfileInviteStats.build) |
| DUP-015 | 7 | 2 | feature:games shared/widgets | `DecoratedBox(BoxDecoration(all(Radius.circular()));SizedBox(Center(AssetAppIcon())))` | lib/features/games/src/presentation/details/widgets/game_media_tile.dart:71 (GameMediaTile.build)<br>lib/shared/widgets/reward_pill.dart:49 (RewardPill.build) |
| DUP-016 | 7 | 3 | feature:player_profile | `DecoratedBox(BoxDecoration(all(Radius.circular()));Padding(symmetric();Text()))` | lib/features/player_profile/src/presentation/account_menu_screen.dart:705 (_MenuRow.build)<br>lib/features/player_profile/src/presentation/account_reference_pages.dart:170 (-._badge)<br>lib/features/player_profile/src/presentation/widgets/account_menu_badge.dart:34 (AccountMenuBadge.build) |
| DUP-017 | 7 | 2 | feature:player_profile | `IdentityEntryLayout(Column(ProfilePageHeading();IdentityFormFields(IdentityFormField();IdentityFormField()));I` | lib/features/player_profile/src/presentation/identity_form_screens.dart:37 (IdentityNameScreen.build)<br>lib/features/player_profile/src/presentation/identity_form_screens.dart:128 (IdentityDetailsScreen.build) |
| DUP-018 | 7 | 2 | feature:missions | `Padding(all();Row(SvgPicture.asset();SizedBox();Expanded(Text())))` | lib/features/missions/src/presentation/widgets/mission_quest_steps.dart:33 (MissionQuestSteps.build)<br>lib/features/missions/src/presentation/widgets/mission_survey_instructions.dart:81 (MissionInstructions.build) |
| DUP-019 | 7 | 2 | feature:player_profile | `Semantics(TextButton(ButtonStyle(WidgetStatePropertyAll();WidgetStatePropertyAll());ExcludeSemantics(AccountSo` | lib/features/player_profile/src/presentation/widgets/settings_password_field.dart:211 (_SettingsPasswordFieldState.build)<br>lib/features/player_profile/src/presentation/widgets/settings_password_toast.dart:101 (_SettingsPasswordToastState.build) |
| DUP-020 | 7 | 2 | feature:shop | `Row(AppButton(ValueKey());SizedBox();Expanded(AppButton(ValueKey())))` | lib/features/shop/src/presentation/widgets/shop_bill_verification.dart:292 (_ShopBillVerificationState.build)<br>lib/features/shop/src/presentation/widgets/shop_redeem_sheet.dart:163 (_ShopRedeemSheetState.build) |

[واقعیت] نمونه‌های مهم: DUP-003 دکمه دایره‌ای Close با ButtonStyle دستی در دو کلاس Account؛ DUP-005/DUP-034 «Pill Action» با Border و Padding دستی در سه فیچر؛ DUP-010 هدر Reel در games و home؛ DUP-026 TextButton.styleFrom مشابه در Shop و DS.
