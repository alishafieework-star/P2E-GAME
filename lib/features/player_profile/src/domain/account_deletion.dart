/// Source reason identities; the backend owns availability and the actual
/// deletion challenge/outcome. Selecting a reason is never confirmation.
enum AccountDeletionReason {
  noLongerUsed,
  anotherAccount,
  privacy,
  notifications,
  rewards,
  somethingElse,
}

enum AccountDeletionChannel { phone, email }

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty || value.length > 512) {
    throw const FormatException('Invalid deletion response text');
  }
  return value;
}

T _choice<T extends Enum>(Object? value, List<T> values) {
  final matches = values.where((item) => item.name == value);
  if (matches.length != 1) {
    throw const FormatException('Unsupported deletion choice');
  }
  return matches.single;
}

DateTime _instant(Object? value) {
  final raw = _text(value);
  if (!RegExp(r'(Z|[+-][0-9]{2}:[0-9]{2})$').hasMatch(raw)) {
    throw const FormatException('Deletion time must have an explicit zone');
  }
  return DateTime.parse(raw).toUtc();
}

final class AccountDeletionContact {
  const AccountDeletionContact(this.channel, this.label);
  final AccountDeletionChannel channel;
  final String label;
}

final class AccountDeletionOptions {
  AccountDeletionOptions._(
    this.reasons,
    this.contacts,
    this.defaultReason,
    this.defaultChannel,
  );
  final List<AccountDeletionReason> reasons;
  final List<AccountDeletionContact> contacts;
  final AccountDeletionReason? defaultReason;
  final AccountDeletionChannel? defaultChannel;

  factory AccountDeletionOptions.fromJson(Map<String, Object?> data) {
    final rawReasons = data['reasons'], rawContacts = data['channels'];
    if (rawReasons is! List ||
        rawContacts is! List ||
        rawReasons.isEmpty ||
        rawReasons.length > AccountDeletionReason.values.length ||
        rawContacts.isEmpty ||
        rawContacts.length > AccountDeletionChannel.values.length) {
      throw const FormatException('Deletion options unavailable');
    }
    final reasons = [
      for (final value in rawReasons)
        _choice(value, AccountDeletionReason.values),
    ];
    final contacts = [
      for (final row in rawContacts)
        if (row is Map)
          AccountDeletionContact(
            _choice(row['channel'], AccountDeletionChannel.values),
            _text(row['label']),
          )
        else
          throw const FormatException('Invalid deletion contact'),
    ];
    if (reasons.toSet().length != reasons.length ||
        contacts.map((contact) => contact.channel).toSet().length !=
            contacts.length) {
      throw const FormatException('Duplicate deletion choices');
    }
    final reason = data['defaultReason'] == null
        ? null
        : _choice(data['defaultReason'], reasons);
    final channel = data['defaultChannel'] == null
        ? null
        : _choice(
            data['defaultChannel'],
            contacts.map((c) => c.channel).toList(),
          );
    return AccountDeletionOptions._(
      List.unmodifiable(reasons),
      List.unmodifiable(contacts),
      reason,
      channel,
    );
  }
}

final class AccountDeletionChallenge {
  AccountDeletionChallenge._({
    required this.id,
    required this.channel,
    required this.reason,
    required this.destination,
    required this.prefix,
    required this.expiresAt,
    required this.resendAt,
  });
  final String id, destination, prefix;
  final AccountDeletionChannel channel;
  final AccountDeletionReason reason;
  final DateTime expiresAt, resendAt;

  factory AccountDeletionChallenge.fromJson(Map<String, Object?> data) {
    final prefix = _text(data['codePrefix']);
    final expires = _instant(data['expiresAt']);
    final resend = _instant(data['resendAt']);
    if (!RegExp(r'^[A-Z]$').hasMatch(prefix) || !expires.isAfter(resend)) {
      throw const FormatException('Invalid deletion code contract');
    }
    return AccountDeletionChallenge._(
      id: _text(data['challenge']),
      channel: _choice(data['channel'], AccountDeletionChannel.values),
      reason: _choice(data['reason'], AccountDeletionReason.values),
      destination: _text(data['destination']),
      prefix: prefix,
      expiresAt: expires,
      resendAt: resend,
    );
  }

  bool completeCode(String code) => RegExp('^$prefix[0-9]{5}\$').hasMatch(code);
}

/// Server confirmation only. This contains no OTP, credential or authentication
/// authority; root composition validates the issuing account before teardown.
final class AccountDeletionReceipt {
  AccountDeletionReceipt._({
    required this.operationId,
    required this.challenge,
    required this.userId,
    required this.pushUnbound,
    required this.pending,
    required this.resolved,
  });
  final String operationId, challenge, userId;
  final bool pushUnbound;
  final List<String> pending, resolved;

  factory AccountDeletionReceipt.fromJson(Map<String, Object?> data) {
    List<String> references(Object? value) {
      if (value is! List || value.length > 10000) {
        throw const FormatException('Invalid deletion recovery references');
      }
      final result = [for (final id in value) _text(id)];
      if (result.toSet().length != result.length) {
        throw const FormatException('Duplicate deletion recovery reference');
      }
      return List.unmodifiable(result);
    }

    final pending = references(data['pending']);
    final resolved = references(data['resolved']);
    if (data['deleted'] != true ||
        data['pushUnbound'] is! bool ||
        pending.any(resolved.contains)) {
      throw const FormatException('Deletion was not confirmed');
    }
    return AccountDeletionReceipt._(
      operationId: _text(data['operationId']),
      challenge: _text(data['challenge']),
      userId: _text(data['userId']),
      pushUnbound: data['pushUnbound'] as bool,
      pending: pending,
      resolved: resolved,
    );
  }
}

final class AccountDeletionFailure implements Exception {
  const AccountDeletionFailure(this.code);
  final String code;
}

final class AccountDeletionRequest {
  bool cancelled = false;
  void Function()? _abort;
  void attach(void Function() abort) {
    if (cancelled) {
      abort();
    } else {
      _abort = abort;
    }
  }

  void cancel() {
    cancelled = true;
    _abort?.call();
  }
}

abstract interface class AccountDeletionGateway {
  Future<AccountDeletionOptions> options(AccountDeletionRequest request);
  Future<AccountDeletionChallenge> requestCode(
    AccountDeletionReason reason,
    AccountDeletionChannel channel,
    String requestId,
    AccountDeletionRequest request,
  );
  Future<AccountDeletionReceipt> confirm(
    String challenge,
    String code,
    String operationId,
    AccountDeletionRequest request, {
    List<String> knownReferences = const [],
  });
}
