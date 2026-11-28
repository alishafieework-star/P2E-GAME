// Development-only benchmark entrypoint. No Inspector or backend is mounted.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mygame_p2e/features/missions/src/presentation/widgets/countdown.dart';
import 'package:mygame_p2e/features/shop/src/presentation/widgets/shop_receipt_machine.dart';
import 'package:mygame_p2e/features/missions/missions.dart';
import 'package:p2e_design_system/design_system.dart';

import 'product_asset_bridge.dart';

void main() {
  if (!kProfileMode) throw StateError('Run this benchmark in profile mode.');
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Profile());
}

class _Profile extends StatefulWidget {
  const _Profile();
  @override
  State<_Profile> createState() => _ProfileState();
}

class _ProfileState extends State<_Profile> {
  final _frames = <Map<String, Object>>[];
  final _clock = Stopwatch()..start();
  Timer? _sequence;
  Timer? _tick;
  var _round = 0;
  final _seconds = ValueNotifier<int>(49);
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_timings);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_round >= 4) _seconds.value = (_seconds.value - 1) % 60;
    });
    _sequence = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_round >= 5) {
        _finish();
        return;
      }
      setState(() => _round++);
    });
  }

  void _timings(List<FrameTiming> frames) {
    for (final frame in frames) {
      _frames.add({
        'deliveredAtMs': _clock.elapsedMilliseconds,
        'workload': _round < 4 ? 'receipt' : 'mission',
        'warm': _round > 0 && _round != 4,
        'uiUs': frame.buildDuration.inMicroseconds,
        'rasterUs': frame.rasterDuration.inMicroseconds,
        'vsyncUs': frame.timestampInMicroseconds(FramePhase.vsyncStart),
      });
    }
  }

  Future<void> _finish() async {
    _sequence?.cancel();
    _tick?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_timings);
    final view = PlatformDispatcher.instance.views.first;
    final output = const String.fromEnvironment('PROFILE_OUTPUT');
    if (output.isEmpty) {
      throw StateError('PROFILE_OUTPUT must be an absolute JSON output path.');
    }
    await File(output).writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'mode': 'profile',
        'inspector': false,
        'platform': Platform.operatingSystem,
        'refreshHz': view.display.refreshRate,
        'devicePixelRatio': view.devicePixelRatio,
        'physicalWidth': view.physicalSize.width,
        'physicalHeight': view.physicalSize.height,
        'elapsedMs': _clock.elapsedMilliseconds,
        'fixture':
            'four 6s receipt runs (first cold), then two 6s Mission runs',
        'classification': 'FrameTiming delivery workload; first receipt run is cold. Raw vsync timestamps retained.',
        'frames': _frames,
      }),
    );
    exit(0);
  }

  @override
  void dispose() {
    _sequence?.cancel();
    _tick?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_timings);
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DefaultAssetBundle(
    bundle: ProductAssetBridge(rootBundle),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.noScaling, disableAnimations: false),
        child: child!,
      ),
      theme: AppThemeFactory.build(
        brightness: Brightness.dark,
        skin: productSkin,
      ),
      home: UiIdentityScope(
        routeName: 'profile.shop-motion',
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 402,
              child: SingleChildScrollView(
                child: _round < 4
                    ? ShopReceiptMachine(
                        key: ValueKey(_round),
                        slip: _slip,
                        copy: _copy,
                      )
                    : QuestCard(
                        key: ValueKey(_round),
                        elementId: 'profile.quest',
                        icon: const AssetImage(
                          'packages/mygame_p2e/docs/snapshots/2026-10-24_home/assets/featured_icon.png',
                        ),
                        gameName: 'Clash Royal',
                        creator: 'Supercell',
                        actionLabel: 'Continue',
                        onAction: () {},
                        caption: 'Free to Play',
                        rewards: const [
                          QuestStepReward(amount: '+250', unit: 'pts'),
                          QuestStepReward(amount: '+500', unit: 'pts'),
                          QuestStepReward(amount: '1,000', unit: 'pts'),
                        ],
                        completed: 2,
                        started: true,
                        progressLabel: 'Completed 2 of 3',
                        status: const [QuestStatusPart('Completed 2 of 3')],
                        total: const QuestTotal(
                          earned: '750',
                          possible: '1,750',
                          unit: 'pts',
                        ),
                        countdown: [
                          CountdownUnit(digits: '00', label: 'Day'),
                          CountdownUnit(digits: '06', label: 'Hour'),
                          CountdownUnit(digits: '47', label: 'Minute'),
                          CountdownUnit(digits: '49', label: 'Second'),
                        ],
                        countdownLabel: 'Time left',
                        countdownChild: ValueListenableBuilder<int>(
                          valueListenable: _seconds,
                          builder: (context, value, _) => Countdown(
                            semanticLabel: 'Time left',
                            units: [
                              const CountdownUnit(digits: '00', label: 'Day'),
                              const CountdownUnit(digits: '06', label: 'Hour'),
                              const CountdownUnit(
                                digits: '47',
                                label: 'Minute',
                              ),
                              CountdownUnit(
                                digits: value.toString().padLeft(2, '0'),
                                label: 'Second',
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

const _copy = ShopReceiptCopy(
  buy: 'Buy',
  processing: 'Processing your order',
  printing: 'Printing your receipt',
  complete: 'Order complete',
  failed: 'Order failed',
  brand: 'My Game',
  title: 'Title',
  subtotal: 'Subtotal',
  tax: 'Tax 10%',
  total: 'TOTAL PAID',
  order: 'Order',
  method: 'Payment Method',
  date: 'Date',
  status: 'Status',
  save: 'Save Receipt',
  close: 'Close',
);
const _slip = ShopReceiptSlip(
  succeeded: true,
  points: false,
  emphasis: '220',
  kind: 'Coin',
  priceLabel: 'Total Price',
  price: '20,000',
  unit: 'IRR',
  reward: '+25',
  rewardUnit: 'T',
  headline: 'Payment confirmed',
  detail: '+220 coins added to your account +25 bonus points',
  bonus: '+20 Bonus',
  subtotal: '19,500 IRR',
  tax: '500 IRR',
  total: '20,000 IRR',
  orderId: 'MG-635306',
  methodValue: 'Wallet',
  date: '13 Nov 2026 • 14:26',
  status: 'Success',
);
