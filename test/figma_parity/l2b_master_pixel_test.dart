// W5 T3 pixel parity, L2 slice 2 (ADR-DS-10): the remaining L2 sets with a
// code widget (EN and FA) and the FA twins of slice 1, against read-only Dark
// Master renders in design/figma/2026-12-08_l2-renders/ (get_screenshot,
// scale 1x). Sample text is what each Master variant shows. Regenerate the
// ratchet baseline with
// `flutter test --dart-define=PARITY_WRITE=true test/figma_parity/l2b_master_pixel_test.dart`.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
import 'package:mygame_p2e/shared/tokens/stat_verify_tokens.dart';
import 'package:mygame_p2e/shared/widgets/bottom_cta.dart';
import 'package:mygame_p2e/shared/widgets/choice_row.dart';
import 'package:mygame_p2e/shared/widgets/countdown.dart';
import 'package:mygame_p2e/shared/widgets/details_card.dart';
import 'package:mygame_p2e/shared/widgets/event_offer_card.dart';
import 'package:mygame_p2e/shared/widgets/game_compact_card.dart';
import 'package:mygame_p2e/shared/widgets/game_info_row.dart';
import 'package:mygame_p2e/shared/widgets/game_list_row.dart';
import 'package:mygame_p2e/shared/widgets/leaderboard_row.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:mygame_p2e/shared/widgets/reel_card.dart';
import 'package:mygame_p2e/shared/widgets/settings_address_card.dart';
import 'package:mygame_p2e/shared/widgets/signed_in_account_card.dart';
import 'package:mygame_p2e/shared/widgets/sponsored_game_card.dart';
import 'package:mygame_p2e/shared/widgets/stat_tile.dart';
import 'package:mygame_p2e/shared/widgets/step_wizard.dart';
import 'package:mygame_p2e/shared/widgets/verify_status.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../apps/design_system_viewer/test/figma_parity/parity_harness.dart';

// 1x1 PNG; raster images are masked by the harness.
final _image = MemoryImage(
  Uint8List.fromList(const [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0xF8,
    0xFF,
    0xFF,
    0x3F,
    0x00,
    0x05,
    0xFE,
    0x02,
    0xFE,
    0xA7,
    0x35,
    0x81,
    0x84,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]),
);

Widget _scope(Widget child, {required bool hug}) => UiIdentityScope(
  routeName: 'parity.l2b',
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: hug
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [child],
  ),
);

ParityCase _case(
  String fig,
  String node,
  String name,
  Size size,
  Widget Function() build, {
  String lang = 'en',
  bool hug = false,
  int backdrop = 10,
  int bleed = 0,
}) => ParityCase(
  family: fig,
  nodeId: node,
  name: name,
  size: size,
  lang: lang,
  hugWidth: hug,
  backdrop: backdrop,
  masterBleed: bleed,
  width: hug ? null : size.width,
  build: () => _scope(build(), hug: hug),
);

PriceTag _tag(String id, String amount, String unit, PriceTagType type) =>
    PriceTag(
      elementId: id,
      amount: amount,
      unit: unit,
      type: type,
      size: PriceTagSize.small,
    );

const _fa = ['۱', '۲', '۳', '۴', '۵', '۶'];

List<DetailsCardRow> get _faRows => [
  for (var i = 0; i < 4; i++)
    DetailsCardRow(
      label: 'Label ${_fa[i]}',
      value: 'Value',
      note: 'Value ${_fa[i]} Note',
      unit: 'pts',
    ),
  for (var i = 4; i < 6; i++)
    DetailsCardRow(label: 'Label ${_fa[i]}', value: 'Value', unit: 'pts'),
];

ListRow _settings({ListRowTrailing? trailing, bool toggled = false}) =>
    trailing == null
    ? const ListRow(
        elementId: 'parity.row',
        label: 'Notifications',
        detail: 'What you get alerts for',
        icon: AppIconId.notifications,
        value: 'On',
      )
    : ListRow(
        elementId: 'parity.row',
        label: 'Notifications',
        detail: 'What you get alerts for',
        icon: AppIconId.notifications,
        trailing: trailing,
        toggled: toggled,
        onToggle: (_) {},
      );

ChoiceRow _choice(bool selected) => ChoiceRow(
  elementId: 'parity.choice',
  title: 'National card',
  subtitle: 'Front and back · fastest to check',
  badgeLabel: 'Recommended',
  artwork: const AssetAppIcon(AppIconId.idCard, decorative: true),
  selected: selected,
  onPressed: () {},
);

const _eventTitle = 'Hero Electro Wizard & Evolved Electro Giant';
const _eventBody =
    'Hero Electro Wizard is even more stunning than before! Activate his Hero '
    'ability to stun nearby enemies with twin beams of shocking proportions.';

List<ParityCase> _newSets() => [
  for (final (lang, node) in [('en', '20632:203232'), ('fa', '21056:344')])
    _case(
      'FIG-040 StepWizard',
      node,
      'steps 4 current 2',
      const Size(354, 4),
      // The Master component is the 354 bar block; StepWizard also carries
      // its 24px placement padding, so it gets its 402 screen slot here.
      () => const SizedBox(
        width: 354,
        height: 4,
        child: OverflowBox(
          maxWidth: 402,
          child: StepWizard(elementId: 'parity.wizard', steps: 4, current: 2),
        ),
      ),
      lang: lang,
      bleed: 2,
    ),
  for (final (lang, node) in [('en', '19864:45888'), ('fa', '21032:122445')])
    _case(
      'FIG-055 ReelCard',
      node,
      'default',
      const Size(140, 248),
      () => ReelCard(
        elementId: 'parity.reel',
        poster: _image,
        gameIcon: _image,
        caption: lang == 'fa'
            ? 'Sifu: ۱۲-hit combo without a scratch'
            : 'Sifu: 12-hit combo without a scratch',
        gameName: 'Sifu',
        viewCount: lang == 'fa' ? '۳۱.۲K' : '31.2K',
        onPressed: () {},
      ),
      lang: lang,
    ),
  for (final (lang, node) in [('en', '19864:50100'), ('fa', '21058:43856')])
    _case(
      'FIG-077 GameInfoRow',
      node,
      'featured',
      const Size(370, 78),
      () => GameInfoRow(
        elementId: 'parity.gamerow',
        layout: GameInfoLayout.featured,
        icon: _image,
        name: lang == 'fa' ? 'کلش آو کلنز' : 'Clash of Clans',
        creator: lang == 'fa' ? 'سوپرسل' : 'Supercell',
        actionLabel: 'Play Now',
        caption: lang == 'fa' ? 'رایگان' : 'Free to Play',
        onAction: () {},
      ),
      lang: lang,
    ),
  for (final (lang, node) in [('en', '20229:129995'), ('fa', '21033:135737')])
    _case(
      'FIG-088 SponsoredGameCard',
      node,
      'default',
      const Size(276, 104),
      () => SponsoredGameCard(
        elementId: 'parity.sponsored',
        image: _image,
        title: 'Chess',
        publisher: 'Chess.com',
        rating: lang == 'fa' ? '۴.۹' : '4.9',
        adLabel: 'Sponsored',
        onPressed: () {},
      ),
      lang: lang,
    ),
  for (final (lang, node, h) in [
    ('en', '18526:11871', 270.0),
    ('fa', '21058:289', 282.0),
  ])
    _case(
      'FIG-093 EventOfferCard',
      node,
      'default',
      Size(370, h),
      () => EventOfferCard(
        elementId: 'parity.event',
        image: _image,
        title: _eventTitle,
        description: _eventBody,
        rewardAmount: lang == 'fa' ? '+۱,۵۰۰' : '+1,500',
        // Master FA hides the unit (E-162); the code tag always shows it.
        rewardUnit: lang == 'fa' ? 'امتیاز' : 'pts',
        semanticLabel: _eventTitle,
        onPressed: () {},
      ),
      lang: lang,
    ),
  for (final (lang, node, detailed, h) in [
    ('en', '18451:10177', true, 204.0),
    ('en', '18530:2907', false, 178.0),
    ('fa', '21035:28257', true, 212.0),
    ('fa', '21035:28273', false, 178.0),
  ])
    _case(
      'FIG-068 GameCompactCard',
      node,
      detailed ? 'detailed' : 'default',
      Size(120, h),
      () => GameCompactCard(
        elementId: 'parity.compact',
        appearance: detailed
            ? GameCompactCardAppearance.detailed
            : GameCompactCardAppearance.simple,
        image: _image,
        name: 'Sifu',
        creator: detailed ? 'Kepler Interactive' : null,
        rating: lang == 'fa' ? '۴.۴' : '4.4',
        ratingLabel: 'Rating',
        rewardAmount: lang == 'fa' ? '+۲۵۰' : '+250',
        // Master FA hides the unit (E-162); the code tag always shows it.
        rewardUnit: lang == 'fa' ? 'امتیاز' : 'pts',
        onPressed: () {},
      ),
      lang: lang,
      hug: true,
    ),
];

List<ParityCase> _faTwins() => [
  _case(
    'FIG-044 ListRow',
    '21059:334',
    'chevron + value',
    const Size(374, 83),
    _settings,
    lang: 'fa',
  ),
  _case(
    'FIG-044 ListRow',
    '21059:355',
    'toggle on',
    const Size(374, 83),
    () => _settings(trailing: ListRowTrailing.toggle, toggled: true),
    lang: 'fa',
  ),
  _case(
    'FIG-122 ListRow.badge',
    '21058:74564',
    'menu item',
    const Size(374, 56),
    () => const ListRow(
      elementId: 'parity.menu',
      label: 'Your profile',
      icon: AppIconId.person,
      trailing: ListRowTrailing.badge,
      value: '۳ new',
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-045 DetailsCard',
    '21056:56',
    'base',
    const Size(370, 256),
    () => DetailsCard(
      elementId: 'parity.details',
      rows: _faRows,
      footerLabel: 'Reward',
      footerPrices: [
        _tag('parity.p1', '۲۹۰', 'امتیاز', PriceTagType.points),
        _tag('parity.p2', '۲۰,۰۰۰', 'ریال', PriceTagType.rial),
      ],
      orLabel: 'یا',
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-106 ReceiptCard',
    '21058:72962',
    'base',
    const Size(370, 280),
    () => ReceiptCard(
      elementId: 'parity.receipt',
      rows: _faRows,
      footerLabel: 'Total Price',
      footerPrices: [
        _tag('parity.r1', '۲۹۰', 'سکه', PriceTagType.coins),
        _tag('parity.r2', '۲۹۰', 'امتیاز', PriceTagType.points),
        _tag('parity.r3', '۲۰,۰۰۰', 'ریال', PriceTagType.rial),
      ],
      orLabel: 'یا',
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-046 BottomCta',
    '21056:291',
    'cancel + primary',
    const Size(402, 78),
    () => BottomCta(
      elementId: 'parity.cta',
      secondary: AppButton(
        elementId: 'parity.cta.cancel',
        label: 'Cancel',
        type: AppButtonType.tonal,
        onPressed: () {},
      ),
      primary: AppButton(
        elementId: 'parity.cta.primary',
        label: 'Start 7-day break',
        family: AppButtonFamily.fill,
        // Caller sample paint in this Master instance: Rose/500 fill.
        backgroundColor: productSkin.valuesFor(Brightness.dark).rose500,
        foregroundColor: productSkin
            .valuesFor(Brightness.dark)
            .color('Alpha/White'),
        onPressed: () {},
      ),
    ),
    lang: 'fa',
    backdrop: 23,
  ),
  _case(
    'FIG-123 StatTile',
    '21058:74554',
    'pink',
    const Size(118, 98),
    () => const StatTile(
      elementId: 'parity.stat',
      value: '۷',
      label: 'Invited',
      tone: StatTileTone.pink,
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-127 ChoiceRow',
    '21059:885',
    'default',
    const Size(370, 76),
    () => _choice(false),
    lang: 'fa',
  ),
  _case(
    'FIG-127 ChoiceRow',
    '21059:896',
    'selected',
    const Size(370, 79),
    () => _choice(true),
    lang: 'fa',
  ),
  for (final (node, kind, label, w) in [
    ('21058:74538', VerifyStatusKind.verified, 'تایید شده', 81.0),
    ('21058:74534', VerifyStatusKind.inReview, 'در حال بررسی', 97.0),
  ])
    _case(
      'FIG-128 VerifyStatus',
      node,
      kind.name,
      Size(w, 24),
      () =>
          VerifyStatus(elementId: 'parity.verify', status: kind, label: label),
      lang: 'fa',
      hug: true,
    ),
  _case(
    'FIG-129 AddressSavedCard',
    '21059:949',
    'default (unselected)',
    const Size(370, 146),
    () => const AddressSavedCard(
      elementId: 'parity.address',
      title: 'Home',
      address: 'Tehran, Vanak Sq., Mollasadra St., Sheikh Bahaei St., No. ۲۴',
      detail: 'Plaque ۲۴ · Unit ۷ · Postal code ۱۹۹۱۹-۴۵۶۳۱',
      editLabel: 'Edit',
      icon: SettingsAccountArtwork.addressHome,
      recipient: 'Ardeshir Rashidi · ۰۹۱۲ ۸۲۷ ۹۵۰۳',
      defaultLabel: 'Default',
      usage: AddressCardUsage.unselected,
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-157 SignedInAccountCard',
    '21056:1577',
    'default',
    const Size(362, 68),
    () => SignedInAccountCard(
      elementId: 'parity.signed',
      initial: 'آ',
      label: 'Logging in as',
      identifier: '+۹۸ ۹۱۲ ۸۲۷ ۹۵۰۳',
      changeLabel: 'Change',
      onChange: () {},
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-101 LeaderboardRow',
    '21058:2',
    'default',
    const Size(302, 64),
    () => const LeaderboardRow(
      elementId: 'parity.lb',
      rank: '۲۶',
      avatarLetter: 'K',
      // Caller sample: Master instance avatar is Container/Teal.
      avatarTheme: 1,
      name: 'Kian Rostami',
      points: '۶۳۰',
      pointsUnit: 'امتیاز',
    ),
    lang: 'fa',
  ),
  _case(
    'FIG-063 Countdown',
    '21032:113410',
    'default',
    const Size(338, 50),
    () => Countdown(
      elementId: 'parity.countdown',
      semanticLabel: '0 days 6 hours 47 minutes 49 seconds',
      units: const [
        CountdownUnit(digits: '۰۰', label: 'روز'),
        CountdownUnit(digits: '۰۶', label: 'ساعت'),
        CountdownUnit(digits: '۴۷', label: 'دقیقه'),
        CountdownUnit(digits: '۴۹', label: 'ثانیه'),
      ],
    ),
    lang: 'fa',
    backdrop: 23,
  ),
  _case(
    'FIG-078 GameListRow',
    '21059:107',
    'installed',
    const Size(370, 78),
    () => GameListRow(
      elementId: 'parity.game',
      state: GameListRowState.installed,
      image: _image,
      name: 'Game name',
      studio: 'Studio',
      genre: 'details',
      rating: 'Rating',
      size: 'Size',
      actionLabel: 'Open',
      onAction: () {},
    ),
    lang: 'fa',
  ),
];

void main() {
  parityGroup(
    rendersDir: 'design/figma/2026-12-08_l2-renders',
    baselineName: 'l2b_pixel_baseline',
    cases: [..._newSets(), ..._faTwins()],
  );
}
