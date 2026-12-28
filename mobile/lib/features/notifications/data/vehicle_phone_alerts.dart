import 'dart:convert';
import 'dart:ui';

import 'package:uuid/uuid.dart';

import '../../../core/notifications/local_notification_client.dart';
import '../../../generated/app_localizations.dart';
import '../domain/vehicle_alerts.dart';
import 'vehicle_alert_store.dart';
import 'reminder_copy.dart';

class VehiclePhoneAlerts {
  const VehiclePhoneAlerts(this._client);

  final LocalNotificationClient _client;

  Future<void> sync({
    required List<VehicleAlert> alerts,
    required Set<VehicleAlertKind> enabled,
    required VehicleAlertStore store,
    required String userId,
    required Locale locale,
    required DateTime now,
    required bool Function() isCurrent,
  }) async {
    final next = await store.readAlarms();
    final pending = (await _client.pendingIds()).toSet();
    final before = Map.of(next);
    final candidates = {for (final alert in alerts) alert.key: alert};
    for (final entry in before.entries) {
      final alarm = entry.value;
      if (!isCurrent()) return;
      if (alarm.delivered) continue;
      final candidate = candidates[entry.key];
      if (candidate == null || !enabled.contains(candidate.kind)) {
        if (pending.remove(alarm.id)) await _client.cancel(alarm.id);
        if (alarm.fireAt.isAfter(now)) {
          next.remove(entry.key);
        } else {
          next[entry.key] = (
            id: alarm.id,
            fireAt: alarm.fireAt,
            delivered: true,
          );
        }
      } else if (!pending.contains(alarm.id) && !alarm.fireAt.isAfter(now)) {
        next[entry.key] = (id: alarm.id, fireAt: alarm.fireAt, delivered: true);
      }
    }

    final occupied = {...pending, ...next.values.map((alarm) => alarm.id)};
    final s = lookupAppLocalizations(locale);
    final ordered = alerts.toList()
      ..sort((a, b) => a.fireAt.compareTo(b.fireAt));
    try {
      for (final alert in ordered) {
        if (!isCurrent()) return;
        if (!enabled.contains(alert.kind)) continue;
        final existing = next[alert.key];
        if (existing?.delivered ?? false) continue;
        final future = alert.fireAt.isAfter(now);
        final isPending = existing != null && pending.contains(existing.id);
        if (isPending && existing.fireAt.isAtSameMomentAs(alert.fireAt)) {
          continue;
        }
        if (!future && alert.kind == VehicleAlertKind.monthlyRecap) {
          // Moving today's recap time into the past must retire the old alarm.
          if (isPending) {
            await _client.cancel(existing.id);
            pending.remove(existing.id);
            next.remove(alert.key);
          }
          continue;
        }
        if (future &&
            !isPending &&
            pending.length >= (_client.pendingLimit ?? 0x7fffffff)) {
          continue;
        }
        final id = existing?.id ?? _availableId(userId, alert.key, occupied);
        if (id == null) continue;
        final title = ReminderCopy.vehicleTitle(s, alert.kind);
        final body = ReminderCopy.vehicleBody(s, alert.kind);
        final payload = jsonEncode({
          'vehicleAlertUser': userId,
          'key': alert.key,
          'kind': alert.kind.name,
          'vehicleId': alert.vehicleId,
          'fireAt': alert.fireAt.toIso8601String(),
        });
        if (future) {
          await _client.schedule(
            id: id,
            title: title,
            body: body,
            fireAt: alert.fireAt,
            payload: payload,
            kind: LocalNotificationKind.vehicleUpdate,
          );
          pending.add(id);
        } else {
          if (isPending) await _client.cancel(id);
          await _client.show(
            id: id,
            title: title,
            body: body,
            payload: payload,
            kind: LocalNotificationKind.vehicleUpdate,
          );
        }
        if (!isCurrent()) {
          await _client.cancel(id);
          return;
        }
        occupied.add(id);
        next[alert.key] = (id: id, fireAt: alert.fireAt, delivered: !future);
      }
    } finally {
      if (isCurrent() &&
          (next.length != before.length ||
              next.entries.any((entry) => before[entry.key] != entry.value))) {
        await store.saveAlarms(next);
      }
    }
  }

  static int? _availableId(String user, String key, Set<int> occupied) {
    final hash = const Uuid().v5(Namespace.url.value, '$user:$key');
    final start = int.parse(hash.substring(0, 4), radix: 16);
    for (var i = 0; i < vehicleUpdateNotificationIdCount; i++) {
      final id =
          firstVehicleUpdateNotificationId +
          ((start + i) % vehicleUpdateNotificationIdCount);
      if (!occupied.contains(id)) return id;
    }
    return null;
  }

  static ({String userId, VehicleAlert alert})? parseTap(String payload) {
    try {
      final json = jsonDecode(payload);
      if (json is! Map || json['vehicleAlertUser'] is! String) return null;
      final kind = VehicleAlertKind.values.asNameMap()[json['kind']];
      if (kind == null) return null;
      final date = DateTime.tryParse(json['fireAt'] as String? ?? '');
      final key = json['key'] as String?;
      final vehicleId = json['vehicleId'] as String?;
      if (date == null ||
          key == null ||
          (kind != VehicleAlertKind.monthlyRecap && vehicleId == null)) {
        return null;
      }
      return (
        userId: json['vehicleAlertUser'] as String,
        alert: VehicleAlert(
          key: key,
          kind: kind,
          fireAt: date,
          vehicleId: vehicleId,
        ),
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
