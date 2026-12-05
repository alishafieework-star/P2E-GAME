import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'qr_decode_verifier.dart';

/// One explicitly selected local PNG; never opens the encoded URL.
void main(List<String> arguments) {
  if (arguments.isEmpty || arguments.length > 2) {
    stderr.writeln(
      'Usage: dart run tool/settings/verify_invite_qr_png.dart PNG [EXPECTED_LINK]',
    );
    exitCode = 64;
    return;
  }
  final file = File(arguments[0]);
  final bytes = file.readAsBytesSync();
  final decoded = decodeQrPng(bytes);
  final matches = arguments.length == 2 ? decoded == arguments[1] : null;
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'input': file.absolute.path,
      'pngSha256': sha256.convert(bytes).toString(),
      'decoded': decoded,
      'matchesExpectedLink': matches,
      'decoder': 'zxing2 0.2.4; independent of backend qr encoder',
      'networkNavigationPerformed': false,
      'cameraVerified': false,
    }),
  );
  if (matches == false) exitCode = 1;
}
