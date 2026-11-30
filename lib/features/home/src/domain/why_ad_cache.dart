import 'home_extras.dart';

/// Last Why This Ad payload for one account. Not a balance or auth authority.
final class WhyAdCache {
  final _items = <String, HomeWhyAd>{};

  HomeWhyAd? read(String accountId) => _items[accountId];

  void write(String accountId, HomeWhyAd value) {
    if (accountId.isEmpty) return;
    _items[accountId] = value;
  }

  void drop(String accountId) => _items.remove(accountId);
}
