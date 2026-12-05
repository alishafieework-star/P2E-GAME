import 'package:mygame_p2e/l10n/generated/app_localizations.dart';

import 'legal_document_copy.dart';

LegalCopy legalCopy(AppLocalizations strings, bool terms) {
  if (terms) {
    return LegalCopy(
      updated: strings.legalUpdated,
      read: strings.legalReadTerms,
      summary: strings.legalTermsSummary,
      points: [
        strings.legalTermsPoint1,
        strings.legalTermsPoint2,
        strings.legalTermsPoint3,
        strings.legalTermsPoint4,
      ],
      sections: [
        (strings.legalTermsTitle1, strings.legalTermsBody1),
        (strings.legalTermsTitle2, strings.legalTermsBody2),
        (strings.legalTermsTitle3, strings.legalTermsBody3),
        (strings.legalTermsTitle4, strings.legalTermsBody4),
        (strings.legalTermsTitle5, strings.legalTermsBody5),
        (strings.legalTermsTitle6, strings.legalTermsBody6),
        (strings.legalTermsTitle7, strings.legalTermsBody7),
        (strings.legalTermsTitle8, strings.legalTermsBody8),
        (strings.legalTermsTitle9, strings.legalTermsBody9),
      ],
      ending: strings.legalTermsEnd,
    );
  }
  return LegalCopy(
    updated: strings.legalUpdated,
    read: strings.legalReadPrivacy,
    summary: strings.legalPrivacySummary,
    points: [
      strings.legalPrivacyPoint1,
      strings.legalPrivacyPoint2,
      strings.legalPrivacyPoint3,
      strings.legalPrivacyPoint4,
    ],
    sections: [
      (strings.legalPrivacyTitle1, strings.legalPrivacyBody1),
      (strings.legalPrivacyTitle2, strings.legalPrivacyBody2),
      (strings.legalPrivacyTitle3, strings.legalPrivacyBody3),
      (strings.legalPrivacyTitle4, strings.legalPrivacyBody4),
      (strings.legalPrivacyTitle5, strings.legalPrivacyBody5),
      (strings.legalPrivacyTitle6, strings.legalPrivacyBody6),
      (strings.legalPrivacyTitle7, strings.legalPrivacyBody7),
      (strings.legalPrivacyTitle8, strings.legalPrivacyBody8),
    ],
    ending: strings.legalPrivacyEnd,
  );
}
