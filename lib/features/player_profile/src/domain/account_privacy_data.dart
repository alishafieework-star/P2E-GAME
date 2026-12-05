/// Supported privacy values from the account server, never local defaults.
enum PrivacyAudience { everybody, friends, friendsOfFriends, nobody }

enum PrivacyField {
  photo,
  points,
  activity,
  online,
  clan,
  friendRequests,
  challenges,
  clanInvites;

  Set<PrivacyAudience> get supported => this == clanInvites
      ? PrivacyAudience.values.toSet()
      : {
          PrivacyAudience.everybody,
          PrivacyAudience.friends,
          PrivacyAudience.nobody,
        };
}

enum PrivacyToggle { publicLeaderboards, realName, clanRank }

enum PrivacySectionKind { visibility, leaderboards, interactions }

typedef PrivacyModule = ({PrivacySectionKind kind, List<String> rows});

final class AccountPrivacyData {
  AccountPrivacyData._(this.audiences, this.toggles, this.modules);
  final Map<PrivacyField, PrivacyAudience> audiences;
  final Map<PrivacyToggle, bool> toggles;
  final List<PrivacyModule> modules;

  factory AccountPrivacyData.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Missing account privacy');
    final audiences = <PrivacyField, PrivacyAudience>{};
    for (final field in PrivacyField.values) {
      final raw = json[field.name];
      final matching = field.supported.where((value) => value.name == raw);
      if (matching.length != 1) {
        throw FormatException('Unsupported privacy audience: ${field.name}');
      }
      audiences[field] = matching.single;
    }
    final toggles = <PrivacyToggle, bool>{};
    for (final field in PrivacyToggle.values) {
      final raw = json[field.name];
      if (raw is! bool) {
        throw FormatException('Missing privacy toggle: ${field.name}');
      }
      toggles[field] = raw;
    }
    final rawModules = json['modules'];
    if (rawModules is! List) {
      throw const FormatException('Missing privacy composition');
    }
    final modules = <PrivacyModule>[];
    for (final module in rawModules) {
      if (module is! Map || module['rows'] is! List) {
        throw const FormatException('Invalid privacy module');
      }
      final kinds = PrivacySectionKind.values.where(
        (value) => value.name == module['kind'],
      );
      if (kinds.length != 1) {
        throw const FormatException('Unsupported privacy module');
      }
      final kind = kinds.single;
      final allowed = switch (kind) {
        PrivacySectionKind.visibility => {
          'photo',
          'points',
          'activity',
          'online',
          'clan',
        },
        PrivacySectionKind.leaderboards => {
          'publicLeaderboards',
          'realName',
          'clanRank',
        },
        PrivacySectionKind.interactions => {
          'friendRequests',
          'challenges',
          'clanInvites',
        },
      };
      final rows = module['rows'] as List;
      if (rows.any((row) => !allowed.contains(row)) ||
          rows.toSet().length != rows.length) {
        throw const FormatException('Unsupported privacy module row');
      }
      modules.add((kind: kind, rows: List.unmodifiable(rows.cast<String>())));
    }
    if (modules.map((module) => module.kind).toSet().length != modules.length) {
      throw const FormatException('Duplicate privacy module');
    }
    return AccountPrivacyData._(
      Map.unmodifiable(audiences),
      Map.unmodifiable(toggles),
      List.unmodifiable(modules),
    );
  }
}
