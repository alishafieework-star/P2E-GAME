import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_games_list.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

class _SignedIn extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

class _Gateway implements AccountMenuGateway {
  _Gateway(this.data);
  final AccountMenuData data;
  @override
  Future<AccountMenuData> load() async => data;
  @override
  Future<AccountMenuData> save(AccountMenuData values) async => values;
}

AccountMenuData _data({
  List<String> order = const ['installed', 'bookmarked'],
  int count = 1,
}) => {
  'librarySections': order,
  'installed': [
    for (var index = 0; index < count; index++)
      <String, Object?>{
        'id': 'clash-$index',
        'title': index == 0 ? 'Clash of Clans' : 'Another game $index',
        'category': 'Strategy',
        'artwork': 'assets/images/account_menu/clash_of_clans.jpeg',
        'rating': 4.5,
        'sizeMb': 573,
        'launchKind': 'native',
        'launchTarget': 'clash_native',
        'packageName': 'com.supercell.clashofclans',
      },
  ],
  'bookmarked': [],
};

Future<void> _open(
  WidgetTester tester, {
  double width = 402,
  double scale = 1,
  bool persian = false,
  required AccountMenuData data,
  required ValueChanged<String> launch,
}) async {
  tester.view.physicalSize = Size(width, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(_SignedIn.new),
        accountMenuGatewayProvider.overrideWithValue(_Gateway(data)),
        accountInstalledPackageProvider.overrideWith(
          (ref, package) async => true,
        ),
        accountGameLaunchProvider.overrideWithValue(
          (target, kind) async => launch('$kind:$target'),
        ),
      ],
      child: MaterialApp(
        locale: Locale(persian ? 'fa' : 'en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppThemeFactory.build(
          brightness: Brightness.dark,
          skin: productSkin,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: const EdgeInsets.only(top: 54, bottom: 12),
            viewPadding: const EdgeInsets.only(top: 54, bottom: 12),
          ),
          child: child!,
        ),
        home: const UiIdentityScope(
          routeName: 'account.games.fixture',
          child: RepaintBoundary(
            key: ValueKey('games.capture'),
            child: AccountDestinationScreen(AccountDestination.games),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (find.byType(ProfileGameRow).evaluate().isNotEmpty) {
    final context = tester.element(find.byType(ProfileGameRow).first);
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/account_menu/clash_of_clans.jpeg'),
        context,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<RawImage>(
            find.descendant(
              of: find.byType(ProfileGameRow).first,
              matching: find.byType(RawImage),
            ),
          )
          .image,
      isNotNull,
    );
  }
}

void main() {
  for (final width in [402.0, 320.0]) {
    for (final persian in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final name =
            'my-games-${persian ? 'fa' : 'en'}-${width.toInt()}-${scale.toInt()}x';
        testWidgets('actual library source body and launch $name', (
          tester,
        ) async {
          final launches = <String>[];
          await _open(
            tester,
            width: width,
            persian: persian,
            scale: scale,
            data: _data(),
            launch: launches.add,
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(ProfileGamesList), findsOneWidget);
          expect(find.byType(ProfileGameRow), findsOneWidget);
          if (width == 320 && scale == 2) {
            expect(
              tester.getSize(find.text('Clash of Clans')).height,
              lessThanOrEqualTo(80),
            );
          }
          Map<String, List<double>>? sourceGeometry;
          if (!persian && scale == 1 && width == 402) {
            final game = find.byType(ProfileGameRow);
            expect(tester.getRect(game), const Rect.fromLTWH(16, 246, 370, 88));
            final rating = tester.getRect(find.text('4.5'));
            final star = tester.getRect(
              find.descendant(
                of: game,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is AssetAppIcon && widget.id == AppIconId.star,
                ),
              ),
            );
            expect(star.left - rating.right, closeTo(2, 0.01));
            expect(star.center.dy, closeTo(rating.center.dy, 0.01));
            final size = tester.getRect(find.text('573 MB'));
            final sizeSeparator = tester.getRect(find.text('·').last);
            expect(sizeSeparator.left - star.right, closeTo(4, 0.01));
            expect(size.left - sizeSeparator.right, closeTo(4, 0.01));
            const instruction =
                'Use the bookmark button on any game page to keep it here.';
            final hint = find.text(instruction);
            expect(tester.getRect(hint), const Rect.fromLTWH(72, 412, 262, 40));
            final paragraph = tester.renderObject<RenderParagraph>(hint);
            final endOfFirstLine = instruction.indexOf('any');
            final startOfSecondLine = instruction.indexOf('game');
            final any = paragraph
                .getBoxesForSelection(
                  TextSelection(
                    baseOffset: endOfFirstLine,
                    extentOffset: endOfFirstLine + 3,
                  ),
                )
                .single;
            final gameWord = paragraph
                .getBoxesForSelection(
                  TextSelection(
                    baseOffset: startOfSecondLine,
                    extentOffset: startOfSecondLine + 4,
                  ),
                )
                .single;
            expect(gameWord.top - any.top, closeTo(20, 0.01));
            sourceGeometry = {
              for (final (label, rect) in [
                ('gameRow', tester.getRect(game)),
                ('category', tester.getRect(find.text('Strategy'))),
                ('rating', rating),
                ('ratingStar', star),
                ('sizeSeparator', sizeSeparator),
                ('size', size),
                ('bookmarkHint', tester.getRect(hint)),
              ])
                label: [rect.left, rect.top, rect.width, rect.height],
            };
          }
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('games.capture')),
            name,
            configuration: {
              'locale': persian ? 'fa' : 'en',
              'textScale': scale,
              'sourceFrame': '23168:224956',
              'scope':
                  'actual My games destination with reference safe-area insets',
              'runtimeGeometry': ?sourceGeometry,
              'incomplete': [
                'P03-SVG-04 original unread artwork',
                'system status and navigation indicators',
                'full-frame raster acceptance',
              ],
            },
          );
          final row = tester.widget<ProfileGameRow>(
            find.byType(ProfileGameRow),
          );
          final action = find.descendant(
            of: find.byType(ProfileGameRow),
            matching: find.text(row.game.action),
          );
          await tester.ensureVisible(action);
          await tester.tap(action);
          await tester.pumpAndSettle();
          expect(launches, ['native:clash_native']);
          expect(tester.takeException(), isNull);

          if (width == 320 && scale == 2) {
            final strings = AppLocalizations.of(
              tester.element(find.byType(ProfileGamesList)),
            );
            final hint = find.text(strings.accountGamesBookmarkHintV2);
            await tester.ensureVisible(hint);
            await tester.pumpAndSettle();
            final bounds = tester.getRect(hint);
            expect(bounds.top, greaterThanOrEqualTo(118));
            expect(bounds.bottom, lessThanOrEqualTo(862));
            await captureProductEvidence(
              tester,
              find.byKey(const ValueKey('games.capture')),
              '$name-bookmarks-scrolled',
              configuration: {
                'locale': persian ? 'fa' : 'en',
                'textScale': scale,
                'scope': 'complete bookmark hint after scrolling',
              },
            );
          }
        });
      }
    }
  }

  testWidgets('server order, omission and variable game count', (tester) async {
    await _open(
      tester,
      data: _data(order: const ['bookmarked', 'installed'], count: 7),
      launch: (_) {},
    );
    expect(
      tester.getTopLeft(find.text('Bookmarks')).dy,
      lessThan(tester.getTopLeft(find.text('Installed').first).dy),
    );
    expect(find.byType(ProfileGameRow), findsNWidgets(7));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await _open(
      tester,
      data: _data(order: const [], count: 7),
      launch: (_) {},
    );
    expect(find.byType(ProfileGameRow), findsNothing);
  });

  testWidgets('missing launch kind never enables a native launch', (
    tester,
  ) async {
    final data = _data();
    ((data['installed'] as List).first as Map<String, Object?>)['launchKind'] =
        null;
    await _open(tester, data: data, launch: (_) => fail('Invalid launch'));
    expect(
      tester.widget<ProfileGameRow>(find.byType(ProfileGameRow)).game.onOpen,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-out removes the previous account library', (tester) async {
    await _open(tester, data: _data(), launch: (_) {});
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AccountDestinationScreen)),
    );
    container
        .read(sessionControllerProvider.notifier)
        .update(SessionStatus.signedOut);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileGameRow), findsNothing);
    expect(find.text('Clash of Clans'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty server lists render no fabricated game', (tester) async {
    await _open(
      tester,
      data: _data(count: 0),
      launch: (_) => fail('Empty launch'),
    );
    expect(find.byType(ProfileGameRow), findsNothing);
    expect(find.text('Bookmarks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
