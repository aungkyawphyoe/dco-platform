import 'dart:io';

import 'account_lifecycle.dart';

/// Run before opening Drift or restoring a session. A failed reset must finish
/// on retry before any old outbox can be sent to the new backend.
Future<void> resetPreBaselineStorage({
  required Directory documents,
  required Directory support,
  required Directory temporary,
  required Future<void> Function() clearCredentials,
  required Future<void> Function() cancelNotifications,
}) async {
  final marker = File('${support.path}/dco-storage-baseline-v1');
  if (await marker.exists()) return;

  await clearCredentials();
  await cancelNotifications();
  final database = RegExp(
    r'^dco_(owner|org_[\w-]+)\.sqlite(-wal|-shm|-journal)?$',
  );
  for (final root in {documents.path, support.path}) {
    final directory = Directory(root);
    if (!await directory.exists()) continue;
    await for (final file in directory.list(followLinks: false)) {
      final name = file.path.split(Platform.pathSeparator).last;
      if (file is File && database.hasMatch(name)) await file.delete();
    }
  }
  await cleanAccountFiles(
    documentsDirectory: documents,
    supportDirectory: support,
    temporaryDirectory: temporary,
  );
  await FileLifecycleJournal(File('${support.path}/account-lifecycle.json'))
      .write({
        'installed': true,
        'locked_user_id': null,
        'cleanup_pending': false,
      });
  // The marker is independent of logout, account deletion and schema versions.
  await marker.create();
}
