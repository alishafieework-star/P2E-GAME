import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/games_data.dart';
import 'package:mygame_p2e/features/games/src/presentation/details/game_about_section.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  final raw = File('tool/fake_backend/fixtures/games/clash_of_clans.json')
      .readAsStringSync()
      .replaceAll('{{media}}', 'https://assets.example.test');

  test('legacy details omit optional features and release notes', () {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final about = data['about'] as Map<String, dynamic>;
    about.remove('features');
    about.remove('release');
    final details = parseGameDetails(jsonEncode(data));
    expect(details.about.features, isEmpty);
    expect(details.about.release, isNull);
  });

  testWidgets('About exposes all four Tour targets and grows at 2× in RTL', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final details = parseGameDetails(raw);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        locale: const Locale('fa'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(402, 874),
            textScaler: TextScaler.linear(2),
          ),
          child: UiIdentityScope(
            routeName: 'game.about',
            child: PageScaffold(
              elementId: 'game.about.page',
              child: GameAboutPageContent(details: details),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final information = find.byKey(const ValueKey('game.about.information'));
    await tester.ensureVisible(information);
    expect(Directionality.of(tester.element(information)), TextDirection.rtl);
    for (final section in [
      'introduction',
      'features',
      'whats-new',
      'information',
    ]) {
      expect(find.byKey(ValueKey('game.about.$section')), findsOneWidget);
    }
    expect(find.text(details.about.features.first), findsOneWidget);
    expect(find.text(details.about.release!.version), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
