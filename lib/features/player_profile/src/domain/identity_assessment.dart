enum IdentityAssessmentRowKind {
  documentReceived,
  faceMatched,
  comparing,
  orderCard,
  claimPrize,
  savedAddresses,
  documentsAndSelfie,
  manualReview,
  notification,
  frontClear,
  backRetake,
  facePassed,
}

enum IdentityAssessmentAction { wait, returnToCaller, retakeBack }

final class IdentityAssessmentRow {
  const IdentityAssessmentRow(this.kind, this.label);
  final IdentityAssessmentRowKind kind;
  final String label;
}

/// The authenticated result declares the visible assessment, available action
/// and polling cadence. The client does not infer capability from the title.
final class IdentityAssessment {
  IdentityAssessment._(
    this.note,
    this.actionLabel,
    this.action,
    this.rows,
    this.pollAfter,
  );
  final String note, actionLabel;
  final IdentityAssessmentAction action;
  final List<IdentityAssessmentRow> rows;
  final Duration? pollAfter;

  factory IdentityAssessment.fromJson(Object? json, {required String stage}) {
    if (json is! Map) {
      throw const FormatException('Missing identity assessment');
    }
    String label(Object? raw, int maximum) {
      if (raw is! String ||
          raw.trim().isEmpty ||
          raw.length > maximum ||
          raw.runes.any((rune) => rune < 32 || rune == 127)) {
        throw const FormatException('Invalid assessment text');
      }
      return raw;
    }

    final roles = switch (stage) {
      'checking' => const {
        IdentityAssessmentRowKind.documentReceived,
        IdentityAssessmentRowKind.faceMatched,
        IdentityAssessmentRowKind.comparing,
      },
      'verified' => const {
        IdentityAssessmentRowKind.orderCard,
        IdentityAssessmentRowKind.claimPrize,
        IdentityAssessmentRowKind.savedAddresses,
      },
      'inReview' => const {
        IdentityAssessmentRowKind.documentsAndSelfie,
        IdentityAssessmentRowKind.manualReview,
        IdentityAssessmentRowKind.notification,
      },
      'rejected' => const {
        IdentityAssessmentRowKind.frontClear,
        IdentityAssessmentRowKind.backRetake,
        IdentityAssessmentRowKind.facePassed,
      },
      _ => throw const FormatException('Unexpected assessment'),
    };
    final action = IdentityAssessmentAction.values
        .where((action) => action.name == json['action'])
        .firstOrNull;
    final cadence = json['pollAfterMs'];
    if (action == null ||
        (stage == 'checking' &&
            (action != IdentityAssessmentAction.wait ||
                cadence is! int ||
                cadence < 250 ||
                cadence > 15000)) ||
        (stage != 'checking' &&
            (cadence != null || action == IdentityAssessmentAction.wait)) ||
        (action == IdentityAssessmentAction.retakeBack &&
            stage != 'rejected')) {
      throw const FormatException('Invalid assessment action');
    }
    final rawRows = json['rows'];
    if (rawRows is! List || rawRows.length > roles.length) {
      throw const FormatException('Invalid assessment rows');
    }
    final rows = <IdentityAssessmentRow>[];
    final seen = <IdentityAssessmentRowKind>{};
    for (final raw in rawRows) {
      if (raw is! Map) throw const FormatException('Invalid assessment row');
      final kind = roles.where((kind) => kind.name == raw['kind']).firstOrNull;
      if (kind == null || !seen.add(kind)) {
        throw const FormatException('Unsupported assessment row');
      }
      rows.add(IdentityAssessmentRow(kind, label(raw['label'], 160)));
    }
    if (action == IdentityAssessmentAction.retakeBack &&
        !seen.contains(IdentityAssessmentRowKind.backRetake)) {
      throw const FormatException('Unspecified retake request');
    }
    return IdentityAssessment._(
      label(json['note'], 320),
      label(json['actionLabel'], 120),
      action,
      List.unmodifiable(rows),
      cadence is int ? Duration(milliseconds: cadence) : null,
    );
  }
}
