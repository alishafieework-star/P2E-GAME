/// Composition-root integration. Implementations launch a provider-owned page
/// and return only after the initiated operation is confirmed by the backend.
/// No external-provider password or app authentication token enters this API.
abstract class AccountLinkAuthorization {
  Future<void> authorize(String providerId);

  /// Keeps an uncertain completion retryable until the caller confirms readback.
  void acknowledge(String providerId) {}
  String? get pendingProviderId => null;
}

final class AccountLinkCancelled implements Exception {
  const AccountLinkCancelled();
}

abstract interface class AccountLinkBrowser {
  Future<AccountLinkBrowserSession> open(Uri url);
}

abstract interface class AccountLinkBrowserSession {
  bool get isClosed;
  Future<void> get closed;
  Future<void> close();
}
