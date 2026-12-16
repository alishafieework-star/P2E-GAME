import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/digits.dart';
import '../../../../shared/formatting/solar_birth_date.dart';
import '../../../../shared/session/session.dart';
import '../domain/identity_verification.dart';
import 'identity_flow_sheets.dart';
import 'identity_form_controller.dart';
import 'identity_form_screens.dart';
import 'identity_verification_controller.dart';

class IdentityFlowForm extends ConsumerStatefulWidget {
  const IdentityFlowForm({
    super.key,
    required this.options,
    required this.snapshot,
    required this.onBack,
    required this.hasUnread,
  });
  final IdentityVerificationOptions options;
  final IdentityVerificationSnapshot snapshot;
  final VoidCallback onBack;
  final bool hasUnread;

  @override
  ConsumerState<IdentityFlowForm> createState() => _IdentityFlowFormState();
}

class _IdentityFlowFormState extends ConsumerState<IdentityFlowForm> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _number = TextEditingController();
  final _birth = TextEditingController();
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(identityFormControllerProvider, (_, state) {
      _sync(_first, state.firstName);
      _sync(_last, state.lastName);
      // D-498: digits are shown in the locale's digits and read normalized.
      _sync(_number, _digits(state.documentNumber));
      _sync(
        _birth,
        state.birthDate == null
            ? ''
            : _digits(formatSolarBirthDate(state.birthDate!)),
      );
    }, fireImmediately: true);
  }

  // Set from the locale once dependencies are available; until then the
  // first sync shows ASCII and didChangeDependencies writes it again.
  String _language = 'en';
  String _digits(String value) =>
      localizedDigits(value, languageCode: _language);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    final state = ref.read(identityFormControllerProvider);
    _sync(_number, _digits(state.documentNumber));
    _sync(
      _birth,
      state.birthDate == null
          ? ''
          : _digits(formatSolarBirthDate(state.birthDate!)),
    );
  }

  void _sync(TextEditingController field, String value) {
    if (field.text == value) return;
    field.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _number.dispose();
    _birth.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate(DateTime? previous) async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    final scope = ref.read(sessionScopeProvider);
    final draft = widget.snapshot.id;
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      final selected = await chooseIdentityBirthDate(
        context,
        widget.options,
        previous ?? widget.options.initialBirthDate,
      );
      if (selected != null &&
          mounted &&
          scope == ref.read(sessionScopeProvider) &&
          ref.read(identityVerificationControllerProvider).snapshot?.id ==
              draft) {
        ref.read(identityFormControllerProvider.notifier).birth(selected);
      }
    } finally {
      _sheetOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final form = ref.watch(identityFormControllerProvider);
    final protocol = ref.watch(identityVerificationControllerProvider);
    final controller = ref.read(identityFormControllerProvider.notifier);
    final busy = form.busy || protocol.busy;
    final locked = busy || protocol.operationUncertain;
    final error = switch (form.error) {
      null => null,
      'invalid_name' => s.accountIdentityFormNameError,
      'invalid_details' => s.accountIdentityFormDetailsError,
      _ => s.accountDetailError,
    };
    if (widget.snapshot.step == IdentityVerificationStep.name) {
      return IdentityNameScreen(
        firstName: _first,
        lastName: _last,
        nameLimit: widget.options.maximumNameLength,
        onBack: widget.onBack,
        onContinue: busy ? null : () => unawaited(controller.submitNames()),
        onChanged: () => controller.names(_first.text, _last.text),
        hasUnread: widget.hasUnread,
        fromScan:
            widget.snapshot.firstName != null &&
            widget.snapshot.lastName != null,
        busy: busy,
        readOnly: locked,
        error: error,
      );
    }
    return IdentityDetailsScreen(
      documentNumber: _number,
      birthDate: _birth,
      idLength: widget.options.idLength,
      onBack: widget.onBack,
      onSubmit: busy ? null : () => unawaited(controller.submitDetails()),
      onBirthDate: locked
          ? null
          : () => unawaited(_pickBirthDate(form.birthDate)),
      onChanged: () => controller.number(_number.text),
      hasUnread: widget.hasUnread,
      busy: busy,
      readOnly: locked,
      error: error,
    );
  }
}
