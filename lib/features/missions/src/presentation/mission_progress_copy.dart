import 'widgets/quest_card.dart' show QuestStatusPart;

/// Emphasize formatted numeric inputs without assuming English word order.
List<QuestStatusPart> missionProgressParts(String label) {
  final result = <QuestStatusPart>[];
  var cursor = 0;
  for (final match in RegExp(
    r'[0-9\u0660-\u0669\u06f0-\u06f9]+',
  ).allMatches(label)) {
    if (match.start > cursor) {
      result.add(QuestStatusPart(label.substring(cursor, match.start)));
    }
    result.add(QuestStatusPart(match.group(0)!, numeric: true));
    cursor = match.end;
  }
  if (cursor < label.length) {
    result.add(QuestStatusPart(label.substring(cursor)));
  }
  return result;
}
