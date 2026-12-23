import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/entities/driving_license.dart';
import '../domain/document_expiry.dart';
import '../domain/entities/notification.dart';
import '../domain/reminder_policy.dart';

typedef DocumentPhoneAlarm = ({DateTime fireAt, bool delivered});

/// Document alerts are device-local. Their keys are independent of maintenance
/// notifications and survive preference changes and app restarts.
class DocumentExpiryStore {
  DocumentExpiryStore(this._db, String userId)
    : _prefix = 'document-expiry:${Uri.encodeComponent(userId)}:';

  static const defaultLeadDays = 30;
  static const minLeadDays = 7;
  static const maxLeadDays = 60;

  final AppDatabase _db;
  final String _prefix;

  String get _alerts => '${_prefix}alert:';

  Stream<AppMetaData?> _watchValue(String key) => (_db.select(
    _db.appMeta,
  )..where((row) => row.key.equals(key))).watchSingleOrNull();

  Future<void> _saveValue(String key, String? value) async {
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

  Stream<int> watchLeadDays() => _watchValue('${_prefix}lead-days')
      .map(
        (row) => (int.tryParse(row?.value ?? '') ?? defaultLeadDays).clamp(
          minLeadDays,
          maxLeadDays,
        ),
      )
      .distinct();

  Future<void> saveLeadDays(int days) => _saveValue(
    '${_prefix}lead-days',
    days.clamp(minLeadDays, maxLeadDays).toString(),
  );

  Stream<ExpirySource?> watchLicense() =>
      _watchValue('${_prefix}license')
          .map((row) => row?.value)
          .distinct()
          .map((value) {
            if (value == null) return null;
            final json = jsonDecode(value) as Map<String, dynamic>;
            return ExpirySource(
              id: json['id'] as String,
              expiresOn: DateTime.parse(json['expiry'] as String),
            );
          });

  Future<void> cacheLicense(DrivingLicense? license) {
    final expiry = license?.expiryDate;
    return _saveValue(
      '${_prefix}license',
      expiry == null
          ? null
          : jsonEncode({'id': license!.id, 'expiry': expiry.toIso8601String()}),
    );
  }

  String get _followUps => '${_prefix}follow-up:';

  Future<void> remindLater(ExpirySource source, DateTime day) => _saveValue(
    '$_followUps${source.alertKey(ReminderPhase.due)}',
    DateTime(
      day.year,
      day.month,
      day.day,
      ReminderPolicy.fireHour,
    ).toIso8601String(),
  );

  Future<Map<String, DateTime>> followUps(
    Set<String> active, {
    required bool vehiclesReady,
  }) async {
    final rows =
        await (_db.select(_db.appMeta)..where(
              (row) => row.key.substr(1, _followUps.length).equals(_followUps),
            ))
            .get();
    final result = <String, DateTime>{};
    for (final row in rows) {
      final key = row.key.substring(_followUps.length);
      final at = DateTime.tryParse(row.value ?? '');
      if (active.contains(key) && at != null) {
        result[key] = at;
      } else if (vehiclesReady) {
        await (_db.delete(
          _db.appMeta,
        )..where((r) => r.key.equals(row.key))).go();
      }
    }
    return result;
  }

  Future<Map<int, DocumentPhoneAlarm>> readPhoneAlarms() async {
    final key = '${_prefix}phone';
    final row = await (_db.select(
      _db.appMeta,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    final json = jsonDecode(row?.value ?? '{}') as Map<String, dynamic>;
    return {
      for (final entry in json.entries)
        int.parse(entry.key): (
          fireAt: DateTime.parse(entry.value['fireAt'] as String),
          delivered: entry.value['delivered'] as bool,
        ),
    };
  }

  Future<void> savePhoneAlarms(Map<int, DocumentPhoneAlarm> alarms) =>
      _saveValue(
        '${_prefix}phone',
        jsonEncode({
          for (final entry in alarms.entries)
            '${entry.key}': {
              'fireAt': entry.value.fireAt.toUtc().toIso8601String(),
              'delivered': entry.value.delivered,
            },
        }),
      );

  Stream<List<ExpiryAlert>> watchAlerts() =>
      (_db.select(_db.appMeta)
            ..where((row) => row.key.substr(1, _alerts.length).equals(_alerts)))
          .watch()
          .map((rows) => rows.map(_decodeAlert).toList());

  Future<void> recordEligible(
    Iterable<ExpirySource> sources, {
    required DateTime now,
    required int leadDays,
  }) async {
    final alerts = <AppMetaCompanion>[];
    for (final source in sources) {
      final phase = source.phaseOn(now, leadDays);
      if (phase == null) continue;
      alerts.add(
        AppMetaCompanion.insert(
          key: '$_alerts${source.alertKey(phase)}',
          value: Value(
            jsonEncode({
              'id': source.id,
              'vehicleId': source.vehicleId,
              'phase': phase.name,
              'expiry': source.expiresOn!.toIso8601String(),
              'createdAt': now.toUtc().toIso8601String(),
            }),
          ),
        ),
      );
    }
    if (alerts.isEmpty) return;
    await _db.batch(
      (batch) =>
          batch.insertAll(_db.appMeta, alerts, mode: InsertMode.insertOrIgnore),
    );
  }

  Future<void> setStatus(String key, NotificationStatus status) async {
    await _db.transaction(() async {
      final query = _db.select(_db.appMeta)
        ..where((row) => row.key.equals('$_alerts$key'));
      final row = await query.getSingleOrNull();
      if (row == null || row.value == null) return;
      final json = jsonDecode(row.value!) as Map<String, dynamic>;
      if (json['status'] == status.storage) return;
      await _saveValue(row.key, jsonEncode(json..['status'] = status.storage));
    });
  }

  ExpiryAlert _decodeAlert(AppMetaData row) {
    final json = jsonDecode(row.value!) as Map<String, dynamic>;
    return ExpiryAlert(
      key: row.key.substring(_alerts.length),
      source: (
        id: json['id'] as String,
        vehicleId: json['vehicleId'] as String?,
      ),
      phase: ReminderPhase.values.byName(json['phase'] as String),
      expiry: DateTime.parse(json['expiry'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: NotificationStatus.parse(json['status'] as String?),
    );
  }
}
