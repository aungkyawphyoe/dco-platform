import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/providers.dart';
import 'data/repositories/mobile_release_repository.dart';
import 'domain/entities/mobile_release.dart';

final appPackageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

final _repository = Provider<MobileReleaseRepository?>((ref) {
  if (kIsWeb) return null;
  final platform = switch (defaultTargetPlatform) {
    TargetPlatform.android => ReleasePlatform.android,
    TargetPlatform.iOS => ReleasePlatform.ios,
    _ => null,
  };
  if (platform == null) return null;
  return MobileReleaseRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    platform,
  );
});

final mobileReleaseRefreshProvider = Provider<void>((ref) {
  ref.listen(syncStatusProvider, (previous, next) async {
    final completed = next.asData?.value.completedSince(previous?.asData?.value);
    if (completed != true) return;
    try {
      await ref.read(_repository)?.refresh();
    } catch (_) {
      // A failed release check leaves the cached notice and sync result intact.
    }
  });
});

final mobileReleaseProvider = StreamProvider<MobileRelease?>(
  (ref) => ref.watch(_repository)?.watch() ?? Stream.value(null),
);
