import 'dart:io';

import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/core/storage/account_lifecycle.dart';
import 'package:dco_mobile/core/storage/baseline_reset.dart';
import 'package:dco_mobile/core/sync/outbox_models.dart';
import 'package:dco_mobile/core/sync/outbox_writer.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root, documents, support, temporary;
  int credentials = 0, notifications = 0;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('dco-cutover-');
    documents = await Directory('${root.path}/docs').create();
    support = await Directory('${root.path}/support').create();
    temporary = await Directory('${root.path}/tmp').create();
    credentials = notifications = 0;
  });
  tearDown(() => root.delete(recursive: true));

  Future<void> reset({bool interrupt = false}) => resetPreBaselineStorage(
    documents: documents,
    support: support,
    temporary: temporary,
    clearCredentials: () async {
      credentials++;
    },
    cancelNotifications: () async {
      if (interrupt) throw StateError('interrupted');
      notifications++;
    },
  );

  Future<void> queue(File file, String user) async {
    final db = AppDatabase(NativeDatabase(file));
    await OutboxWriter(db).enqueue(
      userId: user,
      entityType: 'expense',
      entityId: 'local',
      op: OutboxOp.upsert,
      payload: {'amount': 100},
    );
    await db.close();
  }

  test(
    'drops pre-cutover outboxes, sidecars and caches once across scopes',
    () async {
      final owner = File('${documents.path}/dco_owner.sqlite');
      final fleet = File('${support.path}/dco_org_driver-1_fleet-2.sqlite');
      await queue(owner, 'old');
      await queue(fleet, 'driver');
      final extra = [
        File('${fleet.path}-wal'),
        File('${owner.path}-shm'),
        File('${owner.path}-journal'),
        File('${documents.path}/vehicles/photo'),
        File('${support.path}/documents/doc'),
        File('${temporary.path}/upload'),
      ];
      for (final f in extra) {
        await f.create(recursive: true);
      }
      final other = await File('${documents.path}/other.sqlite').create();
      final journal = FileLifecycleJournal(
        File('${support.path}/account-lifecycle.json'),
      );
      await journal.write({'locked_user_id': 'old', 'cleanup_pending': true});
      await reset();
      for (final f in [owner, fleet, ...extra]) {
        expect(await f.exists(), isFalse, reason: f.path);
      }
      expect(await other.exists(), isTrue);
      expect((await journal.read())!['locked_user_id'], isNull);
      await queue(owner, 'new');
      await queue(fleet, 'new');
      await reset();
      for (final f in [owner, fleet]) {
        final db = AppDatabase(NativeDatabase(f));
        expect((await db.select(db.outboxEntries).getSingle()).userId, 'new');
        await db.close();
      }
      expect([credentials, notifications], [1, 1]);
    },
  );

  test('an interruption cannot mark an unfinished reset complete', () async {
    final old = await File('${documents.path}/dco_owner.sqlite').create();
    await expectLater(reset(interrupt: true), throwsStateError);
    await reset();
    expect(await old.exists(), isFalse);
    expect([credentials, notifications], [2, 1]);
  });
}
