import 'dart:math';

String _selectionId() {
  final random = Random.secure();
  return List.generate(
    24,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Development server inputs from the read-only Settings source, not UI fallbacks.
Map<String, Object?> settingsPrivacyAddressFixture() => {
  // A normalized test selection, not a provider/geolocation result. Its opaque
  // per-account instance ID cannot resolve another account's private draft.
  'addressSelections': [
    {
      'id': _selectionId(),
      'provider': 'neshan',
      'placeName': 'Sheikh Bahaei St.',
      'isDefault': false,
      'address': 'Tehran, Vanak, Mollasadra St., Sheikh Bahaei St., No. 24',
      'coordinate': {'latitude': 35.756, 'longitude': 51.395},
      'plaque': '24',
      'unit': '7',
      'postalCode': '1991945631',
    },
  ],
  'profilePrivacy': <String, Object?>{
    'modules': [
      {
        'kind': 'visibility',
        'rows': ['photo', 'points', 'activity', 'online', 'clan'],
      },
      {
        'kind': 'leaderboards',
        'rows': ['publicLeaderboards', 'realName', 'clanRank'],
      },
      {
        'kind': 'interactions',
        'rows': ['friendRequests', 'challenges', 'clanInvites'],
      },
    ],
    'photo': 'everybody',
    'points': 'friends',
    'activity': 'friends',
    'online': 'nobody',
    'clan': 'everybody',
    'friendRequests': 'everybody',
    'challenges': 'friends',
    'clanInvites': 'friendsOfFriends',
    'publicLeaderboards': true,
    'realName': false,
    'clanRank': true,
  },
  'addresses': <Map<String, Object?>>[
    {
      'id': 'address-home',
      'kind': 'home',
      'isDefault': true,
      'address': 'Tehran, Vanak Sq., Mollasadra St., Sheikh Bahaei St., No. 24',
      'plaque': '24',
      'unit': '7',
      'postalCode': '1991945631',
      'recipient': 'Ardeshir Rashidi',
      'phone': '09128279503',
    },
    {
      'id': 'address-work',
      'kind': 'work',
      'isDefault': false,
      'address': 'Tehran, Jordan, Africa Blvd., Golestan Tower, Floor 9',
      'plaque': '112',
      'unit': '9',
      'postalCode': '1967733415',
    },
  ],
};
