enum OutboxOp {
  upsert,
  archive,
  delete;

  String get storage => name;
}

abstract final class OutboxEntityType {
  static const trip = 'trip';
  static const routeEvent = 'route_event';
  static const vehicle = 'vehicle';
  static const planItem = 'plan_item';
  static const serviceRecord = 'service_record';
  static const part = 'part';
  static const fuelType = 'fuel_type';
  static const fuelLog = 'fuel_log';
  static const document = 'document';
  static const expense = 'expense';
  static const notification = 'notification';
  static const media = 'media';
  static const user = 'user';
  static const vehicleShare = 'vehicle_share';
  static const warranty = 'warranty';
  static const handoverReceipt = 'handover_receipt';
}
