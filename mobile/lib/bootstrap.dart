import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'core/storage/account_lifecycle.dart';
import 'core/storage/baseline_reset.dart';
import 'core/gating/license_store.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/analytics/analytics.dart';
import 'core/analytics/firebase_analytics_sink.dart';
import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/notifications/flutter_local_notification_client.dart';
import 'core/providers.dart';
import 'core/storage/entry_preferences.dart';
import 'core/storage/secure_token_store.dart';

Future<List<Override>> bootstrap() async {
  final config = AppConfig.fromEnvironment();
  final tokenStore = SecureTokenStore();
  final notifications = FlutterLocalNotificationClient();
  await notifications.initialize();
  late final AccountLifecycle lifecycle;
  final support = await getApplicationSupportDirectory();
  await resetPreBaselineStorage(
    support: support,
    documents: await getApplicationDocumentsDirectory(),
    temporary: await getTemporaryDirectory(),
    clearCredentials: () async {
      await tokenStore.clear();
      await SecureLicenseStore().clearAll();
    },
    cancelNotifications: notifications.cancelAll,
  );
  final database = AppDatabase();
  lifecycle = AccountLifecycle(
    primary: database,
    tokens: tokenStore,
    notifications: notifications,
    journal: FileLifecycleJournal(
      File('${support.path}/account-lifecycle.json'),
    ),
    clearSecrets: () => SecureLicenseStore().clearAll(),
    cleanFiles: cleanAccountFiles,
    discoverDatabases: () => lifecycle.openInactiveDatabases(),
  );
  try {
    await lifecycle.initialize();
  } catch (_) {
    /* The session gate retries incomplete cleanup. */
  }
  final analytics = await _initAnalytics(config);
  return [
    accountLifecycleProvider.overrideWithValue(lifecycle),
    appConfigProvider.overrideWithValue(config),
    tokenStoreProvider.overrideWithValue(tokenStore),
    appDatabaseProvider.overrideWithValue(database),
    localNotificationClientProvider.overrideWithValue(notifications),
    analyticsProvider.overrideWithValue(analytics),
    initialEntryThemeProvider.overrideWithValue(
      await _readEntryTheme(database),
    ),
  ];
}

/// Reads the device-wide appearance choice before `runApp` so the splash
/// honors Light / Dark instead of briefly defaulting to System.
Future<String?> _readEntryTheme(AppDatabase database) async {
  try {
    final row = await (database.select(
      database.appMeta,
    )..where((r) => r.key.equals('entry.theme'))).getSingleOrNull();
    return row?.value;
  } catch (_) {
    return null;
  }
}

/// Best-effort Firebase init. When the native config files are absent (a
/// fresh checkout or a build without `flutterfire configure`) the app must
/// still start — analytics just no-ops.
Future<Analytics> _initAnalytics(AppConfig config) async {
  if (!config.analyticsEnabled) return const Analytics();
  try {
    await Firebase.initializeApp();
    return Analytics(FirebaseAnalyticsSink(FirebaseAnalytics.instance));
  } catch (error) {
    if (kDebugMode) {
      debugPrint(
        '[analytics] Firebase is not configured; analytics disabled. '
        'Run `flutterfire configure` and add google-services.json / '
        'GoogleService-Info.plist. Cause: $error',
      );
    }
    return const Analytics();
  }
}
