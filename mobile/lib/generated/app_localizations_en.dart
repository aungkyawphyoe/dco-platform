// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get planWarningDays => 'Remind this many days before due';

  @override
  String get planWarningDistance => 'Remind this distance before due';

  @override
  String get appTitle => 'AutoX';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get remove => 'Remove';

  @override
  String get done => 'Done';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get none => 'None';

  @override
  String get all => 'All';

  @override
  String get optional => 'Optional';

  @override
  String get required => 'Required';

  @override
  String get active => 'active';

  @override
  String get inactive => 'inactive';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get retryAction => 'Retry';

  @override
  String get syncDefaultError => 'Your changes will retry automatically.';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get somethingWentWrongTryAgain => 'Something went wrong. Try again.';

  @override
  String get navGarage => 'Garage';

  @override
  String get navMaintenance => 'Maintenance';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navSettings => 'Setting';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get signUpFailed => 'Sign up failed';

  @override
  String get signInFailed => 'Sign in failed';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetPasswordBody =>
      'Enter your email. We send a reset link if the account exists.';

  @override
  String get resetLinkSent =>
      'If that email is registered, we sent a reset link.';

  @override
  String get resetFailed => 'Reset failed';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get authIncorrectCredentials => 'Email or password is incorrect';

  @override
  String get authEmailAlreadyRegistered => 'That email is already registered';

  @override
  String get authNetworkError =>
      'Could not connect. Check your connection and try again.';

  @override
  String get authTooManyAttempts => 'Too many attempts. Try again shortly';

  @override
  String get authSessionExpired => 'Session expired. Sign in again';

  @override
  String get authUnknownError => 'Something went wrong';

  @override
  String get identifierLabel => 'Email or username';

  @override
  String get identifierHint => 'you@example.com or driver_john';

  @override
  String get changePassword => 'Change password';

  @override
  String get forcedPasswordChangeBody =>
      'Your temporary password must be changed before accessing fleet features.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get passwordChangeFailed => 'Password change failed';

  @override
  String get dashboardNoVehicle => 'No vehicle';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get dashboardGarageTooltip => 'Garage';

  @override
  String get dashboardNotificationsTooltip => 'Notifications';

  @override
  String get dashboardVerifyEmail => 'Verify your email';

  @override
  String get dashboardResend => 'Resend';

  @override
  String get dashboardLoadError => 'Could not load dashboard';

  @override
  String get dashboardEmptyTitle => 'Register a vehicle';

  @override
  String get dashboardEmptyBody =>
      'Add your first car to see spend, upcoming service, and history here.';

  @override
  String get dashboardOwnershipSummary => 'Ownership Summary';

  @override
  String get dashboardTotalSpent => 'Total spent';

  @override
  String get dashboardThisMonth => 'This month';

  @override
  String get dashboardQuickActions => 'Quick Actions';

  @override
  String get dashboardHistory => 'History';

  @override
  String get dashboardCharge => 'Charge';

  @override
  String get dashboardRefuel => 'Refuel';

  @override
  String get dashboardInsurance => 'Insurance';

  @override
  String get dashboardNotes => 'Notes';

  @override
  String get dashboardSeeMore => 'See more';

  @override
  String get activityHistoryLoadError => 'Could not load history';

  @override
  String get activityMileage => 'Mileage';

  @override
  String get activityExpense => 'Expense';

  @override
  String get dashboardRecentActivity => 'Recent Activity';

  @override
  String get dashboardNoActivityYet => 'No activity yet';

  @override
  String get dashboardActivityEmptyBody =>
      'Add a refuel, service, or expense to see it here.';

  @override
  String get dashboardActivityLoadError => 'Could not load recent activity';

  @override
  String get dashboardNoServicesYet => 'No services yet';

  @override
  String get dashboardNextMaintenance => 'Next Maintenance';

  @override
  String get dashboardNoPlanItemsYet => 'No plan items yet';

  @override
  String get dashboardAddPlanItem => 'Add a plan item';

  @override
  String get dashboardLogService => 'Log Service';

  @override
  String get overdue => 'Overdue';

  @override
  String overdueBy(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Overdue by $_temp0';
  }

  @override
  String dueIn(Object distance) {
    return 'Due in $distance';
  }

  @override
  String get dueSoon => 'Due soon';

  @override
  String due(Object distance) {
    return 'Due $distance';
  }

  @override
  String get garageMyGarage => 'My Garage';

  @override
  String get garageRegisterTooltip => 'Register a vehicle';

  @override
  String get garageLoadError => 'Could not load garage';

  @override
  String get garageEmptyTitle => 'No vehicles yet';

  @override
  String get garageEmptyBody =>
      'Register a vehicle to start tracking maintenance, documents, and spend.';

  @override
  String get garageSwitchFailed => 'Switch failed';

  @override
  String get garageSwitchFailedBody =>
      'Could not reach the server. Your change stays on this device and syncs later.';

  @override
  String get garageAddCardTitle => '+ Register Another Vehicle';

  @override
  String get garageAddCardSubtitle => 'Track maintenance, expenses & documents';

  @override
  String get vehicleEditTitle => 'Edit Vehicle';

  @override
  String get vehicleRegisterTitle => 'Register Vehicle';

  @override
  String get vehicleRequiredInfo => 'Required Information';

  @override
  String get vehicleNameLabel => 'Name *';

  @override
  String get vehicleYearLabel => 'Year *';

  @override
  String get vehicleMakeLabel => 'Make *';

  @override
  String get vehicleModelLabel => 'Model *';

  @override
  String get vehiclePlateLabel => 'License Plate *';

  @override
  String get vehicleMileageLabel => 'Odometer *';

  @override
  String get vehicleFuelTypeLabel => 'Fuel Type *';

  @override
  String get vehicleFuelTypeRequired => 'Fuel type is required';

  @override
  String get vehicleOptionalDetails => 'Optional Details';

  @override
  String get vehicleVinLabel => 'VIN';

  @override
  String get vehicleColorLabel => 'Color';

  @override
  String get vehicleNicknameLabel => 'Nickname';

  @override
  String get vehiclePurchaseDateLabel => 'Purchase Date';

  @override
  String get vehicleArchiveButton => 'Archive vehicle';

  @override
  String get vehicleArchiveTitle => 'Archive this vehicle?';

  @override
  String get vehicleArchiveBody =>
      'This vehicle and its history will be removed from your Garage. If it is your selected Free vehicle, you can choose a replacement after syncing.';

  @override
  String get vehicleArchiveAction => 'Archive';

  @override
  String get vehicleAddPhoto => 'Add photo';

  @override
  String get vehicleSetActive => 'Set active';

  @override
  String get vehicleEditTooltip => 'Edit vehicle';

  @override
  String get vehiclePlateDuplicate =>
      'That license plate is already in your garage';

  @override
  String get vehicleVinDuplicate => 'That VIN already belongs to a vehicle';

  @override
  String get vehicleMileageDecrease => 'Odometer cannot decrease';

  @override
  String get vehicleNotFound => 'Vehicle not found';

  @override
  String get vehicleNameRequired => 'Name is required';

  @override
  String get vehicleMakeRequired => 'Make is required';

  @override
  String get vehicleModelRequired => 'Model is required';

  @override
  String get vehicleYearRequired => 'Year is required';

  @override
  String get vehicleYearInvalid => 'Enter a valid year';

  @override
  String vehicleYearRange(Object max) {
    return 'Year must be between 1900 and $max';
  }

  @override
  String get vehiclePlateRequired => 'License plate is required';

  @override
  String get vehiclePlateMaxLength =>
      'License plate must be 20 characters or fewer';

  @override
  String get vehicleMileageRequired => 'Odometer is required';

  @override
  String get vehicleMileageInvalid => 'Enter a valid odometer';

  @override
  String get vehicleMileageNegative => 'Odometer cannot be negative';

  @override
  String get vehicleVinLength => 'VIN must be 17 characters';

  @override
  String get fuelPetrol => 'Petrol';

  @override
  String get fuelElectric => 'Electric';

  @override
  String get fuelHybridPlugin => 'Hybrid plugin';

  @override
  String get serviceSchedule => 'Service schedule';

  @override
  String serviceEither(Object date, Object distance) {
    return '$distance or $date';
  }

  @override
  String serviceRemaining(Object amount) {
    return '$amount left';
  }

  @override
  String serviceLateDistance(Object distance) {
    return '$distance overdue';
  }

  @override
  String get maintenanceTitle => 'Maintenance';

  @override
  String get maintenanceHistoryTooltip => 'History';

  @override
  String get maintenanceLoadError => 'Could not load maintenance';

  @override
  String get maintenanceNoActiveVehicle => 'No active vehicle';

  @override
  String get maintenanceNoActiveVehicleBody =>
      'Register a vehicle to plan service and keep history.';

  @override
  String get maintenanceUpcomingReminders => 'Upcoming Reminders';

  @override
  String get maintenanceNothingDue => 'Nothing due';

  @override
  String get maintenanceScheduled => 'Scheduled';

  @override
  String get maintenanceNothingScheduled => 'Nothing scheduled';

  @override
  String get maintenanceServiceHistory => 'Service History';

  @override
  String get maintenanceNoServicesLogged => 'No services logged';

  @override
  String get maintenanceRegisterService => 'Register service';

  @override
  String get maintenanceLoadFromReceipt => 'Load from Receipt';

  @override
  String get maintenancePlanTitle => 'Maintenance Plan';

  @override
  String get maintenancePlanNoActiveVehicleBody =>
      'Register a vehicle to build a maintenance plan.';

  @override
  String get maintenancePlanLoadError => 'Could not load plan';

  @override
  String get maintenancePlanEmptyTitle => 'No plan items yet';

  @override
  String get maintenancePlanEmptyBody =>
      'Add a custom item or pick from suggested services.';

  @override
  String get maintenancePlanAddItem => 'Create Service Item';

  @override
  String get maintenancePlanAddSuggested => 'Add Suggested';

  @override
  String get serviceHistoryTitle => 'Service History';

  @override
  String get serviceHistoryNoActiveVehicleBody =>
      'Register a vehicle to see services logged against it.';

  @override
  String get serviceHistoryLoadError => 'Could not load services';

  @override
  String get serviceHistoryEmptyTitle => 'No services yet';

  @override
  String get serviceHistoryEmptyBody =>
      'Logged services for this vehicle will show up here.';

  @override
  String get serviceDetailTitle => 'Service';

  @override
  String get serviceDetailNotFound => 'Service not found';

  @override
  String get serviceDetailNotFoundBody => 'This record is no longer available.';

  @override
  String get serviceDetailMileage => 'Odometer';

  @override
  String get serviceDetailTotal => 'Total';

  @override
  String get serviceDetailWorkshop => 'Workshop';

  @override
  String get serviceDetailNotes => 'Notes';

  @override
  String get serviceDetailServices => 'Services';

  @override
  String get serviceDetailParts => 'Parts';

  @override
  String get loggedBy => 'Logged by';

  @override
  String get registerServiceTitle => 'Register Service';

  @override
  String get registerServiceEditTitle => 'Edit service';

  @override
  String get registerServiceNoActiveVehicleBody =>
      'Register a vehicle before logging a service.';

  @override
  String get registerServiceJobTitle => 'Job Title';

  @override
  String get registerServiceDate => 'Date *';

  @override
  String get registerServiceMileage => 'Odometer *';

  @override
  String get odometerReadingAction => 'Add reading';

  @override
  String get odometerReadingTitle => 'Odometer reading';

  @override
  String registerServiceCurrentMileage(Object mileage) {
    return 'Last: $mileage';
  }

  @override
  String get registerServiceNotes => 'Notes';

  @override
  String get registerServiceSection => 'Service';

  @override
  String get registerServiceCostHint => 'cost';

  @override
  String get registerServiceAddService => 'add service';

  @override
  String get registerServicePartsSection => 'Parts';

  @override
  String get registerServiceAssignPart => 'assign part';

  @override
  String get registerServiceTotal => 'Total';

  @override
  String get registerServiceAddServiceTitle => 'Add service';

  @override
  String get registerServiceAddServiceEmpty =>
      'No due or scheduled items left. Add a custom service below.';

  @override
  String get registerServiceCustomService => 'Custom service';

  @override
  String get registerServiceCustomHint => 'e.g. Alignment';

  @override
  String get registerServiceAddCustom => 'Add custom';

  @override
  String get registerServiceAssignPartTitle => 'Assign part';

  @override
  String get registerServiceAssignPartEmpty =>
      'No parts in the catalog yet. Add one, then assign it here.';

  @override
  String get registerServiceAssignPartAllAssigned =>
      'Every part is already assigned to this service.';

  @override
  String get registerServiceAddNewPart => 'Add a new part';

  @override
  String get servicePlanIntro => 'Do you know when your next service is?';

  @override
  String get servicePlanHint =>
      'Check your last service receipt or the sticker on your windshield or door.';

  @override
  String get servicePlanNameError => 'Enter a service name.';

  @override
  String get servicePlanReadingError => 'Enter a valid odometer reading.';

  @override
  String servicePlanDateDue(Object date) {
    return 'Next service is due on $date.';
  }

  @override
  String servicePlanDistanceDue(Object distance) {
    return 'Next service is due at $distance.';
  }

  @override
  String servicePlanBothDue(Object date, Object distance) {
    return 'Due at $distance or on $date, whichever comes first.';
  }

  @override
  String servicePlanRepeat(Object interval) {
    return 'Then every $interval.';
  }

  @override
  String servicePlanRepeatBoth(Object distance, Object time) {
    return 'Then every $distance or $time.';
  }

  @override
  String servicePlanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String servicePlanMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String servicePlanYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get servicePlanUnitDays => 'Days';

  @override
  String get servicePlanUnitMonths => 'Months';

  @override
  String get servicePlanUnitYears => 'Years';

  @override
  String get servicePlanToday => 'Due today';

  @override
  String get servicePlanNow => 'Due now';

  @override
  String get servicePlanInactive => 'This reminder is inactive.';

  @override
  String get planItemFormEditTitle => 'Edit Service Item';

  @override
  String get planItemFormCreateTitle => 'Create Service Item';

  @override
  String get planItemFormName => 'Name *';

  @override
  String get planItemFormSchedule => 'Schedule *';

  @override
  String get planItemFormActive => 'Active';

  @override
  String get planItemFormActiveHelper =>
      'When off, this item is hidden from tracking and reminders.';

  @override
  String get planItemRemoveAction => 'Remove from plan';

  @override
  String planItemRemoveTitle(String itemName) {
    return 'Remove $itemName from this plan?';
  }

  @override
  String get planItemRemoveBody =>
      'Future reminders will stop. Completed services will stay in Service History.';

  @override
  String get planItemRemoveError =>
      'Could not remove this plan item. Please try again.';

  @override
  String get planItemFormRecurring => 'Recurring';

  @override
  String get planItemFormRecurringHelper =>
      'When on, repeats at the interval. When off, one-time only.';

  @override
  String get planItemFormRepeatEvery => 'Repeat every';

  @override
  String get planItemFormUnit => 'Unit';

  @override
  String get planItemFormEveryMileage => 'Repeat distance';

  @override
  String get planItemFormOverrideStart => 'Next due';

  @override
  String get planItemFormOverrideHelper =>
      'Set at least one due target. Each repeat interval requires its corresponding first due target.';

  @override
  String get planItemFormTrackingStart => 'Tracking Start';

  @override
  String get planItemFormTrackingStartHelper =>
      'When to begin tracking this item. The first due date/odometer is calculated from here.';

  @override
  String get planItemFormDate => 'Date';

  @override
  String get planItemFormDateRequired => 'Date *';

  @override
  String get planItemFormMileage => 'Odometer';

  @override
  String get planItemFormMileageRequired => 'Odometer *';

  @override
  String get planItemFormNotes => 'Note';

  @override
  String get suggestedItemsTitle => 'Maintenance Items';

  @override
  String get suggestedItemsNoActiveVehicleBody =>
      'Register a vehicle to add suggested items.';

  @override
  String get suggestedItemsAllAdded => 'All suggested items added';

  @override
  String get suggestedItemsAllAddedBody =>
      'You can still create a custom service item from the plan.';

  @override
  String suggestedItemAdd(Object itemName) {
    return 'Add $itemName';
  }

  @override
  String get suggestedItemsSelected => 'selected';

  @override
  String get suggestedItemsTrackingStartTitle => 'Tracking Start';

  @override
  String suggestedItemsTrackingStartBody(Object itemCount) {
    return 'Set when to start tracking $itemCount item(s). The first due date/odometer will be calculated from this point.';
  }

  @override
  String get suggestedItemsStartDate => 'Start Date';

  @override
  String get suggestedItemsStartMileage => 'Start Odometer';

  @override
  String get lengthUnitKm => 'km';

  @override
  String get planItemTileOverdue => 'Overdue';

  @override
  String planItemTileOverdueBy(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Overdue by $_temp0';
  }

  @override
  String get planItemTileNextMileage => 'Next Odometer: ';

  @override
  String get planItemTileNextDate => 'Next Date: ';

  @override
  String get planItemTileNoDueDate => 'No due date set';

  @override
  String get planItemTileRemaining => 'Remaining: ';

  @override
  String get planItemTileTimeLeft => 'Time left: ';

  @override
  String get planItemTileDay => 'day';

  @override
  String get planItemTileDays => 'days';

  @override
  String get maintenanceMileageDecrease => 'Odometer cannot decrease';

  @override
  String get maintenanceVehicleNotFound => 'Vehicle not found';

  @override
  String get maintenancePlanItemNotFound => 'Plan item not found';

  @override
  String get maintenanceServiceRecordNotFound => 'Service record not found';

  @override
  String get planItemNameRequired => 'Name is required';

  @override
  String planItemNameMaxLength(Object max) {
    return 'Name must be $max characters or fewer';
  }

  @override
  String get planItemScheduleRequired =>
      'Set a time interval, a distance interval, or both';

  @override
  String get planItemDueRequired => 'Set a due date, a due odometer, or both';

  @override
  String get planItemMileageRequired => 'Odometer is required';

  @override
  String get planItemMileageInvalid => 'Enter a valid odometer';

  @override
  String get planItemWholeNumber => 'Enter a whole number greater than 0';

  @override
  String get planItemDateRequired => 'Date is required';

  @override
  String get planItemAtLeastOneService => 'Add at least one service';

  @override
  String get planItemTotalRequired => 'Total is required';

  @override
  String get planItemAmountInvalid => 'Enter a valid amount';

  @override
  String get catalogMileageUpdate => 'Mileage Update';

  @override
  String get catalogRoutine => 'Routine';

  @override
  String get catalogOilChange => 'Oil Change';

  @override
  String get catalogAirFilterCabin => 'Air Filter (Cabin)';

  @override
  String get catalogNewTires => 'New Tires';

  @override
  String get catalogBrakeChange => 'Brake Change';

  @override
  String get catalogBrakeFluid => 'Brake Fluid';

  @override
  String get catalogBelts => 'Belts';

  @override
  String get catalogFuelFilter => 'Fuel Filter';

  @override
  String get catalogWash => 'Wash';

  @override
  String get catalogBattery => 'Battery';

  @override
  String get catalogAirConditioning => 'Air Conditioning';

  @override
  String get catalogRotateTires => 'Rotate Tires';

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get expensesAddTooltip => 'Add expense';

  @override
  String get expensesNoActiveVehicle => 'No active vehicle';

  @override
  String get expensesNoActiveVehicleBody =>
      'Register a vehicle to log spend. Fuel here is money only — not a fuel log.';

  @override
  String get expensesLoadError => 'Could not load expenses';

  @override
  String get expensesEmptyTitle => 'No expenses yet';

  @override
  String expensesEmptyBody(Object vehicleName) {
    return 'Log spend for $vehicleName. Fuel is money only — not a fuel log.';
  }

  @override
  String get expensesAddExpense => 'Add expense';

  @override
  String get expensesNoMatching => 'No matching expenses';

  @override
  String get expensesNoMatchingBody => 'Try a different category.';

  @override
  String get expensesThisMonth => 'This month';

  @override
  String get expensesTotal => 'Total';

  @override
  String get expensesAllFilter => 'All';

  @override
  String get expenseDetailTitle => 'Expense details';

  @override
  String get expenseDetailNotFound => 'Expense not found';

  @override
  String get expenseDetailNotFoundBody =>
      'This expense is no longer available.';

  @override
  String get expenseDetailAmount => 'Amount';

  @override
  String get expenseDetailNotes => 'Notes';

  @override
  String get expenseDetailParts => 'Parts';

  @override
  String get expenseFormEditTitle => 'Edit expense';

  @override
  String get expenseFormAddTitle => 'Add expense';

  @override
  String get expenseRenewalVehicleChanged => 'Different vehicle selected';

  @override
  String get expenseRenewalSelectVehicle =>
      'Select the vehicle that owns this document before recording the renewal expense.';

  @override
  String get expenseFormNoActiveVehicleBody =>
      'Register a vehicle to log spend.';

  @override
  String get expenseFormNotFound => 'Expense not found';

  @override
  String get expenseFormNotFoundBody => 'It may have been deleted.';

  @override
  String get expenseFormCategory => 'Category *';

  @override
  String get expenseFormCategoryHint => 'Choose a category';

  @override
  String get expenseFormCategorySheetTitle => 'Category';

  @override
  String get expenseFormAmount => 'Amount *';

  @override
  String get expenseFormDate => 'Date *';

  @override
  String get expenseFormNotes => 'Notes';

  @override
  String get expenseFormNotesHint => 'Optional';

  @override
  String get expenseFormReceiptSection => 'Receipt';

  @override
  String get expenseFormAddReceipt => 'Add receipt photo';

  @override
  String get expenseFormReplace => 'Replace';

  @override
  String get expenseFormPartsSection => 'Parts';

  @override
  String get expenseFormAssignPart => 'assign part';

  @override
  String get expenseFormAssignPartTitle => 'Assign part';

  @override
  String get expenseFormAssignPartEmpty =>
      'No parts in the catalog yet. Add one, then assign it here.';

  @override
  String get expenseFormAssignPartAllAssigned =>
      'Every part is already assigned to this expense.';

  @override
  String get expenseFormAddNewPart => 'Add a new part';

  @override
  String get expenseFormDeleteButton => 'Delete expense';

  @override
  String get expenseFormDeleteTitle => 'Delete this expense?';

  @override
  String get expenseFormDeleteBody =>
      'This removes the entry and its receipt photo. This cannot be undone.';

  @override
  String get expenseFormCameraDenied =>
      'Camera or photo access was denied. You can save without a photo.';

  @override
  String get expenseFormCameraOption => 'Camera';

  @override
  String get expenseFormPhotoLibraryOption => 'Photo library';

  @override
  String get expenseNotFound => 'Expense not found';

  @override
  String get expenseCategoryFuel => 'Fuel';

  @override
  String get expenseCategoryMaintenance => 'Maintenance';

  @override
  String get expenseCategoryInsurance => 'Insurance';

  @override
  String get expenseCategoryParking => 'Parking';

  @override
  String get expenseCategoryTolls => 'Tolls';

  @override
  String get expenseCategoryParts => 'Parts';

  @override
  String get expenseCategoryOther => 'Other';

  @override
  String get expenseCategoryRequired => 'Category is required';

  @override
  String get expenseAmountRequired => 'Amount is required';

  @override
  String get expenseAmountTooSmall => 'Enter an amount greater than 0';

  @override
  String get expenseAmountTooLarge => 'Amount must be 999,999.99 or less';

  @override
  String get expenseDateRequired => 'Date is required';

  @override
  String get expenseDateTooFarFuture =>
      'Date cannot be more than one day in the future';

  @override
  String expenseNotesMaxLength(Object max) {
    return 'Notes must be $max characters or fewer';
  }

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsNoActiveVehicle => 'No active vehicle';

  @override
  String get documentsEmptyTitle => 'No documents yet';

  @override
  String get documentsEmptyBodyNoVehicle =>
      'Register a vehicle to store insurance, registration, and receipts.';

  @override
  String documentsEmptyBody(Object vehicleName) {
    return 'Upload insurance, registration, and receipts for $vehicleName.';
  }

  @override
  String get documentsAddTooltip => 'Add document';

  @override
  String get documentsNoActiveVehicleBody =>
      'Register a vehicle to store documents.';

  @override
  String get documentsLoadError => 'Could not load documents';

  @override
  String get documentsAddDocument => 'Add document';

  @override
  String get documentCategoryInsurance => 'Insurance';

  @override
  String get documentCategoryRegistration => 'Registration';

  @override
  String get documentCategoryInvoice => 'Invoice';

  @override
  String get documentCategoryWarranty => 'Warranty';

  @override
  String get documentCategoryReceipt => 'Receipt';

  @override
  String get documentCategoryOther => 'Other';

  @override
  String get documentRenew => 'Renew document';

  @override
  String get documentRenewAction => 'Renew';

  @override
  String get documentRenewDate => 'New expiry date *';

  @override
  String get documentRenewInvalid =>
      'Choose a date after today and the current expiry date.';

  @override
  String get documentRenewFile =>
      'Keep the current file or replace it with a new one.';

  @override
  String get documentRenewed => 'Document renewed';

  @override
  String get documentRenewExpense =>
      'Record a renewal expense for this vehicle?';

  @override
  String get documentChanged =>
      'This document has changed. Reopen it to continue.';

  @override
  String get documentFormEditTitle => 'Edit Document';

  @override
  String get documentFormAddTitle => 'Add Document';

  @override
  String get documentFormName => 'Name *';

  @override
  String get documentFormNameHint => 'e.g., Insurance Policy 2025';

  @override
  String get documentFormCategory => 'Category *';

  @override
  String get documentFormCategoryHint => 'Choose a category';

  @override
  String get documentFormCategorySheetTitle => 'Category';

  @override
  String get documentFormNotes => 'Notes';

  @override
  String get documentFormNotesHint => 'Optional';

  @override
  String get documentFormExpiryDate => 'Expiry date';

  @override
  String get documentFormFileSection => 'File';

  @override
  String get documentFormAddFile => 'Add file';

  @override
  String get documentFormReplaceFile => 'Replace';

  @override
  String get documentFormDeleteButton => 'Delete document';

  @override
  String get documentFormDeleteTitle => 'Delete this document?';

  @override
  String get documentConfirmReplaceTitle => 'Replace linked file?';

  @override
  String get documentConfirmReplaceBody =>
      'These records use this file. Replacing it may change their attachments. The records and amounts will stay the same.';

  @override
  String get documentConfirmDeleteLinks =>
      'The file will also be removed from these records. The records and amounts will stay the same.';

  @override
  String get documentConfirmExpense => 'Expense';

  @override
  String get documentConfirmFuel => 'Fuel log';

  @override
  String get documentConfirmUnavailable => 'Record details unavailable';

  @override
  String get documentConfirmError =>
      'Could not check linked records. Reopen the document and try again.';

  @override
  String get documentFormDeleteBody =>
      'This removes the document and its file. This cannot be undone.';

  @override
  String get documentFormFileRequired => 'Please attach a file';

  @override
  String get documentFormCameraDenied =>
      'Camera or photo access was denied. You can save without a file.';

  @override
  String get documentFormCameraOption => 'Camera';

  @override
  String get documentFormGalleryOption => 'Photo library';

  @override
  String get documentFormPdfOption => 'PDF';

  @override
  String get documentFormPickError => 'Could not pick file. Try again.';

  @override
  String get documentFormNoActiveVehicleBody =>
      'Register a vehicle to store documents.';

  @override
  String get documentFormNotFound => 'Document not found';

  @override
  String get documentFormNotFoundBody => 'It may have been deleted.';

  @override
  String get documentFormAttachFile => 'Attach file';

  @override
  String get documentFormReplace => 'Replace';

  @override
  String get documentViewerTitle => 'Document';

  @override
  String get documentViewerNotFound => 'Document not found';

  @override
  String get documentViewerNotFoundBody => 'This document could not be loaded.';

  @override
  String get documentViewerEdit => 'Edit';

  @override
  String get documentViewerNoFile => 'No file';

  @override
  String get documentViewerNoFileBody => 'This document has no file attached.';

  @override
  String get documentViewerRemote => 'Cloud document';

  @override
  String get documentViewerRemoteBody =>
      'This file is stored in the cloud and will sync when online.';

  @override
  String get documentInfoCategory => 'Category';

  @override
  String get documentInfoAdded => 'Added';

  @override
  String get documentInfoNotes => 'Notes';

  @override
  String get documentInfoStatus => 'Status';

  @override
  String get documentStatusSynced => 'Synced';

  @override
  String get documentStatusQueued => 'Queued';

  @override
  String get documentNotFound => 'Document not found';

  @override
  String get partsTitle => 'Parts';

  @override
  String get partsAddTooltip => 'Add a part';

  @override
  String get partsNoActiveVehicle => 'No active vehicle';

  @override
  String get partsNoActiveVehicleBody =>
      'Register a vehicle to keep a parts catalog for it.';

  @override
  String get partsLoadError => 'Could not load parts';

  @override
  String get partsEmptyTitle => 'No parts yet';

  @override
  String partsEmptyBody(Object vehicleName) {
    return 'Add parts for $vehicleName. Assign them when you log a service or an expense.';
  }

  @override
  String get partsAddPart => 'Add a part';

  @override
  String get partFormEditTitle => 'Edit Part';

  @override
  String get partFormAddTitle => 'Add Part';

  @override
  String get partFormName => 'Name *';

  @override
  String get partFormNameHint => 'Oil filter';

  @override
  String get partFormBrand => 'Brand';

  @override
  String get partFormBrandHint => 'Bosch';

  @override
  String get partFormPartNumber => 'Part number';

  @override
  String get partFormPartNumberHint => 'OF-1234';

  @override
  String get partFormNotes => 'Notes';

  @override
  String get partFormNotesHint => 'Size, source, or fitment';

  @override
  String get partDuplicate => 'That part is already in this vehicle';

  @override
  String get partNotFound => 'Part not found';

  @override
  String get partNameRequired => 'Name is required';

  @override
  String partNameMaxLength(Object max) {
    return 'Name must be $max characters or fewer';
  }

  @override
  String partBrandMaxLength(Object max) {
    return 'Brand must be $max characters or fewer';
  }

  @override
  String partNumberMaxLength(Object max) {
    return 'Part number must be $max characters or fewer';
  }

  @override
  String partNotesMaxLength(Object max) {
    return 'Notes must be $max characters or fewer';
  }

  @override
  String get fuelLogsTitle => 'Refuel';

  @override
  String get fuelLogsTypesTooltip => 'Fuel Types';

  @override
  String get fuelLogsAddChargeTooltip => 'Add a charge';

  @override
  String get fuelLogsAddRefuelTooltip => 'Add a refill';

  @override
  String get fuelLogsNoActiveVehicle => 'No active vehicle';

  @override
  String get fuelLogsNoActiveVehicleBody =>
      'Register a vehicle to log fuel or charging.';

  @override
  String fuelLogsLoadError(Object title) {
    return 'Could not load $title';
  }

  @override
  String get fuelLogsEmptyTitleCharges => 'No charges yet';

  @override
  String get fuelLogsEmptyTitleRefuels => 'No refuels yet';

  @override
  String fuelLogsEmptyBodyCharges(Object vehicleName) {
    return 'Log charging for $vehicleName.';
  }

  @override
  String fuelLogsEmptyBodyRefuels(Object vehicleName) {
    return 'Log a refill for $vehicleName.';
  }

  @override
  String get fuelLogsNoMatching => 'No matching logs';

  @override
  String get fuelLogsNoMatchingBody =>
      'Try a different fuel type or date filter.';

  @override
  String get fuelLogsAllTypes => 'All types';

  @override
  String get fuelLogsAllDates => 'All dates';

  @override
  String get fuelLogsThisMonth => 'This month';

  @override
  String get fuelLogDetailTitle => 'Refuel details';

  @override
  String get fuelLogDetailNotFound => 'Refuel log not found';

  @override
  String get fuelLogDetailNotFoundBody => 'This log is no longer available.';

  @override
  String get fuelLogDetailAmount => 'Amount';

  @override
  String get fuelLogDetailCost => 'Cost';

  @override
  String get fuelLogFormTypeSheetTitle => 'Fuel Type';

  @override
  String get fuelLogFormAddFuelType => 'Add fuel type';

  @override
  String get fuelLogFormTypesLink => 'Fuel Types';

  @override
  String get fuelLogFormDate => 'Date *';

  @override
  String get fuelLogFormFuelType => 'Fuel Type *';

  @override
  String get fuelLogFormFuelTypeHint => 'Add a fuel type';

  @override
  String get fuelLogFormSelect => 'Select';

  @override
  String get fuelLogFormAmount => 'Amount *';

  @override
  String get fuelLogFormCost => 'Cost *';

  @override
  String get fuelBatteryRange => 'Battery level';

  @override
  String get fuelBatteryRangeHint =>
      'Drag the handles to set the levels before and after charging.';

  @override
  String get fuelBatteryLevelError =>
      'Select the battery levels before and after charging.';

  @override
  String get fuelLogFormOdometer => 'Odometer';

  @override
  String get fuelLogFormOdometerHint => 'Optional';

  @override
  String get fuelTypesTitle => 'Fuel Types';

  @override
  String get fuelTypesAddTooltip => 'Add a fuel type';

  @override
  String get fuelTypesNoActiveVehicle => 'No active vehicle';

  @override
  String get fuelTypesNoActiveVehicleBody =>
      'Register a vehicle to keep a fuel type catalog.';

  @override
  String get fuelTypesLoadError => 'Could not load fuel types';

  @override
  String get fuelTypesEmptyTitle => 'No fuel types yet';

  @override
  String get fuelTypesEmptyBody =>
      'Add petrol, diesel, electricity, or your own names.';

  @override
  String get fuelTypesAddFuelType => 'Add fuel type';

  @override
  String get fuelTypesNoMatching => 'No matching types';

  @override
  String get fuelTypesNoMatchingBody => 'Try a different filter or add a type.';

  @override
  String get fuelTypesAll => 'All';

  @override
  String get fuelTypesLiquid => 'Liquid';

  @override
  String get fuelTypesElectric => 'Electric';

  @override
  String get fuelTypeFormEditTitle => 'Edit Fuel Type';

  @override
  String get fuelTypeFormAddTitle => 'Add Fuel Type';

  @override
  String get fuelTypeFormName => 'Name *';

  @override
  String get fuelTypeFormNameHintElectric => 'Electricity';

  @override
  String get fuelTypeFormNameHintPetrol => 'Petrol';

  @override
  String get fuelTypeFormKind => 'Kind *';

  @override
  String get fuelTypeFormUnit => 'Unit *';

  @override
  String get fuelTypeDuplicate => 'That fuel type is already in your catalog';

  @override
  String get fuelTypeNotFound => 'Fuel type not found';

  @override
  String get fuelLogNotFound => 'Log not found';

  @override
  String get fuelTypeMismatch => 'That fuel type does not match this vehicle';

  @override
  String get fuelNameRequired => 'Name is required';

  @override
  String fuelNameMaxLength(Object max) {
    return 'Name must be $max characters or fewer';
  }

  @override
  String get fuelUnitInvalid => 'Choose a valid unit';

  @override
  String get fuelDateRequired => 'Date is required';

  @override
  String get fuelDateTooFuture => 'Date cannot be in the future';

  @override
  String get fuelTypeRequired => 'Fuel type is required';

  @override
  String get fuelAmountRequired => 'Amount is required';

  @override
  String get fuelAmountTooSmall => 'Enter an amount greater than 0';

  @override
  String get fuelAmountTooLarge => 'Amount is too large';

  @override
  String get fuelCostRequired => 'Cost is required';

  @override
  String get fuelCostInvalid => 'Enter a valid cost';

  @override
  String get fuelCostTooLarge => 'Cost is too large';

  @override
  String get fuelKindLiquid => 'Liquid';

  @override
  String get fuelKindElectric => 'Electric';

  @override
  String get fuelLogRefuel => 'Refuel';

  @override
  String get fuelLogCharge => 'Charge';

  @override
  String get fuelLogAddRefuel => 'Add Refuel';

  @override
  String get fuelLogAddCharge => 'Add Charge';

  @override
  String get fuelLogEditRefuel => 'Edit Refuel';

  @override
  String get fuelLogEditCharge => 'Edit Charge';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsManageVehicles => 'Manage vehicles';

  @override
  String get settingsDocuments => 'Documents';

  @override
  String get settingsLocalization => 'Localization';

  @override
  String get settingsUnitFormat => 'Unit and Format';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get appearanceSystemHint =>
      'System follows your device\'s light or dark setting.';

  @override
  String settingsRemindersSummary(Object days, Object distance) {
    return '$days days · $distance';
  }

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirmTitle => 'Sign out?';

  @override
  String get settingsSignOutConfirmBody =>
      'Your changes will sync first. Then all app data, cached files, and preferences will be removed from this device. You can download synced records after signing in again. Local-only Notes will be permanently deleted.';

  @override
  String get settingsSignOutFailed => 'Couldn\'t sign out. Try again.';

  @override
  String get settingsHelp => 'Help';

  @override
  String get helpTitle => 'Help';

  @override
  String get helpReplayTour => 'Replay tour';

  @override
  String get helpReplayTourBody => 'Walk through the main areas again.';

  @override
  String get tourOfferTitle => 'Show me around?';

  @override
  String get tourOfferBody =>
      'A quick tour of your garage, maintenance, expenses, and settings.';

  @override
  String get tourShowMe => 'Show me around';

  @override
  String get tourNotNow => 'Not now';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourBack => 'Back';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Done';

  @override
  String tourStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get tourVehicleTitle => 'Your active vehicle';

  @override
  String get tourVehicleBody =>
      'This card is your active vehicle. Open your garage from the top bar to switch vehicles or add another.';

  @override
  String get tourVehicleEmptyBody =>
      'No vehicle yet. Add your first vehicle to start tracking maintenance and expenses.';

  @override
  String get tourVehicleDriverBody =>
      'Your assigned vehicles appear here. Your fleet admin manages assignments.';

  @override
  String get tourVehicleDriverEmptyBody =>
      'No vehicle is assigned yet. Your fleet admin assigns vehicles; maintenance and expenses appear after that.';

  @override
  String get tourMaintenanceTitle => 'Maintenance';

  @override
  String get tourMaintenanceBody =>
      'The Maintenance tab shows the plan and service history for the active vehicle.';

  @override
  String get tourExpensesTitle => 'Expenses';

  @override
  String get tourExpensesBody =>
      'The Expenses tab tracks spending and totals for the active vehicle.';

  @override
  String get tourSettingsTitle => 'More and settings';

  @override
  String get tourSettingsBody =>
      'Change preferences, check sync status, and replay this tour from Help.';

  @override
  String get settingsSyncStatusFailed => 'Sync failed';

  @override
  String get settingsSyncStatusSyncing => 'Syncing...';

  @override
  String get settingsSyncStatusJustSynced => 'Just synced';

  @override
  String settingsSyncStatusMinutesAgo(Object minutes) {
    return 'Synced ${minutes}m ago';
  }

  @override
  String settingsSyncStatusHoursAgo(Object hours) {
    return 'Synced ${hours}h ago';
  }

  @override
  String settingsSyncStatusDaysAgo(Object days) {
    return 'Synced ${days}d ago';
  }

  @override
  String get settingsSyncTapToSync => 'Tap to sync your data';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePhoto => 'Profile Photo';

  @override
  String get profilePhotoTapToChange => 'Tap to change photo';

  @override
  String get profileName => 'Name';

  @override
  String get profileNameHint => 'Enter your name';

  @override
  String get profileContactPhone => 'Contact Number';

  @override
  String get profileContactPhoneHint => 'Phone number (optional)';

  @override
  String get profileAddress => 'Address';

  @override
  String get profileAddressHint => 'Address (optional)';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailVerified => 'Verified';

  @override
  String get profileEmailNotVerified => 'Not verified';

  @override
  String get profileMemberSince => 'Member since';

  @override
  String get profileSave => 'Save Profile';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get profileCompleteBanner => 'Complete your profile';

  @override
  String get profileCompleteBannerAction => 'Set up';

  @override
  String get profileDeleteAccount => 'Delete Account';

  @override
  String get profileDeleteAccountTitle => 'Delete Account?';

  @override
  String get profileDeleteAccountBody =>
      'Confirm with a connected sign-in method to permanently delete your AutoX account and personal data. If you have a paid subscription, stop renewal in the store where you purchased it.';

  @override
  String get profileDeleteAccountPassword => 'Enter your password to confirm';

  @override
  String get profileDeleteAccountSuccess => 'Your account has been deleted.';

  @override
  String get profileLicenseSection => 'Driving License';

  @override
  String get profileLicensePhotos => 'License Photos';

  @override
  String get profileLicenseNumber => 'License No';

  @override
  String get profileLicenseNumberHint => 'D1234567';

  @override
  String get profileLicenseExpiry => 'Valid Up To';

  @override
  String get profileLicenseExpiryHint => 'YYYY-MM-DD';

  @override
  String get profileLicenseFrontPhotoTitle => 'Front Photo';

  @override
  String get profileLicenseBackPhotoTitle => 'Back Photo';

  @override
  String get profileLicensePlaceFront =>
      'Align the front of your license within the frame';

  @override
  String get profileLicensePlaceBack =>
      'Align the back of your license within the frame';

  @override
  String get profileLicenseProcessing => 'Processing photo...';

  @override
  String get profileLicenseSave => 'Save License';

  @override
  String get profileLicenseSaved => 'License updated';

  @override
  String get profileLicenseRemovePhoto => 'Remove Photo';

  @override
  String get profileLicenseNotSet => 'Not set';

  @override
  String get profileLicenseNoLicense => 'No license on file';

  @override
  String get profileLicenseFrontSaved => 'Front photo saved';

  @override
  String get profileLicenseBackSaved => 'Back photo saved';

  @override
  String get localizationTitle => 'Localization';

  @override
  String get localizationLanguage => 'Language';

  @override
  String get localizationHelper =>
      'App copy stays in English for now. This stores your choice.';

  @override
  String get unitsFormatsTitle => 'Unit and Format';

  @override
  String get unitsFormatsCurrency => 'Currency';

  @override
  String get unitsFormatsCurrencyHelper =>
      'MMK shows whole kyat, and large amounts use K or M (25K, 23M).';

  @override
  String get unitsFormatsLengthUnit => 'Unit of length';

  @override
  String get unitsFormatsLengthUnitHelper =>
      'Odometer, service intervals, and due odometer readings follow this unit.';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersBestTime => 'Best time for notifications';

  @override
  String get remindersTimeError =>
      'Could not load or save the notification time.';

  @override
  String remindersIntro(Object days, Object distance) {
    return 'Each service reminder sends two notifications: one $days before the due date, and one when it is due or the odometer is within $distance.';
  }

  @override
  String get remindersSoonDaysLabel => 'Days before due';

  @override
  String get remindersSoonDaysHelp =>
      'An upcoming reminder fires this many days before a due date.';

  @override
  String remindersSoonDaysValue(Object days) {
    return '$days days';
  }

  @override
  String get remindersSoonDistanceLabel => 'Distance before due';

  @override
  String get remindersSoonDistanceHelp =>
      'You’ll get a reminder when the remaining distance reaches this limit or falls below it.';

  @override
  String get remindersDocumentDaysLabel => 'Document expiry';

  @override
  String get remindersDocumentDaysHelp =>
      'Choose how early to receive alerts for dated vehicle documents and your driving license. Phone alerts follow your device notification settings.';

  @override
  String get documentRemindLater => 'Remind me later';

  @override
  String documentReminderTime(Object time) {
    return 'Remind me at $time';
  }

  @override
  String documentReminderSaved(Object date, Object time) {
    return 'Reminder saved for $date at $time';
  }

  @override
  String get documentReminderDenied =>
      'Enable notifications in your device settings to receive reminders.';

  @override
  String get remindersDocumentSaveError =>
      'Could not load or save the document expiry setting.';

  @override
  String get remindersReset => 'Reset to defaults';

  @override
  String get remindersEmailTitle => 'Email reminders';

  @override
  String get remindersEmailBody =>
      'Get an email before a plan item is due, and again when it is due.';

  @override
  String remindersEmailTo(String email) {
    return 'Sent to $email.';
  }

  @override
  String get remindersEmailLeadLabel => 'Email lead time';

  @override
  String get remindersEmailLeadHelp =>
      'Send the email this many days before the due date.';

  @override
  String get remindersEmailNeedsVerification =>
      'Verify your email address to turn on email reminders.';

  @override
  String get remindersEmailUnavailable =>
      'Add and verify an email address to use email reminders.';

  @override
  String get remindersEmailVerify => 'Verify email';

  @override
  String get remindersEmailSaveError =>
      'Could not save email reminder settings.';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMyanmar => 'Myanmar';

  @override
  String get currencyUSD => 'US Dollar (USD)';

  @override
  String get currencyMMK => 'Myanmar Kyat (MMK)';

  @override
  String get unitMilesShort => 'mi';

  @override
  String get unitKilometersShort => 'km';

  @override
  String get unitMilesFull => 'Miles';

  @override
  String get unitKilometersFull => 'Kilometers';

  @override
  String get notificationsDetailTitle => 'Notification details';

  @override
  String get notificationsDetailVehicle => 'Vehicle';

  @override
  String get notificationsDetailDueDate => 'Due date';

  @override
  String get notificationsDetailDueMileage => 'Due odometer';

  @override
  String get notificationsDetailReceived => 'Received';

  @override
  String get notificationsDetailEstimatedRefuel => 'Estimated refill date';

  @override
  String get notificationsDetailReminderDate => 'Reminder date';

  @override
  String get notificationsAttentionTitle => 'Needs attention';

  @override
  String get notificationsAttentionEmpty =>
      'Nothing needs attention right now.';

  @override
  String get notificationsRecentTitle => 'Recent alerts';

  @override
  String get notificationsDocumentUpcoming => 'Expiring soon';

  @override
  String get notificationsDocumentDue => 'Expires today';

  @override
  String get notificationsDocumentExpired => 'Expired';

  @override
  String get notificationsDocumentDeadline => 'Document expiry';

  @override
  String get vehicleRecapTitle => 'Monthly vehicle recap';

  @override
  String get vehicleRecapReady => 'Your monthly vehicle recap is ready.';

  @override
  String get vehicleRecapSpent => 'Logged spending';

  @override
  String get vehicleRecapReading => 'Latest odometer reading';

  @override
  String get vehicleRecapEmpty => 'No vehicle activity for this month';

  @override
  String get vehicleRecapPhone => 'Monthly recap notification';

  @override
  String get estimatedRefuelPhone => 'Estimated refueling notification';

  @override
  String get odometerAlertPhone => 'Odometer updating notification';

  @override
  String get vehicleAlertSettingsError =>
      'Could not save notification settings.';

  @override
  String get estimatedRefuelTitle => 'You may be due for a refill';

  @override
  String get estimatedRefuelBody => 'Already refueled? Log it in AutoX.';

  @override
  String get odometerAlertTitle => 'Update odometer';

  @override
  String get odometerAlertBody =>
      'Add a fresh reading for more accurate maintenance reminders.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsLoadError => 'Could not load notifications';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptyBody => 'Due reminders will show up here.';

  @override
  String get notificationsMarkDone => 'Mark done';

  @override
  String get notificationsDismiss => 'Dismiss';

  @override
  String get notificationsRestore => 'Restore';

  @override
  String get notificationsReminderUpcomingTitle => 'Upcoming maintenance';

  @override
  String get notificationsReminderDueTitle => 'Maintenance due';

  @override
  String notificationsReminderBodyDate(Object date, Object name) {
    return '$name — due $date';
  }

  @override
  String notificationsReminderBodyMileage(Object mileage, Object name) {
    return '$name — due at $mileage';
  }

  @override
  String notificationsReminderBodyBoth(
    Object date,
    Object mileage,
    Object name,
  ) {
    return '$name — due $date · $mileage';
  }

  @override
  String get insuranceTitle => 'Insurance';

  @override
  String get insuranceNoActiveVehicle => 'No active vehicle';

  @override
  String get insuranceComingLater => 'Insurance coming later';

  @override
  String get insuranceNoActiveVehicleBody =>
      'Register a vehicle to keep policies against it.';

  @override
  String insuranceEmptyBody(Object vehicleName) {
    return 'Policies for $vehicleName will live here. For now, store insurance papers in Documents.';
  }

  @override
  String get vehicleDetailTitle => 'My Vehicle';

  @override
  String get vehicleDetailTabOverview => 'Overview';

  @override
  String get vehicleDetailTabMaintenance => 'Maintenance';

  @override
  String get vehicleDetailTabDetails => 'Details';

  @override
  String get vehicleDetailNotFound => 'Vehicle not found';

  @override
  String get vehicleDetailNotFoundBody => 'It may have been archived.';

  @override
  String get vehicleDetailSetActive => 'Set as active';

  @override
  String get vehicleDetailNextService => 'Next Service';

  @override
  String get vehicleDetailNoPlan => 'No service plan';

  @override
  String get vehicleDetailHealth => 'Vehicle Health';

  @override
  String get vehicleDetailHealthGood => 'All good';

  @override
  String get vehicleDetailHealthAttention => 'Attention needed';

  @override
  String get vehicleDetailTire => 'Last tire service';

  @override
  String get vehicleDetailNoTireService => 'No tire service yet';

  @override
  String get vehicleDetailLicenseDue => 'License Due';

  @override
  String get vehicleDetailAddRegistration => 'Add registration';

  @override
  String get vehicleDetailExpired => 'Expired';

  @override
  String get vehicleDetailName => 'Name';

  @override
  String get vehicleDetailYear => 'Year';

  @override
  String get vehicleDetailMake => 'Make';

  @override
  String get vehicleDetailModel => 'Model';

  @override
  String get vehicleDetailPlate => 'License Plate';

  @override
  String get vehicleDetailMileage => 'Odometer';

  @override
  String get vehicleDetailFuelType => 'Fuel Type';

  @override
  String get vehicleDetailColor => 'Color';

  @override
  String get vehicleDetailPhoto => 'Photo';

  @override
  String get vehicleDetailPhotoAdded => 'Added';

  @override
  String get vehicleDetailPhotoNone => 'Not set';

  @override
  String get carDetailTitle => 'Car Detail';

  @override
  String get carDetailNotFound => 'Vehicle not found';

  @override
  String get carDetailNotFoundBody => 'This vehicle could not be loaded.';

  @override
  String get carDetailIdentitySection => 'Vehicle Identity';

  @override
  String get carDetailVinPrefix => 'VIN: ';

  @override
  String get carDetailDocumentsSection => 'Documents';

  @override
  String get carDetailAddDocument => 'Add';

  @override
  String get carDetailNoDocuments => 'No documents yet';

  @override
  String get carDetailNoDocumentsBody =>
      'Add registration, insurance, or other documents.';

  @override
  String get carDetailAddDocumentAction => 'Add Document';

  @override
  String get carDetailQuickActions => 'Quick Actions';

  @override
  String get carDetailLogService => 'Log Service';

  @override
  String get carDetailLogFuel => 'Log Fuel';

  @override
  String get carDetailAddDocumentButton => 'Add Document';

  @override
  String get userDetailProfileTitle => 'Profile';

  @override
  String get userDetailMemberTitle => 'Member Detail';

  @override
  String get userDetailNotFound => 'User not found';

  @override
  String get userDetailTakePhoto => 'Take Photo';

  @override
  String get userDetailChooseGallery => 'Choose from Gallery';

  @override
  String userDetailUploadFailed(Object error) {
    return 'Failed to upload: $error';
  }

  @override
  String get userDetailEditLicenseTitle => 'Edit Driving License';

  @override
  String get userDetailLicenseNumber => 'License Number';

  @override
  String get userDetailLicenseNumberHint => 'D1234567';

  @override
  String get userDetailIssuingCountry => 'Issuing Country (ISO)';

  @override
  String get userDetailIssuingCountryHint => 'US';

  @override
  String get userDetailExpiryDate => 'Expiry Date (YYYY-MM-DD)';

  @override
  String get userDetailExpiryDateHint => '2028-12-31';

  @override
  String get userDetailCategories => 'Categories';

  @override
  String get userDetailCategoriesHint => 'B, BE';

  @override
  String get userDetailUploadLicensePhoto => 'Upload License Photo';

  @override
  String get userDetailDrivingLicenseSection => 'Driving License';

  @override
  String get userDetailEditLicense => 'Edit';

  @override
  String get userDetailUploadLicense => 'Upload';

  @override
  String get userDetailNoLicense => 'No license uploaded';

  @override
  String get userDetailUploadLicenseAction => 'Upload License';

  @override
  String get userDetailFront => 'Front';

  @override
  String get userDetailBack => 'Back';

  @override
  String get userDetailExpires => 'Expires';

  @override
  String get userDetailNumber => 'Number';

  @override
  String get userDetailCountry => 'Country';

  @override
  String get userDetailLicenseValid => 'License Valid';

  @override
  String get userDetailLicenseExpiringSoon => 'Expiring Soon';

  @override
  String get userDetailLicenseExpired => 'Expired';

  @override
  String get userDetailLicenseNone => 'No License';

  @override
  String get drawerUpdate => 'Update';

  @override
  String get drawerQuickAccess => 'Quick Access';

  @override
  String get drawerFeatures => 'Features';

  @override
  String get drawerStats => 'Stats';

  @override
  String get drawerFamilyFleet => 'Additional';

  @override
  String get drawerSync => 'Sync';

  @override
  String get drawerDocuments => 'Documents';

  @override
  String get drawerParts => 'Parts';

  @override
  String get drawerMaintenancePlan => 'Maintenance Plan';

  @override
  String get drawerInsurance => 'Insurance';

  @override
  String get statsReportTitle => 'Stats Report';

  @override
  String get drawerFleet => 'Fleet';

  @override
  String get fuelStatsTitle => 'Refuel Stats';

  @override
  String get maintenanceStatsTitle => 'Maintenance Stats';

  @override
  String get expenseStatsTitle => 'Expense Stats';

  @override
  String get fleetTitle => 'Fleet Mode';

  @override
  String get syncStatusTitle => 'Sync Status';

  @override
  String get syncAutoSync => 'Auto Sync';

  @override
  String get syncAutoSyncDescription =>
      'Automatically sync data when connected';

  @override
  String get syncManualSync => 'Sync Now';

  @override
  String get syncPendingItems => 'Pending Changes';

  @override
  String syncPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String get syncParkedTitle => 'Rejected changes';

  @override
  String syncParkedBody(Object count) {
    return '$count changes rejected — upgrade to keep them syncing';
  }

  @override
  String get syncNoPendingItems => 'No pending changes';

  @override
  String get syncPendingLoadError => 'Could not load pending changes';

  @override
  String get syncServiceRecords => 'Service records';

  @override
  String get syncMedia => 'Media';

  @override
  String get syncRecord => 'Record';

  @override
  String get syncStatusConnected => 'Connected';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String get syncLastSynced => 'Last synced';

  @override
  String get syncNever => 'Never';

  @override
  String get syncHowItWorks => 'How syncing works';

  @override
  String get syncHowItWorksDescription =>
      'Your data is stored locally first, then synced to the server when connected. Offline changes are queued and sent automatically.';

  @override
  String get syncVehicles => 'Vehicles';

  @override
  String get syncMaintenance => 'Maintenance';

  @override
  String get syncExpenses => 'Expenses';

  @override
  String get syncDocuments => 'Documents';

  @override
  String get syncParts => 'Parts';

  @override
  String get syncFuelLogs => 'Fuel Logs';

  @override
  String get syncOther => 'Other';

  @override
  String get refuelSuccessTitle => 'Refuel Logged!';

  @override
  String get chargeSuccessTitle => 'Charge Logged!';

  @override
  String get expenseSuccessTitle => 'Expense Logged!';

  @override
  String get logSuccessSubtitle =>
      'Saved on this device. Sync will continue when a connection is available.';

  @override
  String get registerSuccessTitle => 'Service Logged!';

  @override
  String get registerSuccessSubtitle =>
      'Your maintenance record has been saved successfully.';

  @override
  String get registerSuccessDetails => 'Logged Details';

  @override
  String get registerSuccessBackHome => 'Back to Home';

  @override
  String get registerErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyBody =>
      'Capture ideas, checklists, and reminders in one place.';

  @override
  String get notesNewNote => 'New note';

  @override
  String get notesLoadError => 'Could not load notes';

  @override
  String get noteFormAddTitle => 'New note';

  @override
  String get noteFormEditTitle => 'Edit note';

  @override
  String get noteFormTitle => 'Title';

  @override
  String get noteFormTitleHint => 'Note title (optional)';

  @override
  String get noteFormBody => 'Note';

  @override
  String get noteFormBodyHint => 'Start writing…';

  @override
  String get noteUntitled => 'Untitled';

  @override
  String get noteEmptyError => 'Note cannot be empty';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get noteUndo => 'Undo';

  @override
  String get noteDelete => 'Delete';

  @override
  String get fleetHubModeSection => 'Mode';

  @override
  String get fleetModePersonalTitle => 'Personal';

  @override
  String get fleetModePersonalBody => 'Your own vehicles and records';

  @override
  String get fleetModeFleetTitle => 'Fleet mode';

  @override
  String get fleetModeFleetBody => 'Organization vehicles and operations';

  @override
  String get fleetModeDriverTitle => 'Driver mode';

  @override
  String get fleetModeDriverBody => 'Your assigned vehicle and reports';

  @override
  String get fleetHubManageSection => 'Manage';

  @override
  String get fleetHubOrgManagement => 'Organization management';

  @override
  String get fleetHubAssignments => 'Driver assignments';

  @override
  String get fleetHubWarrantyTemplates => 'Warranty templates';

  @override
  String get fleetNoAccessTitle => 'No fleet access';

  @override
  String get fleetNoAccessBody =>
      'Your organization is not active, or you are not a member.';

  @override
  String get fleetHubOrgContact => 'Contact';

  @override
  String get fleetRoleOrgAdmin => 'Admin';

  @override
  String get fleetRoleOrgManager => 'Manager';

  @override
  String get fleetRoleOrgMechanic => 'Mechanic';

  @override
  String get fleetRoleOrgDriver => 'Driver';

  @override
  String get fleetStatusActive => 'Active';

  @override
  String get fleetStatusPending => 'Pending';

  @override
  String get fleetStatusSuspended => 'Suspended';

  @override
  String get fleetStatusArchived => 'Archived';

  @override
  String get fleetOrgTitle => 'Organization';

  @override
  String get fleetOrgMembersTab => 'Members';

  @override
  String get fleetOrgVehiclesTab => 'Vehicles';

  @override
  String get fleetOrgWorkshopsTab => 'Workshops';

  @override
  String get fleetOrgSettingsTab => 'Settings';

  @override
  String get fleetOrgMembersEmpty => 'No members yet';

  @override
  String get fleetOrgVehiclesEmpty => 'No vehicles in this organization yet';

  @override
  String get fleetOrgWorkshopsEmpty => 'No approved workshops yet';

  @override
  String get fleetOrgChangeRole => 'Change role';

  @override
  String get fleetOrgRemoveMember => 'Remove member';

  @override
  String get fleetOrgRemoveConfirmTitle => 'Remove this member?';

  @override
  String get fleetOrgRemoveConfirmBody =>
      'They will lose access to this organization\'s fleet data.';

  @override
  String get fleetOrgNotPermitted => 'You do not have access to this list';

  @override
  String get fleetOrgNotPermittedBody =>
      'Ask an org admin or manager for access.';

  @override
  String get fleetOrgSettingsPlan => 'Plan';

  @override
  String get fleetOrgSettingsStatus => 'Status';

  @override
  String get fleetOrgSettingsEmail => 'Contact email';

  @override
  String get fleetOrgSettingsPhone => 'Contact phone';

  @override
  String get fleetOrgSettingsReadonly =>
      'Contact details are managed by AutoX admin.';

  @override
  String get fleetInventoryTitle => 'Vehicle inventory';

  @override
  String get fleetInventoryEmpty => 'No vehicles in this organization';

  @override
  String get fleetInventoryEmptyBody =>
      'Add a vehicle or import a CSV to get started.';

  @override
  String get fleetInventoryAdd => 'Add vehicle';

  @override
  String get fleetInventoryImport => 'Import CSV';

  @override
  String get fleetInventoryUnassigned => 'Unassigned';

  @override
  String get fleetInventoryImportTitle => 'Import vehicles';

  @override
  String get fleetInventoryImportBody =>
      'Pick a CSV with name, make, model, year, plate, vin, fuel_type columns.';

  @override
  String fleetInventoryImportStarted(Object count) {
    return 'Import started for $count rows';
  }

  @override
  String fleetInventoryImportResult(Object failed, Object success) {
    return 'Import finished: $success added, $failed failed';
  }

  @override
  String get fleetInventoryImportPending => 'Import is still processing...';

  @override
  String get fleetVehicleDetailTitle => 'Vehicle';

  @override
  String get fleetVehicleStatus => 'Status';

  @override
  String get fleetVehicleTemplate => 'Lifecycle';

  @override
  String get fleetVehicleRevenue => 'Revenue label';

  @override
  String get fleetVehicleDriver => 'Assigned driver';

  @override
  String get fleetVehicleTransfer => 'Transfer to buyer';

  @override
  String get fleetVehicleTransferHint =>
      'Showroom vehicles in reserved status only.';

  @override
  String get fleetTransferTitle => 'Transfer to buyer';

  @override
  String get fleetTransferBuyerEmail => 'Buyer email *';

  @override
  String get fleetTransferSaleDate => 'Sale date *';

  @override
  String get fleetTransferMileage => 'Current odometer (km) *';

  @override
  String get fleetTransferWarranty => 'Warranty template';

  @override
  String get fleetTransferNoWarranty => 'No warranty';

  @override
  String get fleetTransferConfirm => 'Confirm transfer';

  @override
  String get fleetTransferSuccess => 'Vehicle transferred to the buyer';

  @override
  String fleetTransferReviewBody(Object email, Object name) {
    return 'Transfer $name to $email?';
  }

  @override
  String get fleetVehicleFormTitle => 'Add fleet vehicle';

  @override
  String get fleetVehicleLifecycle => 'Lifecycle template *';

  @override
  String get fleetVehicleLifecycleShowroom => 'Showroom';

  @override
  String get fleetVehicleLifecycleTaxi => 'Taxi fleet';

  @override
  String get fleetVehicleLifecycleRental => 'Rental';

  @override
  String get fleetVehicleLifecycleCommercial => 'Commercial';

  @override
  String get fleetVehicleRevenueLabel => 'Revenue label';

  @override
  String get fleetVehicleAdded => 'Vehicle added';

  @override
  String get fleetWorkOrdersTitle => 'Work orders';

  @override
  String get fleetWorkOrdersEmpty => 'No work orders yet';

  @override
  String get fleetWorkOrdersEmptyBody =>
      'Drivers report issues here; they appear for review.';

  @override
  String get fleetWoFilterAll => 'All';

  @override
  String get fleetWoStatusReported => 'Reported';

  @override
  String get fleetWoStatusInProgress => 'In progress';

  @override
  String get fleetWoStatusCancelled => 'Cancelled';

  @override
  String get fleetIssueSeverity => 'Severity';

  @override
  String get fleetIssueOtherRepair => 'Other repair';

  @override
  String get fleetIssueBreakdownHint =>
      'A breakdown opens an incident review and a linked repair.';

  @override
  String get fleetIssueBreakdownSubmitted =>
      'Breakdown reported and repair opened.';

  @override
  String get fleetIssueLinkedRepairs => 'Linked repairs';

  @override
  String get fleetIssueRepairNote =>
      'Incident review and repairs are tracked separately.';

  @override
  String get fleetWoStatusCompleted => 'Completed';

  @override
  String get fleetUrgencyLow => 'Low';

  @override
  String get fleetUrgencyMedium => 'Medium';

  @override
  String get fleetUrgencyHigh => 'High';

  @override
  String get fleetUrgencyCritical => 'Critical';

  @override
  String get fleetWoDetailTitle => 'Work order';

  @override
  String get fleetWoStart => 'Start';

  @override
  String get fleetWoResolve => 'Resolve';

  @override
  String get fleetWoResolutionNotes => 'Resolution notes';

  @override
  String get fleetWoResolutionNotesHint => 'What fixed it?';

  @override
  String get fleetWoOdometerKm => 'Odometer (km)';

  @override
  String get fleetWoReportTitle => 'Report issue';

  @override
  String get fleetWoIssueType => 'Issue type';

  @override
  String get fleetWoDescription => 'Description';

  @override
  String get fleetWoDescriptionHint =>
      'Describe the problem (at least 10 characters)';

  @override
  String get fleetWoUrgency => 'Urgency';

  @override
  String get fleetWoReportSubmit => 'Submit report';

  @override
  String get fleetWoReported => 'Issue reported';

  @override
  String get fleetIssueBreakdown => 'Breakdown';

  @override
  String get fleetIssueAccident => 'Accident';

  @override
  String get fleetIssueWearTear => 'Wear and tear';

  @override
  String get fleetIssueScheduledService => 'Scheduled service';

  @override
  String get fleetIssueOther => 'Other';

  @override
  String get fleetWoVehicle => 'Vehicle';

  @override
  String get fleetWoReportedBy => 'Reported by';

  @override
  String get fleetWoAssignedTo => 'Assigned to';

  @override
  String get fleetReportsTitle => 'Analytics';

  @override
  String get fleetReportsTabVehicles => 'Per vehicle';

  @override
  String get fleetReportsTabFleet => 'Fleet summary';

  @override
  String get fleetReportsTabLemons => 'Lemon flags';

  @override
  String get fleetReportsExport => 'Export CSV';

  @override
  String get fleetReportsSpend => 'Total spend';

  @override
  String get fleetReportsCostPerKm => 'Avg cost / km';

  @override
  String get fleetReportsLemons => 'Lemons';

  @override
  String get fleetReportsOpenWorkOrders => 'Open work orders';

  @override
  String get fleetReportsAssignments => 'Active assignments';

  @override
  String get fleetReportsUpcoming => 'Upcoming maintenance';

  @override
  String get fleetReportsVehicles => 'Vehicles';

  @override
  String get fleetReportsNoLemons => 'No lemon flags';

  @override
  String get fleetReportsNoLemonsBody =>
      'No vehicle exceeds the cost-per-km threshold.';

  @override
  String get fleetReportsThreshold => 'Threshold';

  @override
  String get fleetReportsTco => 'TCO';

  @override
  String get fleetReportsCostPerKmShort => 'Cost / km';

  @override
  String get fleetReportsKm => 'Km driven';

  @override
  String get fleetReportsUtilization => 'Utilization';

  @override
  String get fleetReportsMaintenance => 'Maintenance';

  @override
  String get fleetReportsFuel => 'Fuel';

  @override
  String get fleetReportsWear => 'Wear';

  @override
  String get fleetReportsEmpty => 'No fleet data yet';

  @override
  String get fleetAssignmentsEmpty => 'No assignments yet';

  @override
  String get fleetAssignmentsEmptyBody =>
      'Assign a driver to a vehicle to get started.';

  @override
  String get fleetAssignAssign => 'Assign vehicle';

  @override
  String get fleetAssignDriverLabel => 'Driver';

  @override
  String get fleetAssignVehicleLabel => 'Vehicle';

  @override
  String get fleetAssignUnassign => 'Unassign';

  @override
  String get fleetAssignUnassignConfirmTitle => 'Unassign this vehicle?';

  @override
  String get fleetAssignUnassignConfirmBody =>
      'The driver will no longer have access to this vehicle.';

  @override
  String get fleetAssignActive => 'Active';

  @override
  String get fleetAssignHistory => 'History';

  @override
  String get fleetAssignNoDrivers => 'No drivers in this organization';

  @override
  String get fleetAssignNoVehicles => 'No vehicles available';

  @override
  String get fleetAssignDone => 'Assignment saved';

  @override
  String get fleetWarrantyEmpty => 'No warranty templates yet';

  @override
  String get fleetWarrantyEmptyBody =>
      'Templates define duration and mileage coverage for transfers.';

  @override
  String get fleetWarrantyNew => 'New template';

  @override
  String get fleetWarrantyFormTitle => 'New warranty template';

  @override
  String get fleetWarrantyName => 'Name *';

  @override
  String get fleetWarrantyNameHint => 'Standard 2-year cover';

  @override
  String get fleetWarrantyDuration => 'Duration (years) *';

  @override
  String get fleetWarrantyMileageLimit => 'Mileage limit (km) *';

  @override
  String get fleetWarrantyCoverage => 'Coverage categories';

  @override
  String get fleetWarrantyCoverageHint =>
      'Comma-separated, e.g. engine, gearbox';

  @override
  String get fleetWarrantyExclusions => 'Exclusions';

  @override
  String get fleetWarrantyExclusionsHint => 'Comma-separated exclusions';

  @override
  String get fleetWarrantyCreated => 'Warranty template created';

  @override
  String get fleetWarrantyDeleteTitle => 'Delete this template?';

  @override
  String get fleetWarrantyDeleteBody =>
      'Existing warranties keep their coverage.';

  @override
  String fleetWarrantyYearsKm(Object km, Object years) {
    return '$years yr · $km km';
  }

  @override
  String get driverNoVehicleTitle => 'No assigned vehicle';

  @override
  String get driverNoVehicleBody =>
      'Ask your fleet manager to assign you a vehicle.';

  @override
  String get driverLogFuel => 'Log fuel';

  @override
  String get driverVehicleDetails => 'Vehicle details';

  @override
  String get driverVin => 'VIN';

  @override
  String get driverPlate => 'Plate';

  @override
  String get driverGarageReadonlyHint => 'Assigned vehicle · read-only';

  @override
  String get driverInspectionStart => 'Start inspection';

  @override
  String get driverInspectionType => 'Inspection type';

  @override
  String get driverInspectionTypePre => 'Pre-trip';

  @override
  String get driverInspectionTypePost => 'Post-trip';

  @override
  String get driverInspectionTemplateLabel => 'Checklist template';

  @override
  String get driverInspectionNoTemplates => 'No inspection templates';

  @override
  String get driverInspectionNoTemplatesBody =>
      'Ask a fleet admin or manager to create or restore a checklist.';

  @override
  String get driverInspectionRequired => 'required';

  @override
  String get driverInspectionSubmit => 'Submit inspection';

  @override
  String get driverInspectionOk => 'OK';

  @override
  String get driverInspectionNotOk => 'Not OK';

  @override
  String get driverInspectionCompleted => 'Inspection completed';

  @override
  String get driverInspectionFailed => 'Inspection saved with failed items.';

  @override
  String get driverInspectionsEmpty => 'No inspections yet';

  @override
  String get driverInspectionNotes => 'Notes';

  @override
  String get driverFuelTitle => 'Log fuel';

  @override
  String get driverFuelAmount => 'Amount';

  @override
  String get driverFuelCost => 'Cost';

  @override
  String get driverFuelDate => 'Date';

  @override
  String get driverFuelNoTypes => 'No fuel types yet';

  @override
  String get driverFuelLogged => 'Fuel logged';

  @override
  String get driverReportsTitle => 'Reports';

  @override
  String get driverReportsWorkOrders => 'Work orders';

  @override
  String get driverReportsInspections => 'Inspections';

  @override
  String get driverReportsInspectionPassed => 'Passed';

  @override
  String get driverReportsInspectionFailed => 'Failed';

  @override
  String get driverMyWorkOrdersEmpty => 'No reports yet';

  @override
  String get driverMyWorkOrdersEmptyBody =>
      'Report an issue and track its status here.';

  @override
  String get driverMaintenancePlanTitle => 'Maintenance plan';

  @override
  String get driverMaintenancePlanEmpty => 'No maintenance items';

  @override
  String get driverMaintenancePlanEmptyBody =>
      'Items generated for this vehicle will show up here.';

  @override
  String get driverMaintenancePlanAddSuggested => 'Add suggested';

  @override
  String get driverPlanDue => 'Due';

  @override
  String get driverPlanItemAdded => 'Added to plan';

  @override
  String get driverSuggestedTitle => 'Suggested items';

  @override
  String get driverSuggestedEmpty => 'No suggested items';

  @override
  String get driverSuggestedEmptyBody =>
      'Suggestions come from the maintenance template assigned to this vehicle.';

  @override
  String get driverSuggestedNoInterval => 'No interval';

  @override
  String get driverSuggestedAdd => 'Add to plan';

  @override
  String get driverQuickReportIssue => 'Report Issue';

  @override
  String get driverQuickStartInspection => 'Start Inspection';

  @override
  String get driverQuickRefuel => 'Refuel';

  @override
  String get driverQuickNotes => 'Notes';

  @override
  String get driverRegisterServiceTitle => 'Register service';

  @override
  String get driverRegisterLogAction => 'Log';

  @override
  String get driverRegisterBranchLabel => 'How do you want to log it?';

  @override
  String get driverRegisterBranchReport => 'Report';

  @override
  String get driverRegisterBranchReportHint => 'Send to your fleet for review';

  @override
  String get driverRegisterBranchDoMyself => 'Do myself';

  @override
  String get driverRegisterBranchDoMyselfHint => 'Log it as completed yourself';

  @override
  String get driverRegisterItemLabel => 'Service item';

  @override
  String get driverRegisterItemHint => 'e.g. Oil change';

  @override
  String get driverRegisterPlanLinked => 'From maintenance plan';

  @override
  String get driverRegisterFreeText => 'Something else';

  @override
  String get driverRegisterCostLabel => 'Total cost';

  @override
  String get driverRegisterDateLabel => 'Date';

  @override
  String get driverRegisterOdometerLabel => 'Odometer (km)';

  @override
  String get driverRegisterNotesLabel => 'Notes';

  @override
  String get driverRegisterSubmitted => 'Service logged';

  @override
  String get driverRegisterReportSubmitted =>
      'Maintenance reported to your fleet';

  @override
  String get driverHistoryTitle => 'Maintenance history';

  @override
  String get driverFuelTotalLabel => 'Total fuel spend';

  @override
  String get driverFuelLogsLabel => 'Fuel logs';

  @override
  String get driverFuelNoLogsTitle => 'No fuel logged yet';

  @override
  String get driverFuelNoLogsBody =>
      'Refuels and charges you log for this vehicle will show up here.';

  @override
  String get driverHistoryEmpty => 'No maintenance logged yet';

  @override
  String get driverHistoryEmptyBody =>
      'Services you log or report will show up here.';

  @override
  String get fleetActionFailed => 'Action failed. Please try again.';

  @override
  String get statsYear => 'Year';

  @override
  String get statsMonth => 'Month';

  @override
  String get statsAll => 'All';

  @override
  String get statsNoActiveVehicle => 'No active vehicle';

  @override
  String get statsNoActiveVehicleBody => 'Register a vehicle to see its stats.';

  @override
  String get statsDefinitionsAction => 'What do these stats mean?';

  @override
  String get statsNoRecordsPeriod => 'No records in this period';

  @override
  String get statsNoRecordsPeriodBody =>
      'Change the year or month, or clear the filters.';

  @override
  String get statsClearFilters => 'Clear filters';

  @override
  String get statsOther => 'Other';

  @override
  String get statsChartNoData => 'No data for this period';

  @override
  String statsEmptyFuelBodyRefuels(Object vehicleName) {
    return 'Log a refill for $vehicleName to see its stats.';
  }

  @override
  String statsEmptyFuelBodyCharges(Object vehicleName) {
    return 'Log charging for $vehicleName to see its stats.';
  }

  @override
  String statsEmptyMaintenanceBody(Object vehicleName) {
    return 'Log a service for $vehicleName to see its stats.';
  }

  @override
  String statsEmptyExpensesBody(Object vehicleName) {
    return 'Log spend for $vehicleName to see its stats.';
  }

  @override
  String get statsTotalRefuels => 'Total refuels';

  @override
  String get statsTotalCharges => 'Total charges';

  @override
  String get statsTotalCost => 'Total cost';

  @override
  String get statsTotalVolume => 'Total volume';

  @override
  String get statsTotalKwh => 'Total kWh';

  @override
  String get statsTotalDistance => 'Total distance';

  @override
  String get statsAvgConsumption => 'Avg consumption';

  @override
  String get statsAvgEfficiency => 'Avg efficiency';

  @override
  String statsCostPer100(Object unit) {
    return 'Cost per 100 $unit';
  }

  @override
  String get statsMostExpensiveRefuel => 'Most expensive refuel';

  @override
  String get statsMostExpensiveCharge => 'Most expensive charge';

  @override
  String get statsTotalJobs => 'Total jobs';

  @override
  String get statsTotalServiceItems => 'Total service items';

  @override
  String get statsTopServiceType => 'Top service type';

  @override
  String get statsMostExpensiveJob => 'Most expensive job';

  @override
  String get statsTotalExpenses => 'Total expenses';

  @override
  String get statsTopCategory => 'Top category';

  @override
  String get statsMostExpensiveExpense => 'Most expensive expense';

  @override
  String get statsMonthlyCost => 'Monthly cost';

  @override
  String get statsEfficiencyTrend => 'Efficiency trend';

  @override
  String get statsCostByServiceType => 'Cost by service type';

  @override
  String get statsCostByCategory => 'Cost by category';

  @override
  String get statsDefPeriod =>
      'Figures follow the selected Year and Month. — means there is not enough data yet.';

  @override
  String get statsDefFuelCount => 'Number of fuel logs in the period.';

  @override
  String get statsDefTotalCost => 'Sum of all costs in the period.';

  @override
  String get statsDefAvgCostPerUnit => 'Total cost divided by total volume.';

  @override
  String get statsDefAvgCostPerKwh => 'Total cost divided by total kWh.';

  @override
  String get statsDefTotalVolume =>
      'Fuel volume logged in the period; mixed units show one line per unit.';

  @override
  String get statsDefTotalKwh => 'Energy logged in the period.';

  @override
  String get statsDefTotalDistance =>
      'Distance between odometer readings in the period; needs at least two segments.';

  @override
  String get statsDefAvgConsumption =>
      'Fuel used per 100 km (or miles per gallon) between odometer readings; approximate when a tank is not filled to full.';

  @override
  String get statsDefAvgEfficiency =>
      'Distance per kWh charged between readings at the same post-charge battery level, including top-ups along the way.';

  @override
  String get statsDefCostPer100 =>
      'Cost between odometer readings, scaled to 100 km (or 100 miles).';

  @override
  String get statsDefMostExpensiveRefuel =>
      'The most expensive refuel in the period, with its date.';

  @override
  String get statsDefMostExpensiveCharge =>
      'The most expensive charge in the period, with its date.';

  @override
  String get statsDefSegments =>
      'A segment is the distance between two consecutive odometer readings. Distance and consumption KPIs need at least two segments in the period.';

  @override
  String get statsDefUnits =>
      'Distances follow your Settings length unit; money follows your currency.';

  @override
  String get statsDefMonthLabel =>
      'Month labels use MM when a year is selected, and MM/YYYY for All.';

  @override
  String get statsDefMonthlyCostChart =>
      'One bar per month showing total cost in the period.';

  @override
  String get statsDefEfficiencyChart =>
      'One point per month with a usable segment; months without one are gaps.';

  @override
  String get statsDefTotalJobs => 'Service records saved in the period.';

  @override
  String get statsDefTotalServiceItems =>
      'Individual service line items on those records.';

  @override
  String get statsDefAvgJobCost => 'Total cost divided by the number of jobs.';

  @override
  String get statsDefTopServiceType =>
      'The service item name with the highest combined cost.';

  @override
  String get statsDefMostExpensiveJob =>
      'The most expensive service record in the period, with its date.';

  @override
  String get statsDefDonutService =>
      'Combined line-item cost grouped by service name; smaller groups combine into Other.';

  @override
  String get statsDefTotalExpenses => 'Expense records in the period.';

  @override
  String get statsDefAvgPerExpense =>
      'Total divided by the number of expenses.';

  @override
  String get statsDefTopCategory =>
      'The category with the highest combined spend.';

  @override
  String get statsDefMostExpensiveExpense =>
      'The single most expensive expense in the period, with its date.';

  @override
  String get statsDefDonutCategory =>
      'Spend grouped by category; smaller groups combine into Other.';

  @override
  String get garageOwnedTab => 'Owned';

  @override
  String get garageSharedBadge => 'Shared';

  @override
  String get vehicleShareTooltip => 'Share vehicle';

  @override
  String get drawerShareVehicles => 'Vehicle Sharing';

  @override
  String get drawerSharedWithMe => 'Shared with Me';

  @override
  String get drawerJoinShare => 'Join Vehicle Share';

  @override
  String get shareVehicleTitle => 'Share Vehicle';

  @override
  String get shareEmailTab => 'Invite by Email';

  @override
  String get shareCodeTab => 'Code / QR';

  @override
  String get shareEmailLabel => 'Email address';

  @override
  String get shareEmailHint => 'name@example.com';

  @override
  String get shareEmailRequired => 'Email is required';

  @override
  String get shareEmailInvalid => 'Enter a valid email address';

  @override
  String get shareAccessLabel => 'Access level';

  @override
  String get shareAccessView => 'View only';

  @override
  String get shareAccessAddEditOwn => 'Add & edit own';

  @override
  String get shareAccessViewDescription =>
      'See the vehicle, maintenance, documents, and expenses.';

  @override
  String get shareAccessAddEditOwnDescription =>
      'Also add and edit their own records on this vehicle.';

  @override
  String get shareSendInvite => 'Send invitation';

  @override
  String shareInviteSent(Object email) {
    return 'Invitation sent to $email';
  }

  @override
  String get shareSending => 'Sending...';

  @override
  String get shareCodeLabel => 'Share code';

  @override
  String get shareCodeHelper =>
      'Share this code, or let someone scan the QR to join.';

  @override
  String get shareCodeCopied => 'Code copied';

  @override
  String get shareCodeExpiry =>
      'Codes expire in 7 days. Regenerating invalidates the old one.';

  @override
  String get shareQrHint => 'Scan with the AutoX app';

  @override
  String get shareRegenerate => 'Regenerate code';

  @override
  String get shareRegenerateTitle => 'Regenerate share code?';

  @override
  String get shareRegenerateBody =>
      'The current code stops working immediately.';

  @override
  String get shareRegenerateAction => 'Regenerate';

  @override
  String get shareManagementTitle => 'Share management';

  @override
  String get shareTabActive => 'Active';

  @override
  String get shareTabPending => 'Pending';

  @override
  String get shareTabCode => 'Code & QR';

  @override
  String get shareActiveEmpty => 'No one has access yet';

  @override
  String get shareActiveEmptyBody =>
      'Invite by email or share the code to give someone access.';

  @override
  String get sharePendingEmpty => 'No pending invitations';

  @override
  String get sharePendingEmptyBody =>
      'Invitations you send show up here until they are accepted.';

  @override
  String get shareRevoke => 'Revoke';

  @override
  String get shareRevokeTitle => 'Revoke access?';

  @override
  String shareRevokeBody(Object name) {
    return '$name will lose access to this vehicle.';
  }

  @override
  String get shareRevokeAction => 'Revoke';

  @override
  String get shareRevoked => 'Access revoked';

  @override
  String get shareChangeAccess => 'Change access';

  @override
  String get shareResend => 'Resend';

  @override
  String get shareCancelInvite => 'Cancel invite';

  @override
  String get shareInviteResent => 'Invitation resent';

  @override
  String get shareInviteCancelled => 'Invitation cancelled';

  @override
  String shareExpiresOn(Object date) {
    return 'Expires $date';
  }

  @override
  String shareJoinedOn(Object date) {
    return 'Joined $date';
  }

  @override
  String sharePendingSince(Object date) {
    return 'Sent $date';
  }

  @override
  String shareLimits(Object active, Object limit) {
    return '$active of $limit active shares on this vehicle';
  }

  @override
  String sharePlanLimitReached(Object limit) {
    return 'Your plan allows $limit active shares per vehicle';
  }

  @override
  String get planLimitTitle => 'Plan limit reached';

  @override
  String planLimitVehicle(Object limit, Object plan) {
    return 'Your $plan plan allows $limit vehicles.';
  }

  @override
  String planLimitUpgradeTo(Object limit, Object plan) {
    return 'Upgrade to $plan for $limit vehicles.';
  }

  @override
  String get planLimitChecking =>
      'Checking your plan. Please try again in a moment.';

  @override
  String get shareOwnerOnly => 'Only the vehicle owner can manage shares.';

  @override
  String get shareManage => 'Manage shares';

  @override
  String get shareAcceptTitle => 'Vehicle shared with you';

  @override
  String shareAcceptBody(Object owner) {
    return '$owner wants to share a vehicle with you.';
  }

  @override
  String get shareAcceptVehicleLabel => 'Vehicle';

  @override
  String get shareAcceptAccessLabel => 'Access level';

  @override
  String get shareAccept => 'Accept';

  @override
  String get shareDecline => 'Decline';

  @override
  String get shareAccepted => 'Access accepted';

  @override
  String get shareDeclined => 'Invitation declined';

  @override
  String get shareAcceptInvalid => 'This invitation is invalid or expired';

  @override
  String get shareJoinTitle => 'Join vehicle share';

  @override
  String get shareJoinBody => 'Enter the 8-character code shared with you.';

  @override
  String get shareJoinLabel => 'Share code';

  @override
  String get shareJoinHint => 'ABCD1234';

  @override
  String get shareJoinAction => 'Join';

  @override
  String get shareJoining => 'Joining...';

  @override
  String get shareJoinPreviewVehicle => 'Vehicle';

  @override
  String get shareJoinPreviewOwner => 'Owner';

  @override
  String get shareJoinPreviewAccess => 'Access level';

  @override
  String get shareJoinInvalid => 'Invalid or expired share code';

  @override
  String get shareJoined => 'Vehicle shared with you';

  @override
  String get shareJoinUnknownCode => 'Enter a valid 8-character code first.';

  @override
  String get shareScanQr => 'Scan QR code';

  @override
  String get shareScanTitle => 'Scan share code';

  @override
  String get shareScanHint => 'Point the camera at the vehicle share QR code.';

  @override
  String get shareScanTorch => 'Flashlight';

  @override
  String get shareScanEnterManually => 'Enter code instead';

  @override
  String get shareScanPermission =>
      'Camera access is off. Allow camera access in Settings, then try again.';

  @override
  String get shareScanCameraError =>
      'The camera could not start. Enter the code instead.';

  @override
  String get shareScanInvalid => 'That code is not a vehicle share code.';

  @override
  String get sharedWithMeTitle => 'Shared with Me';

  @override
  String get sharedWithMeEmpty => 'No shared vehicles yet';

  @override
  String get sharedWithMeEmptyBody =>
      'When someone shares a vehicle with you it appears here.';

  @override
  String get sharedWithMeJoin => 'Join with code';

  @override
  String get shareOwnerLabel => 'Owner';

  @override
  String get shareAccessViewBadge => 'View';

  @override
  String get shareAccessAddEditBadge => 'Add & edit';

  @override
  String get shareSectionSharedUsers => 'Shared users';

  @override
  String get shareErrorGeneric => 'Could not share this vehicle';

  @override
  String get share => 'Share';

  @override
  String get shareAlreadyShared =>
      'That person already has access to this vehicle.';

  @override
  String get shareOwnedBadge => 'Owned';

  @override
  String get shareSelfBadge => 'You';

  @override
  String get shareAcceptIntro =>
      'You\'ve been invited to access someone\'s vehicle. Accept to see it in your garage.';

  @override
  String get shareAcceptFailed => 'Could not accept this invitation';

  @override
  String get shareAcceptedBody =>
      'The vehicle is now listed under Shared with Me.';

  @override
  String get shareDeclinedBody =>
      'The owner will not see this invitation again.';

  @override
  String get shareExpiresAt => 'Expires';

  @override
  String get introGarageTitle => 'A home for your car';

  @override
  String get introGarageBody =>
      'Keep vehicle details and important documents together, wherever you go.';

  @override
  String get introMaintenanceTitle => 'Stay one step ahead';

  @override
  String get introMaintenanceBody =>
      'Track service history and get reminders for what is due next.';

  @override
  String get introExpensesTitle => 'Know where your money goes';

  @override
  String get introExpensesBody =>
      'Record fuel and expenses, then see your spending clearly.';

  @override
  String get authNext => 'Continue';

  @override
  String get authSkip => 'Skip';

  @override
  String get authLater => 'Do this later';

  @override
  String get authGetStarted => 'Get started';

  @override
  String get authGoogle => 'Sign in with Google';

  @override
  String get authApple => 'Sign in with Apple';

  @override
  String get authAccountChoice => 'Keep your garage in one account';

  @override
  String get authExistingAccount => 'I already have an account';

  @override
  String get authNewAccount => 'Create a new account';

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String get authVerifyBody =>
      'Enter the six-digit code from your email. Personal features are available now; verify before creating or accepting a share.';

  @override
  String get authCode => 'Six-digit code';

  @override
  String get authSendCode => 'Send code';

  @override
  String get authResend => 'Resend code';

  @override
  String get authCheckCode => 'Verify email';

  @override
  String get authCorrectEmail => 'Correct email address';

  @override
  String get authRecoveryInfo =>
      'If this email has a password account, a code will arrive shortly. If you use Google or Apple, sign in with that provider.';

  @override
  String get authResetDone =>
      'Password updated. Sign in with your new password.';

  @override
  String get authFirstVehicle => 'Your garage starts here';

  @override
  String get authFirstVehicleBody =>
      'Add your first vehicle, or explore AutoX and add one later.';

  @override
  String get authAddVehicle => 'Add your first vehicle';

  @override
  String get authConnections => 'Account connections';

  @override
  String get authLinked => 'Connected';

  @override
  String get authConnectGoogle => 'Connect Google';

  @override
  String get authAppleAndroidAccess =>
      'To use this AutoX account on Android, connect Google or set a password for your verified email.';

  @override
  String get authConnectApple => 'Connect Apple';

  @override
  String get authFinishLink => 'Connect to this account';

  @override
  String get authFirstPassword => 'Add a password';

  @override
  String get authRecentLogin =>
      'For your security, sign in again and return here.';

  @override
  String get authCodeInvalid =>
      'The code is incorrect, expired, or already used. Request a new code if needed.';

  @override
  String get authRateLimited =>
      'Too many attempts. Please wait before trying again.';

  @override
  String get authNotConfigured =>
      'This sign-in service is not available yet. Please use email sign-in.';

  @override
  String get authEmailTaken =>
      'This email already has an account. Sign in or reset its password before connecting.';

  @override
  String get authDeliveryError =>
      'We could not send the email. Please try again shortly.';

  @override
  String get authGenericError =>
      'Could not complete this action. Please try again.';

  @override
  String get authPasswordMismatch =>
      'Use at least eight characters and make both passwords match.';

  @override
  String get authInvalidEmail =>
      'Enter a valid email address (up to 254 characters).';

  @override
  String get authInvalidIdentifier =>
      'Enter a valid email address or username.';

  @override
  String get authPasswordRequired =>
      'Enter a password with at least eight characters.';

  @override
  String get authInvalidCredentials =>
      'Your email, username, or password is incorrect.';

  @override
  String get authOr => 'or';

  @override
  String get authSocialHeading => 'Continue with a social account';

  @override
  String get authNewUser => 'New user?';

  @override
  String get alreadyHaveAccountPrefix => 'Already have an account?';

  @override
  String get authTermsIntro =>
      'By signing in with an account, you agree to our';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get authAnd => 'and';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get syncReviewTitle => 'Submission review';

  @override
  String get syncReviewSubmission => 'Vehicle record submission';

  @override
  String get syncReviewAccepted => 'Accepted by Fleet Admin';

  @override
  String get syncReviewRejected => 'Declined by Fleet Admin';

  @override
  String get syncReviewPending => 'Waiting for Fleet Admin';

  @override
  String get recordUpdatedByAdmin => 'Updated by Fleet Admin · Read-only';

  @override
  String get recordDeleteBody =>
      'Delete this record and its linked expense? Totals and any linked maintenance schedule will update after synchronization.';

  @override
  String get fuelFillStatus => 'Tank after refueling';

  @override
  String get fuelFillUnknown => 'Not recorded';

  @override
  String get fuelFillFull => 'Full tank';

  @override
  String get fuelFillPartial => 'Partial fill';

  @override
  String get fuelFillHelp =>
      'Full tanks with odometer readings help calculate fuel consumption.';

  @override
  String get pricingTitle => 'Plans & subscriptions';

  @override
  String get pricingViewPlans => 'View plans';

  @override
  String get pricingCurrent => 'Current plan';

  @override
  String get pricingMonthly => 'Monthly';

  @override
  String get pricingAnnual => 'Annual';

  @override
  String get pricingComingSoon => 'Paid subscriptions coming soon';

  @override
  String get pricingGiftTitle => 'Have a gift code?';

  @override
  String get pricingCode => 'Gift code';

  @override
  String get pricingRedeem => 'Redeem code';

  @override
  String get pricingGiftTerms =>
      'Gift access ends automatically. No payment or renewal.';

  @override
  String get pricingVerify => 'Verify your email before redeeming a gift.';

  @override
  String get pricingActiveGift =>
      'You already have an active gift. Redeem a different promotion after it expires.';

  @override
  String get pricingIneligible =>
      'Gift codes are available to Free accounts only.';

  @override
  String get pricingUnavailable =>
      'This code is invalid, expired, disabled, or fully redeemed.';

  @override
  String get pricingAlreadyRedeemed =>
      'You have already redeemed this promotion.';

  @override
  String get pricingRetry => 'Retry';

  @override
  String get pricingOffline =>
      'Could not refresh. Saved information is shown when available. Connect to the internet and retry.';

  @override
  String get pricingNetworkError =>
      'Could not confirm redemption. Connect and retry the same code safely.';

  @override
  String get pricingSuccess => 'Gift redeemed. Your access is ready.';

  @override
  String get pricingLicensePending =>
      'Gift confirmed. Connect and tap Retry to finish updating access on this device.';

  @override
  String get pricingRateLimited =>
      'Too many attempts. Please try again in a few minutes.';

  @override
  String get pricingUnlimited => 'Unlimited';

  @override
  String get pricingCoreFeatures =>
      'Fuel & charging logs · Maintenance & reminders · Expenses · Documents';

  @override
  String get pricingNoPlans => 'Plan information is not available yet.';

  @override
  String get pricingEnded =>
      'Your gift has ended. Existing records and shares remain available.';

  @override
  String pricingGiftEnds(String date) {
    return 'Gift access ends $date';
  }

  @override
  String pricingVehicleLimit(String count) {
    return '$count vehicles';
  }

  @override
  String pricingShareLimit(String count) {
    return '$count active shares';
  }

  @override
  String pricingStorageLimit(String count) {
    return '$count MB storage';
  }

  @override
  String pricingPrice(String amount, String period) {
    return '$amount MMK / $period';
  }

  @override
  String get pricingHeadline => 'A plan for every garage.';

  @override
  String get pricingIntro =>
      'More room for your vehicles. Everything you need to keep them moving.';

  @override
  String get pricingFreeDescription =>
      'Your everyday essentials, in one place.';

  @override
  String get pricingLiteDescription =>
      'A little more room for the vehicles you love.';

  @override
  String get pricingStandardDescription =>
      'Your growing garage, beautifully organized.';

  @override
  String get pricingFreeForever => 'Free, always';

  @override
  String get pricingComparePeriods => 'Compare pricing';

  @override
  String get pricingMonthlyPrice => 'Price per month';

  @override
  String get pricingAnnualPrice => 'Price for the full year';

  @override
  String pricingAnnualSaving(String amount) {
    return 'Save $amount MMK per year';
  }

  @override
  String get pricingVehicleBenefit => 'Keep your vehicles together';

  @override
  String get pricingShareBenefit => 'Share with the people you trust';

  @override
  String get pricingStorageBenefit => 'Space for documents and receipts';

  @override
  String get pricingGiftCta => 'Redeem a gift code';

  @override
  String get pricingGiftWelcome => 'A little gift. More possibilities.';

  @override
  String get pricingGiftIntro =>
      'Enter your code to enjoy time on Lite or Standard.';

  @override
  String get pricingGiftReady => 'Your gift is ready.';

  @override
  String get pricingBackToPlans => 'Back to plans';

  @override
  String get playUnavailablePrice => 'Not available';

  @override
  String get appleSubscribe => 'Subscribe with the App Store';

  @override
  String get appleTerms =>
      'Apple charges your Apple Account at purchase. Your subscription renews automatically at the displayed price each billing period until you cancel. Manage or cancel it in the App Store. You can also use AutoX Free.';

  @override
  String appleCheckoutTerms(String price, String period) {
    return '$price / $period. Auto-renews until canceled in the App Store.';
  }

  @override
  String get applePending =>
      'Payment is pending. Access starts when the App Store confirms it.';

  @override
  String get appleInactive =>
      'This subscription is inactive. Check its status in the App Store.';

  @override
  String get appleUnavailable =>
      'App Store billing is unavailable. Check your connection and try again.';

  @override
  String get appleDemoUnavailable =>
      'Sign in with a real account to use App Store billing.';

  @override
  String get billingRestoreEmpty =>
      'No active purchases were found in this store account.';

  @override
  String get playSubscribe => 'Subscribe with Google Play';

  @override
  String get playRestore => 'Restore purchases';

  @override
  String get playManage => 'Manage subscription';

  @override
  String get playTerms =>
      'Payment is charged to your Google Play account. Your subscription renews automatically at the displayed price each billing period until canceled. Cancel in Google Play. Free remains available without a subscription.';

  @override
  String get playPending =>
      'Payment is pending. Access will activate after Google Play confirms it.';

  @override
  String get playVerifying => 'Confirming your purchase…';

  @override
  String get playSuccess =>
      'Your subscription is ready. Enjoy your upgraded garage.';

  @override
  String get playCanceled => 'Purchase canceled. You have not been charged.';

  @override
  String get playAccountMismatch =>
      'Sign in to the AutoX account used for this purchase, then restore again.';

  @override
  String get playRestoreComplete =>
      'Restore finished. Any active purchases will be verified for this account.';

  @override
  String get playInactive =>
      'This subscription is not active. Check its status in Google Play.';

  @override
  String get playEligibility =>
      'Already have paid or gifted access? Manage your existing subscription, or wait until that access ends before subscribing.';

  @override
  String get playUnavailable =>
      'Google Play billing is unavailable. Check your connection and try again.';

  @override
  String get playVerificationPending =>
      'We could not confirm your purchase yet. Do not buy again. Use Restore purchases to retry.';

  @override
  String playCheckoutTerms(String price, String period) {
    return '$price / $period. Auto-renews until canceled in Google Play.';
  }

  @override
  String get playChoosePlan => 'Choose a paid plan';

  @override
  String get playDemoUnavailable =>
      'Google Play checkout is unavailable in demo mode. Sign in with a real account in a billing-enabled Android build.';

  @override
  String get playAndroidOnly =>
      'Google Play subscriptions are available in the Android app. Checkout is not available on this platform.';

  @override
  String get authFlowExpired =>
      'Sign-in expired or did not complete. Tap the sign-in button to start again.';

  @override
  String get authServiceUnavailable =>
      'The sign-in service is temporarily unavailable. Please try again later.';

  @override
  String get helpOfflineIntro => 'Quick answers, even when you are offline.';

  @override
  String get helpFaqTitle => 'Common questions';

  @override
  String get helpLoginQuestion => 'Why can’t I sign in?';

  @override
  String get helpLoginAnswer =>
      'Sign-in needs an internet connection. Check your connection and try again. If Google sign-in fails, restart it or use email and password if your account has a password. Use Forgot password to reset an existing password.';

  @override
  String get helpVehicleQuestion => 'How do I set up or switch vehicles?';

  @override
  String get helpVehicleAnswer =>
      'Open My Garage from the vehicle selector on Garage. Add your vehicle there, or select another vehicle to see its records. Your plan determines how many vehicles you can add.';

  @override
  String get helpDriverVehicleAnswer =>
      'Your organization assigns your vehicles. Use the vehicle selector to switch between assignments. If no vehicle appears, contact your fleet administrator. Vehicle details and maintenance plans are managed by your organization.';

  @override
  String get helpMaintenanceQuestion => 'How do I record maintenance?';

  @override
  String get helpMaintenanceAnswer =>
      'Choose the correct vehicle, then open Maintenance to view its plan and history. Register a completed service with its date, odometer, and cost. Recording planned work updates the linked plan item. Drivers can log services, while their organization manages the plan.';

  @override
  String get helpExpensesQuestion => 'Where do I track costs and fuel?';

  @override
  String get helpExpensesAnswer =>
      'Expenses shows costs for the selected vehicle. Add an expense with its category, date, and amount. Use Refuel or Charge to record fuel quantity or charging energy. Check existing records before entering the same cost again.';

  @override
  String get helpSyncQuestion => 'What happens when I am offline?';

  @override
  String get helpSyncAnswer =>
      'After signing in, core records can be used offline. Changes wait on this device until they sync. Reconnect and check Sync status; use the manual sync action if needed. Do not uninstall or clear app data while changes are waiting. Sign-in, account changes, and some online features still need a connection.';

  @override
  String get helpNotesQuestion => 'Are my Notes backed up?';

  @override
  String get helpNotesAnswer =>
      'Notes are private to your account on this device. They do not sync or have a server backup. Uninstalling AutoX or clearing app data can remove them. Keep a separate copy of important notes before changing devices.';

  @override
  String get helpSyncAction => 'Open sync status';

  @override
  String get helpFeedbackTitle => 'Send feedback';

  @override
  String get helpFeedbackIntro =>
      'Tell us what happened and what you expected. You can review the email before sending. Do not include passwords or private vehicle documents.';

  @override
  String get helpFeedbackMessage => 'Your feedback';

  @override
  String get helpFeedbackPlatform => 'Include platform information';

  @override
  String get helpFeedbackEmail => 'Open email draft';

  @override
  String get helpFeedbackCopy => 'Copy feedback';

  @override
  String get helpFeedbackCopied =>
      'Feedback copied. Paste it into your preferred email app.';

  @override
  String get helpFeedbackUnavailable =>
      'Could not open an email app. Copy your feedback and send it using your preferred email app.';

  @override
  String get helpFeedbackCopyFailed =>
      'Could not copy. Your feedback is still here; select and copy the text manually.';

  @override
  String get helpFeedbackSubject => 'AutoX feedback';

  @override
  String get suggestedItemsUnavailable => 'Suggestions unavailable';

  @override
  String get suggestedItemsRetryBody =>
      'Connect to the internet and let your vehicle sync, then retry. Your maintenance plan has not been changed.';

  @override
  String get suggestedItemsNoneAvailable =>
      'No suggestions for this vehicle yet';

  @override
  String get suggestedItemsNoneAvailableBody =>
      'The catalog currently has no suggestions for this vehicle. You can add maintenance items manually or retry later.';

  @override
  String get suggestedItemsCached =>
      'Showing saved suggestions. Refresh failed.';

  @override
  String get apiErrorNetwork =>
      'Could not connect. Check your connection and try again.';

  @override
  String get apiErrorTimeout =>
      'The connection timed out. Check your connection and try again.';

  @override
  String get apiErrorSecureConnection =>
      'The connection could not be verified. Try again on a trusted network.';

  @override
  String get apiErrorSessionExpired => 'Your session expired. Sign in again.';

  @override
  String get apiErrorForbidden => 'You do not have access to do this.';

  @override
  String get apiErrorNotFound => 'This item is no longer available.';

  @override
  String get apiErrorConflict =>
      'This change conflicts with newer data. Refresh and try again.';

  @override
  String get apiErrorValidation =>
      'Some details are invalid. Check them and try again.';

  @override
  String get apiErrorRateLimited =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get apiErrorServer =>
      'The service is temporarily unavailable. Try again shortly.';

  @override
  String get apiErrorFileTooLarge =>
      'This file is too large. Choose a smaller file.';

  @override
  String get apiErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get apiErrorAccountDeactivated =>
      'This account is deactivated. Contact support for help.';

  @override
  String get apiErrorEmailVerificationRequired =>
      'Verify your email before continuing.';

  @override
  String get apiErrorInvalidLink =>
      'This link is invalid or has expired. Request a new one.';

  @override
  String get apiErrorCurrentPasswordIncorrect =>
      'Your current password is incorrect.';

  @override
  String get apiErrorEmailRequired => 'Add an email address to continue.';

  @override
  String get apiErrorEmailMismatch => 'That email does not match this account.';

  @override
  String get apiErrorNoEmailOnAccount =>
      'This account has no email address. Add one before continuing.';

  @override
  String get apiErrorAlreadyVerified => 'Your email is already verified.';

  @override
  String get apiErrorPasswordChangeRequired =>
      'Change your temporary password to continue.';

  @override
  String get apiErrorPortalAccessRestricted =>
      'Driver accounts cannot use the Fleet Portal.';

  @override
  String get apiErrorFleetAccessRequired =>
      'An active Enterprise organization membership is required.';

  @override
  String get apiErrorPlanLimit =>
      'Your plan limit was reached. Upgrade to continue.';

  @override
  String get apiErrorReadOnlyPlan =>
      'Your plan makes this record read-only. Upgrade to edit it.';

  @override
  String get apiErrorInvalidCredentials =>
      'Your email, username, or password is incorrect.';

  @override
  String get apiErrorEmailTaken =>
      'This email already has an account. Sign in or reset its password.';

  @override
  String get apiErrorCodeInvalid =>
      'The code is incorrect, expired, or already used. Request a new code.';

  @override
  String get apiErrorProviderNotConfigured =>
      'This sign-in method is not available yet. Use email sign-in.';

  @override
  String get apiErrorFlowExpired =>
      'Sign-in expired or did not complete. Start again.';

  @override
  String get apiErrorDeliveryFailed =>
      'We could not send the email. Try again shortly.';

  @override
  String get apiErrorDuplicatePlate =>
      'A vehicle with this plate already exists in your garage.';

  @override
  String get apiErrorDuplicateVin => 'A vehicle with this VIN already exists.';

  @override
  String get apiErrorMileage =>
      'Odometer cannot be lower than the last recorded value.';

  @override
  String get apiErrorCurrency =>
      'This amount uses a currency that is no longer available. Update it and try again.';

  @override
  String get apiErrorVehicleNotAssigned =>
      'This vehicle is no longer assigned to you.';

  @override
  String get apiErrorInvitation =>
      'This invitation is invalid, expired, or already used.';

  @override
  String get apiErrorAccountLinkRequired =>
      'An account with this email already exists. Sign in, then connect this sign-in method from Account connections.';

  @override
  String get syncErrorTitle => 'Could not sync';

  @override
  String get syncErrorNetwork =>
      'You\'re offline or the connection is unstable. Your changes are saved on this device and will sync when you connect again.';

  @override
  String get syncErrorSession =>
      'Your session expired. Sign in again to keep syncing. Your changes are saved on this device.';

  @override
  String get syncErrorServer =>
      'The server is unavailable right now. Your changes are saved and will retry automatically.';

  @override
  String get syncErrorRateLimited =>
      'Too many sync attempts. Your changes are saved and will retry shortly.';

  @override
  String get syncErrorPlan =>
      'Your plan limit was reached. Some changes are waiting until you upgrade.';

  @override
  String get syncErrorStorage =>
      'Your storage is full. Free up space or upgrade to keep syncing.';

  @override
  String get syncErrorForbidden =>
      'You don\'t have permission to sync these changes. Check your account access.';

  @override
  String get syncErrorConflict =>
      'Some changes conflict with newer data. They are saved and will retry.';

  @override
  String get syncErrorValidation =>
      'The server could not accept some changes. They are saved and will retry.';

  @override
  String get syncErrorGeneric =>
      'Some changes have not synced. Your changes are saved on this device. Tap Retry to try again.';

  @override
  String get authLoadAccessFailed =>
      'Unable to load account access. Check your connection and try again.';

  @override
  String get settingsSyncBeforeLogout => 'Sync required before logout';

  @override
  String settingsLogoutPendingSummary(int changes, int uploads) {
    return '$changes changes and $uploads uploads have not synced. Retry syncing before logging out. If a change cannot be synced, you can explicitly discard it. Discarded data cannot be restored.';
  }

  @override
  String get settingsDiscardAndLogout => 'Discard changes and log out';

  @override
  String get settingsDiscardLogoutBody =>
      'Permanently discard all unsynced changes and uploads, delete local-only Notes, and clear every app preference on this device? Synced server records will remain available.';

  @override
  String get settingsClearLocalData => 'Clear local data';

  @override
  String get settingsAccountLockedBody =>
      'This device still holds data from the previous account. Sign in to that same account to finish syncing, or explicitly discard the local data before using another account.';

  @override
  String get suggestedItemsSetUp => 'Set up';

  @override
  String get planItemFormNextDate => 'Next due date';

  @override
  String get planItemFormNextOdometer => 'Next due odometer';

  @override
  String get planDueTargetRequired => 'Enter a due date or odometer reading.';

  @override
  String get planRepeatTimeRequired =>
      'Enter a repeat time of at least 1 month.';

  @override
  String get planRepeatDistanceRequired =>
      'Enter a repeat distance greater than zero.';

  @override
  String get suggestedItemsAlreadySetUp => 'Already set up';

  @override
  String get dashboardChooseVehicleTitle => 'Choose an active vehicle';

  @override
  String get dashboardChooseVehicleBody =>
      'Go to Garage and activate a vehicle to see its dashboard.';

  @override
  String get dashboardChooseVehicleAction => 'Go to Garage';

  @override
  String get dashboardVehicleLoadFailed => 'Couldn’t load your vehicles';

  @override
  String get dashboardVehicleLoadRetryBody =>
      'Retry to check your account’s vehicles.';

  @override
  String get navMore => 'More';

  @override
  String get moreManagement => 'Management';

  @override
  String get morePreferences => 'Preferences';

  @override
  String get moreSupport => 'Support & Information';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutLinkError => 'Could not open the link. Please try again.';

  @override
  String get sharedUsersTitle => 'Shared Users';

  @override
  String get sharedUsersPending => 'Pending invitations';

  @override
  String get sharedUsersExpired => 'Expired';

  @override
  String sharedUsersUsed(int count) {
    return '$count vehicle shares used';
  }

  @override
  String sharedUsersRemaining(int count) {
    return '$count sharing slots remaining';
  }

  @override
  String get sharedUsersUnlimited => 'Unlimited sharing';

  @override
  String sharedUsersVehicleCount(int count) {
    return '$count vehicles';
  }

  @override
  String get sharedUsersQuotaHelp =>
      'Each active vehicle share uses one slot, even for the same person. Pending invitations do not use slots. Per-vehicle limits still apply.';

  @override
  String get sharedUsersUpgradeTitle => 'Need more sharing slots?';

  @override
  String get sharedUsersUpgradeBody =>
      'Explore premium plans to share with more people.';

  @override
  String get sharedUsersEmptyBody =>
      'Open a vehicle in My Garage to manage sharing and invite someone.';

  @override
  String get sharedUsersCached =>
      'Could not refresh. Showing the last saved overview.';

  @override
  String get sharedUsersLoadError =>
      'Connect to load your shared users, then try again.';

  @override
  String sharedUsersUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get dashboardVehiclesNotDownloaded =>
      'Your vehicles are not on this device yet';

  @override
  String get dashboardVehiclesNotDownloadedBody =>
      'Open Sync Status to download your account’s vehicles.';

  @override
  String get attachmentProcessing => 'Preparing attachment…';

  @override
  String get attachmentImageError =>
      'Could not prepare this image. Please choose another image.';

  @override
  String get documentsFilterAll => 'All';

  @override
  String get documentsFilterPhotos => 'Photos';

  @override
  String get documentsFilterEmpty => 'No matching documents';

  @override
  String get documentsFilterEmptyBody =>
      'Choose another file type or add a document.';

  @override
  String get planItemInitialServiceRequired => 'Initial service required';

  @override
  String get vehicleDetailWarranty => 'Warranty';

  @override
  String get vehicleDetailWarrantyActive => 'Active warranty';

  @override
  String vehicleDetailWarrantyMileage(String mileage) {
    return '$mileage km limit';
  }

  @override
  String get vehicleDetailHandoverReceipt => 'Handover receipt';

  @override
  String get vehicleDetailReceiptCompleted => 'Completed';

  @override
  String get vehicleDetailReceiptView => 'View what you received';

  @override
  String get handoverReceiptTitle => 'Handover receipt';

  @override
  String get handoverReceiptNotFound => 'No handover receipt';

  @override
  String get handoverReceiptNotFoundBody =>
      'This vehicle was not received through a showroom handover.';

  @override
  String get handoverReceiptSaleDate => 'Sale date';

  @override
  String get handoverReceiptMileage => 'Odometer at handover';

  @override
  String get handoverReceiptStatus => 'Status';

  @override
  String get handoverReceiptCompleted => 'Completed';

  @override
  String get handoverReceiptCompletedOn => 'Completed on';

  @override
  String get handoverReceiptPlan => 'Maintenance plan';

  @override
  String get handoverReceiptPlanItem => 'Plan item';

  @override
  String get handoverReceiptNoPlan => 'No maintenance plan was copied.';

  @override
  String get handoverReceiptInitialService => 'Initial service';

  @override
  String get handoverReceiptWarranty => 'Warranty';

  @override
  String handoverReceiptWarrantyDuration(int years) {
    return '$years year warranty';
  }

  @override
  String handoverReceiptWarrantyMileage(String mileage) {
    return '$mileage km mileage limit';
  }

  @override
  String get handoverReceiptWarrantyCoverage => 'Coverage';

  @override
  String get handoverReceiptWarrantyExclusions => 'Exclusions';

  @override
  String get handoverReceiptWarrantyWorkshops => 'Approved workshops';

  @override
  String get handoverReceiptHistoryNote =>
      'This receipt covers the vehicle and plan you received. The seller’s service and expense records stay private.';

  @override
  String get accountCodeTitle => 'Account code';

  @override
  String get accountCodeCopy => 'Copy account ID';

  @override
  String get accountCodeCopied => 'Account ID copied';

  @override
  String get accountCodeExplanation =>
      'This code identifies your account only. It is not a login or consent, and it does not give anyone access to your garage.';

  @override
  String get profileAccountCode => 'Account code';

  @override
  String get profileAccountCodeSubtitle =>
      'Show or scan to identify your account';

  @override
  String get incidentTitle => 'Incidents';

  @override
  String get incidentReport => 'Report incident';

  @override
  String get incidentDetails => 'Incident details';

  @override
  String get incidentAccident => 'Accident';

  @override
  String get incidentBreakdown => 'Breakdown';

  @override
  String get incidentDamage => 'Damage';

  @override
  String get incidentOther => 'Other incident';

  @override
  String get incidentOpen => 'Awaiting review';

  @override
  String get incidentClosed => 'Reviewed';

  @override
  String get incidentAccess => 'Fleet access is required.';

  @override
  String get incidentRetryList => 'Retry loading incidents';

  @override
  String get incidentRetryDetails => 'Retry loading incident';

  @override
  String get incidentEmpty => 'No incidents to show.';

  @override
  String get incidentPrevious => 'Previous';

  @override
  String get incidentNext => 'Next';

  @override
  String get incidentSubmitted => 'Incident submitted.';

  @override
  String get incidentReviewNote => 'Review note';

  @override
  String get incidentPhotoUnavailable => 'Photo unavailable';

  @override
  String get incidentPhoto => 'Incident photo';

  @override
  String get incidentPickerError => 'Could not open the photo picker.';

  @override
  String get incidentSubmissionConflict =>
      'This report may already have been submitted. Check Reports before submitting again.';

  @override
  String get incidentSubmitError =>
      'Could not submit your report. Check your connection and try again.';

  @override
  String get incidentEventTime => 'Event time';

  @override
  String get incidentCategory => 'Category';

  @override
  String get incidentDescription => 'Description';

  @override
  String get incidentDescriptionRequired => 'Enter a description.';

  @override
  String get incidentRemovePhoto => 'Remove photo';

  @override
  String get incidentAddPhotos => 'Add photos';

  @override
  String get incidentSubmitting => 'Submitting…';

  @override
  String get incidentSubmit => 'Submit incident';

  @override
  String get tripLogTitle => 'Trip Log';

  @override
  String get tripStart => 'Start trip';

  @override
  String get tripEnd => 'End trip';

  @override
  String get tripInProgress => 'Trip in progress';

  @override
  String get tripCancel => 'Cancel trip';

  @override
  String get tripLoadFailed => 'Could not load trips. Tap to retry.';

  @override
  String get tripEmpty => 'No trips yet';

  @override
  String get tripEmptyHelp =>
      'Start a trip now or log one you already finished.';

  @override
  String get tripNoVehicle =>
      'Choose an owned or assigned vehicle to log a trip.';

  @override
  String get tripHistory => 'Trip history';

  @override
  String get tripPending => 'Pending sync';

  @override
  String get tripReview => 'Needs review';

  @override
  String get tripRejected => 'Not accepted';

  @override
  String get tripSynced => 'Synced';

  @override
  String get tripAdd => 'Add trip';

  @override
  String tripUseReading(String reading) {
    return 'Use $reading';
  }

  @override
  String get tripOrigin => 'Origin';

  @override
  String get tripClock => 'Time';

  @override
  String get tripMoreDetails => 'More details';

  @override
  String get tripReason => 'Reason';

  @override
  String get tripEnergyCost => 'Estimated energy cost';

  @override
  String get tripEstimateUnavailable => 'Unavailable';

  @override
  String get tripDeparture => 'Departure';

  @override
  String get tripFinishLater => 'Leave blank to finish the trip later.';

  @override
  String get tripArrival => 'Arrival';

  @override
  String get tripAlreadyCompleted => 'Trip already completed';

  @override
  String get tripSaveCompleted => 'Save completed trip';

  @override
  String tripOdometerDistance(String distance) {
    return 'Distance: $distance';
  }

  @override
  String get tripDiscard => 'Discard trip';

  @override
  String get tripDiscardHelp =>
      'The saved details for this trip will be removed from this device.';

  @override
  String get tripKeep => 'Keep trip';

  @override
  String get tripPurposePersonal => 'Personal';

  @override
  String get tripPurposeBusiness => 'Business';

  @override
  String get tripPurposeDelivery => 'Delivery';

  @override
  String get tripPurposeClient => 'Client visit';

  @override
  String get tripPurposeBranch => 'Inter-branch';

  @override
  String get tripPurposeOther => 'Other';

  @override
  String get tripVehicle => 'Vehicle';

  @override
  String get tripDestination => 'Destination or route name';

  @override
  String get tripPurpose => 'Purpose';

  @override
  String get tripRequired => 'Enter or choose a value.';

  @override
  String get tripBillable => 'Billable status';

  @override
  String get tripBillableUnset => 'Unspecified';

  @override
  String get tripBillableYes => 'Billable';

  @override
  String get tripBillableNo => 'Non-billable';

  @override
  String get tripStartTime => 'Start date and time';

  @override
  String get tripEndTime => 'End date and time';

  @override
  String get tripStartReading => 'Starting odometer';

  @override
  String get tripEndReading => 'Ending odometer';

  @override
  String get tripOdometerHint => 'Check the reading on your vehicle.';

  @override
  String get tripReadingInvalid =>
      'Enter a reading with at most one decimal place.';

  @override
  String get tripReadingLower =>
      'The ending reading must be at least the starting reading.';

  @override
  String get tripSaveFailed =>
      'Could not save. Check the vehicle, readings, and times, then try again.';

  @override
  String get tripEdit => 'Edit trip';

  @override
  String get tripSaveChanges => 'Save changes';

  @override
  String get tripVoid => 'Void trip';

  @override
  String get tripVoided => 'Voided';

  @override
  String get tripVoidReason => 'Reason for voiding this trip';

  @override
  String get tripLinkedExpenses => 'Linked expenses';

  @override
  String get tripNoExpenses => 'No linked expenses.';

  @override
  String get tripAttachExpenses => 'Choose linked expenses';

  @override
  String get tripAddFuel => 'Refuel or charge';

  @override
  String get tripAddExpense => 'Log toll or parking';

  @override
  String get tripParking => 'Parking';

  @override
  String get tripTolls => 'Tolls';

  @override
  String get tripAttachToTrip => 'Link this record to the trip';

  @override
  String get tripLinkFailed =>
      'Saved the record. Open Trip Log to link it again.';

  @override
  String get tripGpsTitle => 'Trip GPS';

  @override
  String get tripGpsTracking => 'GPS recording is active';

  @override
  String get tripGpsRecord => 'Record GPS path';

  @override
  String get tripGpsConsent =>
      'Tracks this trip until you end it, even with the screen locked. Only you can view the path. AutoX keeps raw points for up to 30 days.';

  @override
  String get tripGpsUnavailable =>
      'GPS is unavailable. You can still use the odometer.';

  @override
  String get tripGpsResume => 'Resume GPS recording';

  @override
  String get tripGpsPending => 'GPS upload pending';

  @override
  String get tripGpsComplete => 'GPS coverage complete';

  @override
  String get tripGpsPartial => 'GPS coverage incomplete';

  @override
  String get tripGpsRemove => 'Remove GPS path';

  @override
  String get routesDestination => 'Destination';

  @override
  String get routesStopsOnly => 'Stops only · No saved path';

  @override
  String get routesPlannedPath => 'Planned path · North up · Pinch to zoom';

  @override
  String get routesCoordinates => 'Path coordinates';

  @override
  String get routesTitle => 'Routes';

  @override
  String get routesRefresh => 'Sync routes';

  @override
  String get routesEmpty =>
      'No assigned routes. Connect to download your assignments.';

  @override
  String get routesProgressReview => 'Some stop or route updates need review.';

  @override
  String get routesInspection => 'Pre-trip inspection';

  @override
  String get routesCompleted => 'Completed';

  @override
  String get routesSkipped => 'Skipped';

  @override
  String get routesArrived => 'Arrived';

  @override
  String get routesStopPending => 'Pending';

  @override
  String get routesFinish => 'Finish route';

  @override
  String get routesSkipReason => 'Reason for skipping';

  @override
  String get receiptScan => 'Scan receipt';

  @override
  String get receiptReview => 'Review receipt';

  @override
  String get receiptSource => 'Choose a source';

  @override
  String get receiptShare =>
      'People with access to this vehicle can see saved receipts.';

  @override
  String get receiptCrop => 'Crop or rotate';

  @override
  String get receiptRead => 'Read receipt';

  @override
  String get receiptManual => 'Choose log type';

  @override
  String get receiptUnreadable =>
      'No usable details found. Choose a log type to attach the receipt and enter details yourself.';

  @override
  String get receiptDuplicate => 'This receipt is already attached';

  @override
  String get receiptView => 'View existing';

  @override
  String get receiptAnyway => 'Continue anyway';

  @override
  String get receiptResume => 'Resume receipt';

  @override
  String get receiptDiscard => 'Discard receipt draft?';

  @override
  String get receiptProblem =>
      'Could not open this receipt. Check the file and connection, or choose another file.';

  @override
  String get receiptCheck =>
      'Check highlighted values against the receipt before saving.';

  @override
  String get receiptMerchant => 'Merchant';

  @override
  String get receiptTax => 'Tax';

  @override
  String get receiptPrice => 'Unit price';

  @override
  String get receiptRows => 'Line items';

  @override
  String get receiptContinue => 'Continue';

  @override
  String get receiptEmpty => 'No eligible documents for this vehicle.';

  @override
  String get receiptNoAccess => 'Select a vehicle you can add records to.';

  @override
  String get receiptPage => 'Page';

  @override
  String get receiptUnit => 'Unit';

  @override
  String get receiptDescription => 'Description';

  @override
  String get receiptGallery => 'Gallery';

  @override
  String get receiptCheckField => 'Check';

  @override
  String get receiptPreview => 'Preview receipt';

  @override
  String get receiptLimit => 'Select a PDF up to 15 MB.';

  @override
  String get receiptInvalid => 'Check the date and numeric fields.';

  @override
  String get receiptReading => 'Reading receipt…';

  @override
  String get receiptConfirm => 'I checked the highlighted values';

  @override
  String get receiptNote =>
      'Tax and unit price are for review only. The original receipt stays attached.';
}
