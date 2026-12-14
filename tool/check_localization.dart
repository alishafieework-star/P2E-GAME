import 'dart:convert';
import 'dart:io';

/// R17 (`docs/RTL/01-rulebook.md`): physical layout and language-code
/// branching stay out of new code, and the ARB files stay in step.
/// Files listed in [legacyPhysical] / [legacyLanguageBranches] held these
/// before the rule and are reviewed screen by screen; their counts may only
/// go down.
List<String> checkLocalization(Directory root) {
  final violations = <String>[];
  const scopes = [
    'lib/features',
    'lib/shared',
    'packages/design_system/lib/src/components',
  ];
  final physical = RegExp(
    r'\bEdgeInsets\.only\([^)]*\b(?:left|right)\s*:|\bEdgeInsets\.fromLTRB\(|'
    r'\bAlignment\.(?:topLeft|topRight|centerLeft|centerRight|bottomLeft|bottomRight)\b|'
    r'\bTextAlign\.(?:left|right)\b|\bBorderRadius\.only\(',
  );
  final positioned = RegExp(r'\bPositioned\(');
  final side = RegExp(r'\b(?:left|right)\s*:');
  final languageBranch = RegExp(
    r"languageCode\s*[!=]=\s*'[a-z]{2}'|'[a-z]{2}'\s*[!=]=\s*\S*languageCode",
  );
  for (final scope in scopes) {
    final dir = Directory('${root.path}/$scope');
    if (!dir.existsSync()) continue;
    for (final file in dir.listSync(recursive: true).whereType<File>()) {
      final path = file.absolute.path
          .substring(root.absolute.path.length + 1)
          .replaceAll('\\', '/');
      if (!path.endsWith('.dart') ||
          path.endsWith('.g.dart') ||
          path.contains('/generated/')) {
        continue;
      }
      final lines = file.readAsLinesSync();
      var physicalCount = 0, branchCount = 0;
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line.trimLeft().startsWith('//')) continue;
        final before = lines.sublist(i < 3 ? 0 : i - 3, i + 1).join(' ');
        final end = i + 4 > lines.length ? lines.length : i + 4;
        final after = lines.sublist(i, end).join(' ');
        final annotated =
            before.contains('PHYSICAL') ||
            (i + 1 < lines.length && lines[i + 1].contains('PHYSICAL'));
        final hit =
            physical.hasMatch(line) ||
            (positioned.hasMatch(line) && side.hasMatch(after));
        if (hit && !annotated) physicalCount++;
        if (languageBranch.hasMatch(line)) branchCount++;
      }
      if (physicalCount > (legacyPhysical[path] ?? 0)) {
        violations.add(
          '$path: physical left/right without // PHYSICAL: reason (R4)',
        );
      }
      if (branchCount > (legacyLanguageBranches[path] ?? 0)) {
        violations.add(
          '$path: languageCode comparison; read AppLocaleProfile (R2)',
        );
      }
    }
  }
  violations.addAll(_checkArb(root));
  return violations;
}

/// Pre-rule physical layout, reviewed per screen in its localization phase.
const legacyPhysical = {
  'lib/features/home/src/presentation/widgets/home_event_banner.dart': 2,
  'lib/features/home/src/presentation/widgets/home_story_tile.dart': 2,
  'lib/features/home/src/presentation/widgets/home_viewer_chrome.dart': 2,
  'lib/features/onboarding/src/presentation/onboarding_climb.dart': 3,
  'lib/features/onboarding/src/presentation/onboarding_quests.dart': 1,
  'lib/features/onboarding/src/presentation/onboarding_ring.dart': 2,
  'lib/features/onboarding/src/presentation/onboarding_wall.dart': 3,
  'lib/features/shop/src/presentation/widgets/shop_receipt_paper.dart': 1,
  'lib/shared/widgets/parallax/app_parallax_canvas.dart': 2,
  'packages/design_system/lib/src/components/progress/app_progress_bar.dart': 1,
};

/// Pre-rule language branches in Account pages, outside the first scope.
const legacyLanguageBranches = {
  'lib/features/player_profile/src/presentation/account_destinations.dart': 1,
  'lib/features/player_profile/src/presentation/account_menu_screen.dart': 1,
  'lib/features/player_profile/src/presentation/account_reference_pages.dart':
      2,
  'lib/features/player_profile/src/presentation/account_responsible_usage.dart':
      1,
  'lib/features/player_profile/src/presentation/account_settings_v2_body.dart':
      3,
};

/// Keys missing from `app_fa.arb` when R17 started; the number may only go
/// down (every new key needs a Persian value).
const legacyMissingPersianKeys = 485;

List<String> _checkArb(Directory root) {
  final violations = <String>[];
  final en = File('${root.path}/l10n/app_en.arb');
  final fa = File('${root.path}/l10n/app_fa.arb');
  if (!en.existsSync() || !fa.existsSync()) return violations;
  Map<String, Object?> read(File file) =>
      (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
  final template = read(en), persian = read(fa);
  Set<String> keys(Map<String, Object?> arb) =>
      arb.keys.where((key) => !key.startsWith('@')).toSet();
  final enKeys = keys(template), faKeys = keys(persian);
  for (final key in faKeys.difference(enKeys)) {
    violations.add('l10n/app_fa.arb: $key is not in the template');
  }
  final missing = enKeys.difference(faKeys).length;
  if (missing > legacyMissingPersianKeys) {
    violations.add(
      'l10n/app_fa.arb: $missing keys missing '
      '(limit $legacyMissingPersianKeys, R17)',
    );
  }
  final placeholder = RegExp(r'\{([A-Za-z_]\w*)\s*[,}]');
  Set<String> names(Object? value) =>
      placeholder.allMatches('$value').map((m) => m[1]!).toSet();
  for (final key in enKeys.intersection(faKeys)) {
    final a = names(template[key]), b = names(persian[key]);
    if (!a.containsAll(b)) {
      violations.add(
        'l10n/app_fa.arb: $key uses a placeholder the template lacks',
      );
    }
  }
  return violations;
}
