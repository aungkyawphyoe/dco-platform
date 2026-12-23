import 'dart:convert';
import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/notifications/local_notification_client.dart';
import '../../../generated/app_localizations.dart';
import '../domain/document_expiry.dart';
import '../domain/reminder_policy.dart';
import 'document_expiry_store.dart';
import 'reminder_copy.dart';

class DocumentPhoneReminders {
  const DocumentPhoneReminders(this._client);

  final LocalNotificationClient _client;

  Future<void> sync({
    required DocumentExpiryStore store,
    required String userId,
    required List<ExpirySource> sources,
    required bool vehiclesReady,
    required bool licenseReady,
    required int leadDays,
    required bool allowed,
    required Locale locale,
    required bool Function() isCurrent,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final previous = await store.readPhoneAlarms();
    final followUps = await store.followUps({
      for (final source in sources)
        if (source.vehicleId != null && source.expiresOn != null)
          source.alertKey(ReminderPhase.due),
    }, vehiclesReady: vehiclesReady);
    final pending = (await _client.pendingIds()).toSet();
    final next = Map<int, DocumentPhoneAlarm>.of(previous);
    final extraIds = <int>{};
    final candidates =
        <int, ({ExpirySource source, ReminderPhase phase, DateTime fireAt})>{};
    for (final source in sources) {
      final expiry = source.expiresOn;
      if (expiry == null) continue;
      final dueAt = DateTime(
        expiry.year,
        expiry.month,
        expiry.day,
        ReminderPolicy.fireHour,
      );
      final followUp = followUps[source.alertKey(ReminderPhase.due)];
      if (followUp != null) {
        final phase = followUp.isBefore(dueAt)
            ? ReminderPhase.upcoming
            : ReminderPhase.due;
        final id = _osId(userId, source, phase, followUp: followUp);
        if (followUp.isAfter(at) || pending.contains(id)) {
          extraIds.add(id);
          candidates[id] = (source: source, phase: phase, fireAt: followUp);
        }
      }
      for (final phase in ReminderPhase.values) {
        if (phase == ReminderPhase.upcoming && source.daysUntil(at)! <= 0) {
          continue;
        }
        final fireAt = phase == ReminderPhase.due
            ? dueAt
            : DateTime(
                expiry.year,
                expiry.month,
                expiry.day - leadDays,
                ReminderPolicy.fireHour,
              );
        candidates[_osId(userId, source, phase)] = (
          source: source,
          phase: phase,
          fireAt: fireAt,
        );
      }
    }

    for (final MapEntry(:key, :value) in previous.entries) {
      if (!value.delivered &&
          !pending.contains(key) &&
          !value.fireAt.isAfter(at)) {
        next[key] = (fireAt: value.fireAt, delivered: true);
      }
    }

    bool canReconcile(int id) =>
        candidates.containsKey(id) ||
        ((!isVehicleUpdateNotificationId(id) || previous.containsKey(id)) &&
            (_isLicenseId(id) ? licenseReady : vehiclesReady));
    final reserved = pending.where((id) => id >= 0 || !canReconcile(id)).length;
    var remaining =
        (_client.pendingLimit ?? (reserved + candidates.length)) - reserved;
    final queued = candidates.entries.toList()
      ..sort((a, b) {
        // Optional follow-ups never displace a regular alarm on a full device.
        final extra = extraIds.contains(a.key);
        if (extra != extraIds.contains(b.key)) return extra ? 1 : -1;
        return a.value.fireAt.compareTo(b.value.fireAt);
      });
    final keep = <int>{};
    final display = <int>{};

    for (final MapEntry(:key, :value) in queued) {
      final existing = next[key];
      if (existing?.delivered ?? false) continue;
      if (value.fireAt.isAfter(at)) {
        if (allowed && remaining > 0) {
          keep.add(key);
          remaining--;
        }
      } else if (pending.contains(key) &&
          (existing?.fireAt.isAtSameMomentAs(value.fireAt) ?? false) &&
          allowed) {
        // An inexact system alarm can still be pending after its target time.
        keep.add(key);
        remaining--;
      } else if (allowed) {
        display.add(key);
      }
    }

    for (final id in pending) {
      if (!isCurrent()) return;
      if (id >= 0 || keep.contains(id)) continue;
      if (!canReconcile(id)) continue;
      await _client.cancel(id);
      if (next[id]?.delivered == false) next.remove(id);
    }

    // Unscheduled future entries must not later be mistaken for delivered alarms.
    next.removeWhere(
      (id, alarm) => !alarm.delivered && !keep.contains(id) && canReconcile(id),
    );

    try {
      if (keep.isNotEmpty || display.isNotEmpty) {
        await ReminderCopy(locale).ensureInitialized();
        final s = lookupAppLocalizations(locale);
        final format = DateFormat.yMMMd(locale.toString());
        for (final MapEntry(:key, :value) in queued) {
          if (!isCurrent()) return;
          final show = display.contains(key);
          if (!show && !keep.contains(key)) continue;
          if (!show && !value.fireAt.isAfter(at)) continue;
          final title = value.phase == ReminderPhase.upcoming
              ? s.notificationsDocumentUpcoming
              : s.notificationsDocumentDeadline;
          // The OS preview never needs a filename, a policy number or a license number.
          final date = format.format(value.source.expiresOn!);
          final body = value.source.vehicleId == null
              ? '${s.profileLicenseSection} · $date'
              : '${s.userDetailExpires} · $date';
          final payload = jsonEncode({'documentExpiryUser': userId});
          if (show) {
            await _client.show(
              id: key,
              title: title,
              body: body,
              payload: payload,
              kind: LocalNotificationKind.documentExpiry,
            );
          } else {
            await _client.schedule(
              id: key,
              title: title,
              body: body,
              fireAt: value.fireAt,
              payload: payload,
              kind: LocalNotificationKind.documentExpiry,
            );
          }
          if (!isCurrent()) {
            await _client.cancel(key);
            return;
          }
          next[key] = (fireAt: value.fireAt, delivered: show);
        }
      }
    } finally {
      if (isCurrent() && !_sameAlarms(previous, next)) {
        await store.savePhoneAlarms(next);
      }
    }
  }

  static bool _sameAlarms(
    Map<int, DocumentPhoneAlarm> a,
    Map<int, DocumentPhoneAlarm> b,
  ) =>
      a.length == b.length &&
      a.entries.every((entry) {
        final other = b[entry.key];
        return other != null &&
            other.delivered == entry.value.delivered &&
            other.fireAt.isAtSameMomentAs(entry.value.fireAt);
      });

  // Maintenance IDs occupy the non-negative range. Split negative IDs so
  // a missing data source during startup cannot cancel the other kind's alarms.
  static int _osId(
    String userId,
    ExpirySource source,
    ReminderPhase phase, {
    DateTime? followUp,
  }) {
    final suffix = followUp == null
        ? ''
        : ':later:${followUp.toIso8601String()}';
    final hash = const Uuid().v5(
      Namespace.url.value,
      '$userId:${source.alertKey(phase)}$suffix',
    );
    final bits = int.parse(hash.substring(0, 8), radix: 16) & 0x3fffffff;
    final id = -1 - (bits | (source.vehicleId == null ? 0x40000000 : 0));
    return isVehicleUpdateNotificationId(id)
        ? id + vehicleUpdateNotificationIdCount
        : id;
  }

  static bool _isLicenseId(int id) => id < -0x40000000;

  static String? tapUser(String payload) {
    try {
      final json = jsonDecode(payload);
      return json is Map ? json['documentExpiryUser'] as String? : null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
