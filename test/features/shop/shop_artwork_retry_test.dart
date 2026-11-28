import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_artwork_image.dart';
import 'package:p2e_design_system/design_system.dart';

final class _RealHttp extends HttpOverrides {}

void main() {
  testWidgets(
    'failed HTTP artwork retries in the same slot and loads original bytes',
    (tester) async {
      final bytes = File('assets/images/shop/figma/coin_100.png')
          .readAsBytesSync();
      var requests = 0;
      final server = await tester.runAsync(
        () => HttpServer.bind(InternetAddress.loopbackIPv4, 0),
      );
      final client = HttpOverrides.runWithHttpOverrides(
        HttpClient.new,
        _RealHttp(),
      );
      debugNetworkImageHttpClientProvider = () => client;
      addTearDown(() async {
        debugNetworkImageHttpClientProvider = null;
        client.close(force: true);
        await server!.close(force: true);
      });
      server!.listen((request) async {
        requests++;
        if (requests == 1) {
          request.response.statusCode = HttpStatus.serviceUnavailable;
        } else {
          request.response.headers.contentType = ContentType('image', 'png');
          request.response.add(bytes);
        }
        await request.response.close();
      });
      final image = NetworkImage('http://127.0.0.1:${server.port}/coin.png');
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemeFactory.build(
            brightness: Brightness.dark,
            skin: productSkin,
          ),
          home: Center(
            child: SizedBox(
              width: 80,
              height: 80,
              child: ShopArtworkImage(image: image, retryLabel: 'Retry'),
            ),
          ),
        ),
      );
      Future<void> waitFor(bool Function() ready) async {
        for (var i = 0; i < 100 && !ready(); i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump();
        }
        expect(ready(), isTrue);
      }

      await waitFor(() => find.text('Retry').evaluate().isNotEmpty);
      expect(requests, 1);
      final rect = tester.getRect(find.byType(ShopArtworkImage));
      await tester.tap(find.text('Retry'));
      await waitFor(
        () =>
            requests == 2 &&
            find
                .byType(RawImage)
                .evaluate()
                .any((e) => (e.widget as RawImage).image != null),
      );
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsNothing);
      expect(tester.getRect(find.byType(ShopArtworkImage)), rect);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(image.evict);
      debugNetworkImageHttpClientProvider = null;
      client.close(force: true);
      await tester.pump();
    },
  );
}
