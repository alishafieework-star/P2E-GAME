import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/account_invite_data.dart';
import '../domain/account_menu_content.dart';
import '../domain/account_menu_data.dart';
import 'account_menu_content_codec.dart';

/// Data-layer mapping dependency; presentation consumes it through providers
/// without importing a codec/transport implementation directly.
final accountMenuContentDecoderProvider =
    Provider<AccountMenuContent Function(Map<String, Object?>)>(
      (_) => decodeAccountMenuContent,
    );

final accountInviteDecoderProvider =
    Provider<AccountInviteData Function(AccountMenuData)>(
      (_) => decodeAccountInviteData,
    );
