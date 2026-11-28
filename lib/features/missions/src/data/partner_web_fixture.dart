/// Public, non-personal partner documents served only by development hosts.
/// They are not a production application, authentication or signup service.
String? developmentPartnerAppDocument(String path) {
  final name = switch (path) {
    '/partner-apps/app-web.html' => 'Music Box',
    '/partner-apps/app-fitsteps.html' => 'Fit Steps',
    '/partner-apps/app-quick-taxi.html' => 'Quick Taxi',
    _ => null,
  };
  if (name == null) return null;
  return '''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>$name</title></head><body><main><h1>$name</h1><p>Development partner app fixture.</p></main></body></html>''';
}
