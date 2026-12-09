import 'dart:convert';

import '../../support/shop_identity_image.dart';

import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_identity_attachment.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mygame_p2e/app/router/shop_transition.dart';
import 'package:mygame_p2e/features/shop/shop.dart';
import 'package:mygame_p2e/features/shop/shop_data.dart';
import 'package:mygame_p2e/features/shop/src/data/dev_physical_shop_api.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_physical_codec.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_repository_client.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_owned_item_card.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_physical_content.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_owned_code.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_prize_detail_content.dart';
import 'package:mygame_p2e/shared/platform/external_links.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/balance/balance.dart';
import 'package:mygame_p2e/shared/balance/fake_balance.dart';
import 'package:p2e_design_system/design_system.dart';

ShopPhysicalSnapshot fixture(
  ShopPhysicalStep step, {
  String? accountKey,
  List<Map<String, String>> media = const [
    {'kind': 'video', 'url': ''},
  ],
}) {
  final account = accountKey ?? 'physical-render-${step.name}';
  DevPhysicalShopApi.configure(
    account,
    rejectIdentity: step == ShopPhysicalStep.rejected,
    media: media,
  );
  String? reference;
  ShopPhysicalSnapshot call(
    ShopPhysicalAction action, {
    Map<String, String> fields = const {},
  }) {
    if (action == ShopPhysicalAction.submitIdentity) {
      final upload = DevShopApi.handle(
        ShopApiRequest(
          method: 'POST',
          path: '/v1/shop/physical',
          accountKey: account,
          body: jsonEncode({
            'action': 'uploadIdentityPhoto',
            'reference': reference,
            'fields': {
              'fileName': 'identity.png',
              'bytes': shopIdentityImageBase64,
            },
          }),
        ),
      );
      if (upload.status != 200) throw StateError(upload.body);
      fields = {
        ...fields,
        'idPhoto': (jsonDecode(upload.body) as Map)['photoReference'] as String,
      };
    }
    final r = DevShopApi.handle(
      ShopApiRequest(
        method: 'POST',
        path: '/v1/shop/physical',
        accountKey: account,
        body: jsonEncode({
          'action': action.name,
          'sku': 'iphone-18-pro',
          'reference': ?reference,
          'fields': fields,
        }),
      ),
    );
    if (r.status != 200) throw StateError(r.body);
    final data = ShopPhysicalCodec.read(
      jsonDecode(r.body) as Map<String, dynamic>,
    );
    if (data.reference != 'inventory') reference = data.reference;
    return data;
  }

  if ({
    ShopPhysicalStep.identity,
    ShopPhysicalStep.reviewing,
    ShopPhysicalStep.verified,
    ShopPhysicalStep.rejected,
    ShopPhysicalStep.address,
    ShopPhysicalStep.review,
    ShopPhysicalStep.received,
  }.contains(step)) {
    var d = call(ShopPhysicalAction.start);
    if (step == d.step) return d;
    d = call(
      ShopPhysicalAction.submitIdentity,
      fields: {
        'name': 'Ali Rezaei',
        'nationalId': '0012345678',
        'birthDate': '1990-01-01',
        'idPhoto': 'fixture-upload-reference',
        'phone': '09123456789',
      },
    );
    if (step == d.step) return d;
    d = call(ShopPhysicalAction.refreshIdentity);
    if (step == d.step) return d;
    d = call(ShopPhysicalAction.address);
    if (step == d.step) return d;
    d = call(
      ShopPhysicalAction.saveAddress,
      fields: {
        'province': 'Tehran',
        'city': 'Tehran',
        'address': 'Valiasr St, No. 12, Unit 3',
        'postalCode': '1234567890',
        'phone': '09123456789',
      },
    );
    if (step == d.step) return d;
    return call(ShopPhysicalAction.confirm);
  }
  if (step == ShopPhysicalStep.inventory) {
    return call(ShopPhysicalAction.inventory);
  }
  if ({
    ShopPhysicalStep.voucher,
    ShopPhysicalStep.discount,
    ShopPhysicalStep.delivery,
    ShopPhysicalStep.howTo,
  }.contains(step)) {
    final d = call(
      ShopPhysicalAction.item,
      fields: {
        'id': step == ShopPhysicalStep.discount
            ? 'discount'
            : step == ShopPhysicalStep.delivery
            ? 'physical'
            : 'voucher',
      },
    );
    return step == ShopPhysicalStep.howTo ? call(ShopPhysicalAction.howTo) : d;
  }
  final support = call(ShopPhysicalAction.support);
  if (step == ShopPhysicalStep.support) return support;
  final sent = call(
    ShopPhysicalAction.sendTicket,
    fields: {
      'topic': 'Prize not delivered',
      'description': 'The tracking code doesn’t work on the post website.',
      'phone': '09123456789',
    },
  );
  if (step == ShopPhysicalStep.ticketSent) return sent;
  return call(ShopPhysicalAction.ticket);
}

class _PartnerLinks implements ExternalLinkPort {
  final opened = <Uri>[];
  bool failNext = false;
  @override
  Future<Result<void>> open(ExternalLink link) async =>
      const Failure(UnknownFailure());
  @override
  Future<Result<void>> openUri(Uri uri) async {
    opened.add(uri);
    if (failNext) {
      failNext = false;
      return const Failure(NetworkFailure());
    }
    return const Success(null);
  }
}

class _ImageSelection implements ImageSelectionPort {
  @override
  Future<Result<SelectedImage?>> choose({
    required int maxBytes,
    required String typeLabel,
  }) async => Success(
    SelectedImage(
      name: 'identity.png',
      bytes: base64Decode(shopIdentityImageBase64),
    ),
  );
}

class _RecoveringPhysicalRepository extends ShopRepositoryClient {
  bool unavailable = true;
  @override
  Future<ShopApiResponse> send(
    String path, {
    Map<String, Object?>? body,
  }) async {
    if (unavailable) return const ShopApiResponse(503, '{}');
    return DevShopApi.handle(
      ShopApiRequest(
        method: 'POST',
        path: '/v1/shop/$path',
        accountKey: 'physical-recovery',
        body: jsonEncode(body),
      ),
    );
  }
}

void main() {
  testWidgets(
    'initial server failure retries without fabricating a physical state',
    (tester) async {
      DevPhysicalShopApi.configure('physical-recovery');
      final repository = _RecoveringPhysicalRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            shopRepositoryProvider.overrideWithValue(repository),
            balanceRepositoryProvider.overrideWithValue(
              const FakeBalanceRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const UiIdentityScope(
              routeName: 'physical.recovery',
              child: ShopPhysicalScreen(sku: 'iphone-18-pro'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Verify your identity'), findsNothing);
      final retry = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'shop.physical.retry',
      );
      expect(retry, findsOneWidget);
      repository.unavailable = false;
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.text('Verify your identity'), findsOneWidget);
      expect(find.byType(ShopIdentityAttachment), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('owned help media follows zero, one and five backend images', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final count in [0, 1, 5]) {
      final data = fixture(
        ShopPhysicalStep.voucher,
        media: List.generate(
          count,
          (_) => {'kind': 'image', 'url': 'shop/prize_iphone.png'},
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            shopRepositoryProvider.overrideWithValue(
              const FakeShopRepository(),
            ),
            balanceRepositoryProvider.overrideWithValue(
              const FakeBalanceRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: UiIdentityScope(
              routeName: 'physical.media',
              child: ShopPhysicalScreen(key: ValueKey(count), initial: data),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(ShopPrizeMediaSlider),
        count == 0 ? findsNothing : findsOneWidget,
      );
      if (count > 0) {
        await tester.ensureVisible(find.byType(ShopPrizeMediaSlider));
        await tester.pumpAndSettle();
        expect(
          tester.widget<AppShelf>(find.byType(AppShelf)).children.length,
          count,
        );
        expect(
          find.byType(AppPageIndicator),
          count == 1 ? findsNothing : findsOneWidget,
        );
        if (count > 1) {
          await tester.drag(find.byType(AppShelf), const Offset(-340, 0));
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<AppPageIndicator>(find.byType(AppPageIndicator))
                .index,
            1,
          );
        }
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets(
    'rejected identity retries through server and survives app resume',
    (tester) async {
      final rejected = fixture(
        ShopPhysicalStep.rejected,
        accountKey: 'isolated-in-process-development',
      );
      final router = GoRouter(
        initialLocation: '/shop/physical/rejected',
        routes: [
          GoRoute(
            path: '/shop/physical/:step',
            pageBuilder: (_, state) => ShopTransitionPage(
              key: ValueKey('${state.pageKey.value}:${state.uri}'),
              child: UiIdentityScope(
                routeName: 'physical.retry',
                child: ShopPhysicalScreen(
                  view: state.pathParameters['step'],
                  initial: state.extra as ShopPhysicalSnapshot? ?? rejected,
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            shopRepositoryProvider.overrideWithValue(
              const FakeShopRepository(),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final retry = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'shop.physical.try-again',
      );
      expect(retry, findsOneWidget);
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/physical/identity');
      expect(find.text('Verify your identity'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Verify your identity'), findsOneWidget);
      expect(find.byType(ShopIdentityAttachment), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  for (final lang in ['en', 'fa']) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'all physical frames scroll at $lang ${brightness.name} ${scale}x',
          (tester) async {
            tester.view.physicalSize = const Size(402, 874);
            tester.view.devicePixelRatio = 1;
            tester.view.padding = const FakeViewPadding(top: 54, bottom: 12);
            addTearDown(tester.view.reset);
            for (final step in ShopPhysicalStep.values) {
              // Source expand frames are captured at their natural size. Other
              // matrix cases retain the actual compact phone viewport.
              tester.view.physicalSize = Size(
                402,
                lang == 'en' && brightness == Brightness.dark && scale == 1
                    ? switch (step) {
                        ShopPhysicalStep.voucher => 1056,
                        ShopPhysicalStep.discount => 1028,
                        ShopPhysicalStep.delivery => 952,
                        ShopPhysicalStep.howTo => 970,
                        ShopPhysicalStep.review => 876,
                        _ => 874,
                      }
                    : 874,
              );
              if (brightness == Brightness.light &&
                  {
                    ShopPhysicalStep.identity,
                    ShopPhysicalStep.address,
                    ShopPhysicalStep.review,
                    ShopPhysicalStep.support,
                    ShopPhysicalStep.ticket,
                    ShopPhysicalStep.howTo,
                  }.contains(step)) {
                continue; // D-175: owner deferred the missing Back Light twin.
              }
              final key = GlobalKey();
              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    imageSelectionPortProvider.overrideWithValue(
                      _ImageSelection(),
                    ),
                    shopRepositoryProvider.overrideWithValue(
                      const FakeShopRepository(),
                    ),
                    balanceRepositoryProvider.overrideWithValue(
                      const FakeBalanceRepository(),
                    ),
                  ],
                  child: MaterialApp(
                    theme: AppThemeFactory.build(
                      brightness: brightness,
                      skin: productSkin,
                    ),
                    locale: Locale(lang),
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(scale),
                        disableAnimations: true,
                      ),
                      child: child!,
                    ),
                    home: UiIdentityScope(
                      routeName: 'physical.matrix',
                      child: RepaintBoundary(
                        key: key,
                        child: ShopPhysicalScreen(
                          key: ValueKey(step),
                          initial: fixture(step),
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: step.name);
              if (lang == 'en' && brightness == Brightness.dark && scale == 1) {
                for (final element in find.byType(Image).evaluate().toList()) {
                  await tester.runAsync(
                    () =>
                        precacheImage((element.widget as Image).image, element),
                  );
                }
                await tester.pumpAndSettle();
                if (step == ShopPhysicalStep.inventory) {
                  expect(
                    tester.getRect(find.byType(ShopOwnedItemCard).first).top,
                    // Master Tabs row is 44 (36 item + 4 padding), D-405.
                    242,
                  );
                  expect(
                    // Master Inventory Item 20366:802 row is 104 (D-421).
                    tester.getSize(find.byType(ShopOwnedItemCard).first),
                    const Size(370, 104),
                  );
                }
                if (step == ShopPhysicalStep.identity) {
                  final first = find.byWidgetPredicate(
                    (w) =>
                        w is AppTextField &&
                        w.elementId == 'shop.physical.field.name',
                  );
                  expect(tester.getRect(first).top, 196);
                  final submit = find.byWidgetPredicate(
                    (w) =>
                        w is AppButton &&
                        w.elementId == 'shop.physical.submit-identity',
                  );
                  expect(tester.getRect(submit).top, 646);
                }
                if (step == ShopPhysicalStep.rejected) {
                  expect(
                    tester.getRect(find.byType(ShopPhysicalNoticeGroup)).top,
                    324,
                  );
                  expect(
                    tester.getSize(find.byType(ShopPhysicalNoticeGroup)),
                    const Size(370, 132),
                  );
                }
                if (step == ShopPhysicalStep.delivery) {
                  final status = tester.getRect(
                    find.byType(ShopPhysicalNoticeGroup).first,
                  );
                  expect(status.top, 226);
                  expect(status.size, const Size(370, 264));
                }
                if (step == ShopPhysicalStep.review) {
                  final confirm = find.byKey(
                    const ValueKey('shop.physical.confirm'),
                  );
                  expect(tester.getSize(confirm), const Size(370, 36));
                  final blocks = find.byType(ShopPhysicalDetails);
                  expect(tester.getRect(blocks.at(0)).top, 226);
                  expect(tester.getRect(blocks.at(1)).top, 386);
                  expect(tester.getRect(blocks.at(2)).top, 546);
                }
                if (step == ShopPhysicalStep.verified ||
                    step == ShopPhysicalStep.received) {
                  final primary = find.byWidgetPredicate(
                    (w) =>
                        w is AppButton &&
                        w.elementId ==
                            (step == ShopPhysicalStep.verified
                                ? 'shop.physical.continue-redeem'
                                : 'shop.physical.back-shop'),
                  );
                  expect(tester.getRect(primary).right, 386);
                  expect(tester.getRect(primary).top, 812);
                  if (step == ShopPhysicalStep.verified) {
                    expect(
                      tester.getRect(find.byType(ShopPhysicalDetails)).top,
                      194,
                    );
                  } else {
                    expect(
                      tester.getRect(find.byType(ShopPhysicalReceipt)).top,
                      212,
                    );
                    expect(
                      tester.getSize(find.byType(ShopPhysicalReceipt)).height,
                      162,
                    );
                  }
                }
                if (step == ShopPhysicalStep.ticket) {
                  expect(
                    find.byType(ShopPhysicalMessageBubble),
                    findsNWidgets(2),
                  );
                  expect(find.text('A'), findsOneWidget);
                  expect(find.text('M'), findsOneWidget);
                  expect(
                    tester
                        .getRect(find.byType(ShopPhysicalMessageBubble).first)
                        .top,
                    356,
                  );
                  final reply = find.byWidgetPredicate(
                    (w) =>
                        w is AppTextField &&
                        w.elementId == 'shop.physical.field.reply',
                  );
                  expect(tester.getRect(reply).top, 602);
                }
                if ({
                  ShopPhysicalStep.voucher,
                  ShopPhysicalStep.discount,
                  ShopPhysicalStep.howTo,
                }.contains(step)) {
                  final media = tester.getRect(find.byType(ShopPhysicalMedia));
                  expect(media.size, const Size(370, 200));
                  expect(media.top, switch (step) {
                    ShopPhysicalStep.voucher => 692,
                    ShopPhysicalStep.discount => 742,
                    _ => 684,
                  });
                }
                await tester.runAsync(() async {
                  final boundary =
                      key.currentContext!.findRenderObject()!
                          as RenderRepaintBoundary;
                  final image = await boundary.toImage();
                  final bytes = await image.toByteData(
                    format: ui.ImageByteFormat.png,
                  );
                  File('build/physical-${step.name}.png')
                      .writeAsBytesSync(bytes!.buffer.asUint8List());
                  image.dispose();
                });
              }
              // The routed test owns polling; avoid advancing its timer in this
              // isolated appearance host, which deliberately has no router.
              if (step == ShopPhysicalStep.reviewing) {
                await tester.pumpWidget(const SizedBox.shrink());
                continue;
              }
              for (var i = 0; i < 4; i++) {
                await tester.drag(
                  find.byType(CustomScrollView).first,
                  const Offset(0, -400),
                );
                await tester.pumpAndSettle();
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '${step.name} scroll $i',
                );
              }
              await tester.pumpWidget(const SizedBox.shrink());
            }
          },
        );
      }
    }
  }

  testWidgets(
    'real route actions submit identity, poll, review address and redeem',
    (tester) async {
      DevPhysicalShopApi.configure('isolated-in-process-development');
      final links = _PartnerLinks();
      var failClipboard = false;
      Map<String, dynamic>? clipboard;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            if (failClipboard) {
              failClipboard = false;
              throw PlatformException(code: 'clipboard-test-failure');
            }
            clipboard = Map<String, dynamic>.from(call.arguments as Map);
            return null;
          case 'Clipboard.getData':
            return clipboard;
          case 'Clipboard.hasStrings':
            return {'value': (clipboard?['text'] as String? ?? '').isNotEmpty};
          default:
            return null;
        }
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: '/shop/physical/start?sku=iphone-18-pro',
        routes: [
          GoRoute(
            path: '/shop/coins',
            builder: (_, _) => const UiIdentityScope(
              routeName: 'physical.coins',
              child: ShopCoinPacksScreen(),
            ),
          ),
          GoRoute(
            path: '/shop/physical/:step',
            pageBuilder: (_, state) => ShopTransitionPage(
              key: ValueKey('${state.pageKey.value}:${state.uri}'),
              child: UiIdentityScope(
                routeName: 'physical.interaction',
                child: ShopPhysicalScreen(
                  view: state.pathParameters['step'],
                  initial: state.extra as ShopPhysicalSnapshot?,
                  sku: state.uri.queryParameters['sku'],
                  reference: state.uri.queryParameters['reference'],
                  openInventory: state.pathParameters['step'] == 'inventory',
                ),
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            externalLinkPortProvider.overrideWithValue(links),
            imageSelectionPortProvider.overrideWithValue(_ImageSelection()),
            shopRepositoryProvider.overrideWithValue(
              const FakeShopRepository(),
            ),
            balanceRepositoryProvider.overrideWithValue(
              const FakeBalanceRepository(),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppThemeFactory.build(
              brightness: Brightness.dark,
              skin: productSkin,
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Verify your identity'),
        findsOneWidget,
        reason: find
            .byType(Text)
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .join(' | '),
      );
      Future<void> field(String key, String value) async {
        if (key == 'idPhoto') {
          final attachment = find.byType(ShopIdentityAttachment);
          await tester.ensureVisible(attachment);
          await tester.tap(attachment);
          await tester.pumpAndSettle();
          expect(find.text('identity.png'), findsWidgets);
          return;
        }
        final control = find
            .byWidgetPredicate(
              (w) =>
                  w is AppTextField &&
                  w.elementId == 'shop.physical.field.${key.toLowerCase()}',
            )
            .last;
        await tester.ensureVisible(control);
        await tester.tap(control);
        await tester.pump();
        final f = find
            .byKey(ValueKey('shop.physical.field.${key.toLowerCase()}.editor'))
            .last;
        await tester.ensureVisible(f);
        await tester.enterText(f, value);
        await tester.pump();
      }

      Future<void> press(String id) async {
        // Inventory tabs are Master Tabs (D-405): tap the segment label.
        final tab = switch (id) {
          'active' => 0,
          'used' => 1,
          _ => null,
        };
        final f = tab != null
            ? find
                  .descendant(
                    of: find.byType(AppSegmentedTabs),
                    matching: find.byType(Text),
                  )
                  .at(tab)
            : id == 'confirm'
            ? find.byKey(const ValueKey('shop.physical.confirm'))
            : find
                  .byWidgetPredicate(
                    (w) =>
                        (w is AppButton &&
                            w.elementId == 'shop.physical.$id') ||
                        (w is ShopFilterChip &&
                            w.elementId == 'shop.physical.$id'),
                  )
                  .last;
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await field('name', 'Ali Rezaei');
      await field('nationalId', '0012345678');
      await field('birthDate', '1990-01-01');
      await field('idPhoto', 'development-upload-reference');
      await field('phone', '09123456789');
      await press('submit-identity');
      expect(find.text('We’re checking your details'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(
        find.text('You’re verified'),
        findsOneWidget,
        reason:
            '${router.state.uri} | ${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).join(' | ')}',
      );
      await press('continue-redeem');
      await field('province', 'Tehran');
      await field('city', 'Tehran');
      await field('address', 'Valiasr St, No. 12, Unit 3');
      await field('postalCode', '1234567890');
      await field('phone', '09123456789');
      await press('continue');
      expect(find.text('Step 2 of 2 · Review'), findsOneWidget);
      await press('confirm');
      expect(find.text('Prize request received'), findsOneWidget);
      await press('inventory');
      expect(find.text('Inventory'), findsOneWidget);
      await tester.tap(find.byType(ShopOwnedItemCard).first);
      await tester.pumpAndSettle();
      expect(find.text('Delivery status'), findsOneWidget);
      await press('report');
      await field('topic', 'Prize not delivered');
      await field('description', 'Tracking is unavailable');
      await field('phone', '09123456789');
      await press('send-ticket');
      expect(find.text('Ticket sent'), findsOneWidget);
      await press('view-ticket');
      await tester.ensureVisible(find.byType(ShopPhysicalMessageBubble).first);
      await tester.tap(
        find
            .descendant(
              of: find.byType(ShopPhysicalMessageBubble).first,
              matching: find.byType(PressAction),
            )
            .first,
      );
      await tester.pumpAndSettle();
      final copy = find.byWidgetPredicate(
        (w) => w is AppButton && w.elementId == 'shop.physical.message.copy',
      );
      expect(copy, findsOneWidget);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copy, findsNothing);
      await field('reply', 'Please check my order');
      await press('send-reply');
      expect(find.text('Please check my order'), findsOneWidget);
      await press('solved');
      expect(find.textContaining('Closed'), findsWidgets);
      router.go('/shop/physical/inventory');
      await tester.pumpAndSettle();
      await press('used');
      expect(find.text('10% off a Coin pack'), findsOneWidget);
      final usedCards = find.byType(ShopOwnedItemCard);
      expect(usedCards, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        expect(tester.getSize(usedCards.at(i)), const Size(370, 104));
        // The isolated source body begins after the118px status/header chrome.
        // Master Tabs row is 44 (D-405), 8 taller than the old chips.
        expect(tester.getRect(usedCards.at(i)).top, 188 + 114 * i);
      }
      expect(find.textContaining('Items move to'), findsNothing);
      await press('active');
      await tester.tap(find.byType(ShopOwnedItemCard).at(1));
      await tester.pumpAndSettle();
      expect(find.text('Partner store voucher'), findsOneWidget);
      final code = find.byType(ShopOwnedCode);
      await tester.ensureVisible(code);
      failClipboard = true;
      await tester.tap(
        find.descendant(of: code, matching: find.byType(PressAction)).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsNothing);
      await press('retry');
      final voucherClipboard = await Clipboard.getData('text/plain');
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsOneWidget);
      expect(voucherClipboard?.text, 'PRTN-7K2M-99XA');
      await press('how-to');
      expect(find.text('Step by step'), findsOneWidget);
      links.failNext = true;
      await press('partner');
      expect(links.opened, hasLength(1));
      expect(
        find.byWidgetPredicate(
          (w) => w is AppButton && w.elementId == 'shop.physical.retry',
        ),
        findsOneWidget,
      );
      await press('retry');
      expect(links.opened, [
        Uri.parse('https://example.com/'),
        Uri.parse('https://example.com/'),
      ]);
      router.go('/shop/physical/inventory');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ShopOwnedItemCard).at(2));
      await tester.pumpAndSettle();
      expect(find.text('20% off a Coin pack'), findsOneWidget);
      await press('go-coins');
      final discountClipboard = await Clipboard.getData('text/plain');
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/shop/coins');
      expect(discountClipboard?.text, 'COIN20-8F3Q');
    },
  );
}
