import 'dart:typed_data';

import 'account_menu_data.dart';

enum InviteSection { invite, stats, rewards, activity, instructions }

enum InviteRowKind { signup, mission, milestone, badge, person, pending }

enum InviteRewardUnit { points, coins }

typedef InviteRow = ({
  InviteRowKind kind,
  String title,
  String? detail,
  int? amount,
  InviteRewardUnit? unit,
});

typedef InviteStep = ({String title, String detail});

/// A read-only projection of data delivered by the authenticated account API.
final class AccountInviteData {
  AccountInviteData.from(
    AccountMenuData data, {
    required this.qrPng,
    this.isCached = false,
  }) : sections = _sections(data['inviteSections']),
       code = _text(data['inviteCode']),
       link = _link(data['inviteLink']),
       invited = _count(data['invited']),
       joined = _count(data['inviteJoined']),
       earned = _count(data['inviteEarned']),
       rewards = _rows(data['inviteRewardsV2']),
       activity = _rows(data['inviteActivityV2']),
       rewardNote = _text(data['inviteRewardNote']),
       policyNote = _text(data['invitePolicyNote']),
       steps = List.unmodifiable(
         _list(data['inviteInstructions']).map(
           (row) => (
             title: _requiredText(row['title']),
             detail: _requiredText(row['detail']),
           ),
         ),
       );

  final List<InviteSection> sections;
  final String? code, rewardNote, policyNote;
  final Uri? link;
  final Uint8List? qrPng;
  final bool isCached;
  final int? invited, joined, earned;
  final List<InviteRow> rewards, activity;
  final List<InviteStep> steps;

  static List<InviteSection> _sections(Object? value) {
    if (value == null) return const [];
    if (value is! List) throw const FormatException('Invalid invite sections');
    final sections = value.map((item) => _enum(InviteSection.values, item));
    final ordered = sections.toSet();
    if (ordered.length != value.length) {
      throw const FormatException('Repeated invite section');
    }
    return List.unmodifiable(ordered);
  }

  static List<InviteRow> _rows(Object? value) => List.unmodifiable(
    _list(value).map((row) {
      final amount = _count(row['amount']);
      final unit = row['unit'];
      if ((amount == null) != (unit == null)) {
        throw const FormatException('Incomplete invite reward');
      }
      return (
        kind: _enum(InviteRowKind.values, row['kind']),
        title: _requiredText(row['label']),
        detail: _text(row['detail']),
        amount: amount,
        unit: unit == null ? null : _enum(InviteRewardUnit.values, unit),
      );
    }),
  );

  static Iterable<AccountMenuData> _list(Object? value) {
    if (value == null) return const [];
    if (value is! List || value.any((row) => row is! AccountMenuData)) {
      throw const FormatException('Invalid invite rows');
    }
    return value.cast<AccountMenuData>();
  }

  static T _enum<T extends Enum>(List<T> choices, Object? value) {
    for (final choice in choices) {
      if (choice.name == value) return choice;
    }
    throw const FormatException('Unsupported invite presentation');
  }

  static int? _count(Object? value) {
    if (value == null) return null;
    if (value is! int || value < 0) {
      throw const FormatException('Invalid invite count');
    }
    return value;
  }

  static String? _text(Object? value) {
    if (value == null) return null;
    if (value is! String) throw const FormatException('Invalid invite text');
    return value.trim().isEmpty ? null : value;
  }

  static String _requiredText(Object? value) =>
      _text(value) ?? (throw const FormatException('Missing invite text'));

  static Uri? _link(Object? value) {
    final text = _text(value);
    if (text == null) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      throw const FormatException('Invalid invite link');
    }
    return uri;
  }
}
