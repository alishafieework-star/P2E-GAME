import 'dart:convert';

import 'package:image/image.dart' as image;
import 'package:qr/qr.dart';

/// Development catalog data. The QR actually encodes the issued link and
/// leaves a four-module quiet zone. The client receives a ready-to-use PNG.
Map<String, Object?> inviteFixture(String code, {required bool alternate}) {
  final link = Uri.https('example.com', '/i/$code').toString();
  final matrix = QrImage(QrCode(3, QrErrorCorrectLevel.M)..addData(link));
  const quiet = 4;
  const module = 12;
  final size = (matrix.moduleCount + quiet * 2) * module;
  final raster = image.Image(width: size, height: size)
    ..clear(image.ColorRgb8(255, 255, 255));
  final ink = image.ColorRgb8(10, 10, 10);
  final white = image.ColorRgb8(255, 255, 255);
  final far = matrix.moduleCount - 7;
  final finders = [(0, 0), (far, 0), (0, far)];
  for (final (x, y) in finders) {
    for (final (inset, edge, color) in [
      (0, 7, ink),
      (1, 5, white),
      (2, 3, ink),
    ]) {
      final left = (x + inset + quiet) * module;
      final top = (y + inset + quiet) * module;
      image.fillRect(
        raster,
        x1: left,
        y1: top,
        x2: left + edge * module - 1,
        y2: top + edge * module - 1,
        color: color,
        radius: edge * module / 5,
      );
    }
  }
  for (var y = 0; y < matrix.moduleCount; y++) {
    for (var x = 0; x < matrix.moduleCount; x++) {
      if (!matrix.isDark(y, x)) continue;
      if (finders.any(
        (origin) =>
            x >= origin.$1 &&
            x < origin.$1 + 7 &&
            y >= origin.$2 &&
            y < origin.$2 + 7,
      )) {
        continue;
      }
      final startX = (x + quiet) * module;
      final startY = (y + quiet) * module;
      image.fillCircle(
        raster,
        x: startX + module ~/ 2,
        y: startY + module ~/ 2,
        radius: module ~/ 2 - 1,
        color: ink,
        antialias: true,
      );
    }
  }

  return {
    'inviteCode': code,
    'inviteLink': link,
    'inviteQrPng': base64Encode(image.encodePng(raster)),
    'inviteSections': alternate
        ? ['invite', 'activity', 'stats', 'instructions']
        : ['invite', 'stats', 'rewards', 'activity', 'instructions'],
    'invited': alternate ? 1 : 12,
    'inviteJoined': alternate ? 0 : 8,
    'inviteEarned': alternate ? 0 : 2600,
    'inviteRewardsV2': [
      {
        'kind': 'signup',
        'label': 'Friend signs up',
        'detail': 'After they verify their phone',
        'amount': 200,
        'unit': 'points',
      },
      {
        'kind': 'mission',
        'label': 'Friend finishes a mission',
        'detail': 'Their first mission, any game',
        'amount': 200,
        'unit': 'points',
      },
      {
        'kind': 'milestone',
        'label': '3 friends joined',
        'detail': 'Unlocked',
        'amount': 50,
        'unit': 'coins',
      },
      {
        'kind': 'milestone',
        'label': '5 friends joined',
        'detail': 'Unlocked',
        'amount': 100,
        'unit': 'coins',
      },
      {
        'kind': 'badge',
        'label': '10 friends joined',
        'detail': 'Recruiter badge · 8 of 10',
        'amount': 250,
        'unit': 'coins',
      },
    ],
    'inviteActivityV2': [
      if (!alternate) ...[
        {
          'kind': 'person',
          'label': 'sara.m',
          'detail': 'Finished her first mission',
          'amount': 200,
          'unit': 'points',
        },
        {
          'kind': 'person',
          'label': 'reza_k',
          'detail': 'Joined 2 days ago',
          'amount': 200,
          'unit': 'points',
        },
      ],
      {
        'kind': 'pending',
        'label': 'nima.gh',
        'detail': 'Link opened, not joined yet',
      },
    ],
    'inviteRewardNote': 'Your friend gets 100 points to start. Rewards are capped at 50 friends a month.',
    'invitePolicyNote':
        'Duplicate or fake accounts are removed and their rewards reversed.',
    'inviteInstructions': [
      {
        'title': 'Share your link or QR',
        'detail': 'In a chat, a story or face to face.',
      },
      {
        'title': 'Your friend signs up',
        'detail': 'They verify their phone number to count.',
      },
      {
        'title': 'You both earn',
        'detail': 'You get points, they get a head start.',
      },
    ],
  };
}
