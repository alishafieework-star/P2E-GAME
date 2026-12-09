// W5 T3 pixel parity, L2 slice 1 (ADR-DS-10): shared product compositions in
// lib/shared/widgets against read-only Dark Master renders in
// design/figma/2026-12-08_l2-renders/ (get_screenshot, scale 1x). The harness
// is the viewer's (tests are not runtime code; D-019 keeps the viewer
// independent of the product). Regenerate the ratchet baseline with
// `flutter test --dart-define=PARITY_WRITE=true test/figma_parity/l2_master_pixel_test.dart`.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/widgets/bottom_cta.dart';
import 'package:mygame_p2e/shared/widgets/choice_row.dart';
import 'package:mygame_p2e/shared/widgets/countdown.dart';
import 'package:mygame_p2e/shared/widgets/details_card.dart';
import 'package:mygame_p2e/shared/widgets/game_list_row.dart';
import 'package:mygame_p2e/shared/widgets/leaderboard_row.dart';
import 'package:mygame_p2e/shared/widgets/list_row.dart';
import 'package:mygame_p2e/shared/widgets/price_tag.dart';
import 'package:mygame_p2e/shared/widgets/settings_address_card.dart';
import 'package:mygame_p2e/shared/widgets/signed_in_account_card.dart';
import 'package:mygame_p2e/shared/tokens/stat_verify_tokens.dart';
import 'package:mygame_p2e/shared/widgets/stat_tile.dart';
import 'package:mygame_p2e/shared/widgets/verify_status.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';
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

// Product rows sit in scrolling lists: an unbounded-height slot, as there.
Widget _scope(Widget child, {required bool hug}) => UiIdentityScope(
  routeName: 'parity.l2',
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
  bool hug = false,
  int backdrop = 10,
}) => ParityCase(
  family: fig,
  nodeId: node,
  name: name,
  size: size,
  hugWidth: hug,
  backdrop: backdrop,
  width: hug ? null : size.width,
  build: () => _scope(build(), hug: hug),
);

List<DetailsCardRow> get _rows => [
  for (var i = 1; i <= 4; i++)
    DetailsCardRow(
      label: 'Label $i',
      value: 'Value',
      note: 'Value $i Note',
      unit: 'pts',
    ),
  for (var i = 5; i <= 6; i++)
    DetailsCardRow(label: 'Label $i', value: 'Value', unit: 'pts'),
];

PriceTag _tag(String id, String amount, String unit, PriceTagType type) =>
    PriceTag(
      elementId: id,
      amount: amount,
      unit: unit,
      type: type,
      size: PriceTagSize.small,
    );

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

void main() {
  parityGroup(
    rendersDir: 'design/figma/2026-12-08_l2-renders',
    baselineName: 'l2_pixel_baseline',
    cases: [
      _case(
        'FIG-044 ListRow',
        '20686:198681',
        'chevron + value',
        const Size(374, 69),
        _settings,
      ),
      _case(
        'FIG-044 ListRow',
        '20686:198705',
        'toggle on',
        const Size(374, 69),
        () => _settings(trailing: ListRowTrailing.toggle, toggled: true),
      ),
      _case(
        'FIG-122 ListRow.badge',
        '19859:43453',
        'menu item',
        const Size(374, 56),
        () => const ListRow(
          elementId: 'parity.menu',
          label: 'Your profile',
          icon: AppIconId.person,
          trailing: ListRowTrailing.badge,
          value: '3 new',
        ),
      ),
      _case(
        'FIG-045 DetailsCard',
        '20207:2600',
        'base',
        const Size(370, 256),
        () => DetailsCard(
          elementId: 'parity.details',
          rows: _rows,
          footerLabel: 'Reward',
          footerPrices: [
            _tag('parity.p1', '290', 'pts', PriceTagType.points),
            _tag('parity.p2', '20,000', 'IRR', PriceTagType.rial),
          ],
          orLabel: 'or',
        ),
      ),
      _case(
        'FIG-106 ReceiptCard',
        '20278:87',
        'base',
        const Size(370, 278),
        () => ReceiptCard(
          elementId: 'parity.receipt',
          rows: _rows,
          footerLabel: 'Total Price',
          footerPrices: [
            _tag('parity.r1', '290', 'coins', PriceTagType.coins),
            _tag('parity.r2', '290', 'pts', PriceTagType.points),
            _tag('parity.r3', '20,000', 'IRR', PriceTagType.rial),
          ],
          orLabel: 'or',
        ),
      ),
      _case(
        'FIG-046 BottomCta',
        '19856:37751',
        'cancel + primary',
        const Size(402, 78),
        () => BottomCta(
          elementId: 'parity.cta',
          secondary: AppButton(
            elementId: 'parity.cta.cancel',
            label: 'Cancel',
            type: AppButtonType.tonal,
            // Master Tonal now binds Surface Container/High (#262626); the
            // generated Button spec still has #171717 (E-158, waiting for the designer).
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
        backdrop: 23,
      ),
      _case(
        'FIG-123 StatTile',
        '19866:53972',
        'pink',
        const Size(118, 90),
        () => const StatTile(
          elementId: 'parity.stat',
          value: '7',
          label: 'Invited',
          tone: StatTileTone.pink,
        ),
      ),
      _case(
        'FIG-127 ChoiceRow',
        '20604:135',
        'default',
        const Size(370, 72),
        () => _choice(false),
      ),
      _case(
        'FIG-127 ChoiceRow',
        '20604:156',
        'selected',
        const Size(370, 75),
        () => _choice(true),
      ),
      for (final (node, kind, label, w) in [
        ('20604:186', VerifyStatusKind.verified, 'Verified', 74.0),
        ('20604:181', VerifyStatusKind.inReview, 'In review', 79.0),
      ])
        _case(
          'FIG-128 VerifyStatus',
          node,
          kind.name,
          Size(w, 22),
          () => VerifyStatus(
            elementId: 'parity.verify',
            status: kind,
            label: label,
          ),
          hug: true,
        ),
      _case(
        'FIG-129 AddressSavedCard',
        '20604:222',
        'default (unselected)',
        const Size(370, 128),
        () => const AddressSavedCard(
          elementId: 'parity.address',
          title: 'Home',
          address:
              'Tehran, Vanak Sq., Mollasadra St., Sheikh Bahaei St., No. 24',
          detail: 'Plaque 24 · Unit 7 · Postal code 19919-45631',
          editLabel: 'Edit',
          icon: SettingsAccountArtwork.addressHome,
          recipient: 'Ardeshir Rashidi · 0912 827 9503',
          defaultLabel: 'Default',
          usage: AddressCardUsage.unselected,
        ),
      ),
      _case(
        'FIG-157 SignedInAccountCard',
        '19866:52143',
        'default',
        const Size(362, 68),
        () => SignedInAccountCard(
          elementId: 'parity.signed',
          initial: 'A',
          label: 'Logging in as',
          identifier: '+98 912 827 9503',
          changeLabel: 'Change',
          onChange: () {},
        ),
      ),
      _case(
        'FIG-101 LeaderboardRow',
        '19864:42716',
        'default',
        const Size(302, 64),
        () => const LeaderboardRow(
          elementId: 'parity.lb',
          rank: '26',
          avatarLetter: 'K',
          // Caller sample: Master instance avatar is Container/Teal.
          avatarTheme: 1,
          name: 'Kian Rostami',
          points: '630',
          pointsUnit: 'pts',
        ),
      ),
      _case(
        'FIG-063 Countdown',
        '20119:704',
        'default',
        const Size(338, 48),
        () => Countdown(
          elementId: 'parity.countdown',
          semanticLabel: '0 days 6 hours 47 minutes 49 seconds',
          units: const [
            CountdownUnit(digits: '00', label: 'Day'),
            CountdownUnit(digits: '06', label: 'Hour'),
            CountdownUnit(digits: '47', label: 'Minute'),
            CountdownUnit(digits: '49', label: 'Second'),
          ],
        ),
        backdrop: 23,
      ),
      _case(
        'FIG-029 PriceTag',
        '20078:345',
        'points small pill',
        const Size(87, 24),
        () => const PriceTag(
          elementId: 'parity.tag',
          amount: '+1,000',
          unit: 'pts',
          size: PriceTagSize.small,
        ),
        hug: true,
      ),
      _case(
        'FIG-029 PriceTag',
        '20288:91913',
        'coins medium pill',
        const Size(115, 28),
        () => const PriceTag(
          elementId: 'parity.tag',
          amount: '+1,000',
          unit: 'coins',
          type: PriceTagType.coins,
        ),
        hug: true,
      ),
      _case(
        'FIG-078 GameListRow',
        '19914:351',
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
      ),
    ],
  );
}
