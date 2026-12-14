/// Defensive readers for server JSON (audit 3, D9): a wrong or missing field
/// yields null and the caller drops that item, never the page.
typedef Json = Map<String, Object?>;

Json? jsonMap(Object? value) => value is Map<String, Object?> ? value : null;

List<Json> jsonList(Object? value) =>
    value is List ? [for (final item in value) ?jsonMap(item)] : const [];

String? jsonText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

int? jsonInt(Object? value) => value is num ? value.toInt() : null;

double? jsonDouble(Object? value) => value is num ? value.toDouble() : null;

bool jsonBool(Object? value) => value == true;
