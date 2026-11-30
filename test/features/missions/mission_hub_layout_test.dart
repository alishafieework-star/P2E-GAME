import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_api.dart';
import 'package:mygame_p2e/features/missions/src/data/missions_codec.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final locale in ['en', 'fa']) {
      for (final scale in [1.0, 2.0]) {
        for (final width in [402.0, 700.0, 900.0]) {
          testWidgets(
            'Hub server page scrolls through every module $brightness $locale ${scale}x width=$width',
            (tester) async {
              final response = await DevMissionsApi.handle(
                MissionsApiRequest(
                  method: 'GET',
                  path: '/v1/missions/page',
                  accountKey: 'layout-$brightness-$locale-$scale-$width',
                  mediaBase: 'https://media.example',
                ),
              );
              final page = MissionCodec.page(
                jsonDecode(response.body) as Map<String, dynamic>,
              );
              tester.view.physicalSize = Size(width, 874);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    missionPageProvider('mission')
                        .overrideWith((ref) async => page),
                    balanceProvider.overrideWith(
                      (ref) async => Balance(
                        points: page.wallet.points,
                        coins: page.wallet.coins,
                      ),
                    ),
                    profileProvider.overrideWith(
                      (ref) async => const Profile(displayName: 'A'),
                    ),
                  ],
                  child: MaterialApp(
                    theme: AppThemeFactory.build(
                      brightness: brightness,
                      skin: productSkin,
                    ),
                    locale: Locale(locale),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    home: UiIdentityScope(
                      routeName: 'test.hub',
                      child: Builder(
                        builder: (context) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            textScaler: TextScaler.linear(scale),
                            disableAnimations: true,
                          ),
                          child: const MissionScreen(),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pump();
              await tester.pump(const Duration(seconds: 1));
              expect(tester.takeException(), isNull);
              final vertical = find
                  .byWidgetPredicate(
                    (widget) =>
                        widget is Scrollable &&
                        widget.axisDirection == AxisDirection.down,
                  )
                  .first;
              await tester.scrollUntilVisible(
                find.text('Instagram'),
                300,
                scrollable: vertical,
              );
              await tester.pump();
              expect(find.text('Instagram'), findsOneWidget);
              expect(tester.takeException(), isNull);
              final position = tester.state<ScrollableState>(vertical).position;
              expect(position.maxScrollExtent, greaterThan(0));
              position.jumpTo(0);
              await tester.pump();
              expect(find.text('Sponsored quest'), findsOneWidget);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  }
}
