import 'dart:io';

import '../../test/features/player_profile/support/account_menu_content_cases.dart';

/// Runs only the dependency-free account display codec cases when Flutter's
/// runner is unavailable. A pass here is not a phase or platform acceptance.
void main() {
  var count = 0;
  accountMenuContentCases((name, body) {
    body();
    count++;
    stdout.writeln('PASS: $name');
  });
  stdout.writeln(
    'Account content boundary: $count cases passed; Flutter checks separate.',
  );
}
