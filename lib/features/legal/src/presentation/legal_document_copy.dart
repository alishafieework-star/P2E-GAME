/// Copy for one legal document, already localized.
class LegalCopy {
  const LegalCopy({
    required this.updated,
    required this.read,
    required this.summary,
    required this.points,
    required this.sections,
    required this.ending,
  });

  final String updated, read, summary, ending;
  final List<String> points;
  final List<(String, String)> sections;
}
