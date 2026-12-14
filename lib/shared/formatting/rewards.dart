import 'digits.dart';
import 'numbers.dart';

/// Display-only formatting. Wire identifiers are never passed through this.
String formatWelcomeBonus(int points, {required String languageCode}) =>
    localizedDigits(
      '+${groupThousands(points, languageCode: languageCode)}',
      languageCode: languageCode,
    );
