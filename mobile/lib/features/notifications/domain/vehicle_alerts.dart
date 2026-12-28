import '../../expenses/domain/entities/expense.dart';
import '../../fuel/domain/entities/fuel_log.dart';
import '../../garage/domain/entities/vehicle.dart';
import '../../maintenance/domain/entities/plan_item.dart';
import '../../maintenance/domain/entities/service_record.dart';
import 'entities/notification.dart';
import 'reminder_time.dart';

enum VehicleAlertKind { monthlyRecap, estimatedRefuel, updateOdometer }

class VehicleAlert {
  const VehicleAlert({
    required this.key,
    required this.kind,
    required this.fireAt,
    this.vehicleId,
  });

  final String key;
  final VehicleAlertKind kind;
  final DateTime fireAt;
  final String? vehicleId;

  DateTime get recapMonth => DateTime(fireAt.year, fireAt.month - 1);
}

typedef VehicleAlertEvent = ({
  VehicleAlert alert,
  DateTime createdAt,
  NotificationStatus status,
});

typedef VehicleAlertInput = ({
  Vehicle vehicle,
  List<Expense> expenses,
  List<FuelLog> fuel,
  List<ServiceRecord> service,
  List<PlanItem> plans,
});

typedef OdometerReading = ({DateTime on, double miles});

typedef RecapVehicle = ({
  Vehicle vehicle,
  Map<String, double> spending,
  OdometerReading? reading,
});

class VehicleAlertPlan {
  VehicleAlertPlan(this.inputs, this.now, {this.time = ReminderTime.standard});

  final ReminderTime time;

  final List<VehicleAlertInput> inputs;
  final DateTime now;

  static DateTime _calendarDay(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  static String _dateKey(DateTime day) =>
      day.toIso8601String().split('T').first;

  Iterable<OdometerReading> _readings(VehicleAlertInput input) sync* {
    for (final log in input.fuel) {
      if (log.odometer case final miles? when miles.isFinite && miles >= 0) {
        yield (on: log.loggedOn, miles: miles);
      }
    }
    for (final record in input.service) {
      if (record.odometer case final miles? when miles.isFinite && miles >= 0) {
        yield (on: record.servicedOn, miles: miles);
      }
    }
  }

  OdometerReading? _latest(Iterable<OdometerReading> readings) {
    OdometerReading? latest;
    for (final reading in readings) {
      if (latest == null ||
          reading.on.isAfter(latest.on) ||
          (reading.on == latest.on && reading.miles > latest.miles)) {
        latest = reading;
      }
    }
    return latest;
  }

  List<RecapVehicle> recap(DateTime month) {
    bool inMonth(DateTime on) =>
        on.year == month.year && on.month == month.month;
    final vehicles = <RecapVehicle>[];
    for (final input in inputs) {
      final spending = <String, double>{};
      for (final expense in input.expenses.where(
        (expense) => inMonth(expense.incurredOn),
      )) {
        spending.update(
          expense.currency,
          (total) => total + expense.amount,
          ifAbsent: () => expense.amount,
        );
      }
      final reading = _latest(
        _readings(input).where((reading) => inMonth(reading.on)),
      );
      if (spending.isNotEmpty || reading != null) {
        vehicles.add((
          vehicle: input.vehicle,
          spending: spending,
          reading: reading,
        ));
      }
    }
    return vehicles;
  }

  List<VehicleAlert> alerts() {
    final result = <VehicleAlert>[];
    final current = DateTime(now.year, now.month);
    final previous = DateTime(now.year, now.month - 1);
    for (final month in [previous, current]) {
      if (recap(month).isEmpty) continue;
      result.add(
        VehicleAlert(
          key: 'recap:${_dateKey(month)}',
          kind: VehicleAlertKind.monthlyRecap,
          fireAt: time.on(DateTime(month.year, month.month + 1)),
        ),
      );
    }
    for (final input in inputs) {
      final refuel = _estimatedRefuel(input);
      if (refuel != null) result.add(refuel);
      final odometer = _updateOdometer(input);
      if (odometer != null) result.add(odometer);
    }
    return result;
  }

  VehicleAlert? _estimatedRefuel(VehicleAlertInput input) {
    if (input.vehicle.fuelType == FuelType.electric) return null;
    final logs =
        input.fuel.where((log) => log.kind == FuelLogKind.refuel).toList()
          ..sort((a, b) {
            final byDate = b.loggedOn.compareTo(a.loggedOn);
            return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
          });
    if (logs.length < 4) return null;
    final latest = logs.first;
    final today = _calendarDay(now);
    if (_calendarDay(latest.loggedOn).isAfter(today)) return null;

    final recent = logs.take(4).toList();
    if (recent.any(
      (log) =>
          log.fillStatus != 'full' ||
          !log.amount.isFinite ||
          log.amount <= 0 ||
          log.odometer == null ||
          !log.odometer!.isFinite ||
          log.odometer! < 0 ||
          log.fuelTypeId != latest.fuelTypeId,
    )) {
      return null;
    }
    final gaps = <int>[];
    for (var i = 0; i < recent.length - 1; i++) {
      final newer = recent[i];
      final older = recent[i + 1];
      if (newer.odometer! <= older.odometer!) return null;
      final gap = _calendarDay(newer.loggedOn)
          .difference(_calendarDay(older.loggedOn))
          .inDays;
      if (gap < 2 || gap > 60) return null;
      gaps.add(gap);
    }
    gaps.sort();
    if (gaps.last > 2 * gaps.first) return null;

    final expected = _calendarDay(latest.loggedOn).add(Duration(days: gaps[1]));
    if (today.difference(expected).inDays > 7) return null;
    return VehicleAlert(
      key: 'refuel:${input.vehicle.id}:${latest.id}',
      kind: VehicleAlertKind.estimatedRefuel,
      vehicleId: input.vehicle.id,
      fireAt: time.on(expected, dayOffset: -1),
    );
  }

  VehicleAlert? _updateOdometer(VehicleAlertInput input) {
    if (!input.plans.any(
      (plan) =>
          plan.enabled &&
          !plan.initialServiceRequired &&
          plan.nextDueMileage != null &&
          plan.nextDueMileage! > input.vehicle.mileage &&
          (plan.nextDueOn == null ||
              _calendarDay(plan.nextDueOn!).isAfter(_calendarDay(now))),
    )) {
      return null;
    }
    final latest = _latest(_readings(input));
    if (latest == null || _calendarDay(latest.on).isAfter(_calendarDay(now))) {
      return null;
    }
    return VehicleAlert(
      key: 'odometer:${input.vehicle.id}:${_dateKey(latest.on)}',
      kind: VehicleAlertKind.updateOdometer,
      vehicleId: input.vehicle.id,
      fireAt: time.on(latest.on, dayOffset: 30),
    );
  }
}
