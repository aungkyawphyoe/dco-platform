import 'entities/notification.dart';
import 'reminder_policy.dart';

typedef ExpirySourceId = ({String id, String? vehicleId});

class ExpirySource {
  const ExpirySource({
    required this.id,
    this.vehicleId,
    this.name,
    this.expiresOn,
  });

  final String id;
  final String? vehicleId;
  final String? name;
  final DateTime? expiresOn;

  ExpirySourceId get identity => (id: id, vehicleId: vehicleId);

  int? daysUntil(DateTime today) {
    final expiry = expiresOn;
    if (expiry == null) return null;
    return DateTime.utc(
      expiry.year,
      expiry.month,
      expiry.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  }

  ReminderPhase? phaseOn(DateTime today, int leadDays) {
    final days = daysUntil(today);
    if (days == null || days > leadDays) return null;
    return days > 0 ? ReminderPhase.upcoming : ReminderPhase.due;
  }

  String alertKey(ReminderPhase phase) {
    final date = expiresOn!;
    final day = DateTime.utc(date.year, date.month, date.day);
    return '${vehicleId ?? "license"}:$id:${day.toIso8601String().split('T').first}:${phase.name}';
  }
}

class ExpiryAlert {
  const ExpiryAlert({
    required this.key,
    required this.source,
    required this.phase,
    required this.expiry,
    required this.createdAt,
    required this.status,
  });

  final String key;
  final ExpirySourceId source;
  final ReminderPhase phase;
  final DateTime expiry;
  final DateTime createdAt;
  final NotificationStatus status;
}
