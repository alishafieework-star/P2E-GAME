import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/help_cache.dart';
import '../domain/help_repository.dart';

/// Bound by `lib/app`. Null while no backend is configured; screens then show
/// their error state (production remote wiring is out of scope for now).
final helpRepositoryProvider = Provider<HelpRepository?>((_) => null);

/// Account-scoped on-device copy, bound by `lib/app` only while signed in.
/// Never an authority (D-184).
final helpCacheProvider = Provider<HelpCache?>((_) => null);
