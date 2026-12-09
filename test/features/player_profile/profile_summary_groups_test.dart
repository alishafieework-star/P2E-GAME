import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/features/player_profile/src/domain/account_profile_summary_data.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_profile_body.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/widgets/profile_summary_group.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../support/product_capture.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_artwork.g.dart';

Future<AccountMenuData> _source() async {
  final response = await DevMissionsApi.handle(
    const MissionsApiRequest(
      method: 'GET',
      path: '/v1/missions/account-menu',
      accountKey: 'profile-groups',
    ),
  );
  expect(response.status, 200);
  final data = Map<String, Object?>.from(jsonDecode(response.body) as Map);
  data['profileSections'] = ['achievements', 'account'];
  return data;
}

Future<void> _mount(
  WidgetTester tester,
  AccountMenuData data, {
  double width = 402,
  double scale = 1,
  bool persian = false,
  ValueChanged<AccountDestination>? open,
}) async {
  tester.view.physicalSize = Size(width, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(persian ? 'fa' : 'en'),
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => MediaQuery(
        data: MediaQueryData(
          size: Size(width, 1800),
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: UiIdentityScope(
          routeName: 'profile.summary.fixture',
          child: SingleChildScrollView(
            child: RepaintBoundary(
              key: const ValueKey('profile.summary.capture'),
              child: Builder(
                builder: (context) => ColoredBox(
                  color: SkinTheme.of(context)
                      .valuesFor(Brightness.dark)
                      .surfaceBase,
                  child: AccountProfileBody(
                    data: data,
                    summary: AccountProfileSummaryData.from(data),
                    profile: null,
                    balance: null,
                    open: open ?? (_) {},
                    onGame: (_) {},
                    buildGame: null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('summary contract preserves independent counts and rejects invalid composition', () {
    final summary = AccountProfileSummaryData.from({
      'profileAccountRows': ['settings', 'games'],
      'profileAchievementRows': ['next', 'earned'],
      'installedGameCount': 120,
      'achievementCount': 11,
      'achievementTotal': 44,
      'achievementProgress': .25,
      'installed': <Object?>[],
    });
    expect(summary.accountRows, ['settings', 'games']);
    expect(summary.installed, 120);
    expect(summary.progress, .25);
    expect(() => summary.accountRows.add('privacy'), throwsUnsupportedError);
    expect(AccountProfileSummaryData.from({}).accountRows, isEmpty);
    expect(AccountProfileSummaryData.from({}).earned, isNull);
    for (final data in <AccountMenuData>[
      {
        'profileAccountRows': ['privacy', 'privacy'],
      },
      {
        'profileAchievementRows': ['unknown'],
      },
      {'installedGameCount': -1},
      {'achievementProgress': double.nan},
      {'nextAchievement': 7},
    ]) {
      expect(() => AccountProfileSummaryData.from(data), throwsFormatException);
    }
  });

  for (final width in [402.0, 320.0]) {
    for (final persian in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final name =
            'profile-summary-${persian ? 'fa' : 'en'}-${width.toInt()}-${scale.toInt()}x';
        testWidgets('source groups and readable text $name', (tester) async {
          await _mount(
            tester,
            await _source(),
            width: width,
            scale: scale,
            persian: persian,
          );
          expect(find.byType(ProfileSummaryRow), findsNWidgets(6));
          expect(tester.takeException(), isNull);
          final privacy = tester.widget<ProfileSummaryRow>(
            find.byKey(const ValueKey('profile.account.privacy')),
          );
          expect(privacy.entry.onPressed, isNotNull);
          expect(privacy.entry.icon?.iconId, 'account.source.profilePrivacy');
          final walletSvg = find.descendant(
            of: find.byKey(const ValueKey('profile.account.wallet')),
            matching: find.byType(SvgPicture),
          );
          final wallet = tester.widget<SvgPicture>(walletSvg.first);
          expect(wallet.bytesLoader, isA<SvgAssetLoader>());
          expect(
            (wallet.bytesLoader as SvgAssetLoader).assetName,
            SettingsAccountArtwork.wallet.assetPath,
          );
          expect(tester.getSize(walletSvg.first), const Size.square(24));
          expect(
            wallet.colorFilter,
            ColorFilter.mode(productSkin.dark.onSurfaceBase, BlendMode.srcIn),
          );
          if (width == 402 && scale == 1 && !persian) {
            expect(
              tester
                  .getSize(
                    find.byKey(const ValueKey('profile.achievements.earned')),
                  )
                  .height,
              68,
            );
            expect(
              tester
                  .getSize(find.byKey(const ValueKey('profile.account.games')))
                  .width,
              370,
            );
            expect(
              tester
                  .getSize(
                    find.byKey(const ValueKey('profile.account.settings')),
                  )
                  .height,
              56,
            );
            expect(find.text('25%'), findsOneWidget);
            expect(find.text('1 installed'), findsOneWidget);
          }
          await captureProductEvidence(
            tester,
            find.byKey(const ValueKey('profile.summary.capture')),
            name,
            configuration: {
              'source': '23168:224447/224459 in224346',
              'locale': persian ? 'fa' : 'en',
              'textScale': scale,
              'sourceAppearanceReference':
                  !persian && scale == 1 && width == 402,
              'incomplete': ['text raster review'],
              'data': 'authenticated development payload; USD12.00 intentionally varies from source IRR sample',
            },
          );
        });
      }
    }
  }

  testWidgets(
    'row actions use real destination callbacks including Phase06 privacy',
    (tester) async {
      final opened = <AccountDestination>[];
      await _mount(tester, await _source(), open: opened.add);
      for (final kind in [
        'earned',
        'next',
        'games',
        'wallet',
        'privacy',
        'settings',
      ]) {
        final group = kind == 'earned' || kind == 'next'
            ? 'achievements'
            : 'account';
        final row = find.byKey(ValueKey('profile.$group.$kind'));
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pumpAndSettle();
      }
      expect(opened, [
        AccountDestination.achievements,
        AccountDestination.achievements,
        AccountDestination.games,
        AccountDestination.wallet,
        AccountDestination.privacy,
        AccountDestination.settings,
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'server order and presence are honored without inserting missing rows',
    (tester) async {
      final data = await _source();
      data['profileAccountRows'] = ['settings', 'privacy'];
      data['profileAchievementRows'] = <String>[];
      await _mount(tester, data);
      expect(find.byType(ProfileSummaryRow), findsNWidgets(2));
      expect(
        tester
            .getTopLeft(find.byKey(const ValueKey('profile.account.settings')))
            .dy,
        lessThan(
          tester
              .getTopLeft(find.byKey(const ValueKey('profile.account.privacy')))
              .dy,
        ),
      );
      final context = tester.element(find.byType(AccountProfileBody));
      expect(
        find.text(AppLocalizations.of(context).accountFlowEmpty),
        findsOneWidget,
      );
      expect(find.text('25%'), findsNothing);
      expect(find.byKey(const ValueKey('profile.account.games')), findsNothing);
    },
  );
}
