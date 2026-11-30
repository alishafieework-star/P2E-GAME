import 'package:mygame_p2e/features/player_profile/src/data/account_menu_content_codec.dart';

typedef RegisterAccountContentCase = void Function(
  String name,
  void Function() body,
);

/// Shared by flutter_test and the SDK-only preflight runner.
/// The latter verifies this pure Dart boundary, never Flutter rendering/auth.
void accountMenuContentCases(RegisterAccountContentCase register) {
  void check(bool condition, String message) {
    if (!condition) throw StateError(message);
  }

  register('absent data remains unknown rather than a Figma sample', () {
    final content = decodeAccountMenuContent(const {});
    check(content.level == null, 'Missing level must remain unknown');
    check(content.walletMinor == null, 'Missing wallet must remain unknown');
    check(content.walletCurrency == null, 'Missing currency stays unknown');
    check(content.contact == null, 'Missing contact must remain unknown');
    check(content.avatarTheme == null, 'Do not fabricate an avatar choice');
    check(content.online == null, 'Do not fabricate online status');
    check(
      content.savedAddressCount == null,
      'Do not fabricate saved addresses',
    );
    check(content.activeInventoryCount == null, 'Do not fabricate inventory');
    check(
      content.verificationNeeded == null,
      'Do not infer verification state',
    );
    check(
      content.discoverableByUsername == null,
      'Do not fabricate a discoverability preference',
    );
  });

  register('server zero, false and raw identity text survive decoding', () {
    final content = decodeAccountMenuContent(const {
      'displayName': 'Example Player',
      'username': 'player_۰۱',
      'contact': '+98 912 000 0000',
      'level': 0,
      'avatarTheme': 0,
      'walletMinor': 0,
      'walletCurrency': 'IRR',
      'online': true,
      'discoverableByUsername': false,
      'savedAddressCount': 0,
      'activeInventoryCount': 0,
      'verificationNeeded': false,
    });
    check(content.username == 'player_۰۱', 'Do not localize wire text here');
    check(content.contact == '+98 912 000 0000', 'Keep raw contact text');
    check(content.level == 0, 'Zero is known data');
    check(content.walletMinor == 0, 'Zero balance is known data');
    check(content.walletCurrency == 'IRR', 'Keep server currency');
    check(content.avatarTheme == 0, 'Zero is a supplied avatar selection');
    check(content.online == true, 'Online status must remain independent');
    check(content.discoverableByUsername == false, 'False is a known choice');
    check(content.savedAddressCount == 0, 'Zero addresses is known');
    check(content.activeInventoryCount == 0, 'Zero inventory is known');
    check(content.verificationNeeded == false, 'False is a server decision');
  });

  register(
    'decoding a different account cannot retain the previous fields',
    () {
      final previous = decodeAccountMenuContent(const {
        'username': 'first_player',
        'level': 11,
        'walletMinor': 1200,
        'walletCurrency': 'USD',
        'discoverableByUsername': true,
      });
      final next = decodeAccountMenuContent(const {
        'username': 'second_player',
      });
      check(next.username == 'second_player', 'Read the supplied account');
      check(next.level == null, 'Do not retain previous account level');
      check(next.walletMinor == null, 'Do not retain previous account wallet');
      check(next.walletCurrency == null, 'Do not retain previous currency');
      check(next.discoverableByUsername == null, 'Do not retain preferences');
      check(previous.level == 11, 'Decoding must not mutate earlier snapshots');
    },
  );

  register('malformed known fields fail without echoing sensitive values', () {
    const badValues = <String, Object>{
      'displayName': 42,
      'username': ['private_value'],
      'contact': {'private_value': true},
      'level': 'private_value',
      'avatarTheme': 1.5,
      'walletMinor': 'private_value',
      'walletCurrency': false,
      'discoverableByUsername': 'private_value',
      'online': 1,
      'savedAddressCount': -1,
      'activeInventoryCount': 'private_value',
      'verificationNeeded': 'private_value',
    };
    for (final entry in badValues.entries) {
      FormatException? failure;
      try {
        decodeAccountMenuContent({entry.key: entry.value});
      } on FormatException catch (error) {
        failure = error;
      }
      check(failure != null, 'Reject malformed ${entry.key}');
      check(
        !failure!.toString().contains('private_value'),
        'Do not expose rejected values in diagnostics',
      );
    }
  });

  register('future fields do not mutate or invalidate known display data', () {
    final wire = <String, Object?>{
      'level': 27,
      'futureModules': [
        {'kind': 'unsupported-kind'},
      ],
    };
    final content = decodeAccountMenuContent(wire);
    check(content.level == 27, 'Preserve the supplied known field');
    check(wire.containsKey('futureModules'), 'Do not mutate the payload');
    // No module is rendered or substituted by this scalar-field codec.
  });
}
