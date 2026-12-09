import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/initials.dart';
import '../../../../shared/platform/identity_camera.dart';
import '../../../../shared/profile/profile.dart';
import '../../../../shared/session/session.dart';
import '../domain/identity_verification.dart';
import 'account_menu_providers.dart';
import 'identity_assessment_screen.dart';
import 'identity_capture_screens.dart';
import 'identity_document_camera_screen.dart';
import 'identity_document_capture_controller.dart';
import 'identity_entry_screens.dart';
import 'identity_face_camera_screen.dart';
import 'identity_face_capture_controller.dart';
import 'identity_flow_form.dart';
import 'identity_flow_sheets.dart';
import 'identity_verification_controller.dart';
import 'widgets/account_menu_close.dart';
import 'widgets/account_menu_status_view.dart';
import 'widgets/identity_document_camera_surface.dart';
import 'widgets/identity_entry_surfaces.dart';

import 'package:mygame_p2e/shared/tokens/generated/account_menu.g.dart';

/// Owns view state and actions for one authenticated verification route.
/// Capture and outcome authority stay with the capture ports and server.
class IdentityVerificationFlow extends ConsumerStatefulWidget {
  const IdentityVerificationFlow({super.key, required this.onExit});
  final VoidCallback onExit;

  @override
  ConsumerState<IdentityVerificationFlow> createState() =>
      _IdentityVerificationFlowState();
}

class _IdentityVerificationFlowState
    extends ConsumerState<IdentityVerificationFlow>
    with WidgetsBindingObserver {
  late final SessionScope _scope;
  late final IdentityVerificationController _routeCommands;
  late final IdentityCameraPort? _routeCamera;
  final _routeOwner = Object();
  String? _country;
  IdentityDocumentKind? _document;
  Future<void> Function()? _recovery;
  Future<bool>? _backgroundCleanup;
  bool _working = false;
  bool _closing = false;
  bool _external = false;
  bool _visible = true;
  bool _documentSuspended = false;
  bool _denied = false;

  IdentityVerificationController get _commands =>
      ref.read(identityVerificationControllerProvider.notifier);
  IdentityVerificationState get _protocol =>
      ref.read(identityVerificationControllerProvider);
  IdentityDocumentCaptureController get _documents =>
      ref.read(identityDocumentCaptureControllerProvider.notifier);
  IdentityFaceCaptureController get _face =>
      ref.read(identityFaceCaptureControllerProvider.notifier);
  IdentityCameraPort? get _camera => ref.read(identityCameraPortProvider);
  bool get _sameActor =>
      mounted &&
      _scope == ref.read(sessionScopeProvider) &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  bool get _current => _sameActor && !_closing;
  bool get _interactive => _current && _visible;

  @override
  void initState() {
    super.initState();
    // Pin the actor before the route starts an asynchronous action.
    _scope = ref.read(sessionScopeProvider);
    _routeCommands = _commands..bindRoute(_routeOwner);
    _routeCamera = _camera;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _visible = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // An external navigator change can remove the route without a Back press.
    scheduleMicrotask(() {
      if (!_routeCommands.releaseRoute(_routeOwner)) return;
      unawaited(_routeCommands.cancelDraft());
      unawaited(_routeCamera?.stopAll().catchError((Object _) {}));
    });
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // D-376: loss of focus can last without hidden/paused (notification shade,
    // interrupted calls). Only our own permission/chooser owns that exception.
    if (!_current || (state == AppLifecycleState.inactive && _external)) return;
    _visible = state == AppLifecycleState.resumed;
    if (!_visible && !_external && _backgroundCleanup == null) {
      final step = _protocol.snapshot?.step;
      if (step == IdentityVerificationStep.faceCamera) {
        _backgroundCleanup = _face.suspend();
      } else if (step == IdentityVerificationStep.frontCamera ||
          step == IdentityVerificationStep.frontReview ||
          step == IdentityVerificationStep.backCamera) {
        _documentSuspended = true;
        _backgroundCleanup = _documents.suspend();
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _run(Future<void> Function() action) async {
    if (!_interactive || _working) return;
    setState(() {
      _working = true;
      _denied = false;
      _recovery = null;
    });
    try {
      await action();
    } on Object {
      if (_current) setState(() => _recovery = action);
    } finally {
      if (_current) {
        setState(() {
          _working = false;
          if (_denied) _recovery ??= action;
        });
      }
    }
  }

  Future<void> _leave() async {
    if (!_current) return;
    setState(() => _closing = true);
    FocusManager.instance.primaryFocus?.unfocus();
    _commands.pause();
    try {
      await _camera?.stopAll();
    } on Object {
      if (_sameActor) {
        setState(() {
          _closing = false;
          _working = false;
          _recovery = _leave;
        });
      }
      return;
    }
    if (!_sameActor) return;
    // Cancellation retires private state synchronously before the server write.
    _commands.releaseRoute(_routeOwner);
    unawaited(_commands.cancelDraft());
    widget.onExit();
  }

  void _back() => unawaited(_leave());

  Future<bool> _allowCamera() async {
    final port = _camera;
    if (port == null) throw const IdentityCameraFailure('camera_unavailable');
    final access = await port.access();
    if (!mounted || !_interactive) return false;
    if (access == IdentityCameraAccess.granted) return true;
    final needsSettings =
        access == IdentityCameraAccess.permanentlyDenied ||
        access == IdentityCameraAccess.restricted;
    final proceed = await confirmIdentityCameraAccess(
      context,
      needsSettings: needsSettings,
    );
    if (!_interactive || !proceed) return false;
    _external = true;
    try {
      if (needsSettings) {
        await port.openSettings();
        if (_current) setState(() => _denied = true);
        return false;
      }
      final requested = await port.requestAccess();
      if (!_current) return false;
      if (requested == IdentityCameraAccess.granted) return _visible;
      setState(() => _denied = true);
      return false;
    } finally {
      _external = false;
    }
  }

  Future<bool> _resumeDocument() async {
    if (!_documentSuspended) return true;
    await _backgroundCleanup;
    if (!_interactive) return false;
    _backgroundCleanup = null;
    if (!await _documents.resume() || !_interactive) return false;
    _documentSuspended = false;
    return true;
  }

  Future<void> _openDocument() async {
    if (!await _resumeDocument() || !await _allowCamera()) return;
    if (_protocol.operationUncertain && !await _commands.retry()) return;
    if (_interactive) await _documents.open();
  }

  Future<void> _capture() async {
    await _documents.capture();
  }

  Future<void> _gallery() async {
    if (!await _resumeDocument() || !mounted || !_interactive) return;
    final reopening =
        ref.read(identityDocumentCaptureControllerProvider).camera != null;
    final label = AppLocalizations.of(context).shopPhysicalImageTypes;
    _external = true;
    try {
      final selected = await _documents.gallery(typeLabel: label);
      if (!_interactive || selected) return;
      final capture = ref.read(identityDocumentCaptureControllerProvider);
      if (capture.error != null && capture.photograph == null) {
        setState(() => _recovery = _gallery);
      } else if (reopening && capture.error == null) {
        await _openDocument();
      }
    } finally {
      _external = false;
    }
  }

  Future<void> _continueFront() async {
    if (!await _resumeDocument() || !await _allowCamera()) return;
    if (await _documents.submit() && _interactive) await _documents.open();
  }

  Future<void> _retakeFront() async {
    if (!await _resumeDocument() || !await _allowCamera()) return;
    if (_protocol.operationUncertain && !await _commands.retry()) {
      if (_current) setState(() => _recovery = _retakeFront);
      return;
    }
    if (await _documents.retake() && _interactive) {
      await _documents.open();
    } else if (_current && _protocol.error != null) {
      setState(() => _recovery = _retakeFront);
    }
  }

  Future<void> _openFace() async {
    final cleanup = _backgroundCleanup;
    if (cleanup != null) await cleanup;
    if (!_interactive || !await _allowCamera()) return;
    _backgroundCleanup = null;
    final state = ref.read(identityFaceCaptureControllerProvider);
    if (_protocol.operationUncertain ||
        state.error != null ||
        cleanup != null) {
      await _face.retry();
    } else {
      await _face.open();
    }
  }

  Future<void> _chooseCountry(IdentityVerificationOptions options) async {
    final selected = await chooseIdentityCountry(context, options.countries);
    if (selected != null && _current) setState(() => _country = selected);
  }

  String _cameraMessage(
    AppLocalizations s,
    String? error, {
    bool face = false,
  }) => switch (error) {
    'capture_paused' => s.accountIdentityCameraPaused,
    'camera_permission_denied' ||
    'permission_required' => s.accountIdentityCameraAccessDenied,
    'camera_unavailable' when face => s.accountIdentityFrontCameraUnavailable,
    _ => s.accountIdentityCameraFailed,
  };

  Widget _status({
    required bool busy,
    Future<void> Function()? retry,
    String? message,
  }) {
    final s = AppLocalizations.of(context);
    return AccountMenuStatusView(
      close: AccountMenuClose(
        elementId: 'account.identity.status.close',
        label: MaterialLocalizations.of(context).closeButtonLabel,
        onPressed: _closing ? null : _back,
      ),
      loading: busy,
      message: busy
          ? s.accountIdentityPreparing
          : _denied
          ? s.accountIdentityCameraAccessDenied
          : message ?? s.accountDetailError,
      retryLabel: s.accountDetailRetry,
      onRetry: retry == null ? null : () => unawaited(_run(retry)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = ref.watch(sessionScopeProvider);
    final session = ref.watch(sessionControllerProvider);
    if (scope != _scope || session != SessionStatus.signedIn) {
      return const SizedBox.shrink();
    }
    final protocol = ref.watch(identityVerificationControllerProvider);
    final documents = ref.watch(identityDocumentCaptureControllerProvider);
    final face = ref.watch(identityFaceCaptureControllerProvider);
    final step = protocol.snapshot?.step;
    final photo = documents.photograph;
    final reviewing =
        photo != null && documents.side == IdentityDocumentSide.front;
    final screen = _screen(protocol, documents, face, reviewing);
    final body =
        screen is IdentityDocumentCameraScreen ||
            screen is IdentityFaceCameraScreen
        ? PageBodyMotion(child: screen)
        : screen;
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: step == null || MediaQuery.disableAnimationsOf(context)
          ? body
          : TweenAnimationBuilder<double>(
              key: ValueKey((
                reviewing ? IdentityVerificationStep.frontReview : step,
                screen.runtimeType,
              )),
              tween: Tween(begin: 0, end: 1),
              duration: AccountMenuTokens.pagePush,
              builder: (context, progress, child) => PageMotionScope(
                animation: AlwaysStoppedAnimation(progress),
                secondaryAnimation: kAlwaysDismissedAnimation,
                child: child!,
              ),
              child: body,
            ),
    );
  }

  Widget _screen(
    IdentityVerificationState protocol,
    IdentityDocumentCaptureState documents,
    IdentityFaceCaptureState face,
    bool reviewing,
  ) {
    final s = AppLocalizations.of(context);
    final snapshot = protocol.snapshot;
    final options = protocol.options;
    final busy =
        _working || protocol.busy || documents.busy || face.busy || _closing;
    final canAct = !busy && _visible;
    VoidCallback? action(Future<void> Function() callback) =>
        canAct ? () => unawaited(_run(callback)) : null;
    if (_closing || _recovery != null) {
      return _status(busy: _closing, retry: _recovery);
    }
    final data = ref.watch(accountMenuDataProvider);
    final hasUnread =
        !data.isLoading &&
        !data.hasError &&
        data.value?['hasUnreadNotifications'] == true;
    if (snapshot == null || options == null) {
      Future<void> start() async {
        await _commands.start();
      }

      if (protocol.error != null && !busy) {
        return _status(busy: false, retry: start);
      }
      return IdentityIntroScreen(
        onBack: _back,
        onStart: action(start),
        hasUnread: hasUnread,
        busy: busy,
      );
    }
    if (reviewing) {
      // D-376: an interruption preserves the local photo and its explicit
      // Yes/Retake review. A generic Retry must not stand in for approval.
      final failed =
          documents.error != null && documents.error != 'capture_paused';
      if ((_denied || failed) && !busy) {
        return _status(
          busy: false,
          retry: _continueFront,
          message: _cameraMessage(s, documents.error),
        );
      }
      return IdentityFrontReviewScreen(
        jpeg: documents.photograph!,
        onBack: _back,
        onContinue: action(_continueFront),
        onRetake: protocol.operationUncertain ? null : action(_retakeFront),
        hasUnread: hasUnread,
        busy: busy,
      );
    }
    final step = snapshot.step;
    switch (step) {
      case IdentityVerificationStep.document:
        final country = _country ?? snapshot.country;
        final document = _document ?? snapshot.document;
        Future<void> submit() async {
          if (protocol.operationUncertain) {
            await _commands.retry();
          } else {
            await _commands.send(IdentityVerificationAction.document, {
              'country': country,
              'document': document.name,
            });
          }
        }
        if (protocol.error != null && !busy) {
          return _status(busy: false, retry: submit);
        }
        return IdentityDocumentScreen(
          options: options,
          country: country,
          document: document,
          onBack: _back,
          onCountry: options.countries.length < 2
              ? null
              : action(() => _chooseCountry(options)),
          onDocument: !canAct || protocol.operationUncertain
              ? null
              : (kind) => setState(() => _document = kind),
          onContinue: action(submit),
          hasUnread: hasUnread,
          busy: busy,
        );
      case IdentityVerificationStep.frontTips:
      case IdentityVerificationStep.selfieTips:
        final front = step == IdentityVerificationStep.frontTips;
        final proceed = front ? _openDocument : _openFace;
        if (!busy && (_denied || protocol.error != null)) {
          return _status(busy: false, retry: proceed);
        }
        return IdentityCaptureInstructionScreen(
          kind: front
              ? IdentityCaptureInstructionKind.front
              : IdentityCaptureInstructionKind.selfie,
          onBack: _back,
          onContinue: action(proceed),
          onGallery: front ? action(_gallery) : null,
          hasUnread: hasUnread,
          busy: busy,
        );
      case IdentityVerificationStep.frontCamera:
      case IdentityVerificationStep.backCamera:
        final camera = documents.camera;
        if (camera == null ||
            documents.error != null ||
            !_visible ||
            _documentSuspended) {
          return _status(
            busy: busy,
            message: _cameraMessage(s, documents.error),
            retry: documents.photograph == null
                ? _openDocument
                : () async {
                    if (await _resumeDocument()) await _documents.submit();
                  },
          );
        }
        return IdentityDocumentCameraScreen(
          kind: step == IdentityVerificationStep.frontCamera
              ? IdentityCameraDocumentVisual.front
              : IdentityCameraDocumentVisual.back,
          document: IdentityDocumentVisual.values.byName(
            snapshot.document.name,
          ),
          preview: camera.buildPreview(),
          onClose: _back,
          onCapture: action(_capture),
          onGallery: action(_gallery),
          onFlash: camera is IdentityCameraTorch
              ? action(() => (camera as IdentityCameraTorch).toggleTorch())
              : null,
          busy: busy,
        );
      case IdentityVerificationStep.frontReview:
        return _status(busy: busy, retry: _openDocument);
      case IdentityVerificationStep.faceCamera:
        final camera = face.camera;
        if (camera == null || face.error != null || !_visible) {
          return _status(
            busy: busy,
            retry: _openFace,
            message: _cameraMessage(s, face.error, face: true),
          );
        }
        return IdentityFaceCameraScreen(
          preview: camera.buildPreview(),
          feedback: snapshot.feedback,
          onClose: _back,
          onSwitch: null,
          busy: face.uploading || _closing,
        );
      case IdentityVerificationStep.name:
      case IdentityVerificationStep.details:
        return IdentityFlowForm(
          options: options,
          snapshot: snapshot,
          onBack: _back,
          hasUnread: hasUnread,
        );
      case IdentityVerificationStep.checking:
      case IdentityVerificationStep.verified:
      case IdentityVerificationStep.inReview:
      case IdentityVerificationStep.rejected:
        final profile = ref.watch(profileProvider);
        final current = !profile.isLoading && !profile.hasError
            ? profile.value
            : null;
        return IdentityAssessmentScreen(
          initial: profileInitial(current?.displayName ?? ''),
          image: ref.watch(accountProfileAvatarImageProvider),
          hasUnread: hasUnread,
          onBack: _back,
          onReturn: (_) => _back(),
          onRetakeReady: () => unawaited(_run(_openDocument)),
        );
      case IdentityVerificationStep.cancelled:
        return _status(busy: false, retry: _leave);
    }
  }
}
