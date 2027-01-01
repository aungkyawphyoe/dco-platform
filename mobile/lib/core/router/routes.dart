abstract final class AppRoutes {
  static const receiptScan = '/scan-receipt';
  static const verifyEmail = '/verify-email';
  static const firstVehicle = '/first-vehicle';
  static const accountConnections = '/account-connections';
  static const splash = '/splash';
  static const introduction = '/introduction';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const changePassword = '/change-password';
  static const dashboard = '/dashboard';
  static const garage = '/dashboard/garage';
  static const vehicleNew = '/dashboard/garage/new';
  static String vehicleEdit(String id) => '/dashboard/garage/$id/edit';
  static const notifications = '/dashboard/notifications';
  static String vehicleRecap(DateTime month) =>
      '$notifications/recap?month=${month.toIso8601String().substring(0, 7)}';
  static const activityHistory = '/dashboard/history';
  static const serviceHistory = '/dashboard/services';
  static const fuelLogs = '/dashboard/fuel';
  static const fuelLogNew = '/dashboard/fuel/new';
  static String refuelForVehicle(String id) =>
      '$fuelLogNew?vehicle=${Uri.encodeQueryComponent(id)}';
  static const fuelLogSuccess = '/dashboard/fuel/success';
  static String fuelLogDetail(String id) => '/dashboard/fuel/$id';
  static String fuelLogEdit(String id) => '/dashboard/fuel/$id/edit';
  static const fuelTypes = '/dashboard/fuel/types';
  static const fuelTypeNew = '/dashboard/fuel/types/new';
  static String fuelTypeEdit(String id) => '/dashboard/fuel/types/$id/edit';

  static const maintenance = '/maintenance';
  static const maintenanceRegister = '/maintenance/register';
  static String registerReading(String vehicleId) =>
      '/maintenance/register?reading=${Uri.encodeQueryComponent(vehicleId)}';
  static const maintenanceSuccess = '/maintenance/success';
  static String maintenanceRegisterItem(String planItemId) =>
      '/maintenance/register?item=$planItemId';
  static String serviceDetail(String id) => '/maintenance/history/$id';
  static String serviceEdit(String id) => '/maintenance/history/$id/edit';

  static const expenses = '/expenses';
  static const expenseNew = '/expenses/new';
  static const expenseSuccess = '/expenses/success';
  static String expenseDetail(String id) => '/expenses/$id';
  static String expenseEdit(String id) => '/expenses/$id/edit';

  static const pricing = '/pricing';
  static const redeemGift = '/pricing/redeem';
  static const settings = '/settings';
  static const settingsPreferences = '/settings/preferences';
  static const about = '/settings/about';
  static const sharedUsers = '/settings/shared-users';
  static const settingsLocalization = '/settings/localization';
  static const settingsUnits = '/settings/units';
  static const settingsReminders = '/settings/reminders';
  static const settingsAppearance = '/settings/appearance';
  static const settingsHelp = '/settings/help';

  // Drawer routes (top-level, overlay shell)
  static const documents = '/documents';
  static const documentNew = '/documents/new';
  static String documentEdit(String id) => '/documents/$id/edit';
  static String documentView(String id) => '/documents/$id/view';

  static const parts = '/parts';
  static const partNew = '/parts/new';
  static String partEdit(String id) => '/parts/$id/edit';

  static const tripLog = '/trips';
  static const driverRoutes = '/driver/routes';
  static const notes = '/notes';
  static const noteNew = '/notes/new';
  static String noteEdit(String id) => '/notes/$id';

  static const maintenancePlan = '/maintenance-plan';
  static const maintenancePlanRegistered = '/maintenance-plan?registered=1';
  static const maintenancePlanNew = '/maintenance-plan/new';
  static const maintenanceSuggested = '/maintenance-plan/suggested';
  static String maintenancePlanEdit(String id) => '/maintenance-plan/$id/edit';

  static const insurance = '/insurance';

  static const statsReport = '/stats-report';
  static const refuelStats = '/refuel-stats';
  static const maintenanceStats = '/maintenance-stats';
  static const expenseStats = '/expense-stats';

  static const sync = '/sync';
  static const pendingChanges = '/sync/pending';

  // Vehicle sharing (per-vehicle invites + share code/QR)
  static const sharedWithMe = '/shares/shared-with-me';
  static const vehicleShareJoin = '/vehicle/share/join';
  static const vehicleShareScan = '/vehicle/share/join/scan';
  static const vehicleShareAccept = '/vehicle/share/accept';
  static String vehicleShareManage(String id) => '/vehicle/$id/share';
  static String vehicleShareNew(String id) => '/vehicle/$id/share/new';

  // Driver flows
  static const driverReportIssue = '/driver/report-issue';
  static const driverFuelLog = '/driver/fuel-log';
  static const driverInspectionNew = '/driver/inspections/new';
  static const driverMaintenancePlan = '/driver/maintenance-plan';
  static const driverMaintenanceSuggested =
      '/driver/maintenance-plan/suggested';
  static const driverRegisterService = '/driver/register-service';
  static const driverReports = '/driver/reports';

  // Detail screens (top-level, accessible from any tab)
  static String vehicleDetail(String id) => '/vehicle/$id';
  static String vehicleReceipt(String id) => '/vehicle/$id/receipt';

  // Profile (top-level, accessible from any tab)
  static const profileEdit = '/profile/edit';
  static const accountCode = '/profile/account-code';
  static String profileDetail(String id) => '/profile/$id';

  static const authPaths = {introduction, login, signup, forgotPassword};
}
