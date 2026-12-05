import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/providers.dart';
import '../../core/sync/outbox_models.dart';

typedef RouteRun = Map<String, dynamic>;

final driverRoutesProvider = StreamProvider<Map<String, dynamic>>((ref) {
  if (ref.watch(driverOrganizationIdProvider) == null) return Stream.value({});
  final db = ref.watch(recordDatabaseProvider);
  return (db.select(db.appMeta)
        ..where((row) => row.key.equals('driver_routes')))
      .watchSingleOrNull()
      .map((row) {
        return row?.value == null
            ? {}
            : jsonDecode(row!.value!) as Map<String, dynamic>;
      });
});

final pendingRouteEventsProvider = StreamProvider<List<RouteRun>>((ref) {
  if (ref.watch(driverOrganizationIdProvider) == null) return Stream.value([]);
  final db = ref.watch(recordDatabaseProvider);
  return (db.select(db.outboxEntries)
        ..where(
          (row) =>
              row.entityType.equals(OutboxEntityType.routeEvent) &
              row.parked.equals(false),
        )
        ..orderBy([(row) => OrderingTerm.asc(row.id)]))
      .watch()
      .map(
        (rows) =>
            rows.map((row) => jsonDecode(row.payload) as RouteRun).toList(),
      );
});

final routeErrorsProvider = StreamProvider<int>((ref) {
  if (ref.watch(driverOrganizationIdProvider) == null) return Stream.value(0);
  final db = ref.watch(recordDatabaseProvider);
  return (db.select(db.appMeta)..where((row) => row.key.like('route_error:%')))
      .watch()
      .map((rows) => rows.length);
});

Map<String, Object> routeEvent(RouteRun run, Map<String, Object> action) => {
  'id': const Uuid().v4(),
  'run_id': run['id'] as String,
  'revision': run['revision'] as int,
  'event_at': DateTime.now().toUtc().toIso8601String(),
  'action': action,
};

Future<void> queueRouteEvent(
  WidgetRef ref,
  RouteRun run,
  Map<String, Object> action,
) async {
  final user = ref.read(currentUserIdProvider);
  if (user == null || ref.read(driverOrganizationIdProvider) == null) return;
  final event = routeEvent(run, action);
  final sync = ref.read(syncEngineProvider);
  await ref
      .read(outboxWriterProvider)
      .enqueue(
        userId: user,
        entityType: OutboxEntityType.routeEvent,
        entityId: event['id'] as String,
        op: OutboxOp.upsert,
        payload: event,
      );
  sync.requestSync();
}
