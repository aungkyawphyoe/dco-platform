import '../../maintenance/domain/due_calculator.dart';
import '../../maintenance/domain/entities/plan_item.dart';
import 'entities/notification.dart';
import 'reminder_time.dart';

/// The two local OS reminders a plan item gets per due cycle.
enum ReminderPhase {
  /// Fires [DueThresholds.soonDays] before the due date (date-based items only).
  upcoming,

  /// Fires on the due date, or immediately when remaining mileage drops to
  /// the due-soon threshold.
  due,
}

/// When a local OS reminder should fire for a plan item.
///
/// Date reminders use the preferred local time on the due and upcoming days.
/// Mileage reminders still fire when the distance threshold is reached.
abstract final class ReminderPolicy {
  static const titleMax = 80;
  static const bodyMax = 140;

  static String clip(String value, int max) {
    final trimmed = value.trim();
    if (trimmed.length <= max) return trimmed;
    return trimmed.substring(0, max);
  }

  static String cycleKey(PlanItem item) {
    final date = item.nextDueOn == null
        ? ''
        : DueCalculator.dateOnly(item.nextDueOn!).toIso8601String().split('T').first;
    final miles = item.nextDueMileage == null ? '' : item.nextDueMileage!.toString();
    return '$date|$miles';
  }

  /// Cycle key scoped to one phase so the upcoming and due reminders of the
  /// same cycle dedupe independently.
  static String storedCycleKey(PlanItem item, ReminderPhase phase) {
    final base = cycleKey(item);
    return phase == ReminderPhase.upcoming ? '$base#upcoming' : base;
  }

  static String deliveredKey(String planItemId, String cycle) => '$planItemId::$cycle';

  /// Stable Android/iOS notification id for a plan item and phase (31-bit).
  /// The two phases never share an id.
  static int osId(String planItemId, {ReminderPhase phase = ReminderPhase.due}) {
    int hash;
    final hex = planItemId.replaceAll('-', '');
    if (hex.length >= 8) {
      hash = int.parse(hex.substring(0, 8), radix: 16);
    } else {
      hash = 0;
      for (final code in planItemId.codeUnits) {
        hash = 0x7fffffff & (hash * 31 + code);
      }
    }
    final base = hash & 0x3fffffff;
    return phase == ReminderPhase.upcoming ? base | 0x40000000 : base;
  }

  /// Whether a mileage-only item has crossed its due-soon threshold.
  static bool mileageDueSoon({
    required double? nextDueMileage,
    required double vehicleMileage,
    required DueThresholds thresholds,
  }) {
    if (nextDueMileage == null) return false;
    return nextDueMileage - vehicleMileage <= thresholds.soonDistanceMiles;
  }

  /// Local fire time for [phase]: [DueThresholds.soonDays] days before
  /// the due date for [ReminderPhase.upcoming], the due date itself for
  /// [ReminderPhase.due]. Null when the item has no due date.
  static DateTime? windowStart(
    DateTime? nextDueOn, {
    required ReminderPhase phase,
    required DueThresholds thresholds,
    ReminderTime time = ReminderTime.standard,
  }) {
    if (nextDueOn == null) return null;
    return time.on(nextDueOn,
      dayOffset: phase == ReminderPhase.upcoming ? -thresholds.soonDays : 0,
    );
  }

  static NotificationDueReason dueReason({
    required bool dateHit,
    required bool mileageHit,
  }) {
    if (dateHit && mileageHit) return NotificationDueReason.both;
    if (mileageHit) return NotificationDueReason.mileage;
    return NotificationDueReason.date;
  }
}
