import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/entities/notification.dart';
import '../domain/vehicle_alerts.dart';

typedef VehiclePhoneAlarm = ({int id, DateTime fireAt, bool delivered});

class VehicleAlertStore {
  VehicleAlertStore(this._db, String userId)
    : _prefix = 'vehicle-alert:${Uri.encodeComponent(userId)}:';

  final AppDatabase _db;
  final String _prefix;

  String get _events => '${_prefix}event:';

  SimpleSelectStatement<$AppMetaTable, AppMetaData> _row(String key) =>
      _db.select(_db.appMeta)..where((row) => row.key.equals(key));

  Future<void> _write(String key, String value) async {
    await _db
        .into(_db.appMeta)
        .insert(
          AppMetaCompanion.insert(key: key, value: Value(value)),
          onConflict: DoUpdate(
            (_) => AppMetaCompanion(value: Value(value)),
            target: [_db.appMeta.key],
          ),
        );
  }

  Stream<Set<VehicleAlertKind>> watchPhonePreferences() =>
      _row('${_prefix}phone-preferences')
          .watchSingleOrNull()
          .map((row) => row?.value)
          .distinct()
          .map((value) {
            if (value == null) {
              return {
                VehicleAlertKind.estimatedRefuel,
                VehicleAlertKind.updateOdometer,
              };
            }
            final names = (jsonDecode(value) as List).cast<String>();
            return VehicleAlertKind.values
                .where((kind) => names.contains(kind.name))
                .toSet();
          });

  Future<void> setPhonePreference(VehicleAlertKind kind, bool enabled) =>
      _db.transaction(() async {
        final key = '${_prefix}phone-preferences';
        final row = await _row(key).getSingleOrNull();
        final names = row?.value == null
            ? {
                VehicleAlertKind.estimatedRefuel.name,
                VehicleAlertKind.updateOdometer.name,
              }
            : (jsonDecode(row!.value!) as List).cast<String>().toSet();
        if (enabled) {
          names.add(kind.name);
        } else {
          names.remove(kind.name);
        }
        await _write(key, jsonEncode(names.toList()..sort()));
      });

  Stream<List<VehicleAlertEvent>> watchEvents() =>
      (_db.select(_db.appMeta)
            ..where((row) => row.key.substr(1, _events.length).equals(_events)))
          .watch()
          .map(
            (rows) => rows.map((row) {
              final json = jsonDecode(row.value!) as Map<String, dynamic>;
              return (
                alert: VehicleAlert(
                  key: row.key.substring(_events.length),
                  kind: VehicleAlertKind.values.byName(json['kind'] as String),
                  fireAt: DateTime.parse(json['fireAt'] as String),
                  vehicleId: json['vehicleId'] as String?,
                ),
                createdAt: DateTime.parse(json['createdAt'] as String),
                status: NotificationStatus.parse(json['status'] as String?),
              );
            }).toList(),
          );

  Future<void> record(List<VehicleAlert> alerts, DateTime now) async {
    if (alerts.isEmpty) return;
    await _db.batch(
      (batch) => batch.insertAll(
        _db.appMeta,
        alerts.map(
          (alert) => AppMetaCompanion.insert(
            key: '$_events${alert.key}',
            value: Value(
              jsonEncode({
                'kind': alert.kind.name,
                'vehicleId': alert.vehicleId,
                'fireAt': alert.fireAt.toIso8601String(),
                'createdAt': now.toUtc().toIso8601String(),
              }),
            ),
          ),
        ),
        mode: InsertMode.insertOrIgnore,
      ),
    );
  }

  Future<void> setStatus(String alertKey, NotificationStatus status) =>
      _db.transaction(() async {
        final key = '$_events$alertKey';
        final row = await _row(key).getSingleOrNull();
        if (row?.value == null) return;
        final json = jsonDecode(row!.value!) as Map<String, dynamic>;
        await _write(key, jsonEncode(json..['status'] = status.name));
      });

  Future<Map<String, VehiclePhoneAlarm>> readAlarms() async {
    final row = await _row('${_prefix}alarms').getSingleOrNull();
    final json = jsonDecode(row?.value ?? '{}') as Map<String, dynamic>;
    return json.map(
      (key, value) => MapEntry(key, (
        id: value['id'] as int,
        fireAt: DateTime.parse(value['fireAt'] as String),
        delivered: value['delivered'] as bool,
      )),
    );
  }

  Future<void> saveAlarms(Map<String, VehiclePhoneAlarm> alarms) => _write(
    '${_prefix}alarms',
    jsonEncode(
      alarms.map(
        (key, alarm) => MapEntry(key, {
          'id': alarm.id,
          'fireAt': alarm.fireAt.toUtc().toIso8601String(),
          'delivered': alarm.delivered,
        }),
      ),
    ),
  );
}
