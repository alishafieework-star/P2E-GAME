part of 'otp_api.dart';

/// D-320: diagnostic backend only, never a biometric/liveness implementation.
/// Samples are assessed by an explicit server fixture, not by a UI timer.
abstract final class DevIdentityVerificationApi {
  static final _sessions = <String, _IdentityDraft>{};
  static final _starts = <(String, String), String>{};
  static final _replays =
      <(String, String), ({String fingerprint, Map<String, Object?> body})>{};
  static final debugResult = <String, String>{};
  static final debugFaceScenario = <String, String>{};
  static const _documents = [
    'nationalCard',
    'birthCertificate',
    'drivingLicence',
  ];
  static void reset() {
    _sessions.clear();
    _starts.clear();
    _replays.clear();
    debugResult.clear();
    debugFaceScenario.clear();
  }

  static void eraseAccount(String account) {
    final ids = _sessions.values
        .where((d) => d.account == account)
        .map((d) => d.id)
        .toSet();
    _sessions.removeWhere((_, draft) => ids.contains(draft.id));
    _starts.removeWhere((key, _) => key.$1 == account);
    _replays.removeWhere((key, _) => ids.contains(key.$1));
    debugResult.remove(account);
    debugFaceScenario.remove(account);
  }

  static bool _nonce(Object? value) =>
      value is String && RegExp(r'^[A-Za-z0-9_-]{16,96}$').hasMatch(value);
  static String _id() =>
      base64UrlEncode(List.generate(24, (_) => Random.secure().nextInt(256)))
          .replaceAll('=', '');
  static OtpApiResponse _ok(Map<String, Object?> data) =>
      OtpApiResponse(200, jsonEncode(data));
  static OtpApiResponse _error(int status, String code) =>
      OtpApiResponse(status, jsonEncode({'error': code}));
  static OtpApiResponse handle(
    OtpApiRequest request,
    DateTime Function() clock,
  ) {
    final account = DevOtpApi._sessionAccounts[request.authToken];
    final identity = DevOtpApi.identityForSession(request.authToken ?? '');
    if (account == null || identity == null) return _error(401, 'unauthorized');
    final user = identity['id']!;
    final now = clock().toUtc();
    final action = request.path.split('/').last;
    if (request.method != (action == 'options' ? 'GET' : 'POST')) {
      return _error(405, 'method');
    }
    final data = request.body.isEmpty
        ? <String, dynamic>{}
        : DevOtpApi._decode(request.body);
    if (data == null) return _error(400, 'invalid_request');
    if (action == 'options') {
      return _ok({
        'countries': [
          {'code': 'IR', 'label': 'Iran'},
        ],
        'documents': [
          {
            'kind': 'nationalCard',
            'label': 'National card',
            'detail': 'Smart card · front and back',
            'recommended': true,
          },
          {
            'kind': 'birthCertificate',
            'label': 'Birth certificate',
            'detail': 'Smart certificate with your photo',
            'recommended': false,
          },
          {
            'kind': 'drivingLicence',
            'label': 'Driving licence',
            'detail': 'Smart licence · front and back',
            'recommended': false,
          },
        ],
        'defaultCountry': 'IR',
        'defaultDocument': 'nationalCard',
        'minimumBirthDate': '1900-01-01',
        'maximumBirthDate': now.toIso8601String().substring(0, 10),
        'initialBirthDate': '2000-01-01',
        'maximumImageBytes': 3000000,
        'maximumClipBytes': 20000000,
        'imageContentTypes': ['image/jpeg', 'image/png'],
        'sampleIntervalMs': 250,
        'maximumNameLength': 120,
        'idLength': 10,
      });
    }
    if (action == 'start') {
      if (!_nonce(data['requestId'])) return _error(400, 'invalid_request');
      final key = (account, data['requestId'] as String);
      final prior = _starts[key];
      if (prior != null) return _ok(_sessions[prior]!.json());
      final draft = _IdentityDraft(
        _id(),
        _id(),
        account,
        user,
        now.add(const Duration(minutes: 15)),
      );
      _sessions[draft.id] = draft;
      _starts[key] = draft.id;
      return _ok(draft.json());
    }
    final draft = _sessions[data['sessionId']];
    if (draft == null || draft.account != account || draft.user != user) {
      return _error(404, 'session_unavailable');
    }
    if (!draft.expires.isAfter(now)) return _error(410, 'session_expired');
    if (action == 'status') {
      if (draft.step == 'checking' && ++draft.checkingPolls >= 2) {
        final result = debugResult[account] ?? 'verified';
        if (!['verified', 'inReview', 'rejected'].contains(result)) {
          return _error(503, 'assessment_unavailable');
        }
        draft.step = result;
        draft.result = _id();
        draft.revision++;
      }
      return _ok(draft.json());
    }
    if (action != 'command') return _error(404, 'not_found');
    final requestId = data['requestId'],
        values = data['values'],
        command = data['action'];
    if (!_nonce(requestId) ||
        values is! Map ||
        command is! String ||
        data['revision'] is! int) {
      return _error(400, 'invalid_request');
    }
    final replayKey = (draft.id, requestId as String);
    final fingerprint = sha256
        .convert(utf8.encode(jsonEncode([command, data['revision'], values])))
        .toString();
    final previous = _replays[replayKey];
    if (previous != null) {
      return previous.fingerprint == fingerprint
          ? _ok(previous.body)
          : _error(409, 'request_conflict');
    }
    if (command != 'cancel' && data['revision'] != draft.revision) {
      return _error(409, 'revision_conflict');
    }
    if (command == 'cancel') {
      if (!['verified', 'inReview', 'rejected'].contains(draft.step)) {
        draft.step = 'cancelled';
      }
    } else if (command == 'document' && draft.step == 'document') {
      if (values['country'] != 'IR' ||
          !_documents.contains(values['document'])) {
        return _error(422, 'unsupported_document');
      }
      draft.country = values['country'] as String;
      draft.document = values['document'] as String;
      draft.step = 'frontTips';
    } else if (command == 'continue' &&
        ['frontTips', 'frontReview', 'selfieTips'].contains(draft.step)) {
      draft.step = {
        'frontTips': 'frontCamera',
        'frontReview': 'backCamera',
        'selfieTips': 'faceCamera',
      }[draft.step]!;
    } else if (command == 'retake' && draft.step == 'frontReview') {
      draft.front = null;
      draft.step = 'frontCamera';
    } else if (command == 'captureFront' && draft.step == 'frontCamera') {
      if (!_media(values, video: false)) return _error(422, 'invalid_media');
      draft.front = _id();
      draft.step = 'frontReview';
    } else if (command == 'captureBack' && draft.step == 'backCamera') {
      if (!_media(values, video: false)) return _error(422, 'invalid_media');
      draft.back = _id();
      draft.step = 'selfieTips';
    } else if (command == 'frame' &&
        draft.step == 'faceCamera' &&
        !draft.complete) {
      if (!_media(values, video: false)) return _error(422, 'invalid_media');
      final scenario = debugFaceScenario[account] ?? 'guided';
      if (scenario == 'offline') return _error(503, 'assessment_unavailable');
      draft.feedbackSequence++;
      final index = scenario == 'adverse' ? 0 : draft.samples++ % 4;
      draft.quality = ['invalid', 'adjusting', 'tracking', 'accepted'][index];
      draft.fraction = [0.12, 0.3, 0.65, 1.0][index];
      draft.reason = index == 0
          ? 'face_outside_frame'
          : index == 1
          ? 'adjust_distance'
          : null;
      draft.recording = true;
      if (index == 3) {
        draft.accepted.add(['centre', 'left', 'right'][draft.accepted.length]);
        if (draft.accepted.length == 3) {
          draft.complete = true;
          draft.recording = false;
        }
      }
    } else if (command == 'faceClip' &&
        draft.step == 'faceCamera' &&
        draft.complete) {
      if (!_media(values, video: true)) return _error(422, 'invalid_media');
      draft.video = _id();
      draft.step = 'name';
    } else if (command == 'name' && draft.step == 'name') {
      final name = values['name'];
      if (name is! String ||
          name.trim().runes.length < 2 ||
          name.length > 120) {
        return _error(422, 'invalid_name');
      }
      draft.name = name.trim();
      draft.step = 'details';
    } else if (command == 'details' && draft.step == 'details') {
      final birth = values['birthDate'], number = values['documentNumber'];
      DateTime? date;
      if (birth is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(birth)) {
        date = DateTime.tryParse('${birth}T00:00:00Z');
      }
      if (date == null ||
          date.toIso8601String().substring(0, 10) != birth ||
          date.isBefore(DateTime.utc(1900)) ||
          date.isAfter(now) ||
          number is! String ||
          !RegExp(r'^\d{10}$').hasMatch(number)) {
        return _error(422, 'invalid_details');
      }
      draft.birth = birth as String;
      draft.number = number;
      draft.step = 'checking';
    } else {
      return _error(409, 'step_conflict');
    }
    draft.revision++;
    final reply = draft.json();
    _replays[replayKey] = (fingerprint: fingerprint, body: reply);
    return _ok(reply);
  }

  /// Envelope/size validation only. Mock assessment never proves liveness.
  /// Received bytes are not persisted or echoed by this diagnostic endpoint.
  static bool _media(Map values, {required bool video}) {
    final raw = values['data'], mime = values['contentType'];
    final limit = video ? 20000000 : 3000000;
    if (raw is! String ||
        raw.isEmpty ||
        raw.length > ((limit + 2) ~/ 3) * 4 ||
        (video
            ? mime != 'video/mp4'
            : mime != 'image/jpeg' && mime != 'image/png')) {
      return false;
    }
    try {
      final bytes = base64Decode(raw);
      if (bytes.length > limit) return false;
      if (video) {
        return bytes.length >= 12 &&
            utf8.decode(bytes.sublist(4, 8), allowMalformed: true) == 'ftyp';
      }
      if (mime == 'image/png') {
        const signature = [137, 80, 78, 71, 13, 10, 26, 10];
        return bytes.length >= 20 &&
            signature.indexed.every((entry) => bytes[entry.$1] == entry.$2) &&
            utf8.decode(
                  bytes.sublist(bytes.length - 8, bytes.length - 4),
                  allowMalformed: true,
                ) ==
                'IEND';
      }
      return bytes.length >= 4 &&
          bytes[0] == 255 &&
          bytes[1] == 216 &&
          bytes[bytes.length - 2] == 255 &&
          bytes.last == 217;
    } on FormatException {
      return false;
    }
  }
}

final class _IdentityDraft {
  _IdentityDraft(this.id, this.attempt, this.account, this.user, this.expires);
  final String id, attempt, account, user;
  final DateTime expires;
  var revision = 0, feedbackSequence = 0, samples = 0, checkingPolls = 0;
  var step = 'document',
      country = 'IR',
      document = 'nationalCard',
      quality = 'invalid';
  String? front,
      back,
      video,
      name,
      birth,
      number,
      result,
      reason = 'face_outside_frame';
  double fraction = 0;
  bool recording = false, complete = false;
  final accepted = <String>[];
  Map<String, Object?> json() => {
    'sessionId': id,
    'userId': user,
    'attemptId': attempt,
    'revision': revision,
    'step': step,
    'expiresAt': expires.toIso8601String(),
    'country': country,
    'document': document,
    'frontReference': front,
    'backReference': back,
    'videoReference': video,
    'name': name,
    'birthDate': birth,
    'documentNumber': number,
    'resultReference': result,
    if (step == 'faceCamera' || video != null)
      'feedback': {
        'sessionId': id,
        'attemptId': attempt,
        'sequence': feedbackSequence,
        'requestedPose': [
          'centre',
          'left',
          'right',
        ][accepted.length < 3 ? accepted.length : 2],
        'quality': quality,
        'ringFraction': fraction,
        'acceptedPoses': List<String>.of(accepted),
        'recording': recording,
        'captureComplete': complete,
        'reasonCode': reason,
      },
  };
}
