import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/missions/missions_data.dart';
import 'package:mygame_p2e/features/player_profile/player_profile.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/profile/profile.dart';
import 'package:mygame_p2e/shared/session/session.dart';
import 'package:p2e_design_system/design_system.dart';

class _SignedInSession extends SessionController {
  @override
  SessionStatus build() => SessionStatus.signedIn;
}

void main() {
  for (final (size, locale, brightness, scale) in [
    (const Size(402, 874), const Locale('en'), Brightness.dark, 1.0),
    (const Size(402, 874), const Locale('fa'), Brightness.dark, 1.0),
    (const Size(320, 640), const Locale('fa'), Brightness.dark, 2.0),
    (const Size(320, 640), const Locale('fa'), Brightness.light, 2.0),
    (const Size(744, 1133), const Locale('en'), Brightness.light, 1.0),
  ]) {
    for (final destination in AccountDestination.values) {
      testWidgets(
        '${destination.slug} fits $locale $brightness at ${size.width}px and ${scale}x',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sessionControllerProvider.overrideWith(_SignedInSession.new),
                accountMenuDataProvider.overrideWith((_) async {
                  if (destination == AccountDestination.settings ||
                      destination == AccountDestination.security ||
                      destination == AccountDestination.devices ||
                      destination == AccountDestination.twoStep ||
                      destination == AccountDestination.privacy ||
                      destination == AccountDestination.addresses ||
                      destination == AccountDestination.addressManual ||
                      destination == AccountDestination.addressDetails ||
                      destination == AccountDestination.addressMap ||
                      destination == AccountDestination.linked) {
                    final response = await DevMissionsApi.handle(
                      MissionsApiRequest(
                        method: 'GET',
                        path: '/v1/missions/account-menu',
                        accountKey: 'settings-layout-test',
                        accountUsername: 'layout_player',
                      ),
                    );
                    expect(response.status, 200);
                    return jsonDecode(response.body) as AccountMenuData;
                  }
                  return const {
                    'displayName': 'Player',
                    'walletMinor': 1200,
                    'walletCurrency': 'USD',
                    'contact': '+1 202 555 0147',
                    'usernameVerified': true,
                    'username': 'example_player',
                    'discoverableByUsername': true,
                    'librarySections': ['installed', 'bookmarked'],
                    'topUpAmounts': [1000, 2000, 5000, 10000],
                    'playLimits': [0, 1, 2, 4],
                    'spendingLimits': [0, 100000, 250000, 500000],
                    'breakDurations': [1, 7, 30],
                    'signInAlerts': true,
                    'twoStepVerification': true,
                    'breakReminders': false,
                    'nightMode': false,
                    'inviteCode': 'MG-ARDE-7Q',
                    'inviteLink': 'https://example.com/i/MG-ARDE-7Q',
                    'inviteSections': ['invite', 'stats'],
                    'inviteMilestones': [
                      {'target': 5, 'progress': 4, 'reward': 'یک ماه اشتراک'},
                    ],
                    'installed': [
                      {
                        'id': 'clash_of_clans',
                        'title': 'Clash of Clans',
                        'category': 'استراتژی',
                        'sizeMb': 573,
                        'rating': 4.5,
                      },
                    ],
                    'paymentMethods': [
                      {
                        'kind': 'card',
                        'identifier': '•••• 9393',
                        'primary': true,
                      },
                    ],
                    'walletActivity': [
                      {'kind': 'topup', 'method': 'card', 'minor': 1000},
                    ],
                  };
                }),
                profileProvider.overrideWith(
                  (_) async => const Profile(
                    displayName: 'Player',
                    username: 'example_player',
                  ),
                ),
              ],
              child: MaterialApp(
                locale: locale,
                theme: AppThemeFactory.build(
                  brightness: brightness,
                  skin: productSkin,
                ),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: UiIdentityScope(
                  routeName: 'account.${destination.slug}',
                  child: AccountDestinationScreen(destination),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(AccountDestinationScreen), findsOneWidget);
          final identities = tester.widgetList<ElementIdentity>(
            find.byType(ElementIdentity),
          );
          if (!destination.sheet &&
              brightness == Brightness.dark &&
              destination != AccountDestination.addressMap) {
            final bar = identities.firstWhere(
              (item) => item.elementId == 'account.${destination.slug}.app-bar',
            );
            final sourceBar = switch (destination) {
              AccountDestination.profile ||
              AccountDestination.edit ||
              AccountDestination.games ||
              AccountDestination.achievements ||
              AccountDestination.invite => '23168:224890',
              AccountDestination.settings => '23168:227742',
              AccountDestination.security => '23168:226187',
              AccountDestination.language => '23168:229456',
              AccountDestination.devices => '23168:228263',
              AccountDestination.appearance => '23168:229428',
              AccountDestination.sound => '23168:227806',
              AccountDestination.dataStorage => '23168:228014',
              AccountDestination.storageUsage => '23168:228102',
              AccountDestination.responsible => '23168:228802',
              AccountDestination.deleteReason => '23168:229197',
              AccountDestination.deleteConfirm => '23168:229229',
              AccountDestination.deleteCode => '23168:229250',
              AccountDestination.twoStep => '23168:228391',
              AccountDestination.privacy => '23168:228571',
              AccountDestination.linked => '23168:226218',
              AccountDestination.addresses => '23168:227318',
              AccountDestination.addressManual => '23168:227391',
              AccountDestination.addressDetails => '23168:227360',
              _ => null,
            };
            // Master Back App Bar: EN 18618:13169, FA twin 21035:142.
            // D-409: every account bar is the Master instance; sourceBar
            // only marks pages that carry the Notifications trailing.
            expect(
              bar.variantId,
              locale.languageCode == 'fa' ? '21035:142' : '18618:13169',
            );
            if (sourceBar != null &&
                destination != AccountDestination.deleteCode) {
              final bell = identities.firstWhere(
                (item) =>
                    item.elementId ==
                    'account.${destination.slug}.app-bar.notifications',
              );
              // D-457: the Settings bell opens the inbox on pages that pass it.
              // D-457: bars built by the generic host open the inbox; pages with
              // their own bars are wired in N5.
              expect(
                bell.variants['enabled'],
                const {
                      'address-details',
                      'address-manual',
                      'addresses',
                      'data-storage',
                      'delete-confirm',
                      'delete-reason',
                      'linked-accounts',
                      'storage-usage',
                    }.contains(destination.slug)
                    ? 'false'
                    : 'true',
              );
            }
          }
          switch (destination) {
            case AccountDestination.edit:
              final username = identities.firstWhere(
                (item) => item.elementId == 'account.edit.username',
              );
              if (brightness == Brightness.dark) {
                // D-417: Master Base Label Text Field, State=Success.
                expect(
                  username.variantId,
                  locale.languageCode == 'fa' ? '21056:1467' : '18994:23782',
                );
                final field =
                    (username.resolved['field'] as Map)['value'] as Map;
                expect(field['readOnly'], isTrue);
              } else {
                expect(username.variants['state'], 'success');
                final field =
                    (username.resolved['field'] as Map)['value'] as Map;
                expect(field['basisVariantId'], isNotNull);
                expect(field['readOnly'], isTrue);
              }
            case AccountDestination.topUp:
            case AccountDestination.changePassword:
              final confirm = tester
                  .widgetList<AppButton>(find.byType(AppButton))
                  .firstWhere(
                    (item) =>
                        item.elementId ==
                        (destination == AccountDestination.changePassword &&
                                brightness == Brightness.dark
                            ? 'account.password.continue'
                            : 'account.${destination.slug}.confirm'),
                  );
              expect(confirm.onPressed, isNull);
            case AccountDestination.deleteAccount:
              if (brightness == Brightness.dark) {
                final confirm = tester
                    .widgetList<AppButton>(find.byType(AppButton))
                    .singleWhere(
                      (item) =>
                          item.elementId == 'account.deletion.intro.primary',
                    );
                expect(confirm.onPressed, isNull);
              } else {
                expect(
                  find.byWidgetPredicate(
                    (w) =>
                        w is AppButton &&
                        w.elementId == 'account.delete-account.confirm',
                  ),
                  findsNothing,
                );
              }
            case AccountDestination.wallet:
              expect(find.textContaining('9393'), findsOneWidget);
            case AccountDestination.games:
              expect(find.text('Clash of Clans'), findsOneWidget);
            case AccountDestination.invite:
              if (brightness == Brightness.dark) {
                expect(find.text('example.com/i/MG-ARDE-7Q'), findsOneWidget);
                expect(find.byType(LinearProgressIndicator), findsNothing);
              } else {
                expect(find.text('MG-ARDE-7Q'), findsOneWidget);
                expect(find.byType(LinearProgressIndicator), findsOneWidget);
              }
            default:
              break;
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final locale in [const Locale('en'), const Locale('fa')]) {
    for (final brightness in Brightness.values) {
      testWidgets('Account fits 320px at 2x in $locale $brightness', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              accountMenuDataProvider.overrideWith(
                (_) async => const {'username': 'long_player_account_name'},
              ),
              profileProvider.overrideWith(
                (_) async => const Profile(
                  displayName: 'Player',
                  username: 'long_player_account_name',
                ),
              ),
              balanceProvider.overrideWith(
                (_) async => throw StateError('Balance unavailable'),
              ),
            ],
            child: MaterialApp(
              locale: locale,
              theme: AppThemeFactory.build(
                brightness: brightness,
                skin: productSkin,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(2)),
                child: child!,
              ),
              home: const UiIdentityScope(
                routeName: 'account.menu',
                child: AccountMenuScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(AccountMenuScreen));
        final strings = AppLocalizations.of(context);
        expect(find.text('long_player_account_name'), findsOneWidget);
        expect(find.text(strings.homeValueUnknown), findsWidgets);
        expect(
          find.byKey(const ValueKey('account.menu.close')),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text(strings.accountMenuPrivacy),
          280,
        );
        final privacy = find.text(strings.accountMenuPrivacy);
        await tester.ensureVisible(privacy);
        await tester.pumpAndSettle();
        expect(
          tester
              .getRect(find.byKey(const ValueKey('account.menu.scroll')))
              .contains(tester.getCenter(privacy)),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
