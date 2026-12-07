import 'package:drift/drift.dart';

class VehicleRecords extends Table {
  BoolColumn get transferLimitExempt =>
      boolean().withDefault(const Constant(false))();
  TextColumn get purchaseCurrency =>
      text().withDefault(const Constant('MMK'))();
  @override
  String get tableName => 'vehicles';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get nickname => text().nullable()();
  TextColumn get make => text()();
  TextColumn get model => text()();
  IntColumn get year => integer()();
  TextColumn get licensePlate => text()();
  TextColumn get vin => text().nullable()();
  TextColumn get color => text().nullable()();
  TextColumn get fuelType => text()();
  RealColumn get mileage => real()();
  TextColumn get mileageUnit => text().withDefault(const Constant('mi'))();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  RealColumn get purchasePrice => real().nullable()();
  TextColumn get photoLocalPath => text().nullable()();
  TextColumn get photoMediaId => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('owned'))();
  TextColumn get permission => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class UserProfiles extends Table {
  TextColumn get userId => text()();
  TextColumn get activeVehicleId => text().nullable()();
  TextColumn get language => text().withDefault(const Constant('my'))();
  TextColumn get currency => text().withDefault(const Constant('MMK'))();
  TextColumn get lengthUnit => text().withDefault(const Constant('km'))();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  IntColumn get soonDays => integer().withDefault(const Constant(30))();
  RealColumn get soonDistanceKm => real().withDefault(const Constant(500))();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  DateTimeColumn get clientTs => dateTime()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  TextColumn get errorCode => text().nullable()();
  TextColumn get errorDetails => text().nullable()();
  TextColumn get lastError => text().nullable()();

  /// Parked by a server plan-limit rejection (`LIMIT_EXCEEDED`) — out of
  /// the retry loop until requeued after a license refresh (§9).
  BoolColumn get parked => boolean().withDefault(const Constant(false))();
}

class PlanItemRecords extends Table {
  @override
  String get tableName => 'plan_items';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get name => text()();
  DateTimeColumn get baselineDueOn => dateTime().nullable()();
  RealColumn get baselineDueMileage => real().nullable()();
  DateTimeColumn get manualOn => dateTime().nullable()();
  TextColumn get manualServiceId => text().nullable()();
  BoolColumn get baselineEnabled =>
      boolean().withDefault(const Constant(true))();
  IntColumn get timeCount => integer().nullable()();
  TextColumn get timeUnit => text().nullable()();
  IntColumn get warningDays => integer().nullable()();
  RealColumn get warningDistance => real().nullable()();
  IntColumn get intervalDays => integer().nullable()();
  RealColumn get intervalDistance => real().nullable()();
  RealColumn get nextDueMileage => real().nullable()();
  DateTimeColumn get nextDueOn => dateTime().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  BoolColumn get initialServiceRequired =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  TextColumn get catalogKey => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Warranty delivered with a showroom handover. Written only by sync; the
/// buyer never edits it locally.
class WarrantyRecords extends Table {
  @override
  String get tableName => 'vehicle_warranties';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  DateTimeColumn get saleDate => dateTime().nullable()();
  RealColumn get saleMileageKm => real().nullable()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  TextColumn get termsJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Completion receipt for a showroom-to-personal handover. One row per
/// handover; it records what the buyer received, not showroom history.
class HandoverReceiptRecords extends Table {
  @override
  String get tableName => 'handover_receipts';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get buyerUserId => text()();
  TextColumn get transferredVehicleId => text().nullable()();
  DateTimeColumn get saleDate => dateTime().nullable()();
  RealColumn get currentMileageKm => real().nullable()();
  TextColumn get planItemIdsJson => text().withDefault(const Constant('[]'))();
  TextColumn get warrantyInstanceId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('completed'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ServiceRecordRows extends Table {
  BoolColumn get isReading => boolean().withDefault(const Constant(false))();
  TextColumn get currency => text().withDefault(const Constant('MMK'))();
  @override
  String get tableName => 'service_records';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get title => text()();
  DateTimeColumn get servicedOn => dateTime()();
  RealColumn get odometer => real().nullable()();
  RealColumn get totalCost => real()();
  TextColumn get workshopName => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get receiptLocalPath => text().nullable()();
  TextColumn get receiptMediaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ServiceLineRecords extends Table {
  @override
  String get tableName => 'service_record_items';

  TextColumn get id => text()();
  TextColumn get serviceRecordId => text()();
  TextColumn get planItemId => text().nullable()();
  TextColumn get name => text()();
  RealColumn get lineCost => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PartRecords extends Table {
  @override
  String get tableName => 'parts';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get vehicleId => text()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get partNumber => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ServicePartRecords extends Table {
  @override
  String get tableName => 'service_record_parts';

  TextColumn get id => text()();
  TextColumn get serviceRecordId => text()();
  TextColumn get partId => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class FuelTypeRecords extends Table {
  @override
  String get tableName => 'fuel_types';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  TextColumn get unit => text()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class FuelLogRecords extends Table {
  TextColumn get currency => text().withDefault(const Constant('MMK'))();
  @override
  String get tableName => 'fuel_logs';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get vehicleId => text()();
  TextColumn get kind => text()();
  IntColumn get batteryLevel => integer().nullable()();
  IntColumn get batteryLevelBefore => integer().nullable()();
  TextColumn get fillStatus => text().withDefault(const Constant('unknown'))();
  TextColumn get fuelTypeId => text()();
  TextColumn get fuelTypeName => text()();
  TextColumn get unit => text()();
  DateTimeColumn get loggedOn => dateTime()();
  RealColumn get amount => real()();
  RealColumn get cost => real()();
  RealColumn get odometer => real().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ExpenseRecords extends Table {
  TextColumn get currency => text().withDefault(const Constant('MMK'))();
  @override
  String get tableName => 'expenses';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get category => text()();
  RealColumn get amount => real()();
  DateTimeColumn get incurredOn => dateTime()();
  TextColumn get notes => text().nullable()();
  TextColumn get receiptLocalPath => text().nullable()();
  TextColumn get receiptMediaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ExpensePartRecords extends Table {
  @override
  String get tableName => 'expense_parts';

  TextColumn get id => text()();
  TextColumn get expenseId => text()();
  TextColumn get partId => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class NotificationRecords extends Table {
  @override
  String get tableName => 'notifications';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get vehicleId => text().nullable()();
  TextColumn get planItemId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get status => text().withDefault(const Constant('unread'))();
  TextColumn get dueReason => text().nullable()();
  TextColumn get cycleKey => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class VehicleShareRecords extends Table {
  @override
  String get tableName => 'vehicle_shares';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get userId => text()();
  TextColumn get grantedBy => text().nullable()();
  TextColumn get accessLevel => text()(); // view, add_edit_own
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get invitedEmail => text().nullable()();
  TextColumn get shareCode => text().nullable()();
  TextColumn get displayName => text().nullable()();
  TextColumn get email => text().nullable()();
  DateTimeColumn get acceptedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class VehicleShareInvitationRecords extends Table {
  @override
  String get tableName => 'vehicle_share_invitations';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get invitedEmail => text().nullable()();
  TextColumn get invitedBy => text()();
  TextColumn get accessLevel => text()();
  TextColumn get shareCode => text().nullable()();
  DateTimeColumn get expiresAt => dateTime()();
  DateTimeColumn get acceptedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get syncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DrivingLicenseRecords extends Table {
  @override
  String get tableName => 'driving_licenses';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get licenseNumber => text().nullable()();
  DateTimeColumn get expiryDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get syncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DocumentRecords extends Table {
  @override
  String get tableName => 'documents';

  TextColumn get id => text()();
  TextColumn get vehicleId => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get linksJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get expiresOn => dateTime().nullable()();
  TextColumn get localFilePath => text().nullable()();
  TextColumn get mediaId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MaintenanceCatalogRecords extends Table {
  @override
  String get tableName => 'maintenance_catalog';

  TextColumn get id => text()();
  TextColumn get catalogKey => text()();
  TextColumn get name => text()();
  IntColumn get intervalDays => integer().nullable()();
  RealColumn get intervalDistance => real().nullable()();
  TextColumn get fuelTypes => text()(); // JSON array stored as text
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class NoteRecords extends Table {
  @override
  String get tableName => 'notes';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TripRecords extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get vehicleId => text()();
  TextColumn get origin => text().nullable()();
  TextColumn get driverLabel => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get destination => text()();
  TextColumn get purpose => text()();
  BoolColumn get billable => boolean().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get startOdometer => real()();
  RealColumn get endOdometer => real().nullable()();
  TextColumn get odometerUnit => text()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  TextColumn get routeRunId => text().nullable()();
  IntColumn get routeRunRevision => integer().nullable()();
  TextColumn get expenseLinks => text().withDefault(const Constant('[]'))();
  DateTimeColumn get voidedAt => dateTime().nullable()();
  TextColumn get syncStatus => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class TripGpsJobs extends Table {
  TextColumn get tripId => text()();
  TextColumn get userId => text()();
  TextColumn get state => text()();
  BoolColumn get interrupted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get summary => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tripId};
}

class TripGpsPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tripId => text()();
  IntColumn get capturedMillis => integer()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracy => real()();
}
