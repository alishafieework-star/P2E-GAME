import '../../../../core/errors/app_failure.dart';

enum MissionLaunchKind { html5, native, web }

final class MissionLaunchTarget {
  const MissionLaunchTarget({
    required this.id,
    required this.name,
    required this.kind,
    this.url,
    this.packageName,
  });
  final String id, name;
  final MissionLaunchKind kind;
  final Uri? url;
  final String? packageName;
}

abstract interface class MissionLaunchResolver {
  Future<Result<MissionLaunchTarget>> resolve(String id);
}
