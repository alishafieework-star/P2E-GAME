import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:p2e_design_system/design_system.dart';

/// Fixed source-instance glyphs of the Notification settings frame
/// (Figma Master `20689:197692`). Original SVG bytes and paint are kept, like
/// the Settings source artwork; no Fill/Outline pair is invented (D-455).
enum NotificationArtworkId {
  summary('20689:197818'),
  missions('20689:197827'),
  rewards('20689:197841'),
  friends('20689:197855'),
  clan('20689:197869'),
  tournaments('20689:197883'),
  gameUpdates('20689:197897'),
  shop('20689:197909'),
  wallet('20689:197921'),
  sound('20689:197989'),
  vibration('20689:198003'),
  banners('20689:198017'),
  badge('20689:198031'),
  quietHours('20689:198090'),
  pauseAll('20689:198104'),
  push('20689:198159'),
  email('20689:198173'),
  sms('20689:198185'),
  // Inbox row glyphs and button icons, Notifications `20433:181634`.
  inboxStar('20433:181663'),
  inboxSend('20433:181690'),
  inboxPersonAdd('20433:181715'),
  inboxTimer('20433:181741'),
  inboxWallet('20433:181760'),
  inboxTarget('20433:181772'),
  inboxHelp('20433:181784'),
  inboxGiftWhite('I20433:181686;19889:53876'),
  inboxGift('I20433:181646;19862:42704'),
  inboxPersonAddWhite('I20433:181726;18436:1676');

  const NotificationArtworkId(this.figmaNode);
  final String figmaNode;
  String get assetPath => 'assets/icons/system/notifications/$name.svg';
}

class NotificationArtwork extends AppIcon {
  const NotificationArtwork(this.artwork, {super.key});

  final NotificationArtworkId artwork;

  @override
  String get iconId => 'notifications.source.${artwork.name}';
  @override
  AppIcon withStyle(AppIconStyle style) => this;
  @override
  AppIcon forControl(AppIconStyle style) => this;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    artwork.assetPath,
    package: 'p2e_design_system',
    excludeFromSemantics: true,
  );
}
