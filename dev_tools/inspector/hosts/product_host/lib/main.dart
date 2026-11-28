import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

import 'package:mygame_p2e/app/app.dart';
import 'package:mygame_p2e/app/bootstrap.dart';
import 'package:mygame_p2e/app/config/app_config.dart';
import 'package:mygame_p2e/app/platform/dev_otp_transport.dart';
import 'package:mygame_p2e/app/platform/json_http_transport.dart';
import 'package:mygame_p2e/app/platform/session_cookie_store.dart';
import 'package:mygame_p2e/app/platform/transports.dart';
import 'package:mygame_p2e/app/startup/startup_controller.dart';
import 'package:mygame_p2e/core/platform/device_inputs.dart';
import 'package:mygame_p2e/features/auth/auth_data.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:p2e_design_system/inspection.dart';
import 'package:p2e_dev_inspector/inspector.dart';

import 'product_asset_bridge.dart';

import 'package:mygame_p2e/core/sensors/device_tilt_service.dart';

import 'scenarios/product_scenarios.dart';

class ProductSensorDriver implements InspectorSensorDriver {
  const ProductSensorDriver();

  @override
  void setTilt(Offset offset) =>
      DeviceTiltService.instance.setSimulatedTilt(offset);

  @override
  void reset() {
    DeviceTiltService.instance.clearSimulation();
    DeviceTiltService.instance.reset();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  IoJsonTransport? missionTransport;
  if (config.backendMode == BackendMode.fake) {
    await startDevFakeStack(config);
    final transport = IoJsonTransport(cookies: MemorySessionCookieStore());
    try {
      final auth = await IoDevOtpTransport.shared(transport).post(
        Uri.parse(config.fakeApiBase).resolve('auth/otp/verify'),
        jsonEncode({
          'challengeId': 'dev-challenge-1',
          'code': DevOtpApi.acceptedCode,
        }),
        null,
      );
      if (auth.status == 200) {
        missionTransport = transport;
      } else {
        debugPrint('Mission fixtures sign-in failed: ${auth.status}');
      }
    } on AuthDataException catch (error) {
      debugPrint('Mission fixture transport unavailable: ${error.fault}');
    } finally {
      if (missionTransport == null) transport.close();
    }
  }
  runApp(
    ProductInspectionHost(
      initialScenario: 'shell.games',
      missionTransport: missionTransport,
    ),
  );
}

class ProductInspectionHost extends StatefulWidget {
  const ProductInspectionHost({
    super.key,
    this.fixtures = false,
    this.device,
    this.initialScenario = 'auth.entry',
    this.missionTransport,
  });
  final bool fixtures;
  final SimulatedDevice? device;
  final String initialScenario;
  final IoJsonTransport? missionTransport;
  @override
  State<ProductInspectionHost> createState() => _ProductInspectionHostState();
}

class _ProductInspectionHostState extends State<ProductInspectionHost> {
  final _host = GlobalKey<InspectorHostState>();
  late bool fixtures = widget.fixtures;
  late String scenarioId = widget.initialScenario;
  FakeAuthScenario scenario = FakeAuthScenario.success;
  String _seeded = '';
  int _seedAttempts = 0;
  String _overrideKey = '';
  List<Override> _scenarioOverrides = const [];

  @override
  void initState() {
    super.initState();
    if (!fixtures) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _seed(scenarioId));
    }
  }

  List<Override> scenarioOverrides() {
    final key = '$scenarioId:${scenario.name}';
    if (key != _overrideKey) {
      _overrideKey = key;
      _scenarioOverrides = [
        fakeAuthScenarioProvider.overrideWith((_) => scenario),
        ...productScenarioById(scenarioId)
            .overrides(AppConfig.fromEnvironment()),
      ];
    }
    return _scenarioOverrides;
  }

  Future<void> openScenario(String id) {
    final scenario = productScenarioById(id);
    final done = Completer<void>();
    setState(() {
      scenarioId = id;
      fixtures = scenario.fixtures;
      _seeded = '';
      _seedAttempts = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!fixtures) await _seed(id);
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }

  Future<void> _seed(String id) async {
    if (_seeded == id || fixtures) return;
    final context = _host.currentState?.appKey.currentContext;
    if (context == null || !context.mounted) {
      if (_seedAttempts++ < 15) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _seed(id));
      }
      return;
    }
    _seeded = id;
    _seedAttempts = 0;
    await seedProductScenario(
      ProviderScope.containerOf(context),
      productScenarioById(id),
    );
    final anchor = productScenarioById(id).revealKey;
    if (anchor != null) unawaited(_reveal(id, ValueKey(anchor)));
  }

  Future<void> _reveal(String id, Key key) async {
    for (var attempt = 0; attempt < 24; attempt++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || id != scenarioId || fixtures) return;
      final root = _host.currentState?.appKey.currentContext;
      if (root == null) continue;
      Element? target;
      ScrollPosition? scroll;
      void find(Element element) {
        if (target != null) return;
        if (element.widget.key == key) {
          target = element;
          return;
        }
        if (element is StatefulElement && element.state is ScrollableState) {
          final position = (element.state as ScrollableState).position;
          if (axisDirectionToAxis(position.axisDirection) == Axis.vertical &&
              position.haveDimensions &&
              position.maxScrollExtent > 0 &&
              ModalRoute.isCurrentOf(element) == true) {
            scroll ??= position;
          }
        }
        element.visitChildElements(find);
      }

      root.visitChildElements(find);
      if (target case final element?) {
        await Scrollable.ensureVisible(element, alignment: 0.05);
        return;
      }
      if (scroll case final position?) {
        final offset = (position.pixels + position.viewportDimension * 0.75)
            .clamp(position.minScrollExtent, position.maxScrollExtent);
        if (offset != position.pixels) position.jumpTo(offset);
      }
    }
  }

  @override
  Widget build(BuildContext context) => InspectorHost(
    key: _host,
    device: widget.device,
    hostId: 'product_host',
    sensorDriver: const ProductSensorDriver(),
    initialPanelWidth: 760,
    scenarioCatalog: ScenarioCatalog(
      activeId: scenarioId,
      activate: openScenario,
      scenarios: [
        for (final item in productScenarios)
          InspectionScenarioRef(
            id: item.id,
            label: item.label,
            sectionId: item.sectionId,
          ),
      ],
    ),
    controls: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => setState(() => fixtures = !fixtures),
          child: Text(
            fixtures ? toolCopy('productMode') : toolCopy('fixtureMode'),
          ),
        ),
        DropdownButton<FakeAuthScenario>(
          value: scenario,
          items: [
            for (final value in FakeAuthScenario.values)
              DropdownMenuItem(value: value, child: Text(value.name)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => scenario = value);
          },
        ),
      ],
    ),
    appBuilder: (settings, appKey) => composeApp(
      key: ValueKey(scenarioId),
      config: AppConfig.fromEnvironment(),
      includeHomeBindings: productScenarioById(scenarioId).home == null,
      providerOverrides: [
        splashCueProvider.overrideWithValue(scenarioId),
        ...scenarioOverrides(),
        if (widget.missionTransport case final transport?)
          if (scenarioId == 'home.account' ||
              scenarioId.startsWith('account.')) ...[
            jsonHttpTransportProvider.overrideWithValue(transport),
          ],
        if (widget.missionTransport != null &&
            productScenarioById(scenarioId).sectionId == 'missions' &&
            productScenarioById(scenarioId).home == null)
          jsonHttpTransportProvider.overrideWithValue(widget.missionTransport!),
        deviceLocalesProvider.overrideWithBuild(
          (ref, notifier) => settings.locales,
        ),
        deviceTargetPlatformProvider.overrideWithValue(settings.platform),
        deviceMouseDragProvider.overrideWithValue(true),
        appSkinProvider.overrideWithValue(
          settings.testSkin ? testSkin : productSkin,
        ),
      ],
      rootWrapper: (root) => DefaultAssetBundle(
        bundle: ProductAssetBridge(rootBundle),
        child: MediaQuery(
          data: settings.media,
          child: SizedBox.expand(
            key: appKey,
            child: fixtures
                ? MaterialApp(
                    debugShowCheckedModeBanner: false,
                    locale: settings.locale,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    theme: AppThemeFactory.build(
                      brightness: settings.brightness,
                      skin: settings.testSkin ? testSkin : productSkin,
                    ).copyWith(platform: settings.platform),
                    builder: (context, child) => MediaQuery(
                      data: settings.media.copyWith(
                        textScaler: settings.media.textScaler.clamp(
                          maxScaleFactor: contentTextScaleCap,
                        ),
                      ),
                      child: child!,
                    ),
                    home: const InspectionFixtures(),
                  )
                : root,
          ),
        ),
      ),
    ),
  );
}
