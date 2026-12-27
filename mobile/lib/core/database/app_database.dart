import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppMeta,
    VehicleRecords,
    UserProfiles,
    OutboxEntries,
    PlanItemRecords,
    ServiceRecordRows,
    ServiceLineRecords,
    PartRecords,
    ServicePartRecords,
    FuelTypeRecords,
    FuelLogRecords,
    ExpenseRecords,
    ExpensePartRecords,
    NotificationRecords,
    VehicleShareRecords,
    VehicleShareInvitationRecords,
    DrivingLicenseRecords,
    DocumentRecords,
    MaintenanceCatalogRecords,
    NoteRecords,
    WarrantyRecords,
    HandoverReceiptRecords,
    TripRecords,
    TripGpsJobs,
    TripGpsPoints,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// The app intentionally keeps more than one database open at once: the
  /// personal `dco_owner` database plus one org-scoped database per driver
  /// account (`dco_org_<user>_<org>`, see `organizationDatabaseProvider`).
  /// Each instance passes its own executor — either an injected test
  /// executor or [driftDatabase] with a distinct name — so no two instances
  /// ever share a QueryExecutor. Drift's warning is keyed on the class, not
  /// the executor, so it would fire on every driver login; opt out here.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'dco_owner')) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  AppDatabase.scoped(String name, {QueryExecutor? executor})
    : super(executor ?? driftDatabase(name: name)) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  // Each database and transaction gets its own callbacks. A nested commit
  // forwards them to its parent, while a rollback discards them.
  final _commitKey = Object();

  void afterCommit(void Function() callback) {
    final pending = Zone.current[_commitKey] as Set<void Function()>?;
    if (pending == null) {
      callback();
    } else {
      pending.add(callback);
    }
  }

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) async {
    final callbacks = <void Function()>{};
    final result = await super.transaction(
      () => runZoned(action, zoneValues: {_commitKey: callbacks}),
      requireNew: requireNew,
    );
    callbacks.forEach(afterCommit);
    return result;
  }

  // Bootstrap removes pre-baseline files before Drift opens. Keep the version
  // monotonic so an unexpected older file cannot masquerade as a fresh one.
  @override
  int get schemaVersion => 36;
}

class AppMeta extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().unique()();
  TextColumn get value => text().nullable()();
}
