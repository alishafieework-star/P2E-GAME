import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/platform/dev_fake_stack.dart';

final class _RealHttp extends HttpOverrides {}

void main() {
  test('every catalog coin URL serves the original Figma PNG bytes over HTTP', () async {
    Future<ByteData?> asset(String key) async {
      final file = File(key);
      return file.existsSync()
          ? ByteData.sublistView(await file.readAsBytes())
          : null;
    }

    final media = await bindDevMediaServer(loadAsset: asset, port: 0);
    final api = await bindDevApiServer(
      loadAsset: asset,
      port: 0,
      mediaBase: 'http://127.0.0.1:${media.port}',
    );
    final client = HttpOverrides.runWithHttpOverrides(
      HttpClient.new,
      _RealHttp(),
    );
    addTearDown(() async {
      client.close(force: true);
      await api.close(force: true);
      await media.close(force: true);
    });
    final response = await (await client.getUrl(
      Uri.parse('http://127.0.0.1:${api.port}/v1/shop/catalog'),
    )).close();
    final payload = jsonDecode(
      await utf8.decoder.bind(response).join(),
    ) as Map<String, dynamic>;
    expect(payload['coins'], hasLength(6));
    expect(payload['navigationBadgeCount'], 2);
    expect(payload['banners'], hasLength(4));
    expect(payload['prizes'], hasLength(4));
    expect(payload['coinPresentation'], 'inline');
    expect(payload['modules'], [
      'discount',
      'coins',
      'packages',
      'prizePromo',
      'prizes',
      'vouchers',
    ]);
    final entries = [
      ...payload['coins'] as List,
      ...payload['prizes'] as List,
      ...payload['banners'] as List,
      for (final prize in payload['prizes'] as List) ...[
        if (prize['detailImageUrl'] != null)
          {'imageUrl': prize['detailImageUrl']},
        for (final media in prize['media'] as List) ...[
          if (media['kind'] == 'image') {'imageUrl': media['url']},
          if (media['posterUrl'] != null) {'imageUrl': media['posterUrl']},
        ],
      ],
    ];
    for (final coin in entries) {
      final picture = await (await client.getUrl(
        Uri.parse(coin['imageUrl'] as String),
      )).close();
      expect(picture.statusCode, 200);
      expect(picture.headers.contentType?.mimeType, 'image/png');
      final bytes = await picture.fold<List<int>>(
        [],
        (result, chunk) => result..addAll(chunk),
      );
      expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      expect(
        bytes,
        File(
          'assets/images/shop/figma/${Uri.parse(coin['imageUrl'] as String).pathSegments.last}',
        ).readAsBytesSync(),
      );
    }
  });
}
