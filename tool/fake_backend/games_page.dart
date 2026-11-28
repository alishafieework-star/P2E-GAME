import 'dart:io';

import 'package:mygame_p2e/app/platform/dev_games_server.dart';

DevGamesJsonLoader _loadFiles(Directory fixtures) => (asset) async {
  final name = asset.split('/').last;
  final file = File('${fixtures.path}/$name');
  return await file.exists() ? file.readAsString() : null;
};

Future<void> serveGamesPage(
  HttpRequest request,
  Directory fixtures,
  String media,
) => serveDevGamesPage(request, _loadFiles(fixtures), media);

Future<String> buildGamesCatalog(
  Directory fixtures,
  String media,
  String language,
) => buildDevGamesCatalog(_loadFiles(fixtures), media, language);
