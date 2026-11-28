import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/games/games.dart';
import 'package:mygame_p2e/features/games/src/data/game_details_codec.dart';

AndroidRelease _release({
  int minSdk = 26,
  int versionCode = 2,
  int fileSize = 100,
  List<String> abis = const ['arm64-v8a'],
}) => AndroidRelease(
  packageName: 'com.example.sifu',
  versionCode: versionCode,
  versionName: '1.1.0',
  minSdk: minSdk,
  targetSdk: 35,
  supportedAbis: abis,
  fileSize: fileSize,
  sha256: 'a' * 64,
  signingCertDigest: 'b' * 64,
  downloadUrl: Uri.parse('https://example.test/sifu.apk'),
);

AndroidDeviceFacts _device({
  int sdk = 34,
  List<String> abis = const ['arm64-v8a'],
  int freeBytes = 1000,
  bool canInstallPackages = true,
  int? installedVersionCode,
}) => AndroidDeviceFacts(
  sdk: sdk,
  abis: abis,
  freeBytes: freeBytes,
  canInstallPackages: canInstallPackages,
  installedVersionCode: installedVersionCode,
);

void main() {
  test('a compatible device may install', () {
    expect(androidInstallFault(release: _release(), device: _device()), isNull);
  });

  test('missing install permission blocks before download', () {
    expect(
      androidInstallFault(
        release: _release(),
        device: _device(canInstallPackages: false),
      ),
      AndroidInstallFault.permission,
    );
  });

  test('minSdk, abi, space, and a newer install are rejected', () {
    expect(
      androidInstallFault(
        release: _release(minSdk: 36),
        device: _device(sdk: 34),
      ),
      AndroidInstallFault.minSdk,
    );
    expect(
      androidInstallFault(
        release: _release(),
        device: _device(abis: const ['armeabi-v7a']),
      ),
      AndroidInstallFault.abi,
    );
    expect(
      androidInstallFault(
        release: _release(fileSize: 50),
        device: _device(freeBytes: 10),
      ),
      AndroidInstallFault.space,
    );
    expect(
      androidInstallFault(
        release: _release(versionCode: 2),
        device: _device(installedVersionCode: 3),
      ),
      AndroidInstallFault.downgrade,
    );
  });

  test('an older install is an update and an equal install is not', () {
    expect(
      androidUpdateAvailable(
        release: _release(versionCode: 3),
        installedVersionCode: 2,
      ),
      isTrue,
    );
    expect(
      androidUpdateAvailable(
        release: _release(versionCode: 2),
        installedVersionCode: 2,
      ),
      isFalse,
    );
    expect(
      androidUpdateAvailable(release: _release(), installedVersionCode: null),
      isFalse,
    );
  });

  test('sifu fixture carries an Android release and the HTML5 sample stays a stage', () {
    expect(Html5GameRegistry.isHtml5('sample_html5'), isTrue);
    final details = parseGameDetails(
      File('tool/fake_backend/fixtures/games/sifu.json')
          .readAsStringSync()
          .replaceAll('{{media}}', 'https://example.test'),
    );
    expect(details.androidRelease?.packageName, 'com.example.p2esample');
    expect(details.androidRelease?.versionCode, 2);
  });
}
