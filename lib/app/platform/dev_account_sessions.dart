import '../../core/errors/app_failure.dart';
import '../../features/auth/auth_session_data.dart';
import '../../features/player_profile/player_profile_sessions.dart'
    show
        AccountSessions,
        AccountRoster,
        RememberedAccount,
        AccountSelectionResult;
import 'json_http_transport.dart';
import 'remembered_account_sessions.dart';
import 'session_cookie_store.dart';

typedef CandidateSessionTransport = IoJsonTransport Function(
  SessionCookieStore store,
);

/// Development adapter. Credentials remain entirely in app/platform and each
/// selected account is checked on an isolated connection/jar before adoption.
/// The lifecycle owner supplies ordered teardown and a transition-lease guard;
/// constructing this adapter alone does not install or certify those hooks.
final class DevAccountSessions implements AccountSessions {
  DevAccountSessions({
    required this.base,
    required this.active,
    required this.activeCookies,
    required this.remembered,
    required this.beforeChange,
    required this.onChanged,
    required this.canCommit,
    this.onActive,
    this.onFinished,
    CandidateSessionTransport? candidateTransport,
  }) : _candidateTransport =
           candidateTransport ?? ((store) => IoJsonTransport(cookies: store));
  final Uri base;
  final IoJsonTransport active;
  final SessionCookieStore activeCookies;
  final RememberedAccountSessionStore remembered;
  final Future<void> Function(DevSessionIdentity? next) beforeChange;
  final Future<void> Function(DevSessionIdentity? next) onChanged;

  /// Supplied by the lifecycle owner's transition lease, not by the UI.
  final bool Function() canCommit;
  final Future<void> Function(DevSessionIdentity identity)? onActive;
  final void Function()? onFinished;
  final CandidateSessionTransport _candidateTransport;
  int _generation = 0;
  bool _switching = false, _disposed = false;
  IoJsonTransport? _candidate;

  void dispose() {
    _disposed = true;
    _generation++;
    _candidate?.close();
  }

  bool _current(int generation) =>
      !_disposed && generation == _generation && canCommit();
  void _requireCurrent(int generation) {
    if (!_current(generation)) {
      throw const UnauthorizedFailure();
    }
  }

  Future<DevSessionIdentity> _rememberActive(int generation) async {
    final revision = active.sessionRevision;
    final identity = await HttpDevSessionClient(active, base).current();
    final cookies = await activeCookies.readAll();
    _requireCurrent(generation);
    if (active.sessionRevision != revision) throw const UnauthorizedFailure();
    if (cookies[base.host]?['AuthToken']?.isNotEmpty != true) {
      throw const UnauthorizedFailure();
    }
    await remembered.remember(
      RememberedAccountSession(
        identity: identity,
        cookies: {base.host: cookies[base.host]!},
      ),
    );
    _requireCurrent(generation);
    await onActive?.call(identity);
    _requireCurrent(generation);
    return identity;
  }

  @override
  Future<AccountRoster> load() async {
    final generation = _generation;
    _requireCurrent(generation);
    final activeIdentity = await _rememberActive(generation);
    final records = await remembered.read();
    _requireCurrent(generation);
    return AccountRoster(
      activeId: activeIdentity.id,
      accounts: [
        for (final record in records)
          RememberedAccount(
            id: record.identity.id,
            username: record.identity.username,
            contact: record.identity.contact,
          ),
      ],
    );
  }

  @override
  Future<AccountSelectionResult> select(String id) async {
    if (_switching) {
      throw const BusinessFailure('account_change_in_progress');
    }
    final generation = ++_generation;
    _requireCurrent(generation);
    _switching = true;
    var prepared = false;
    try {
      await _rememberActive(generation);
      final originRevision = active.sessionRevision;
      final records = await remembered.read();
      final saved = records
          .where((entry) => entry.identity.id == id)
          .firstOrNull;
      final isolated = MemorySessionCookieStore();
      if (saved != null) await isolated.writeAll(saved.cookies);
      _requireCurrent(generation);
      final candidate = _candidateTransport(isolated);
      _candidate = candidate;
      DevSessionIdentity? selected;
      try {
        selected = await HttpDevSessionClient(candidate, base).current();
      } on UnauthorizedFailure {
        // A rejected candidate is distinct from a network error, and only
        // its isolated transport has seen that401 so far.
        selected = null;
      } finally {
        candidate.close();
        if (identical(_candidate, candidate)) _candidate = null;
      }
      _requireCurrent(generation);
      if (active.sessionRevision != originRevision) {
        throw const UnauthorizedFailure();
      }
      // Never adopt credentials which the server resolves to a different user.
      if (selected != null && selected.id != id) {
        throw const UnauthorizedFailure();
      }
      if (selected != null) {
        // Fallible display/credential cache persistence happens before the
        // lifecycle/adoption commit, never between adoption and scope publish.
        await remembered.remember(
          RememberedAccountSession(
            identity: selected,
            cookies: {base.host: (await isolated.readAll())[base.host]!},
          ),
        );
        _requireCurrent(generation);
      }
      await beforeChange(selected);
      prepared = true;
      _requireCurrent(generation);
      if (selected == null) {
        await active.clearSession();
        await onChanged(null);
        return AccountSelectionResult.authenticationRequired;
      }
      final committed = await active.adoptDevelopmentSession(
        base,
        isolated,
        canCommit: () => _current(generation),
      );
      if (!committed) throw const UnauthorizedFailure();
      await onChanged(selected);
      return AccountSelectionResult.switched;
    } finally {
      if (prepared) onFinished?.call();
      _switching = false;
    }
  }
}
