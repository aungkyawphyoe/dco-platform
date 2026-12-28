import 'dart:async';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/sync/sync_engine.dart';
import 'package:dco_mobile/features/settings/data/repositories/mobile_release_repository.dart';
import 'package:dco_mobile/features/settings/domain/entities/mobile_release.dart';
import 'package:dco_mobile/features/settings/mobile_release_providers.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const android = {
    'platform': 'android',
    'version': '1.10.0',
    'build_number': 12,
  };

  test(
    'only successful sync refreshes releases without blocking cached reads',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final dio = Dio();
      addTearDown(dio.close);
      final states = StreamController<SyncState>.broadcast(sync: true);
      addTearDown(states.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          dioProvider.overrideWithValue(dio),
          syncStatusProvider.overrideWith((ref) => states.stream),
        ],
      );
      addTearDown(container.dispose);
      final pending = Completer<void>();
      final started = Completer<void>();
      var calls = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            calls++;
            if (calls == 1) {
              handler.resolve(
                Response(requestOptions: options, data: {'release': android}),
              );
            } else {
              if (!started.isCompleted) started.complete();
              await pending.future;
              handler.reject(DioException(requestOptions: options));
            }
          },
        ),
      );
      container.read(mobileReleaseRefreshProvider);
      states.add(const SyncState());
      states.add(const SyncState(phase: SyncPhase.syncing));
      states.add(const SyncState(phase: SyncPhase.error, errorCode: 'network'));
      await pumpEventQueue();
      expect(calls, 0);
      final first = SyncState(lastSyncedAt: DateTime.utc(2026));
      final cached = Completer<void>();
      container.listen(mobileReleaseProvider, (_, next) {
        if (next.valueOrNull != null && !cached.isCompleted) cached.complete();
      });
      states.add(first);
      await cached.future;
      states.add(first);
      states.add(first.copyWith(phase: SyncPhase.syncing));
      await pumpEventQueue();
      expect(calls, 1);
      states.add(SyncState(lastSyncedAt: DateTime.utc(2026, 2)));
      await started.future;
      expect(
        (await container.read(mobileReleaseProvider.future))?.buildNumber,
        12,
      );
      pending.complete();
      await pumpEventQueue();
      expect(calls, 2);
      expect(
        (await container.read(mobileReleaseProvider.future))?.buildNumber,
        12,
      );
    },
  );

  test('compares numeric versions before build numbers', () {
    final release = MobileRelease.parse(ReleasePlatform.android, android)!;
    expect(release.isNewerThan('1.9.9', '123'), isTrue);
    expect(release.isNewerThan('1.10.0', '9'), isTrue);
    expect(release.isNewerThan('1.10.0', '12'), isFalse);
    expect(release.isNewerThan('1.10.0', '13'), isFalse);
    expect(release.isNewerThan('2.0.0', '1'), isFalse);
    expect(release.isNewerThan('1.10.0', 'unknown'), isFalse);
    expect(release.isNewerThan('bad', '1'), isFalse);
    expect(
      release.storeUrl,
      'https://play.google.com/store/apps/details?id=com.dco.dco_mobile',
    );
  });

  test('iOS accepts only Apple listing URLs', () {
    String? url(String? value) => MobileRelease.parse(ReleasePlatform.ios, {
      ...android,
      'platform': 'ios',
      'app_store_url': value,
    })!.storeUrl;
    for (final invalid in [
      null,
      '',
      'https://apps.apple.com.evil.com/app/id123',
      'https://apps.apple.com:9000/app/id123',
      'https://me@apps.apple.com/app/id123',
      'https://apps.apple.com/app/preview',
      'http://apps.apple.com/app/id123',
    ]) {
      expect(url(invalid), isNull);
    }
    for (final valid in [
      'https://apps.apple.com/app/id123',
      'https://apps.apple.com/mm/app/auto-x/id123?mt=8',
    ]) {
      expect(url(valid), valid);
    }
  });

  test(
    'cache survives offline and invalid responses until explicitly cleared',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final dio = Dio();
      addTearDown(dio.close);
      Map<String, dynamic>? data = {'release': android};
      final paths = <String>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            paths.add(options.path);
            if (data == null) {
              handler.reject(DioException(requestOptions: options));
            } else {
              handler.resolve(Response(requestOptions: options, data: data));
            }
          },
        ),
      );
      MobileReleaseRepository repo(ReleasePlatform platform) =>
          MobileReleaseRepository(db, dio, platform);
      final play = repo(ReleasePlatform.android);
      final ios = repo(ReleasePlatform.ios);
      await play.refresh();
      expect(paths.single, '/mobile-releases/android');
      data = null;
      await expectLater(play.refresh(), throwsA(isA<DioException>()));
      data = {
        'release': {...android, 'platform': 'ios'},
      };
      await play.refresh();
      expect(
        (await repo(ReleasePlatform.android).watch().first)?.buildNumber,
        12,
      );
      expect(await ios.watch().first, isNull);
      await ios.refresh();
      expect(paths.last, '/mobile-releases/ios');
      expect((await ios.watch().first)!.storeUrl, isNull);
      const url = 'https://apps.apple.com/app/id123';
      data = {
        'release': {...android, 'platform': 'ios', 'app_store_url': url},
      };
      await ios.refresh();
      expect((await repo(ReleasePlatform.ios).watch().first)?.storeUrl, url);
      data = {'release': null};
      await play.refresh();
      expect(await play.watch().first, isNull);
      expect((await ios.watch().first)?.storeUrl, url);
    },
  );
}
