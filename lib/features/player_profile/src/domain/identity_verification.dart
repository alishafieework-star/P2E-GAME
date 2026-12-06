import 'face_check_feedback.dart';
import 'identity_assessment.dart';

enum IdentityDocumentKind { nationalCard, birthCertificate, drivingLicence }

enum IdentityBirthCalendar { solarHijri }

enum IdentityVerificationAction {
  document,
  continueStep,
  retake,
  captureFront,
  captureBack,
  frame,
  faceClip,
  restartFace,
  retakeBack,
  name,
  details,
  cancel;

  String get wire => this == continueStep ? 'continue' : this.name;
}

enum IdentityVerificationStep {
  document,
  frontTips,
  frontCamera,
  frontReview,
  backCamera,
  selfieTips,
  faceCamera,
  name,
  details,
  checking,
  verified,
  inReview,
  rejected,
  cancelled;

  bool get result => this == verified || this == inReview || this == rejected;
}

String _text(Object? value, [int limit = 512]) {
  if (value is! String || value.trim().isEmpty || value.length > limit) {
    throw const FormatException('Invalid identity text');
  }
  return value;
}

T _enum<T extends Enum>(Object? raw, List<T> values) {
  final matches = values.where((v) => v.name == raw);
  if (matches.length != 1) {
    throw const FormatException('Unsupported identity value');
  }
  return matches.single;
}

DateTime identityWireDate(Object? value) {
  final raw = _text(value, 10);
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) {
    throw const FormatException('Invalid identity date');
  }
  final parsed = DateTime.parse('${raw}T00:00:00Z');
  if (parsed.toIso8601String().substring(0, 10) != raw) {
    throw const FormatException('Invalid identity date');
  }
  return parsed;
}

final class IdentityCountry {
  const IdentityCountry(this.code, this.label);
  final String code, label;
}

final class IdentityDocumentOption {
  const IdentityDocumentOption(
    this.kind,
    this.label,
    this.detail,
    this.recommended,
  );
  final IdentityDocumentKind kind;
  final String label, detail;
  final bool recommended;
}

final class IdentityVerificationOptions {
  IdentityVerificationOptions._(
    this.countries,
    this.documents,
    this.country,
    this.document,
    this.minimumBirthDate,
    this.maximumBirthDate,
    this.initialBirthDate,
    this.maximumImageBytes,
    this.maximumClipBytes,
    this.imageContentTypes,
    this.maximumNameLength,
    this.idLength,
    this.sampleInterval,
    this.birthCalendar,
    this.maximumFaceDuration,
  );
  final List<IdentityCountry> countries;
  final List<IdentityDocumentOption> documents;
  final String country;
  final IdentityDocumentKind document;
  final DateTime minimumBirthDate, maximumBirthDate, initialBirthDate;
  final int maximumImageBytes, maximumClipBytes, maximumNameLength, idLength;
  final List<String> imageContentTypes;
  final Duration sampleInterval;
  final IdentityBirthCalendar birthCalendar;
  final Duration maximumFaceDuration;
  factory IdentityVerificationOptions.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Invalid identity options');
    final rawCountries = json['countries'], rawDocuments = json['documents'];
    if (rawCountries is! List ||
        rawCountries.isEmpty ||
        rawCountries.length > 100 ||
        rawDocuments is! List ||
        rawDocuments.isEmpty ||
        rawDocuments.length > IdentityDocumentKind.values.length) {
      throw const FormatException('Invalid identity choices');
    }
    final countries = <IdentityCountry>[];
    for (final item in rawCountries) {
      if (item is! Map) throw const FormatException('Invalid identity country');
      final code = _text(item['code'], 2);
      if (!RegExp(r'^[A-Z]{2}$').hasMatch(code) ||
          countries.any((c) => c.code == code)) {
        throw const FormatException('Invalid identity country');
      }
      countries.add(IdentityCountry(code, _text(item['label'])));
    }
    final documents = <IdentityDocumentOption>[];
    for (final item in rawDocuments) {
      if (item is! Map || item['recommended'] is! bool) {
        throw const FormatException('Invalid identity document');
      }
      final kind = _enum(item['kind'], IdentityDocumentKind.values);
      if (documents.any((d) => d.kind == kind)) {
        throw const FormatException('Duplicate identity document');
      }
      documents.add(
        IdentityDocumentOption(
          kind,
          _text(item['label']),
          _text(item['detail']),
          item['recommended'] as bool,
        ),
      );
    }
    final country = _text(json['defaultCountry'], 2);
    final document = _enum(
      json['defaultDocument'],
      IdentityDocumentKind.values,
    );
    if (!countries.any((c) => c.code == country) ||
        !documents.any((d) => d.kind == document)) {
      throw const FormatException('Unsupported identity default');
    }
    final min = identityWireDate(json['minimumBirthDate']),
        max = identityWireDate(json['maximumBirthDate']),
        initial = identityWireDate(json['initialBirthDate']);
    if (min.isAfter(max) || initial.isBefore(min) || initial.isAfter(max)) {
      throw const FormatException('Invalid identity date bounds');
    }
    int positive(String key, int maximum) {
      final n = json[key];
      if (n is! int || n <= 0 || n > maximum) {
        throw const FormatException('Invalid identity input policy');
      }
      return n;
    }

    final mediaTypes = json['imageContentTypes'];
    if (mediaTypes is! List ||
        mediaTypes.isEmpty ||
        mediaTypes.length > 2 ||
        mediaTypes.any((v) => v != 'image/jpeg' && v != 'image/png') ||
        mediaTypes.toSet().length != mediaTypes.length) {
      throw const FormatException('Unsupported identity image policy');
    }
    return IdentityVerificationOptions._(
      List.unmodifiable(countries),
      List.unmodifiable(documents),
      country,
      document,
      min,
      max,
      initial,
      positive('maximumImageBytes', 20000000),
      positive('maximumClipBytes', 100000000),
      List<String>.unmodifiable(mediaTypes.cast<String>()),
      positive('maximumNameLength', 512),
      positive('idLength', 128),
      Duration(milliseconds: positive('sampleIntervalMs', 10000)),
      _enum(json['birthCalendar'], IdentityBirthCalendar.values),
      Duration(milliseconds: positive('maximumFaceDurationMs', 300000)),
    );
  }
}

final class IdentityVerificationSnapshot {
  IdentityVerificationSnapshot._({
    required this.id,
    required this.userId,
    required this.attemptId,
    required this.revision,
    required this.step,
    required this.expiresAt,
    required this.country,
    required this.document,
    this.frontReference,
    this.backReference,
    this.videoReference,
    this.feedback,
    this.firstName,
    this.lastName,
    this.birthDate,
    this.documentNumber,
    this.resultReference,
    this.assessment,
  });
  final String id, userId, attemptId, country;
  final int revision;
  final IdentityVerificationStep step;
  final DateTime expiresAt;
  final IdentityDocumentKind document;
  final String? frontReference,
      backReference,
      videoReference,
      firstName,
      lastName,
      documentNumber,
      resultReference;
  final DateTime? birthDate;
  final FaceCheckFeedback? feedback;
  final IdentityAssessment? assessment;
  factory IdentityVerificationSnapshot.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Invalid identity snapshot');
    final id = _text(json['sessionId'], 256),
        user = _text(json['userId'], 256),
        attempt = _text(json['attemptId'], 256);
    final revision = json['revision'], expiry = _text(json['expiresAt']);
    if (revision is! int ||
        revision < 0 ||
        !RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(expiry)) {
      throw const FormatException('Invalid identity revision/expiry');
    }
    final step = _enum(json['step'], IdentityVerificationStep.values);
    final assessed = step == IdentityVerificationStep.checking || step.result;
    if (!assessed && json['assessment'] != null) {
      throw const FormatException('Unexpected identity assessment');
    }
    final country = _text(json['country'], 2);
    if (!RegExp(r'^[A-Z]{2}$').hasMatch(country)) {
      throw const FormatException('Invalid identity country');
    }
    String? optional(String key) => json[key] == null ? null : _text(json[key]);
    final front = optional('frontReference'),
        back = optional('backReference'),
        video = optional('videoReference');
    final feedback = json['feedback'] == null
        ? null
        : FaceCheckFeedback.fromJson(json['feedback']);
    if (feedback != null &&
        (feedback.sessionId != id || feedback.attemptId != attempt)) {
      throw const FormatException('Foreign identity feedback');
    }
    if (step != IdentityVerificationStep.cancelled) {
      if (step.index >= IdentityVerificationStep.frontReview.index &&
          front == null) {
        throw const FormatException('Missing front capture');
      }
      if (step.index >= IdentityVerificationStep.selfieTips.index &&
          back == null) {
        throw const FormatException('Missing back capture');
      }
      if (step.index >= IdentityVerificationStep.name.index &&
          (video == null || feedback?.captureComplete != true)) {
        throw const FormatException('Missing accepted face capture');
      }
      if (step.index >= IdentityVerificationStep.details.index &&
          (optional('firstName') == null || optional('lastName') == null)) {
        throw const FormatException('Missing identity name');
      }
      if (step.index >= IdentityVerificationStep.checking.index &&
          (optional('documentNumber') == null || json['birthDate'] == null)) {
        throw const FormatException('Missing identity details');
      }
      if (step.result && optional('resultReference') == null) {
        throw const FormatException('Missing identity result');
      }
    }
    return IdentityVerificationSnapshot._(
      id: id,
      userId: user,
      attemptId: attempt,
      revision: revision,
      step: step,
      expiresAt: DateTime.parse(expiry).toUtc(),
      country: country,
      document: _enum(json['document'], IdentityDocumentKind.values),
      frontReference: front,
      backReference: back,
      videoReference: video,
      feedback: feedback,
      firstName: optional('firstName'),
      lastName: optional('lastName'),
      documentNumber: optional('documentNumber'),
      birthDate: json['birthDate'] == null
          ? null
          : identityWireDate(json['birthDate']),
      resultReference: optional('resultReference'),
      assessment: assessed
          ? IdentityAssessment.fromJson(json['assessment'], stage: step.name)
          : null,
    );
  }
}

final class IdentityVerificationRequest {
  void Function()? _abort;
  bool _cancelled = false;
  void attach(void Function() abort) {
    if (_cancelled) {
      abort();
    } else {
      _abort = abort;
    }
  }

  void cancel() {
    _cancelled = true;
    _abort?.call();
  }
}

final class IdentityVerificationFailure implements Exception {
  const IdentityVerificationFailure(this.code);
  final String code;
}

abstract interface class IdentityVerificationGateway {
  Future<IdentityVerificationOptions> options(
    IdentityVerificationRequest request,
  );
  Future<IdentityVerificationSnapshot> start(
    String requestId,
    IdentityVerificationRequest request,
  );
  Future<IdentityVerificationSnapshot> fetch(
    String sessionId,
    IdentityVerificationRequest request,
  );
  Future<IdentityVerificationSnapshot> command(
    String sessionId,
    String action,
    int revision,
    String requestId,
    Map<String, Object?> values,
    IdentityVerificationRequest request,
  );
}
