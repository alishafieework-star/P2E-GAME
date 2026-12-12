import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/app/config/app_config.dart';

void main() {
  const https = 'https://player.example.com';
  const base = '$https/api/persons';

  AppConfig build(Map<String, String> values, {bool release = false}) =>
      AppConfig.fromValues(values, release: release);

  group('release builds are never dev or fake (D-461)', () {
    test('a release build with APP_ENV=dev is rejected', () {
      expect(
        () => build({'APP_ENV': 'dev'}, release: true),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('release build cannot use APP_ENV=dev'),
          ),
        ),
      );
    });

    test('a release build with the fake backend is rejected', () {
      expect(
        () =>
            build({'APP_ENV': 'stage', 'BACKEND_MODE': 'fake'}, release: true),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('fake backend'),
          ),
        ),
      );
    });

    test('prod can never use the fake backend, in any build', () {
      for (final release in [false, true]) {
        expect(
          () => build({
            'APP_ENV': 'prod',
            'BACKEND_MODE': 'fake',
          }, release: release),
          throwsFormatException,
        );
      }
    });

    test('a non-release build keeps dev and fake as the default', () {
      final config = build({});
      expect(config.environment, AppEnvironment.dev);
      expect(config.backendMode, BackendMode.fake);
    });

    test('stage and prod default to the remote backend', () {
      for (final env in ['stage', 'prod']) {
        expect(build({'APP_ENV': env}).backendMode, BackendMode.remote);
        expect(
          build({'APP_ENV': env}, release: true).backendMode,
          BackendMode.remote,
        );
      }
    });
  });

  group('TLS and Origin', () {
    test('release and prod require https for base and origin', () {
      for (final (env, release) in [
        ('stage', true),
        ('prod', false),
        ('prod', true),
      ]) {
        expect(
          () => build({
            'APP_ENV': env,
            'REMOTE_API_BASE': 'http://player.example.com/api/persons',
          }, release: release),
          throwsFormatException,
          reason: '$env release=$release base',
        );
        expect(
          () => build({
            'APP_ENV': env,
            'REMOTE_API_ORIGIN': 'http://player.example.com',
          }, release: release),
          throwsFormatException,
          reason: '$env release=$release origin',
        );
        expect(
          build({
            'APP_ENV': env,
            'REMOTE_API_BASE': base,
            'REMOTE_API_ORIGIN': https,
          }, release: release).remoteApiBase,
          base,
        );
      }
    });

    test('a non-release dev or stage build may use a local http gateway', () {
      for (final env in ['dev', 'stage']) {
        final config = build({
          'APP_ENV': env,
          'BACKEND_MODE': 'remote',
          'REMOTE_API_BASE': 'http://10.0.2.2:8999/api/persons',
          'REMOTE_API_ORIGIN': 'http://10.0.2.2:8999',
        });
        expect(config.remoteApiOrigin, 'http://10.0.2.2:8999');
      }
    });

    test('the Origin must equal the origin of the base', () {
      expect(
        () => build({
          'APP_ENV': 'stage',
          'REMOTE_API_BASE': base,
          'REMOTE_API_ORIGIN': 'https://other.example.com',
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('must equal the origin'),
          ),
        ),
      );
      // Scheme and port are part of the origin.
      expect(
        () => build({
          'APP_ENV': 'dev',
          'REMOTE_API_BASE': 'http://localhost:8999/api/persons',
          'REMOTE_API_ORIGIN': 'http://localhost:4003',
        }),
        throwsFormatException,
      );
      // An explicit default port is the same origin.
      expect(
        build({
          'APP_ENV': 'stage',
          'REMOTE_API_BASE': 'https://player.example.com:443/api/persons',
          'REMOTE_API_ORIGIN': https,
        }).remoteApiOrigin,
        https,
      );
    });

    test('a base or origin alone, and malformed values, keep their rules', () {
      expect(build({'REMOTE_API_BASE': base}).remoteApiBase, base);
      expect(build({'REMOTE_API_ORIGIN': https}).remoteApiOrigin, https);
      expect(() => build({'REMOTE_API_BASE': '$base/'}), throwsFormatException);
      expect(
        () => build({'REMOTE_API_ORIGIN': '$https/'}),
        throwsFormatException,
      );
      expect(
        () => build({'REMOTE_API_ORIGIN': '$https/path'}),
        throwsFormatException,
      );
      expect(
        () => build({'REMOTE_API_BASE': 'ftp://player.example.com/x'}),
        throwsFormatException,
      );
    });
  });

  group('compile-time constants', () {
    test('this test build is not a release build', () {
      // `flutter test` is not `dart.vm.product`, so the default is dev.
      expect(kAppEnvironmentName, 'dev');
      expect(kBackendModeName, 'fake');
      expect(kDevEnvironment, isTrue);
      expect(kUseFakeBackend, isTrue);
    });
  });
}
