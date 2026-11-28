import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'shop_identity.dart';

import 'shop_receipt_models.dart';
export 'shop_receipt_models.dart';
import 'shop_receipt_paper.dart';
import 'shop_sheet.dart';
import 'receipt_feed.dart';
import 'receipt_confetti.dart';
import 'receipt_spinner.dart';
import 'receipt_status_swap.dart';
import 'shop_source_artwork.dart';

enum _Phase { processing, printing, done }

/// Receipt printer from `docs/Sample/Payment Machine.html`.
///
/// Real-goods frames `106:26092`, `106:26273`, `106:26454`, `106:26635` and
/// coin frames `106:26816`, `106:27007`, `106:27198`, `106:27389` are this
/// one sheet. The prototype's Success / Failed / Replay controls do not ship.
class ShopReceiptMachine extends StatefulWidget {
  const ShopReceiptMachine({
    super.key,
    required this.slip,
    required this.copy,
    this.onExport,
  });

  final ShopReceiptSlip slip;
  final ShopReceiptCopy copy;
  final Future<void> Function(Uint8List bytes, Rect origin)? onExport;

  static Future<void> show(
    BuildContext context, {
    required ShopReceiptSlip slip,
    required ShopReceiptCopy copy,
    Future<void> Function(Uint8List bytes, Rect origin)? onExport,
  }) async {
    final child = ShopReceiptMachine(
      slip: slip,
      copy: copy,
      onExport: onExport,
    );
    if (slip.track == ShopReceiptTrack.historyGoods ||
        slip.track == ShopReceiptTrack.historyCoins) {
      await ShopSheet.show<void>(
        context,
        elementId: 'shop.receipt',
        child: child,
      );
      return;
    }
    final routeName = UiIdentityScope.resolve(context);
    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        transitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : PageMotionScope.duration,
        reverseTransitionDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : PageMotionScope.duration,
        pageBuilder: (context, _, _) => UiIdentityScope(
          routeName: 'shop.receipt.page',
          child: Material(
            color: ShopRoles.surface.resolve(context),
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
        transitionsBuilder: (context, animation, secondary, child) =>
            MediaQuery.disableAnimationsOf(context)
            ? child
            : PageMotionScope(
                animation: animation,
                secondaryAnimation: secondary,
                child: PageBodyMotion(child: child),
              ),
        settings: RouteSettings(name: routeName?.routeName),
      ),
    );
  }

  @override
  State<ShopReceiptMachine> createState() => _ShopReceiptMachineState();
}

class _ShopReceiptMachineState extends State<ShopReceiptMachine>
    with TickerProviderStateMixin {
  final _stage = GlobalKey();
  var _phase = _Phase.processing;
  final _paperKey = GlobalKey();
  var _paperHeight = 0.0;
  var _saving = false;
  var _saveFailed = false;
  var _armed = false;
  Future<void>? _paperAssets;
  var _run = 0;
  late final AnimationController _print;
  late final AnimationController _pop;
  late final AnimationController _burst;
  var _bits = <ReceiptConfettiParticle>[];
  var _burstHeight = 0.0;
  Duration? _lastBurst;
  Timer? _burstDelay;

  ShopReceiptSlip get slip => widget.slip;

  ShopReceiptCopy get copy => widget.copy;

  @override
  void initState() {
    super.initState();
    _print = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ShopMetrics.receiptPrintMs.toInt()),
    )..addListener(_onPrintTick);
    _pop = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ShopMetrics.receiptPopMs.toInt()),
    );
    _burst =
        AnimationController(
            vsync: this,
            duration: Duration(
              milliseconds: ShopMetrics.receiptBurstMs.toInt(),
            ),
          )
          ..addListener(_onBurst)
          ..addStatusListener(_onBurstStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    _armed = true;
    _paperAssets = Future.wait([
      precacheImage(
        const AssetImage('assets/images/shop/paper_noise.png'),
        context,
      ),
      precacheImage(
        const AssetImage('assets/images/shop/receipt_cut.png'),
        context,
      ),
    ]).then((_) {});
    if (MediaQuery.disableAnimationsOf(context)) {
      _phase = _Phase.done;
      _print.value = 1;
      _pop.value = 1;
      return;
    }
    _play();
  }

  @override
  void dispose() {
    _run++;
    _burstDelay?.cancel();
    _print.dispose();
    _pop.dispose();
    _burst.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    final id = ++_run;
    // Warm the fixed paper layers during processing, before feed animation.
    await Future.wait([
      Future<void>.delayed(ShopMotion.duration(ShopMetrics.receiptProcessMs)),
      ?_paperAssets,
    ]);
    if (!mounted || id != _run) return;
    setState(() => _phase = _Phase.printing);
    _print.forward();
  }

  void _onPrintTick() {
    if (_print.value < 1 || !mounted || _phase != _Phase.printing) return;
    final id = _run;
    // Flutter's interpolation simulation completes only after t > duration.
    // HTML finishes at t == duration. Finish on the first clamped endpoint,
    // during the tick and before this frame is built.
    setState(() {
      _phase = _Phase.done;
      _print.value = 1;
    });
    _pop.forward();
    if (!mounted || id != _run || !slip.succeeded) return;
    _burstDelay?.cancel();
    _burstDelay = Timer(ShopMotion.duration(ShopMetrics.receiptSealMs), () {
      if (!mounted || id != _run) return;
      _beginBurst();
    });
  }

  void _beginBurst() {
    final box = _stage.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final random = math.Random(635306);
    final colors = <Color>[
      ShopPaints.plusHeroEnd.resolve(context),
      ShopPaints.statusSuccess.resolve(context),
      ShopPaints.plusHeroStart.resolve(context),
      ShopPaints.confettiYellow.resolve(context),
      ShopPaints.plusHeroMiddle.resolve(context),
      ShopPaints.confettiOrange.resolve(context),
      ShopPaints.confettiMint.resolve(context),
      ShopPaints.confettiPink.resolve(context),
    ];
    _bits = [
      for (var i = 0; i < ShopMetrics.receiptConfettiCount; i++)
        ReceiptConfettiParticle.spawn(
          i,
          box.size,
          random,
          colors[i % colors.length],
        ),
    ];
    _burstHeight = box.size.height;
    _lastBurst = null;
    setState(() {});
    _burst.repeat();
  }

  void _onBurst() {
    final now = _burst.lastElapsedDuration ?? Duration.zero;
    final previous = _lastBurst ?? now;
    _lastBurst = now;
    final dt =
        ((now - previous).inMicroseconds /
                (ShopMetrics.receiptBurstFrameMs * 1000))
            .clamp(0.0, ShopMetrics.receiptBurstDtMax);
    if (dt == 0 || !mounted) return;
    var alive = 0;
    for (final bit in _bits) {
      bit.advance(dt, _burstHeight);
      if (bit.alive) alive++;
    }
    if (alive == 0) {
      _burst.stop();
      setState(() => _bits = []);
    }
  }

  void _onBurstStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() => _bits = []);
  }

  String get _status {
    return switch (_phase) {
      _Phase.processing => copy.processing,
      _Phase.printing => copy.printing,
      _Phase.done => slip.succeeded ? copy.complete : copy.failed,
    };
  }

  bool get _ready => _phase == _Phase.done;

  String _variantId() {
    final fail = _phase == _Phase.done && !slip.succeeded;
    return switch (slip.track) {
      ShopReceiptTrack.coinCheckout => switch (_phase) {
        _Phase.processing => '106:29042',
        _Phase.printing => '106:29194',
        _Phase.done => fail ? '106:29498' : '106:29346',
      },
      ShopReceiptTrack.packCheckout => switch (_phase) {
        _Phase.processing => '106:30025',
        _Phase.printing => '106:30173',
        _Phase.done => fail ? '106:30469' : '106:30321',
      },
      ShopReceiptTrack.historyGoods => switch (_phase) {
        _Phase.processing => '106:26092',
        _Phase.printing => '106:26273',
        _Phase.done => fail ? '106:26635' : '106:26454',
      },
      ShopReceiptTrack.historyCoins => switch (_phase) {
        _Phase.processing => '106:26816',
        _Phase.printing => '106:27007',
        _Phase.done => fail ? '106:27389' : '106:27198',
      },
    };
  }

  bool get _history =>
      slip.track == ShopReceiptTrack.historyGoods ||
      slip.track == ShopReceiptTrack.historyCoins;

  @override
  Widget build(BuildContext context) {
    final scale =
        MediaQuery.textScalerOf(context).scale(ShopText.body.fontSize!) /
        ShopText.body.fontSize!;
    final machineHeight =
        ShopMetrics.receiptMachineHeight +
        (scale - 1).clamp(0, 1) * ShopMetrics.receiptMachineGrowth;
    final exit = machineHeight - ShopMetrics.padXl - ShopMetrics.gapLg;
    final body = slip.track == ShopReceiptTrack.historyGoods
        ? ShopMetrics.receiptBody
        : ShopMetrics.receiptCoinBody;
    final height = math.max(body, exit + _paperHeight);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _paperKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null &&
          box.hasSize &&
          (box.size.height - _paperHeight).abs() > 1) {
        setState(() => _paperHeight = box.size.height);
      }
    });
    return ShopFrame(
      elementId: 'shop.receipt.machine',
      componentId: 'shop.receipt-machine',
      rawSetName: 'Payment Machine',
      rawVariantName: slip.succeeded ? 'Success' : 'Failed',
      variantId: _variantId(),
      variants: {
        'outcome': slip.succeeded ? 'success' : 'failed',
        'tender': slip.points ? 'points' : 'cash',
        'phase': _phase.name,
      },
      child: Stack(
        key: _stage,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_history) _header(),
              Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: ShopMetrics.padSheet,
                ),
                child: SizedBox(
                  height: height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SizedBox(
                        height: machineHeight,
                        width: double.infinity,
                        child: _machine(),
                      ),
                      PositionedDirectional(
                        top: exit,
                        start: 0,
                        end: 0,
                        height: math.max(
                          ShopMetrics.receiptWindow,
                          _paperHeight,
                        ),
                        child: _window(),
                      ),
                    ],
                  ),
                ),
              ),
              _actions(),
            ],
          ),
          if (_bits.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: ReceiptConfettiPainter(_bits, _burst),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header() {
    return AnimatedBuilder(
      animation: _pop,
      builder: (context, _) {
        final t = ShopMotion.receiptPop.transform(_pop.value.clamp(0, 1));
        final turn = ShopMetrics.receiptPopTurn * (1 - t) * math.pi / 180;
        final scale =
            ShopMetrics.receiptPopFrom + (1 - ShopMetrics.receiptPopFrom) * t;
        return Opacity(
          opacity: ShopMotion.receiptFade.transform(
            (_pop.value * ShopMetrics.receiptPopMs / ShopMetrics.receiptFadeMs)
                .clamp(0.0, 1.0),
          ),
          child: Container(
            constraints: BoxConstraints(minHeight: ShopMetrics.receiptHeader),
            padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: turn,
                    child: Transform.scale(scale: scale, child: _seal()),
                  ),
                ),
                SizedBox(height: ShopMetrics.gapMd),
                Text(
                  slip.headline,
                  textAlign: TextAlign.center,
                  style: shopText(context, ShopText.receiptHeading),
                ),
                Text(
                  slip.detail,
                  textAlign: TextAlign.center,
                  style: shopText(context, ShopText.body, muted: true),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _seal() => SizedBox.square(
    dimension: ShopMetrics.receiptSeal,
    child: SourceShopIcon(
      slip.succeeded ? ShopSourceArtwork.success : ShopSourceArtwork.failure,
    ),
  );

  Widget _machine() {
    final chassis = ShopPaints.receiptChassis.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: chassis,
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.receiptRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: ShopRoles.ink.resolve(context).withValues(alpha: 0.5),
            blurRadius: ShopMetrics.gapXs,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(ShopMetrics.padXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: ShopRoles.canvas.resolve(context),
                borderRadius: BorderRadiusDirectional.all(
                  Radius.circular(ShopMetrics.gapLg),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _screenHeader(),
                    SizedBox(height: ShopMetrics.gapXl),
                    CustomPaint(
                      painter: _MachineRule(
                        ShopRoles.outlineVariant.resolve(context),
                      ),
                      child: const SizedBox(width: double.infinity),
                    ),
                    SizedBox(height: ShopMetrics.gapXl),
                    _statusRow(),
                  ],
                ),
              ),
            ),
            SizedBox(height: ShopMetrics.padXl),
            _slot(),
          ],
        ),
      ),
    );
  }

  Widget _screenHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                copy.buy,
                style: shopText(context, ShopText.body, muted: true),
              ),
              Text.rich(
                TextSpan(
                  style: shopText(context, ShopText.title),
                  children: [
                    TextSpan(text: slip.emphasis),
                    TextSpan(
                      text: ' ${slip.kind}',
                      style: shopText(context, ShopText.title, muted: true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              slip.priceLabel,
              style: shopText(context, ShopText.body, muted: true),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _priceDisc(),
                SizedBox(width: ShopMetrics.gapXs),
                Text(slip.price, style: shopText(context, ShopText.title)),
                SizedBox(width: ShopMetrics.gapXs),
                Text(
                  slip.unit,
                  style: shopText(context, ShopText.body, muted: true),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _priceDisc() {
    final fill = slip.points
        ? ShopPaints.badgePink.resolve(context)
        : ShopPaints.badgeMint.resolve(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: SizedBox.square(
        dimension: ShopMetrics.notch,
        child: Center(
          child: slip.points
              ? AssetAppIcon(
                  AppIconId.crown,
                  size: ShopMetrics.gapXl,
                  color: ShopPaints.badgePinkInk.resolve(context),
                  decorative: true,
                )
              : const SourceShopIcon(ShopSourceArtwork.cash),
        ),
      ),
    );
  }

  Widget _statusRow() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final spinning = !_ready && !reduce;
    final mark = slip.succeeded
        ? ShopPaints.statusSuccess.resolve(context)
        : ShopPaints.plusHeroEnd.resolve(context);
    return Row(
      children: [
        Expanded(
          child: ReceiptStatusSwap(
            stateKey: _phase,
            child: Row(
              children: [
                if (spinning)
                  const ReceiptSpinner()
                else if (_ready)
                  AssetAppIcon(
                    slip.succeeded ? AppIconId.check : AppIconId.close,
                    size: ShopMetrics.notch,
                    color: mark,
                    decorative: true,
                  )
                else
                  SizedBox.square(dimension: ShopMetrics.notch),
                SizedBox(width: ShopMetrics.gapSm),
                Expanded(
                  child: Text(
                    _status,
                    style: shopText(context, ShopText.body, muted: true),
                  ),
                ),
              ],
            ),
          ),
        ),
        _reward(),
      ],
    );
  }

  Widget _reward() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ShopPaints.receiptChassis.resolve(context),
        borderRadius: BorderRadiusDirectional.all(
          Radius.circular(ShopMetrics.radiusSm),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShopMetrics.gapXs,
          ShopMetrics.gapXs,
          ShopMetrics.padSm,
          ShopMetrics.gapXs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: ShopPaints.receiptReward.resolve(context),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: ShopMetrics.notch,
                child: Center(
                  child: const SourceShopIcon(ShopSourceArtwork.token),
                ),
              ),
            ),
            SizedBox(width: ShopMetrics.gapXs),
            Text(slip.reward, style: shopText(context, ShopText.caption)),
          ],
        ),
      ),
    );
  }

  Widget _slot() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(ShopMetrics.receiptSlot, constraints.maxWidth);
        return Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ShopRoles.canvas.resolve(context),
              borderRadius: BorderRadiusDirectional.all(
                Radius.circular(ShopMetrics.gapLg),
              ),
            ),
            child: SizedBox(width: width, height: ShopMetrics.gapLg),
          ),
        );
      },
    );
  }

  Widget _window() => RepaintBoundary(
    child: ClipRect(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            ShopRoles.paper
                .resolve(context)
                .withValues(alpha: ShopMetrics.receiptMaskStart),
            ShopRoles.paper
                .resolve(context)
                .withValues(alpha: ShopMetrics.receiptMaskMid),
            ShopRoles.paper.resolve(context),
          ],
          stops: [
            0,
            ShopMetrics.gapXs / rect.height,
            ShopMetrics.receiptPrintExit / rect.height,
          ],
        ).createShader(rect),
        child: Flow(
          delegate: ReceiptFeedDelegate(_print),
          children: [
            RepaintBoundary(
              key: _paperKey,
              child: ShopReceiptPaper(slip: slip, copy: copy),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _actions() {
    final save = AnimatedOpacity(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : ShopMotion.duration(ShopMetrics.transitionMs),
      curve: ShopMotion.receiptFade,
      opacity: _ready ? 1 : ShopMetrics.receiptWait,
      child: IgnorePointer(
        ignoring: !_ready,
        child: AppButton(
          elementId: 'shop.receipt.save',
          label: copy.save,
          onPressed: _saving ? null : _save,
          loading: _saving,
          loadingSemanticsLabel: copy.save,
          family: AppButtonFamily.fill,
          icon: const AssetAppIcon(AppIconId.download, decorative: true),
          iconMode: ButtonIconMode.fill,
          backgroundColor: ShopRoles.surfaceHigh.resolve(context),
          foregroundColor: ShopRoles.emphasis.resolve(context),
        ),
      ),
    );
    final close = AppButton(
      key: const ValueKey('shop.receipt.close'),
      elementId: 'shop.receipt.close',
      label: copy.close,
      onPressed: () => Navigator.of(context).pop(),
      family: AppButtonFamily.fill,
      backgroundColor: ShopPaints.plusHeroStart.resolve(context),
      foregroundColor: ShopRoles.emphasis.resolve(context),
    );
    return Padding(
      padding: EdgeInsetsDirectional.all(ShopMetrics.padSheet),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_saveFailed && copy.exportError != null)
            Text(copy.exportError!, style: shopText(context, ShopText.body)),
          Row(
            children: [
              Expanded(child: save),
              SizedBox(width: ShopMetrics.gapXl),
              Expanded(child: close),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_ready || _saving || widget.onExport == null) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      final boundary =
          _paperKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final origin = boundary.localToGlobal(Offset.zero) & boundary.size;
      final image = await boundary.toImage(
        pixelRatio: ShopMetrics.receiptExportScale,
      );
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
        await widget.onExport!(data!.buffer.asUint8List(), origin);
      } finally {
        image.dispose();
      }
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _MachineRule extends CustomPainter {
  const _MachineRule(this.ink);
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    Offset.zero,
    Offset(size.width, 0),
    Paint()
      ..color = ink
      ..strokeWidth = ShopMetrics.strokeHairline,
  );
  @override
  bool shouldRepaint(_MachineRule oldDelegate) => oldDelegate.ink != ink;
}
