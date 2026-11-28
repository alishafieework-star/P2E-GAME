import 'account_menu_data.dart';

typedef LibraryGame = ({
  String id,
  String title,
  String category,
  String artwork,
  int? sizeMb,
  double? rating,
  String? launchKind,
  String? launchTarget,
  String? packageName,
});
typedef WalletMethod = ({String kind, String? identifier, bool primary});
typedef WalletActivity = ({
  String kind,
  String method,
  int minor,
  DateTime? date,
  int? coinCount,
});
typedef InviteMilestone = ({int target, int progress, String reward});
typedef InviteActivity = ({String name, String state});
typedef PlusBenefit = ({String? kind, String label});

extension AccountDestinationData on AccountMenuData {
  Iterable<Map<String, Object?>> _rows(String key) sync* {
    final value = this[key];
    if (value is! List) return;
    for (final row in value) {
      if (row is Map<String, Object?>) yield row;
    }
  }

  List<LibraryGame> library(String key) => [
    for (final row in _rows(key))
      if ((row['id'], row['title']) case (final String id, final String title))
        (
          id: id,
          title: title,
          category: row['category'] as String? ?? '',
          artwork: row['artwork'] as String? ?? '',
          sizeMb: row['sizeMb'] as int?,
          rating: (row['rating'] as num?)?.toDouble(),
          launchKind: row['launchKind'] as String?,
          launchTarget: row['launchTarget'] as String?,
          packageName: row['packageName'] as String?,
        ),
  ];
  List<WalletMethod> get methods => [
    for (final row in _rows('paymentMethods'))
      if (row['kind'] case final String kind)
        (
          kind: kind,
          identifier: row['identifier'] as String?,
          primary: row['primary'] == true,
        ),
  ];
  List<WalletActivity> get activity => [
    for (final row in _rows('walletActivity'))
      if ((row['kind'], row['method'], row['minor']) case (
        final String kind,
        final String method,
        final int minor,
      ))
        (
          kind: kind,
          method: method,
          minor: minor,
          date: row['date'] is String
              ? DateTime.tryParse(row['date'] as String)
              : null,
          coinCount: row['coinCount'] is int ? row['coinCount'] as int : null,
        ),
  ];
  List<InviteMilestone> get milestones => [
    for (final row in _rows('inviteMilestones'))
      if ((row['target'], row['progress'], row['reward'])
          case (final int target, final int progress, final String reward)
          when target > 0)
        (target: target, progress: progress, reward: reward),
  ];
  List<InviteActivity> get invites => [
    for (final row in _rows('inviteActivity'))
      if ((row['name'], row['state']) case (
        final String name,
        final String state,
      ))
        (name: name, state: state),
  ];

  List<PlusBenefit> get plusBenefits => [
    for (final item in this['plusBenefits'] as List? ?? const [])
      if (item case final String label)
        (kind: null, label: label)
      else if (item case {
        'kind': final String kind,
        'label': final String label,
      })
        (kind: kind, label: label),
  ];
}
