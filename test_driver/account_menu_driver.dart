import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    if (!RegExp(r'^account-[a-z-]+$').hasMatch(name)) return false;
    await File('build/$name.png').writeAsBytes(bytes);
    return true;
  },
);
