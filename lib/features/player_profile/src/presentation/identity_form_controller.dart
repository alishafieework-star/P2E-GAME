import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/formatting/digits.dart';
import '../../../../shared/session/session.dart';
import '../domain/identity_verification.dart';
import 'identity_verification_controller.dart';

final class IdentityFormState {
  const IdentityFormState({
    this.firstName = '',
    this.lastName = '',
    this.documentNumber = '',
    this.birthDate,
    this.namesEdited = false,
    this.detailsEdited = false,
    this.busy = false,
    this.error,
  });
  final String firstName, lastName, documentNumber;
  final DateTime? birthDate;
  final bool namesEdited, detailsEdited, busy;
  final String? error;
}

/// Per-draft form values are memory-only. Dirty values survive server refresh;
/// a changed actor/draft drops them. Only acknowledged commands advance steps.
class IdentityFormController extends Notifier<IdentityFormState> {
  int _generation = 0;
  @override
  IdentityFormState build() {
    ref.watch(sessionScopeProvider);
    ref.watch(sessionControllerProvider);
    ref.watch(
      identityVerificationControllerProvider.select((s) => s.snapshot?.id),
    );
    _generation++;
    ref.listen(
      identityVerificationControllerProvider.select((s) => s.snapshot),
      (_, next) {
        if (next == null) return;
        state = IdentityFormState(
          firstName: state.namesEdited ? state.firstName : next.firstName ?? '',
          lastName: state.namesEdited ? state.lastName : next.lastName ?? '',
          documentNumber: state.detailsEdited
              ? state.documentNumber
              : next.documentNumber ?? '',
          birthDate: state.detailsEdited ? state.birthDate : next.birthDate,
          namesEdited: state.namesEdited,
          detailsEdited: state.detailsEdited,
          busy: state.busy,
          error: state.error,
        );
      },
    );
    final s = ref.read(identityVerificationControllerProvider).snapshot;
    return IdentityFormState(
      firstName: s?.firstName ?? '',
      lastName: s?.lastName ?? '',
      documentNumber: s?.documentNumber ?? '',
      birthDate: s?.birthDate,
    );
  }

  IdentityVerificationState get _protocol =>
      ref.read(identityVerificationControllerProvider);
  IdentityVerificationController get _commands =>
      ref.read(identityVerificationControllerProvider.notifier);
  bool get _editable =>
      !state.busy &&
      !_protocol.busy &&
      !_protocol.operationUncertain &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  IdentityFormState _copy({
    String? firstName,
    String? lastName,
    String? number,
    DateTime? birthDate,
    bool? namesEdited,
    bool? detailsEdited,
    bool busy = false,
    String? error,
  }) => IdentityFormState(
    firstName: firstName ?? state.firstName,
    lastName: lastName ?? state.lastName,
    documentNumber: number ?? state.documentNumber,
    birthDate: birthDate ?? state.birthDate,
    namesEdited: namesEdited ?? state.namesEdited,
    detailsEdited: detailsEdited ?? state.detailsEdited,
    busy: busy,
    error: error,
  );
  void names(String first, String last) {
    if (!_editable ||
        _protocol.snapshot?.step != IdentityVerificationStep.name) {
      return;
    }
    state = _copy(firstName: first, lastName: last, namesEdited: true);
  }

  void number(String number) {
    if (!_editable ||
        _protocol.snapshot?.step != IdentityVerificationStep.details) {
      return;
    }
    state = _copy(number: normalizeDigits(number), detailsEdited: true);
  }

  bool birth(DateTime value) {
    final o = _protocol.options;
    if (!_editable ||
        o == null ||
        _protocol.snapshot?.step != IdentityVerificationStep.details) {
      return false;
    }
    final date = DateTime.utc(value.year, value.month, value.day);
    if (date.isBefore(o.minimumBirthDate) || date.isAfter(o.maximumBirthDate)) {
      return false;
    }
    state = _copy(birthDate: date, detailsEdited: true);
    return true;
  }

  bool _current(int generation, SessionScope scope, String id) =>
      ref.mounted &&
      generation == _generation &&
      scope == ref.read(sessionScopeProvider) &&
      _protocol.snapshot?.id == id &&
      ref.read(sessionControllerProvider) == SessionStatus.signedIn;
  Future<bool> submitNames() => _submit(true);
  Future<bool> submitDetails() => _submit(false);
  Future<bool> _submit(bool names) async {
    if (state.busy || _protocol.busy) return false;
    final snapshot = _protocol.snapshot, o = _protocol.options;
    if (snapshot == null || o == null) return false;
    final expected = names
        ? IdentityVerificationStep.name
        : IdentityVerificationStep.details;
    if (snapshot.step != expected && !_protocol.operationUncertain) {
      return false;
    }
    final scope = ref.read(sessionScopeProvider), generation = ++_generation;
    if (!_protocol.operationUncertain) {
      if (names) {
        bool valid(String value) =>
            value.trim().isNotEmpty &&
            value.runes.length <= o.maximumNameLength &&
            !value.runes.any((c) => c < 32 || c == 127);
        if (!valid(state.firstName) || !valid(state.lastName)) {
          state = _copy(error: 'invalid_name');
          return false;
        }
      } else {
        if (!RegExp('^[0-9]{${o.idLength}}\$').hasMatch(state.documentNumber) ||
            state.birthDate == null ||
            state.birthDate!.isBefore(o.minimumBirthDate) ||
            state.birthDate!.isAfter(o.maximumBirthDate)) {
          state = _copy(error: 'invalid_details');
          return false;
        }
      }
    }
    state = _copy(busy: true);
    final accepted = _protocol.operationUncertain
        ? await _commands.retry()
        : await _commands.send(
            names
                ? IdentityVerificationAction.name
                : IdentityVerificationAction.details,
            names
                ? {
                    'firstName': state.firstName.trim(),
                    'lastName': state.lastName.trim(),
                  }
                : {
                    'documentNumber': state.documentNumber,
                    'birthDate': state.birthDate!.toIso8601String().substring(
                      0,
                      10,
                    ),
                  },
          );
    if (!_current(generation, scope, snapshot.id)) return false;
    state = _copy(error: accepted ? null : _protocol.error);
    return accepted &&
        _protocol.snapshot?.step ==
            (names
                ? IdentityVerificationStep.details
                : IdentityVerificationStep.checking);
  }
}

final identityFormControllerProvider =
    NotifierProvider<IdentityFormController, IdentityFormState>(
      IdentityFormController.new,
    );
