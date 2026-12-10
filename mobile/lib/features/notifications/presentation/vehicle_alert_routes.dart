import '../../../core/router/routes.dart';
import '../domain/vehicle_alerts.dart';

String vehicleAlertRoute(VehicleAlert alert) => switch (alert.kind) {
  VehicleAlertKind.monthlyRecap => AppRoutes.vehicleRecap(alert.recapMonth),
  VehicleAlertKind.estimatedRefuel => AppRoutes.refuelForVehicle(
    alert.vehicleId!,
  ),
  VehicleAlertKind.updateOdometer => AppRoutes.registerReading(
    alert.vehicleId!,
  ),
};
