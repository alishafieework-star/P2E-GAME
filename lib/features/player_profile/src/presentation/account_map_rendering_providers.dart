import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/session/session.dart';
import '../../../../shared/backend/address_map_rendering.dart';
import 'account_menu_providers.dart';

/// Retain confirmed presentation capability through same-scope refresh, never
/// through account replacement. Every tile still requires server authorization.
class AccountMapRendering extends Notifier<AddressMapRendering?> {
  @override
  AddressMapRendering? build() {
    final scope = ref.watch(sessionScopeProvider);
    if (ref.watch(sessionControllerProvider) != SessionStatus.signedIn) {
      return null;
    }
    AddressMapRendering? parse(Object? raw) {
      try {
        return AddressMapRendering.fromJson(raw);
      } on FormatException {
        return null;
      }
    }

    ref.listen(accountMenuDataProvider, (_, next) {
      if (!ref.mounted ||
          ref.read(sessionScopeProvider) != scope ||
          ref.read(sessionControllerProvider) != SessionStatus.signedIn ||
          next.isLoading ||
          next.hasError) {
        return;
      }
      final capability = parse(next.value?['addressMapRendering']);
      if (state != capability) state = capability;
    });
    final initial = ref.read(accountMenuDataProvider);
    return initial.isLoading || initial.hasError
        ? null
        : parse(initial.value?['addressMapRendering']);
  }
}

final accountMapRenderingProvider =
    NotifierProvider.autoDispose<AccountMapRendering, AddressMapRendering?>(
      AccountMapRendering.new,
    );
