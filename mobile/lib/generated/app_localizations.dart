import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_my.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('my'),
  ];

  /// No description provided for @planWarningDays.
  ///
  /// In en, this message translates to:
  /// **'Remind this many days before due'**
  String get planWarningDays;

  /// No description provided for @planWarningDistance.
  ///
  /// In en, this message translates to:
  /// **'Remind this distance before due'**
  String get planWarningDistance;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AutoX'**
  String get appTitle;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get inactive;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @syncDefaultError.
  ///
  /// In en, this message translates to:
  /// **'Your changes will retry automatically.'**
  String get syncDefaultError;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @somethingWentWrongTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWentWrongTryAgain;

  /// No description provided for @navGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get navGarage;

  /// No description provided for @navMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get navMaintenance;

  /// No description provided for @navExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get navExpenses;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Setting'**
  String get navSettings;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @signUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign up failed'**
  String get signUpFailed;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed'**
  String get signInFailed;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. We send a reset link if the account exists.'**
  String get resetPasswordBody;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If that email is registered, we sent a reset link.'**
  String get resetLinkSent;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset failed'**
  String get resetFailed;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @authIncorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect'**
  String get authIncorrectCredentials;

  /// No description provided for @authEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'That email is already registered'**
  String get authEmailAlreadyRegistered;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your connection and try again.'**
  String get authNetworkError;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again shortly'**
  String get authTooManyAttempts;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again'**
  String get authSessionExpired;

  /// No description provided for @authUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get authUnknownError;

  /// No description provided for @identifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get identifierLabel;

  /// No description provided for @identifierHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com or driver_john'**
  String get identifierHint;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @forcedPasswordChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Your temporary password must be changed before accessing fleet features.'**
  String get forcedPasswordChangeBody;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Password change failed'**
  String get passwordChangeFailed;

  /// No description provided for @dashboardNoVehicle.
  ///
  /// In en, this message translates to:
  /// **'No vehicle'**
  String get dashboardNoVehicle;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @dashboardGarageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get dashboardGarageTooltip;

  /// No description provided for @dashboardNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get dashboardNotificationsTooltip;

  /// No description provided for @dashboardVerifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get dashboardVerifyEmail;

  /// No description provided for @dashboardResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get dashboardResend;

  /// No description provided for @dashboardLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load dashboard'**
  String get dashboardLoadError;

  /// No description provided for @dashboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle'**
  String get dashboardEmptyTitle;

  /// No description provided for @dashboardEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first car to see spend, upcoming service, and history here.'**
  String get dashboardEmptyBody;

  /// No description provided for @dashboardOwnershipSummary.
  ///
  /// In en, this message translates to:
  /// **'Ownership Summary'**
  String get dashboardOwnershipSummary;

  /// No description provided for @dashboardTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get dashboardTotalSpent;

  /// No description provided for @dashboardThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dashboardThisMonth;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get dashboardHistory;

  /// No description provided for @dashboardCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get dashboardCharge;

  /// No description provided for @dashboardRefuel.
  ///
  /// In en, this message translates to:
  /// **'Refuel'**
  String get dashboardRefuel;

  /// No description provided for @dashboardInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get dashboardInsurance;

  /// No description provided for @dashboardNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get dashboardNotes;

  /// No description provided for @dashboardSeeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get dashboardSeeMore;

  /// No description provided for @activityHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load history'**
  String get activityHistoryLoadError;

  /// No description provided for @activityMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get activityMileage;

  /// No description provided for @activityExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get activityExpense;

  /// No description provided for @dashboardRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get dashboardRecentActivity;

  /// No description provided for @dashboardNoActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get dashboardNoActivityYet;

  /// No description provided for @dashboardActivityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a refuel, service, or expense to see it here.'**
  String get dashboardActivityEmptyBody;

  /// No description provided for @dashboardActivityLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load recent activity'**
  String get dashboardActivityLoadError;

  /// No description provided for @dashboardNoServicesYet.
  ///
  /// In en, this message translates to:
  /// **'No services yet'**
  String get dashboardNoServicesYet;

  /// No description provided for @dashboardNextMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Next Maintenance'**
  String get dashboardNextMaintenance;

  /// No description provided for @dashboardNoPlanItemsYet.
  ///
  /// In en, this message translates to:
  /// **'No plan items yet'**
  String get dashboardNoPlanItemsYet;

  /// No description provided for @dashboardAddPlanItem.
  ///
  /// In en, this message translates to:
  /// **'Add a plan item'**
  String get dashboardAddPlanItem;

  /// No description provided for @dashboardLogService.
  ///
  /// In en, this message translates to:
  /// **'Log Service'**
  String get dashboardLogService;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @overdueBy.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {count, plural, =1{1 day} other{{count} days}}'**
  String overdueBy(num count);

  /// No description provided for @dueIn.
  ///
  /// In en, this message translates to:
  /// **'Due in {distance}'**
  String dueIn(Object distance);

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoon;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due {distance}'**
  String due(Object distance);

  /// No description provided for @garageMyGarage.
  ///
  /// In en, this message translates to:
  /// **'My Garage'**
  String get garageMyGarage;

  /// No description provided for @garageRegisterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle'**
  String get garageRegisterTooltip;

  /// No description provided for @garageLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load garage'**
  String get garageLoadError;

  /// No description provided for @garageEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet'**
  String get garageEmptyTitle;

  /// No description provided for @garageEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to start tracking maintenance, documents, and spend.'**
  String get garageEmptyBody;

  /// No description provided for @garageSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Switch failed'**
  String get garageSwitchFailed;

  /// No description provided for @garageSwitchFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Your change stays on this device and syncs later.'**
  String get garageSwitchFailedBody;

  /// No description provided for @garageAddCardTitle.
  ///
  /// In en, this message translates to:
  /// **'+ Register Another Vehicle'**
  String get garageAddCardTitle;

  /// No description provided for @garageAddCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track maintenance, expenses & documents'**
  String get garageAddCardSubtitle;

  /// No description provided for @vehicleEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Vehicle'**
  String get vehicleEditTitle;

  /// No description provided for @vehicleRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Vehicle'**
  String get vehicleRegisterTitle;

  /// No description provided for @vehicleRequiredInfo.
  ///
  /// In en, this message translates to:
  /// **'Required Information'**
  String get vehicleRequiredInfo;

  /// No description provided for @vehicleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get vehicleNameLabel;

  /// No description provided for @vehicleYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year *'**
  String get vehicleYearLabel;

  /// No description provided for @vehicleMakeLabel.
  ///
  /// In en, this message translates to:
  /// **'Make *'**
  String get vehicleMakeLabel;

  /// No description provided for @vehicleModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model *'**
  String get vehicleModelLabel;

  /// No description provided for @vehiclePlateLabel.
  ///
  /// In en, this message translates to:
  /// **'License Plate *'**
  String get vehiclePlateLabel;

  /// No description provided for @vehicleMileageLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer *'**
  String get vehicleMileageLabel;

  /// No description provided for @vehicleFuelTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fuel Type *'**
  String get vehicleFuelTypeLabel;

  /// No description provided for @vehicleFuelTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Fuel type is required'**
  String get vehicleFuelTypeRequired;

  /// No description provided for @vehicleOptionalDetails.
  ///
  /// In en, this message translates to:
  /// **'Optional Details'**
  String get vehicleOptionalDetails;

  /// No description provided for @vehicleVinLabel.
  ///
  /// In en, this message translates to:
  /// **'VIN'**
  String get vehicleVinLabel;

  /// No description provided for @vehicleColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get vehicleColorLabel;

  /// No description provided for @vehicleNicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get vehicleNicknameLabel;

  /// No description provided for @vehiclePurchaseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get vehiclePurchaseDateLabel;

  /// No description provided for @vehicleArchiveButton.
  ///
  /// In en, this message translates to:
  /// **'Archive vehicle'**
  String get vehicleArchiveButton;

  /// No description provided for @vehicleArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this vehicle?'**
  String get vehicleArchiveTitle;

  /// No description provided for @vehicleArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'This vehicle and its history will be removed from your Garage. If it is your selected Free vehicle, you can choose a replacement after syncing.'**
  String get vehicleArchiveBody;

  /// No description provided for @vehicleArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get vehicleArchiveAction;

  /// No description provided for @vehicleAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get vehicleAddPhoto;

  /// No description provided for @vehicleSetActive.
  ///
  /// In en, this message translates to:
  /// **'Set active'**
  String get vehicleSetActive;

  /// No description provided for @vehicleEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get vehicleEditTooltip;

  /// No description provided for @vehiclePlateDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That license plate is already in your garage'**
  String get vehiclePlateDuplicate;

  /// No description provided for @vehicleVinDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That VIN already belongs to a vehicle'**
  String get vehicleVinDuplicate;

  /// No description provided for @vehicleMileageDecrease.
  ///
  /// In en, this message translates to:
  /// **'Odometer cannot decrease'**
  String get vehicleMileageDecrease;

  /// No description provided for @vehicleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found'**
  String get vehicleNotFound;

  /// No description provided for @vehicleNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get vehicleNameRequired;

  /// No description provided for @vehicleMakeRequired.
  ///
  /// In en, this message translates to:
  /// **'Make is required'**
  String get vehicleMakeRequired;

  /// No description provided for @vehicleModelRequired.
  ///
  /// In en, this message translates to:
  /// **'Model is required'**
  String get vehicleModelRequired;

  /// No description provided for @vehicleYearRequired.
  ///
  /// In en, this message translates to:
  /// **'Year is required'**
  String get vehicleYearRequired;

  /// No description provided for @vehicleYearInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid year'**
  String get vehicleYearInvalid;

  /// No description provided for @vehicleYearRange.
  ///
  /// In en, this message translates to:
  /// **'Year must be between 1900 and {max}'**
  String vehicleYearRange(Object max);

  /// No description provided for @vehiclePlateRequired.
  ///
  /// In en, this message translates to:
  /// **'License plate is required'**
  String get vehiclePlateRequired;

  /// No description provided for @vehiclePlateMaxLength.
  ///
  /// In en, this message translates to:
  /// **'License plate must be 20 characters or fewer'**
  String get vehiclePlateMaxLength;

  /// No description provided for @vehicleMileageRequired.
  ///
  /// In en, this message translates to:
  /// **'Odometer is required'**
  String get vehicleMileageRequired;

  /// No description provided for @vehicleMileageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid odometer'**
  String get vehicleMileageInvalid;

  /// No description provided for @vehicleMileageNegative.
  ///
  /// In en, this message translates to:
  /// **'Odometer cannot be negative'**
  String get vehicleMileageNegative;

  /// No description provided for @vehicleVinLength.
  ///
  /// In en, this message translates to:
  /// **'VIN must be 17 characters'**
  String get vehicleVinLength;

  /// No description provided for @fuelPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get fuelPetrol;

  /// No description provided for @fuelElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get fuelElectric;

  /// No description provided for @fuelHybridPlugin.
  ///
  /// In en, this message translates to:
  /// **'Hybrid plugin'**
  String get fuelHybridPlugin;

  /// No description provided for @serviceSchedule.
  ///
  /// In en, this message translates to:
  /// **'Service schedule'**
  String get serviceSchedule;

  /// No description provided for @serviceEither.
  ///
  /// In en, this message translates to:
  /// **'{distance} or {date}'**
  String serviceEither(Object date, Object distance);

  /// No description provided for @serviceRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String serviceRemaining(Object amount);

  /// No description provided for @serviceLateDistance.
  ///
  /// In en, this message translates to:
  /// **'{distance} overdue'**
  String serviceLateDistance(Object distance);

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get maintenanceHistoryTooltip;

  /// No description provided for @maintenanceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load maintenance'**
  String get maintenanceLoadError;

  /// No description provided for @maintenanceNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get maintenanceNoActiveVehicle;

  /// No description provided for @maintenanceNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to plan service and keep history.'**
  String get maintenanceNoActiveVehicleBody;

  /// No description provided for @maintenanceUpcomingReminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Reminders'**
  String get maintenanceUpcomingReminders;

  /// No description provided for @maintenanceNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get maintenanceNothingDue;

  /// No description provided for @maintenanceScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get maintenanceScheduled;

  /// No description provided for @maintenanceNothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled'**
  String get maintenanceNothingScheduled;

  /// No description provided for @maintenanceServiceHistory.
  ///
  /// In en, this message translates to:
  /// **'Service History'**
  String get maintenanceServiceHistory;

  /// No description provided for @maintenanceNoServicesLogged.
  ///
  /// In en, this message translates to:
  /// **'No services logged'**
  String get maintenanceNoServicesLogged;

  /// No description provided for @maintenanceRegisterService.
  ///
  /// In en, this message translates to:
  /// **'Register service'**
  String get maintenanceRegisterService;

  /// No description provided for @maintenanceLoadFromReceipt.
  ///
  /// In en, this message translates to:
  /// **'Load from Receipt'**
  String get maintenanceLoadFromReceipt;

  /// No description provided for @maintenancePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Plan'**
  String get maintenancePlanTitle;

  /// No description provided for @maintenancePlanNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to build a maintenance plan.'**
  String get maintenancePlanNoActiveVehicleBody;

  /// No description provided for @maintenancePlanLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load plan'**
  String get maintenancePlanLoadError;

  /// No description provided for @maintenancePlanEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No plan items yet'**
  String get maintenancePlanEmptyTitle;

  /// No description provided for @maintenancePlanEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a custom item or pick from suggested services.'**
  String get maintenancePlanEmptyBody;

  /// No description provided for @maintenancePlanAddItem.
  ///
  /// In en, this message translates to:
  /// **'Create Service Item'**
  String get maintenancePlanAddItem;

  /// No description provided for @maintenancePlanAddSuggested.
  ///
  /// In en, this message translates to:
  /// **'Add Suggested'**
  String get maintenancePlanAddSuggested;

  /// No description provided for @serviceHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Service History'**
  String get serviceHistoryTitle;

  /// No description provided for @serviceHistoryNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to see services logged against it.'**
  String get serviceHistoryNoActiveVehicleBody;

  /// No description provided for @serviceHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load services'**
  String get serviceHistoryLoadError;

  /// No description provided for @serviceHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No services yet'**
  String get serviceHistoryEmptyTitle;

  /// No description provided for @serviceHistoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Logged services for this vehicle will show up here.'**
  String get serviceHistoryEmptyBody;

  /// No description provided for @serviceDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceDetailTitle;

  /// No description provided for @serviceDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Service not found'**
  String get serviceDetailNotFound;

  /// No description provided for @serviceDetailNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This record is no longer available.'**
  String get serviceDetailNotFoundBody;

  /// No description provided for @serviceDetailMileage.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get serviceDetailMileage;

  /// No description provided for @serviceDetailTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get serviceDetailTotal;

  /// No description provided for @serviceDetailWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get serviceDetailWorkshop;

  /// No description provided for @serviceDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get serviceDetailNotes;

  /// No description provided for @serviceDetailServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get serviceDetailServices;

  /// No description provided for @serviceDetailParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get serviceDetailParts;

  /// No description provided for @loggedBy.
  ///
  /// In en, this message translates to:
  /// **'Logged by'**
  String get loggedBy;

  /// No description provided for @registerServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Service'**
  String get registerServiceTitle;

  /// No description provided for @registerServiceEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get registerServiceEditTitle;

  /// No description provided for @registerServiceNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle before logging a service.'**
  String get registerServiceNoActiveVehicleBody;

  /// No description provided for @registerServiceJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job Title'**
  String get registerServiceJobTitle;

  /// No description provided for @registerServiceDate.
  ///
  /// In en, this message translates to:
  /// **'Date *'**
  String get registerServiceDate;

  /// No description provided for @registerServiceMileage.
  ///
  /// In en, this message translates to:
  /// **'Odometer *'**
  String get registerServiceMileage;

  /// No description provided for @odometerReadingAction.
  ///
  /// In en, this message translates to:
  /// **'Add reading'**
  String get odometerReadingAction;

  /// No description provided for @odometerReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Odometer reading'**
  String get odometerReadingTitle;

  /// No description provided for @registerServiceCurrentMileage.
  ///
  /// In en, this message translates to:
  /// **'Last: {mileage}'**
  String registerServiceCurrentMileage(Object mileage);

  /// No description provided for @registerServiceNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get registerServiceNotes;

  /// No description provided for @registerServiceSection.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get registerServiceSection;

  /// No description provided for @registerServiceCostHint.
  ///
  /// In en, this message translates to:
  /// **'cost'**
  String get registerServiceCostHint;

  /// No description provided for @registerServiceAddService.
  ///
  /// In en, this message translates to:
  /// **'add service'**
  String get registerServiceAddService;

  /// No description provided for @registerServicePartsSection.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get registerServicePartsSection;

  /// No description provided for @registerServiceAssignPart.
  ///
  /// In en, this message translates to:
  /// **'assign part'**
  String get registerServiceAssignPart;

  /// No description provided for @registerServiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get registerServiceTotal;

  /// No description provided for @registerServiceAddServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get registerServiceAddServiceTitle;

  /// No description provided for @registerServiceAddServiceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No due or scheduled items left. Add a custom service below.'**
  String get registerServiceAddServiceEmpty;

  /// No description provided for @registerServiceCustomService.
  ///
  /// In en, this message translates to:
  /// **'Custom service'**
  String get registerServiceCustomService;

  /// No description provided for @registerServiceCustomHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alignment'**
  String get registerServiceCustomHint;

  /// No description provided for @registerServiceAddCustom.
  ///
  /// In en, this message translates to:
  /// **'Add custom'**
  String get registerServiceAddCustom;

  /// No description provided for @registerServiceAssignPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign part'**
  String get registerServiceAssignPartTitle;

  /// No description provided for @registerServiceAssignPartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No parts in the catalog yet. Add one, then assign it here.'**
  String get registerServiceAssignPartEmpty;

  /// No description provided for @registerServiceAssignPartAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Every part is already assigned to this service.'**
  String get registerServiceAssignPartAllAssigned;

  /// No description provided for @registerServiceAddNewPart.
  ///
  /// In en, this message translates to:
  /// **'Add a new part'**
  String get registerServiceAddNewPart;

  /// No description provided for @servicePlanIntro.
  ///
  /// In en, this message translates to:
  /// **'Do you know when your next service is?'**
  String get servicePlanIntro;

  /// No description provided for @servicePlanHint.
  ///
  /// In en, this message translates to:
  /// **'Check your last service receipt or the sticker on your windshield or door.'**
  String get servicePlanHint;

  /// No description provided for @servicePlanNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a service name.'**
  String get servicePlanNameError;

  /// No description provided for @servicePlanReadingError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid odometer reading.'**
  String get servicePlanReadingError;

  /// No description provided for @servicePlanDateDue.
  ///
  /// In en, this message translates to:
  /// **'Next service is due on {date}.'**
  String servicePlanDateDue(Object date);

  /// No description provided for @servicePlanDistanceDue.
  ///
  /// In en, this message translates to:
  /// **'Next service is due at {distance}.'**
  String servicePlanDistanceDue(Object distance);

  /// No description provided for @servicePlanBothDue.
  ///
  /// In en, this message translates to:
  /// **'Due at {distance} or on {date}, whichever comes first.'**
  String servicePlanBothDue(Object date, Object distance);

  /// No description provided for @servicePlanRepeat.
  ///
  /// In en, this message translates to:
  /// **'Then every {interval}.'**
  String servicePlanRepeat(Object interval);

  /// No description provided for @servicePlanRepeatBoth.
  ///
  /// In en, this message translates to:
  /// **'Then every {distance} or {time}.'**
  String servicePlanRepeatBoth(Object distance, Object time);

  /// No description provided for @servicePlanDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String servicePlanDays(int count);

  /// No description provided for @servicePlanMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String servicePlanMonths(int count);

  /// No description provided for @servicePlanYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String servicePlanYears(int count);

  /// No description provided for @servicePlanUnitDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get servicePlanUnitDays;

  /// No description provided for @servicePlanUnitMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get servicePlanUnitMonths;

  /// No description provided for @servicePlanUnitYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get servicePlanUnitYears;

  /// No description provided for @servicePlanToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get servicePlanToday;

  /// No description provided for @servicePlanNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get servicePlanNow;

  /// No description provided for @servicePlanInactive.
  ///
  /// In en, this message translates to:
  /// **'This reminder is inactive.'**
  String get servicePlanInactive;

  /// No description provided for @planItemFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Service Item'**
  String get planItemFormEditTitle;

  /// No description provided for @planItemFormCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Service Item'**
  String get planItemFormCreateTitle;

  /// No description provided for @planItemFormName.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get planItemFormName;

  /// No description provided for @planItemFormSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule *'**
  String get planItemFormSchedule;

  /// No description provided for @planItemFormActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get planItemFormActive;

  /// No description provided for @planItemFormActiveHelper.
  ///
  /// In en, this message translates to:
  /// **'When off, this item is hidden from tracking and reminders.'**
  String get planItemFormActiveHelper;

  /// No description provided for @planItemRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove from plan'**
  String get planItemRemoveAction;

  /// No description provided for @planItemRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {itemName} from this plan?'**
  String planItemRemoveTitle(String itemName);

  /// No description provided for @planItemRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Future reminders will stop. Completed services will stay in Service History.'**
  String get planItemRemoveBody;

  /// No description provided for @planItemRemoveError.
  ///
  /// In en, this message translates to:
  /// **'Could not remove this plan item. Please try again.'**
  String get planItemRemoveError;

  /// No description provided for @planItemFormRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get planItemFormRecurring;

  /// No description provided for @planItemFormRecurringHelper.
  ///
  /// In en, this message translates to:
  /// **'When on, repeats at the interval. When off, one-time only.'**
  String get planItemFormRecurringHelper;

  /// No description provided for @planItemFormRepeatEvery.
  ///
  /// In en, this message translates to:
  /// **'Repeat every'**
  String get planItemFormRepeatEvery;

  /// No description provided for @planItemFormUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get planItemFormUnit;

  /// No description provided for @planItemFormEveryMileage.
  ///
  /// In en, this message translates to:
  /// **'Repeat distance'**
  String get planItemFormEveryMileage;

  /// No description provided for @planItemFormOverrideStart.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get planItemFormOverrideStart;

  /// No description provided for @planItemFormOverrideHelper.
  ///
  /// In en, this message translates to:
  /// **'Set at least one due target. Each repeat interval requires its corresponding first due target.'**
  String get planItemFormOverrideHelper;

  /// No description provided for @planItemFormTrackingStart.
  ///
  /// In en, this message translates to:
  /// **'Tracking Start'**
  String get planItemFormTrackingStart;

  /// No description provided for @planItemFormTrackingStartHelper.
  ///
  /// In en, this message translates to:
  /// **'When to begin tracking this item. The first due date/odometer is calculated from here.'**
  String get planItemFormTrackingStartHelper;

  /// No description provided for @planItemFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get planItemFormDate;

  /// No description provided for @planItemFormDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Date *'**
  String get planItemFormDateRequired;

  /// No description provided for @planItemFormMileage.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get planItemFormMileage;

  /// No description provided for @planItemFormMileageRequired.
  ///
  /// In en, this message translates to:
  /// **'Odometer *'**
  String get planItemFormMileageRequired;

  /// No description provided for @planItemFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get planItemFormNotes;

  /// No description provided for @suggestedItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Items'**
  String get suggestedItemsTitle;

  /// No description provided for @suggestedItemsNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to add suggested items.'**
  String get suggestedItemsNoActiveVehicleBody;

  /// No description provided for @suggestedItemsAllAdded.
  ///
  /// In en, this message translates to:
  /// **'All suggested items added'**
  String get suggestedItemsAllAdded;

  /// No description provided for @suggestedItemsAllAddedBody.
  ///
  /// In en, this message translates to:
  /// **'You can still create a custom service item from the plan.'**
  String get suggestedItemsAllAddedBody;

  /// No description provided for @suggestedItemAdd.
  ///
  /// In en, this message translates to:
  /// **'Add {itemName}'**
  String suggestedItemAdd(Object itemName);

  /// No description provided for @suggestedItemsSelected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get suggestedItemsSelected;

  /// No description provided for @suggestedItemsTrackingStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracking Start'**
  String get suggestedItemsTrackingStartTitle;

  /// No description provided for @suggestedItemsTrackingStartBody.
  ///
  /// In en, this message translates to:
  /// **'Set when to start tracking {itemCount} item(s). The first due date/odometer will be calculated from this point.'**
  String suggestedItemsTrackingStartBody(Object itemCount);

  /// No description provided for @suggestedItemsStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get suggestedItemsStartDate;

  /// No description provided for @suggestedItemsStartMileage.
  ///
  /// In en, this message translates to:
  /// **'Start Odometer'**
  String get suggestedItemsStartMileage;

  /// No description provided for @lengthUnitKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get lengthUnitKm;

  /// No description provided for @planItemTileOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get planItemTileOverdue;

  /// No description provided for @planItemTileOverdueBy.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {count, plural, =1{1 day} other{{count} days}}'**
  String planItemTileOverdueBy(num count);

  /// No description provided for @planItemTileNextMileage.
  ///
  /// In en, this message translates to:
  /// **'Next Odometer: '**
  String get planItemTileNextMileage;

  /// No description provided for @planItemTileNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next Date: '**
  String get planItemTileNextDate;

  /// No description provided for @planItemTileNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date set'**
  String get planItemTileNoDueDate;

  /// No description provided for @planItemTileRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining: '**
  String get planItemTileRemaining;

  /// No description provided for @planItemTileTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left: '**
  String get planItemTileTimeLeft;

  /// No description provided for @planItemTileDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get planItemTileDay;

  /// No description provided for @planItemTileDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get planItemTileDays;

  /// No description provided for @maintenanceMileageDecrease.
  ///
  /// In en, this message translates to:
  /// **'Odometer cannot decrease'**
  String get maintenanceMileageDecrease;

  /// No description provided for @maintenanceVehicleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found'**
  String get maintenanceVehicleNotFound;

  /// No description provided for @maintenancePlanItemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Plan item not found'**
  String get maintenancePlanItemNotFound;

  /// No description provided for @maintenanceServiceRecordNotFound.
  ///
  /// In en, this message translates to:
  /// **'Service record not found'**
  String get maintenanceServiceRecordNotFound;

  /// No description provided for @planItemNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get planItemNameRequired;

  /// No description provided for @planItemNameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be {max} characters or fewer'**
  String planItemNameMaxLength(Object max);

  /// No description provided for @planItemScheduleRequired.
  ///
  /// In en, this message translates to:
  /// **'Set a time interval, a distance interval, or both'**
  String get planItemScheduleRequired;

  /// No description provided for @planItemDueRequired.
  ///
  /// In en, this message translates to:
  /// **'Set a due date, a due odometer, or both'**
  String get planItemDueRequired;

  /// No description provided for @planItemMileageRequired.
  ///
  /// In en, this message translates to:
  /// **'Odometer is required'**
  String get planItemMileageRequired;

  /// No description provided for @planItemMileageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid odometer'**
  String get planItemMileageInvalid;

  /// No description provided for @planItemWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number greater than 0'**
  String get planItemWholeNumber;

  /// No description provided for @planItemDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Date is required'**
  String get planItemDateRequired;

  /// No description provided for @planItemAtLeastOneService.
  ///
  /// In en, this message translates to:
  /// **'Add at least one service'**
  String get planItemAtLeastOneService;

  /// No description provided for @planItemTotalRequired.
  ///
  /// In en, this message translates to:
  /// **'Total is required'**
  String get planItemTotalRequired;

  /// No description provided for @planItemAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get planItemAmountInvalid;

  /// No description provided for @catalogMileageUpdate.
  ///
  /// In en, this message translates to:
  /// **'Mileage Update'**
  String get catalogMileageUpdate;

  /// No description provided for @catalogRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get catalogRoutine;

  /// No description provided for @catalogOilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil Change'**
  String get catalogOilChange;

  /// No description provided for @catalogAirFilterCabin.
  ///
  /// In en, this message translates to:
  /// **'Air Filter (Cabin)'**
  String get catalogAirFilterCabin;

  /// No description provided for @catalogNewTires.
  ///
  /// In en, this message translates to:
  /// **'New Tires'**
  String get catalogNewTires;

  /// No description provided for @catalogBrakeChange.
  ///
  /// In en, this message translates to:
  /// **'Brake Change'**
  String get catalogBrakeChange;

  /// No description provided for @catalogBrakeFluid.
  ///
  /// In en, this message translates to:
  /// **'Brake Fluid'**
  String get catalogBrakeFluid;

  /// No description provided for @catalogBelts.
  ///
  /// In en, this message translates to:
  /// **'Belts'**
  String get catalogBelts;

  /// No description provided for @catalogFuelFilter.
  ///
  /// In en, this message translates to:
  /// **'Fuel Filter'**
  String get catalogFuelFilter;

  /// No description provided for @catalogWash.
  ///
  /// In en, this message translates to:
  /// **'Wash'**
  String get catalogWash;

  /// No description provided for @catalogBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get catalogBattery;

  /// No description provided for @catalogAirConditioning.
  ///
  /// In en, this message translates to:
  /// **'Air Conditioning'**
  String get catalogAirConditioning;

  /// No description provided for @catalogRotateTires.
  ///
  /// In en, this message translates to:
  /// **'Rotate Tires'**
  String get catalogRotateTires;

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @expensesAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expensesAddTooltip;

  /// No description provided for @expensesNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get expensesNoActiveVehicle;

  /// No description provided for @expensesNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to log spend. Fuel here is money only — not a fuel log.'**
  String get expensesNoActiveVehicleBody;

  /// No description provided for @expensesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load expenses'**
  String get expensesLoadError;

  /// No description provided for @expensesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get expensesEmptyTitle;

  /// No description provided for @expensesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Log spend for {vehicleName}. Fuel is money only — not a fuel log.'**
  String expensesEmptyBody(Object vehicleName);

  /// No description provided for @expensesAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expensesAddExpense;

  /// No description provided for @expensesNoMatching.
  ///
  /// In en, this message translates to:
  /// **'No matching expenses'**
  String get expensesNoMatching;

  /// No description provided for @expensesNoMatchingBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different category.'**
  String get expensesNoMatchingBody;

  /// No description provided for @expensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get expensesThisMonth;

  /// No description provided for @expensesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get expensesTotal;

  /// No description provided for @expensesAllFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get expensesAllFilter;

  /// No description provided for @expenseDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense details'**
  String get expenseDetailTitle;

  /// No description provided for @expenseDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found'**
  String get expenseDetailNotFound;

  /// No description provided for @expenseDetailNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This expense is no longer available.'**
  String get expenseDetailNotFoundBody;

  /// No description provided for @expenseDetailAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseDetailAmount;

  /// No description provided for @expenseDetailNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseDetailNotes;

  /// No description provided for @expenseDetailParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get expenseDetailParts;

  /// No description provided for @expenseFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseFormEditTitle;

  /// No description provided for @expenseFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseFormAddTitle;

  /// No description provided for @expenseRenewalVehicleChanged.
  ///
  /// In en, this message translates to:
  /// **'Different vehicle selected'**
  String get expenseRenewalVehicleChanged;

  /// No description provided for @expenseRenewalSelectVehicle.
  ///
  /// In en, this message translates to:
  /// **'Select the vehicle that owns this document before recording the renewal expense.'**
  String get expenseRenewalSelectVehicle;

  /// No description provided for @expenseFormNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to log spend.'**
  String get expenseFormNoActiveVehicleBody;

  /// No description provided for @expenseFormNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found'**
  String get expenseFormNotFound;

  /// No description provided for @expenseFormNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get expenseFormNotFoundBody;

  /// No description provided for @expenseFormCategory.
  ///
  /// In en, this message translates to:
  /// **'Category *'**
  String get expenseFormCategory;

  /// No description provided for @expenseFormCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get expenseFormCategoryHint;

  /// No description provided for @expenseFormCategorySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseFormCategorySheetTitle;

  /// No description provided for @expenseFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get expenseFormAmount;

  /// No description provided for @expenseFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date *'**
  String get expenseFormDate;

  /// No description provided for @expenseFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseFormNotes;

  /// No description provided for @expenseFormNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get expenseFormNotesHint;

  /// No description provided for @expenseFormReceiptSection.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get expenseFormReceiptSection;

  /// No description provided for @expenseFormAddReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt photo'**
  String get expenseFormAddReceipt;

  /// No description provided for @expenseFormReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get expenseFormReplace;

  /// No description provided for @expenseFormPartsSection.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get expenseFormPartsSection;

  /// No description provided for @expenseFormAssignPart.
  ///
  /// In en, this message translates to:
  /// **'assign part'**
  String get expenseFormAssignPart;

  /// No description provided for @expenseFormAssignPartTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign part'**
  String get expenseFormAssignPartTitle;

  /// No description provided for @expenseFormAssignPartEmpty.
  ///
  /// In en, this message translates to:
  /// **'No parts in the catalog yet. Add one, then assign it here.'**
  String get expenseFormAssignPartEmpty;

  /// No description provided for @expenseFormAssignPartAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Every part is already assigned to this expense.'**
  String get expenseFormAssignPartAllAssigned;

  /// No description provided for @expenseFormAddNewPart.
  ///
  /// In en, this message translates to:
  /// **'Add a new part'**
  String get expenseFormAddNewPart;

  /// No description provided for @expenseFormDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get expenseFormDeleteButton;

  /// No description provided for @expenseFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get expenseFormDeleteTitle;

  /// No description provided for @expenseFormDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the entry and its receipt photo. This cannot be undone.'**
  String get expenseFormDeleteBody;

  /// No description provided for @expenseFormCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera or photo access was denied. You can save without a photo.'**
  String get expenseFormCameraDenied;

  /// No description provided for @expenseFormCameraOption.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get expenseFormCameraOption;

  /// No description provided for @expenseFormPhotoLibraryOption.
  ///
  /// In en, this message translates to:
  /// **'Photo library'**
  String get expenseFormPhotoLibraryOption;

  /// No description provided for @expenseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found'**
  String get expenseNotFound;

  /// No description provided for @expenseCategoryFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get expenseCategoryFuel;

  /// No description provided for @expenseCategoryMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseCategoryMaintenance;

  /// No description provided for @expenseCategoryInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get expenseCategoryInsurance;

  /// No description provided for @expenseCategoryParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get expenseCategoryParking;

  /// No description provided for @expenseCategoryTolls.
  ///
  /// In en, this message translates to:
  /// **'Tolls'**
  String get expenseCategoryTolls;

  /// No description provided for @expenseCategoryParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get expenseCategoryParts;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCategoryOther;

  /// No description provided for @expenseCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Category is required'**
  String get expenseCategoryRequired;

  /// No description provided for @expenseAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get expenseAmountRequired;

  /// No description provided for @expenseAmountTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get expenseAmountTooSmall;

  /// No description provided for @expenseAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Amount must be 999,999.99 or less'**
  String get expenseAmountTooLarge;

  /// No description provided for @expenseDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Date is required'**
  String get expenseDateRequired;

  /// No description provided for @expenseDateTooFarFuture.
  ///
  /// In en, this message translates to:
  /// **'Date cannot be more than one day in the future'**
  String get expenseDateTooFarFuture;

  /// No description provided for @expenseNotesMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Notes must be {max} characters or fewer'**
  String expenseNotesMaxLength(Object max);

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @documentsNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get documentsNoActiveVehicle;

  /// No description provided for @documentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get documentsEmptyTitle;

  /// No description provided for @documentsEmptyBodyNoVehicle.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to store insurance, registration, and receipts.'**
  String get documentsEmptyBodyNoVehicle;

  /// No description provided for @documentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Upload insurance, registration, and receipts for {vehicleName}.'**
  String documentsEmptyBody(Object vehicleName);

  /// No description provided for @documentsAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get documentsAddTooltip;

  /// No description provided for @documentsNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to store documents.'**
  String get documentsNoActiveVehicleBody;

  /// No description provided for @documentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load documents'**
  String get documentsLoadError;

  /// No description provided for @documentsAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get documentsAddDocument;

  /// No description provided for @documentCategoryInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get documentCategoryInsurance;

  /// No description provided for @documentCategoryRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get documentCategoryRegistration;

  /// No description provided for @documentCategoryInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get documentCategoryInvoice;

  /// No description provided for @documentCategoryWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get documentCategoryWarranty;

  /// No description provided for @documentCategoryReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get documentCategoryReceipt;

  /// No description provided for @documentCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get documentCategoryOther;

  /// No description provided for @documentRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew document'**
  String get documentRenew;

  /// No description provided for @documentRenewAction.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get documentRenewAction;

  /// No description provided for @documentRenewDate.
  ///
  /// In en, this message translates to:
  /// **'New expiry date *'**
  String get documentRenewDate;

  /// No description provided for @documentRenewInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a date after today and the current expiry date.'**
  String get documentRenewInvalid;

  /// No description provided for @documentRenewFile.
  ///
  /// In en, this message translates to:
  /// **'Keep the current file or replace it with a new one.'**
  String get documentRenewFile;

  /// No description provided for @documentRenewed.
  ///
  /// In en, this message translates to:
  /// **'Document renewed'**
  String get documentRenewed;

  /// No description provided for @documentRenewExpense.
  ///
  /// In en, this message translates to:
  /// **'Record a renewal expense for this vehicle?'**
  String get documentRenewExpense;

  /// No description provided for @documentChanged.
  ///
  /// In en, this message translates to:
  /// **'This document has changed. Reopen it to continue.'**
  String get documentChanged;

  /// No description provided for @documentFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Document'**
  String get documentFormEditTitle;

  /// No description provided for @documentFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Document'**
  String get documentFormAddTitle;

  /// No description provided for @documentFormName.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get documentFormName;

  /// No description provided for @documentFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Insurance Policy 2025'**
  String get documentFormNameHint;

  /// No description provided for @documentFormCategory.
  ///
  /// In en, this message translates to:
  /// **'Category *'**
  String get documentFormCategory;

  /// No description provided for @documentFormCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get documentFormCategoryHint;

  /// No description provided for @documentFormCategorySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get documentFormCategorySheetTitle;

  /// No description provided for @documentFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get documentFormNotes;

  /// No description provided for @documentFormNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get documentFormNotesHint;

  /// No description provided for @documentFormExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get documentFormExpiryDate;

  /// No description provided for @documentFormFileSection.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get documentFormFileSection;

  /// No description provided for @documentFormAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add file'**
  String get documentFormAddFile;

  /// No description provided for @documentFormReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get documentFormReplaceFile;

  /// No description provided for @documentFormDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get documentFormDeleteButton;

  /// No description provided for @documentFormDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get documentFormDeleteTitle;

  /// No description provided for @documentConfirmReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace linked file?'**
  String get documentConfirmReplaceTitle;

  /// No description provided for @documentConfirmReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'These records use this file. Replacing it may change their attachments. The records and amounts will stay the same.'**
  String get documentConfirmReplaceBody;

  /// No description provided for @documentConfirmDeleteLinks.
  ///
  /// In en, this message translates to:
  /// **'The file will also be removed from these records. The records and amounts will stay the same.'**
  String get documentConfirmDeleteLinks;

  /// No description provided for @documentConfirmExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get documentConfirmExpense;

  /// No description provided for @documentConfirmFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel log'**
  String get documentConfirmFuel;

  /// No description provided for @documentConfirmUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Record details unavailable'**
  String get documentConfirmUnavailable;

  /// No description provided for @documentConfirmError.
  ///
  /// In en, this message translates to:
  /// **'Could not check linked records. Reopen the document and try again.'**
  String get documentConfirmError;

  /// No description provided for @documentFormDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the document and its file. This cannot be undone.'**
  String get documentFormDeleteBody;

  /// No description provided for @documentFormFileRequired.
  ///
  /// In en, this message translates to:
  /// **'Please attach a file'**
  String get documentFormFileRequired;

  /// No description provided for @documentFormCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera or photo access was denied. You can save without a file.'**
  String get documentFormCameraDenied;

  /// No description provided for @documentFormCameraOption.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get documentFormCameraOption;

  /// No description provided for @documentFormGalleryOption.
  ///
  /// In en, this message translates to:
  /// **'Photo library'**
  String get documentFormGalleryOption;

  /// No description provided for @documentFormPdfOption.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get documentFormPdfOption;

  /// No description provided for @documentFormPickError.
  ///
  /// In en, this message translates to:
  /// **'Could not pick file. Try again.'**
  String get documentFormPickError;

  /// No description provided for @documentFormNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to store documents.'**
  String get documentFormNoActiveVehicleBody;

  /// No description provided for @documentFormNotFound.
  ///
  /// In en, this message translates to:
  /// **'Document not found'**
  String get documentFormNotFound;

  /// No description provided for @documentFormNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get documentFormNotFoundBody;

  /// No description provided for @documentFormAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get documentFormAttachFile;

  /// No description provided for @documentFormReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get documentFormReplace;

  /// No description provided for @documentViewerTitle.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get documentViewerTitle;

  /// No description provided for @documentViewerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Document not found'**
  String get documentViewerNotFound;

  /// No description provided for @documentViewerNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This document could not be loaded.'**
  String get documentViewerNotFoundBody;

  /// No description provided for @documentViewerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get documentViewerEdit;

  /// No description provided for @documentViewerNoFile.
  ///
  /// In en, this message translates to:
  /// **'No file'**
  String get documentViewerNoFile;

  /// No description provided for @documentViewerNoFileBody.
  ///
  /// In en, this message translates to:
  /// **'This document has no file attached.'**
  String get documentViewerNoFileBody;

  /// No description provided for @documentViewerRemote.
  ///
  /// In en, this message translates to:
  /// **'Cloud document'**
  String get documentViewerRemote;

  /// No description provided for @documentViewerRemoteBody.
  ///
  /// In en, this message translates to:
  /// **'This file is stored in the cloud and will sync when online.'**
  String get documentViewerRemoteBody;

  /// No description provided for @documentInfoCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get documentInfoCategory;

  /// No description provided for @documentInfoAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get documentInfoAdded;

  /// No description provided for @documentInfoNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get documentInfoNotes;

  /// No description provided for @documentInfoStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get documentInfoStatus;

  /// No description provided for @documentStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get documentStatusSynced;

  /// No description provided for @documentStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get documentStatusQueued;

  /// No description provided for @documentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Document not found'**
  String get documentNotFound;

  /// No description provided for @partsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get partsTitle;

  /// No description provided for @partsAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get partsAddTooltip;

  /// No description provided for @partsNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get partsNoActiveVehicle;

  /// No description provided for @partsNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to keep a parts catalog for it.'**
  String get partsNoActiveVehicleBody;

  /// No description provided for @partsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load parts'**
  String get partsLoadError;

  /// No description provided for @partsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No parts yet'**
  String get partsEmptyTitle;

  /// No description provided for @partsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add parts for {vehicleName}. Assign them when you log a service or an expense.'**
  String partsEmptyBody(Object vehicleName);

  /// No description provided for @partsAddPart.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get partsAddPart;

  /// No description provided for @partFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Part'**
  String get partFormEditTitle;

  /// No description provided for @partFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Part'**
  String get partFormAddTitle;

  /// No description provided for @partFormName.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get partFormName;

  /// No description provided for @partFormNameHint.
  ///
  /// In en, this message translates to:
  /// **'Oil filter'**
  String get partFormNameHint;

  /// No description provided for @partFormBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get partFormBrand;

  /// No description provided for @partFormBrandHint.
  ///
  /// In en, this message translates to:
  /// **'Bosch'**
  String get partFormBrandHint;

  /// No description provided for @partFormPartNumber.
  ///
  /// In en, this message translates to:
  /// **'Part number'**
  String get partFormPartNumber;

  /// No description provided for @partFormPartNumberHint.
  ///
  /// In en, this message translates to:
  /// **'OF-1234'**
  String get partFormPartNumberHint;

  /// No description provided for @partFormNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get partFormNotes;

  /// No description provided for @partFormNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Size, source, or fitment'**
  String get partFormNotesHint;

  /// No description provided for @partDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That part is already in this vehicle'**
  String get partDuplicate;

  /// No description provided for @partNotFound.
  ///
  /// In en, this message translates to:
  /// **'Part not found'**
  String get partNotFound;

  /// No description provided for @partNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get partNameRequired;

  /// No description provided for @partNameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be {max} characters or fewer'**
  String partNameMaxLength(Object max);

  /// No description provided for @partBrandMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Brand must be {max} characters or fewer'**
  String partBrandMaxLength(Object max);

  /// No description provided for @partNumberMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Part number must be {max} characters or fewer'**
  String partNumberMaxLength(Object max);

  /// No description provided for @partNotesMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Notes must be {max} characters or fewer'**
  String partNotesMaxLength(Object max);

  /// No description provided for @fuelLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Refuel'**
  String get fuelLogsTitle;

  /// No description provided for @fuelLogsTypesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fuel Types'**
  String get fuelLogsTypesTooltip;

  /// No description provided for @fuelLogsAddChargeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add a charge'**
  String get fuelLogsAddChargeTooltip;

  /// No description provided for @fuelLogsAddRefuelTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add a refill'**
  String get fuelLogsAddRefuelTooltip;

  /// No description provided for @fuelLogsNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get fuelLogsNoActiveVehicle;

  /// No description provided for @fuelLogsNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to log fuel or charging.'**
  String get fuelLogsNoActiveVehicleBody;

  /// No description provided for @fuelLogsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load {title}'**
  String fuelLogsLoadError(Object title);

  /// No description provided for @fuelLogsEmptyTitleCharges.
  ///
  /// In en, this message translates to:
  /// **'No charges yet'**
  String get fuelLogsEmptyTitleCharges;

  /// No description provided for @fuelLogsEmptyTitleRefuels.
  ///
  /// In en, this message translates to:
  /// **'No refuels yet'**
  String get fuelLogsEmptyTitleRefuels;

  /// No description provided for @fuelLogsEmptyBodyCharges.
  ///
  /// In en, this message translates to:
  /// **'Log charging for {vehicleName}.'**
  String fuelLogsEmptyBodyCharges(Object vehicleName);

  /// No description provided for @fuelLogsEmptyBodyRefuels.
  ///
  /// In en, this message translates to:
  /// **'Log a refill for {vehicleName}.'**
  String fuelLogsEmptyBodyRefuels(Object vehicleName);

  /// No description provided for @fuelLogsNoMatching.
  ///
  /// In en, this message translates to:
  /// **'No matching logs'**
  String get fuelLogsNoMatching;

  /// No description provided for @fuelLogsNoMatchingBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different fuel type or date filter.'**
  String get fuelLogsNoMatchingBody;

  /// No description provided for @fuelLogsAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get fuelLogsAllTypes;

  /// No description provided for @fuelLogsAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get fuelLogsAllDates;

  /// No description provided for @fuelLogsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get fuelLogsThisMonth;

  /// No description provided for @fuelLogDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Refuel details'**
  String get fuelLogDetailTitle;

  /// No description provided for @fuelLogDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Refuel log not found'**
  String get fuelLogDetailNotFound;

  /// No description provided for @fuelLogDetailNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This log is no longer available.'**
  String get fuelLogDetailNotFoundBody;

  /// No description provided for @fuelLogDetailAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fuelLogDetailAmount;

  /// No description provided for @fuelLogDetailCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get fuelLogDetailCost;

  /// No description provided for @fuelLogFormTypeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get fuelLogFormTypeSheetTitle;

  /// No description provided for @fuelLogFormAddFuelType.
  ///
  /// In en, this message translates to:
  /// **'Add fuel type'**
  String get fuelLogFormAddFuelType;

  /// No description provided for @fuelLogFormTypesLink.
  ///
  /// In en, this message translates to:
  /// **'Fuel Types'**
  String get fuelLogFormTypesLink;

  /// No description provided for @fuelLogFormDate.
  ///
  /// In en, this message translates to:
  /// **'Date *'**
  String get fuelLogFormDate;

  /// No description provided for @fuelLogFormFuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel Type *'**
  String get fuelLogFormFuelType;

  /// No description provided for @fuelLogFormFuelTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Add a fuel type'**
  String get fuelLogFormFuelTypeHint;

  /// No description provided for @fuelLogFormSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get fuelLogFormSelect;

  /// No description provided for @fuelLogFormAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get fuelLogFormAmount;

  /// No description provided for @fuelLogFormCost.
  ///
  /// In en, this message translates to:
  /// **'Cost *'**
  String get fuelLogFormCost;

  /// No description provided for @fuelBatteryRange.
  ///
  /// In en, this message translates to:
  /// **'Battery level'**
  String get fuelBatteryRange;

  /// No description provided for @fuelBatteryRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the handles to set the levels before and after charging.'**
  String get fuelBatteryRangeHint;

  /// No description provided for @fuelBatteryLevelError.
  ///
  /// In en, this message translates to:
  /// **'Select the battery levels before and after charging.'**
  String get fuelBatteryLevelError;

  /// No description provided for @fuelLogFormOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get fuelLogFormOdometer;

  /// No description provided for @fuelLogFormOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get fuelLogFormOdometerHint;

  /// No description provided for @fuelTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fuel Types'**
  String get fuelTypesTitle;

  /// No description provided for @fuelTypesAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add a fuel type'**
  String get fuelTypesAddTooltip;

  /// No description provided for @fuelTypesNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get fuelTypesNoActiveVehicle;

  /// No description provided for @fuelTypesNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to keep a fuel type catalog.'**
  String get fuelTypesNoActiveVehicleBody;

  /// No description provided for @fuelTypesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load fuel types'**
  String get fuelTypesLoadError;

  /// No description provided for @fuelTypesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No fuel types yet'**
  String get fuelTypesEmptyTitle;

  /// No description provided for @fuelTypesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add petrol, diesel, electricity, or your own names.'**
  String get fuelTypesEmptyBody;

  /// No description provided for @fuelTypesAddFuelType.
  ///
  /// In en, this message translates to:
  /// **'Add fuel type'**
  String get fuelTypesAddFuelType;

  /// No description provided for @fuelTypesNoMatching.
  ///
  /// In en, this message translates to:
  /// **'No matching types'**
  String get fuelTypesNoMatching;

  /// No description provided for @fuelTypesNoMatchingBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different filter or add a type.'**
  String get fuelTypesNoMatchingBody;

  /// No description provided for @fuelTypesAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fuelTypesAll;

  /// No description provided for @fuelTypesLiquid.
  ///
  /// In en, this message translates to:
  /// **'Liquid'**
  String get fuelTypesLiquid;

  /// No description provided for @fuelTypesElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get fuelTypesElectric;

  /// No description provided for @fuelTypeFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Fuel Type'**
  String get fuelTypeFormEditTitle;

  /// No description provided for @fuelTypeFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Fuel Type'**
  String get fuelTypeFormAddTitle;

  /// No description provided for @fuelTypeFormName.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get fuelTypeFormName;

  /// No description provided for @fuelTypeFormNameHintElectric.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get fuelTypeFormNameHintElectric;

  /// No description provided for @fuelTypeFormNameHintPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get fuelTypeFormNameHintPetrol;

  /// No description provided for @fuelTypeFormKind.
  ///
  /// In en, this message translates to:
  /// **'Kind *'**
  String get fuelTypeFormKind;

  /// No description provided for @fuelTypeFormUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit *'**
  String get fuelTypeFormUnit;

  /// No description provided for @fuelTypeDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That fuel type is already in your catalog'**
  String get fuelTypeDuplicate;

  /// No description provided for @fuelTypeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Fuel type not found'**
  String get fuelTypeNotFound;

  /// No description provided for @fuelLogNotFound.
  ///
  /// In en, this message translates to:
  /// **'Log not found'**
  String get fuelLogNotFound;

  /// No description provided for @fuelTypeMismatch.
  ///
  /// In en, this message translates to:
  /// **'That fuel type does not match this vehicle'**
  String get fuelTypeMismatch;

  /// No description provided for @fuelNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get fuelNameRequired;

  /// No description provided for @fuelNameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be {max} characters or fewer'**
  String fuelNameMaxLength(Object max);

  /// No description provided for @fuelUnitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid unit'**
  String get fuelUnitInvalid;

  /// No description provided for @fuelDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Date is required'**
  String get fuelDateRequired;

  /// No description provided for @fuelDateTooFuture.
  ///
  /// In en, this message translates to:
  /// **'Date cannot be in the future'**
  String get fuelDateTooFuture;

  /// No description provided for @fuelTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Fuel type is required'**
  String get fuelTypeRequired;

  /// No description provided for @fuelAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get fuelAmountRequired;

  /// No description provided for @fuelAmountTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0'**
  String get fuelAmountTooSmall;

  /// No description provided for @fuelAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Amount is too large'**
  String get fuelAmountTooLarge;

  /// No description provided for @fuelCostRequired.
  ///
  /// In en, this message translates to:
  /// **'Cost is required'**
  String get fuelCostRequired;

  /// No description provided for @fuelCostInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid cost'**
  String get fuelCostInvalid;

  /// No description provided for @fuelCostTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Cost is too large'**
  String get fuelCostTooLarge;

  /// No description provided for @fuelKindLiquid.
  ///
  /// In en, this message translates to:
  /// **'Liquid'**
  String get fuelKindLiquid;

  /// No description provided for @fuelKindElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get fuelKindElectric;

  /// No description provided for @fuelLogRefuel.
  ///
  /// In en, this message translates to:
  /// **'Refuel'**
  String get fuelLogRefuel;

  /// No description provided for @fuelLogCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get fuelLogCharge;

  /// No description provided for @fuelLogAddRefuel.
  ///
  /// In en, this message translates to:
  /// **'Add Refuel'**
  String get fuelLogAddRefuel;

  /// No description provided for @fuelLogAddCharge.
  ///
  /// In en, this message translates to:
  /// **'Add Charge'**
  String get fuelLogAddCharge;

  /// No description provided for @fuelLogEditRefuel.
  ///
  /// In en, this message translates to:
  /// **'Edit Refuel'**
  String get fuelLogEditRefuel;

  /// No description provided for @fuelLogEditCharge.
  ///
  /// In en, this message translates to:
  /// **'Edit Charge'**
  String get fuelLogEditCharge;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsManageVehicles.
  ///
  /// In en, this message translates to:
  /// **'Manage vehicles'**
  String get settingsManageVehicles;

  /// No description provided for @settingsDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get settingsDocuments;

  /// No description provided for @settingsLocalization.
  ///
  /// In en, this message translates to:
  /// **'Localization'**
  String get settingsLocalization;

  /// No description provided for @settingsUnitFormat.
  ///
  /// In en, this message translates to:
  /// **'Unit and Format'**
  String get settingsUnitFormat;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearanceTheme;

  /// No description provided for @appearanceSystemHint.
  ///
  /// In en, this message translates to:
  /// **'System follows your device\'s light or dark setting.'**
  String get appearanceSystemHint;

  /// No description provided for @settingsRemindersSummary.
  ///
  /// In en, this message translates to:
  /// **'{days} days · {distance}'**
  String settingsRemindersSummary(Object days, Object distance);

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get settingsSignOutConfirmTitle;

  /// No description provided for @settingsSignOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes will sync first. Then all app data, cached files, and preferences will be removed from this device. You can download synced records after signing in again. Local-only Notes will be permanently deleted.'**
  String get settingsSignOutConfirmBody;

  /// No description provided for @settingsSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out. Try again.'**
  String get settingsSignOutFailed;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @helpReplayTour.
  ///
  /// In en, this message translates to:
  /// **'Replay tour'**
  String get helpReplayTour;

  /// No description provided for @helpReplayTourBody.
  ///
  /// In en, this message translates to:
  /// **'Walk through the main areas again.'**
  String get helpReplayTourBody;

  /// No description provided for @tourOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Show me around?'**
  String get tourOfferTitle;

  /// No description provided for @tourOfferBody.
  ///
  /// In en, this message translates to:
  /// **'A quick tour of your garage, maintenance, expenses, and settings.'**
  String get tourOfferBody;

  /// No description provided for @tourShowMe.
  ///
  /// In en, this message translates to:
  /// **'Show me around'**
  String get tourShowMe;

  /// No description provided for @tourNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get tourNotNow;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tourDone;

  /// No description provided for @tourStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String tourStepOf(int current, int total);

  /// No description provided for @tourVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your active vehicle'**
  String get tourVehicleTitle;

  /// No description provided for @tourVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'This card is your active vehicle. Open your garage from the top bar to switch vehicles or add another.'**
  String get tourVehicleBody;

  /// No description provided for @tourVehicleEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No vehicle yet. Add your first vehicle to start tracking maintenance and expenses.'**
  String get tourVehicleEmptyBody;

  /// No description provided for @tourVehicleDriverBody.
  ///
  /// In en, this message translates to:
  /// **'Your assigned vehicles appear here. Your fleet admin manages assignments.'**
  String get tourVehicleDriverBody;

  /// No description provided for @tourVehicleDriverEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No vehicle is assigned yet. Your fleet admin assigns vehicles; maintenance and expenses appear after that.'**
  String get tourVehicleDriverEmptyBody;

  /// No description provided for @tourMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get tourMaintenanceTitle;

  /// No description provided for @tourMaintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'The Maintenance tab shows the plan and service history for the active vehicle.'**
  String get tourMaintenanceBody;

  /// No description provided for @tourExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get tourExpensesTitle;

  /// No description provided for @tourExpensesBody.
  ///
  /// In en, this message translates to:
  /// **'The Expenses tab tracks spending and totals for the active vehicle.'**
  String get tourExpensesBody;

  /// No description provided for @tourSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'More and settings'**
  String get tourSettingsTitle;

  /// No description provided for @tourSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Change preferences, check sync status, and replay this tour from Help.'**
  String get tourSettingsBody;

  /// No description provided for @settingsSyncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get settingsSyncStatusFailed;

  /// No description provided for @settingsSyncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get settingsSyncStatusSyncing;

  /// No description provided for @settingsSyncStatusJustSynced.
  ///
  /// In en, this message translates to:
  /// **'Just synced'**
  String get settingsSyncStatusJustSynced;

  /// No description provided for @settingsSyncStatusMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {minutes}m ago'**
  String settingsSyncStatusMinutesAgo(Object minutes);

  /// No description provided for @settingsSyncStatusHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {hours}h ago'**
  String settingsSyncStatusHoursAgo(Object hours);

  /// No description provided for @settingsSyncStatusDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {days}d ago'**
  String settingsSyncStatusDaysAgo(Object days);

  /// No description provided for @settingsSyncTapToSync.
  ///
  /// In en, this message translates to:
  /// **'Tap to sync your data'**
  String get settingsSyncTapToSync;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profilePhoto;

  /// No description provided for @profilePhotoTapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change photo'**
  String get profilePhotoTapToChange;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get profileNameHint;

  /// No description provided for @profileContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact Number'**
  String get profileContactPhone;

  /// No description provided for @profileContactPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get profileContactPhoneHint;

  /// No description provided for @profileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddress;

  /// No description provided for @profileAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get profileAddressHint;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileEmailVerified;

  /// No description provided for @profileEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get profileEmailNotVerified;

  /// No description provided for @profileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get profileMemberSince;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @profileCompleteBanner.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get profileCompleteBanner;

  /// No description provided for @profileCompleteBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get profileCompleteBannerAction;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get profileDeleteAccountTitle;

  /// No description provided for @profileDeleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm with a connected sign-in method to permanently delete your AutoX account and personal data. If you have a paid subscription, stop renewal in the store where you purchased it.'**
  String get profileDeleteAccountBody;

  /// No description provided for @profileDeleteAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get profileDeleteAccountPassword;

  /// No description provided for @profileDeleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get profileDeleteAccountSuccess;

  /// No description provided for @profileLicenseSection.
  ///
  /// In en, this message translates to:
  /// **'Driving License'**
  String get profileLicenseSection;

  /// No description provided for @profileLicensePhotos.
  ///
  /// In en, this message translates to:
  /// **'License Photos'**
  String get profileLicensePhotos;

  /// No description provided for @profileLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'License No'**
  String get profileLicenseNumber;

  /// No description provided for @profileLicenseNumberHint.
  ///
  /// In en, this message translates to:
  /// **'D1234567'**
  String get profileLicenseNumberHint;

  /// No description provided for @profileLicenseExpiry.
  ///
  /// In en, this message translates to:
  /// **'Valid Up To'**
  String get profileLicenseExpiry;

  /// No description provided for @profileLicenseExpiryHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get profileLicenseExpiryHint;

  /// No description provided for @profileLicenseFrontPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Front Photo'**
  String get profileLicenseFrontPhotoTitle;

  /// No description provided for @profileLicenseBackPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Back Photo'**
  String get profileLicenseBackPhotoTitle;

  /// No description provided for @profileLicensePlaceFront.
  ///
  /// In en, this message translates to:
  /// **'Align the front of your license within the frame'**
  String get profileLicensePlaceFront;

  /// No description provided for @profileLicensePlaceBack.
  ///
  /// In en, this message translates to:
  /// **'Align the back of your license within the frame'**
  String get profileLicensePlaceBack;

  /// No description provided for @profileLicenseProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing photo...'**
  String get profileLicenseProcessing;

  /// No description provided for @profileLicenseSave.
  ///
  /// In en, this message translates to:
  /// **'Save License'**
  String get profileLicenseSave;

  /// No description provided for @profileLicenseSaved.
  ///
  /// In en, this message translates to:
  /// **'License updated'**
  String get profileLicenseSaved;

  /// No description provided for @profileLicenseRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get profileLicenseRemovePhoto;

  /// No description provided for @profileLicenseNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get profileLicenseNotSet;

  /// No description provided for @profileLicenseNoLicense.
  ///
  /// In en, this message translates to:
  /// **'No license on file'**
  String get profileLicenseNoLicense;

  /// No description provided for @profileLicenseFrontSaved.
  ///
  /// In en, this message translates to:
  /// **'Front photo saved'**
  String get profileLicenseFrontSaved;

  /// No description provided for @profileLicenseBackSaved.
  ///
  /// In en, this message translates to:
  /// **'Back photo saved'**
  String get profileLicenseBackSaved;

  /// No description provided for @localizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Localization'**
  String get localizationTitle;

  /// No description provided for @localizationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get localizationLanguage;

  /// No description provided for @localizationHelper.
  ///
  /// In en, this message translates to:
  /// **'App copy stays in English for now. This stores your choice.'**
  String get localizationHelper;

  /// No description provided for @unitsFormatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit and Format'**
  String get unitsFormatsTitle;

  /// No description provided for @unitsFormatsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get unitsFormatsCurrency;

  /// No description provided for @unitsFormatsCurrencyHelper.
  ///
  /// In en, this message translates to:
  /// **'MMK shows whole kyat, and large amounts use K or M (25K, 23M).'**
  String get unitsFormatsCurrencyHelper;

  /// No description provided for @unitsFormatsLengthUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit of length'**
  String get unitsFormatsLengthUnit;

  /// No description provided for @unitsFormatsLengthUnitHelper.
  ///
  /// In en, this message translates to:
  /// **'Odometer, service intervals, and due odometer readings follow this unit.'**
  String get unitsFormatsLengthUnitHelper;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersBestTime.
  ///
  /// In en, this message translates to:
  /// **'Best time for notifications'**
  String get remindersBestTime;

  /// No description provided for @remindersTimeError.
  ///
  /// In en, this message translates to:
  /// **'Could not load or save the notification time.'**
  String get remindersTimeError;

  /// No description provided for @remindersIntro.
  ///
  /// In en, this message translates to:
  /// **'Each service reminder sends two notifications: one {days} before the due date, and one when it is due or the odometer is within {distance}.'**
  String remindersIntro(Object days, Object distance);

  /// No description provided for @remindersSoonDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days before due'**
  String get remindersSoonDaysLabel;

  /// No description provided for @remindersSoonDaysHelp.
  ///
  /// In en, this message translates to:
  /// **'An upcoming reminder fires this many days before a due date.'**
  String get remindersSoonDaysHelp;

  /// No description provided for @remindersSoonDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String remindersSoonDaysValue(Object days);

  /// No description provided for @remindersSoonDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance before due'**
  String get remindersSoonDistanceLabel;

  /// No description provided for @remindersSoonDistanceHelp.
  ///
  /// In en, this message translates to:
  /// **'You’ll get a reminder when the remaining distance reaches this limit or falls below it.'**
  String get remindersSoonDistanceHelp;

  /// No description provided for @remindersDocumentDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Document expiry'**
  String get remindersDocumentDaysLabel;

  /// No description provided for @remindersDocumentDaysHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose how early to receive alerts for dated vehicle documents and your driving license. Phone alerts follow your device notification settings.'**
  String get remindersDocumentDaysHelp;

  /// No description provided for @documentRemindLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get documentRemindLater;

  /// No description provided for @documentReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Remind me at {time}'**
  String documentReminderTime(Object time);

  /// No description provided for @documentReminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved for {date} at {time}'**
  String documentReminderSaved(Object date, Object time);

  /// No description provided for @documentReminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications in your device settings to receive reminders.'**
  String get documentReminderDenied;

  /// No description provided for @remindersDocumentSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not load or save the document expiry setting.'**
  String get remindersDocumentSaveError;

  /// No description provided for @remindersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get remindersReset;

  /// No description provided for @remindersEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email reminders'**
  String get remindersEmailTitle;

  /// No description provided for @remindersEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Get an email before a plan item is due, and again when it is due.'**
  String get remindersEmailBody;

  /// No description provided for @remindersEmailTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}.'**
  String remindersEmailTo(String email);

  /// No description provided for @remindersEmailLeadLabel.
  ///
  /// In en, this message translates to:
  /// **'Email lead time'**
  String get remindersEmailLeadLabel;

  /// No description provided for @remindersEmailLeadHelp.
  ///
  /// In en, this message translates to:
  /// **'Send the email this many days before the due date.'**
  String get remindersEmailLeadHelp;

  /// No description provided for @remindersEmailNeedsVerification.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address to turn on email reminders.'**
  String get remindersEmailNeedsVerification;

  /// No description provided for @remindersEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Add and verify an email address to use email reminders.'**
  String get remindersEmailUnavailable;

  /// No description provided for @remindersEmailVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get remindersEmailVerify;

  /// No description provided for @remindersEmailSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save email reminder settings.'**
  String get remindersEmailSaveError;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMyanmar.
  ///
  /// In en, this message translates to:
  /// **'Myanmar'**
  String get languageMyanmar;

  /// No description provided for @currencyUSD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar (USD)'**
  String get currencyUSD;

  /// No description provided for @currencyMMK.
  ///
  /// In en, this message translates to:
  /// **'Myanmar Kyat (MMK)'**
  String get currencyMMK;

  /// No description provided for @unitMilesShort.
  ///
  /// In en, this message translates to:
  /// **'mi'**
  String get unitMilesShort;

  /// No description provided for @unitKilometersShort.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKilometersShort;

  /// No description provided for @unitMilesFull.
  ///
  /// In en, this message translates to:
  /// **'Miles'**
  String get unitMilesFull;

  /// No description provided for @unitKilometersFull.
  ///
  /// In en, this message translates to:
  /// **'Kilometers'**
  String get unitKilometersFull;

  /// No description provided for @notificationsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification details'**
  String get notificationsDetailTitle;

  /// No description provided for @notificationsDetailVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get notificationsDetailVehicle;

  /// No description provided for @notificationsDetailDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get notificationsDetailDueDate;

  /// No description provided for @notificationsDetailDueMileage.
  ///
  /// In en, this message translates to:
  /// **'Due odometer'**
  String get notificationsDetailDueMileage;

  /// No description provided for @notificationsDetailReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get notificationsDetailReceived;

  /// No description provided for @notificationsDetailEstimatedRefuel.
  ///
  /// In en, this message translates to:
  /// **'Estimated refill date'**
  String get notificationsDetailEstimatedRefuel;

  /// No description provided for @notificationsDetailReminderDate.
  ///
  /// In en, this message translates to:
  /// **'Reminder date'**
  String get notificationsDetailReminderDate;

  /// No description provided for @notificationsAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get notificationsAttentionTitle;

  /// No description provided for @notificationsAttentionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention right now.'**
  String get notificationsAttentionEmpty;

  /// No description provided for @notificationsRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent alerts'**
  String get notificationsRecentTitle;

  /// No description provided for @notificationsDocumentUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get notificationsDocumentUpcoming;

  /// No description provided for @notificationsDocumentDue.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get notificationsDocumentDue;

  /// No description provided for @notificationsDocumentExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get notificationsDocumentExpired;

  /// No description provided for @notificationsDocumentDeadline.
  ///
  /// In en, this message translates to:
  /// **'Document expiry'**
  String get notificationsDocumentDeadline;

  /// No description provided for @vehicleRecapTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly vehicle recap'**
  String get vehicleRecapTitle;

  /// No description provided for @vehicleRecapReady.
  ///
  /// In en, this message translates to:
  /// **'Your monthly vehicle recap is ready.'**
  String get vehicleRecapReady;

  /// No description provided for @vehicleRecapSpent.
  ///
  /// In en, this message translates to:
  /// **'Logged spending'**
  String get vehicleRecapSpent;

  /// No description provided for @vehicleRecapReading.
  ///
  /// In en, this message translates to:
  /// **'Latest odometer reading'**
  String get vehicleRecapReading;

  /// No description provided for @vehicleRecapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vehicle activity for this month'**
  String get vehicleRecapEmpty;

  /// No description provided for @vehicleRecapPhone.
  ///
  /// In en, this message translates to:
  /// **'Monthly recap notification'**
  String get vehicleRecapPhone;

  /// No description provided for @estimatedRefuelPhone.
  ///
  /// In en, this message translates to:
  /// **'Estimated refueling notification'**
  String get estimatedRefuelPhone;

  /// No description provided for @odometerAlertPhone.
  ///
  /// In en, this message translates to:
  /// **'Odometer updating notification'**
  String get odometerAlertPhone;

  /// No description provided for @vehicleAlertSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not save notification settings.'**
  String get vehicleAlertSettingsError;

  /// No description provided for @estimatedRefuelTitle.
  ///
  /// In en, this message translates to:
  /// **'You may be due for a refill'**
  String get estimatedRefuelTitle;

  /// No description provided for @estimatedRefuelBody.
  ///
  /// In en, this message translates to:
  /// **'Already refueled? Log it in AutoX.'**
  String get estimatedRefuelBody;

  /// No description provided for @odometerAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Update odometer'**
  String get odometerAlertTitle;

  /// No description provided for @odometerAlertBody.
  ///
  /// In en, this message translates to:
  /// **'Add a fresh reading for more accurate maintenance reminders.'**
  String get odometerAlertBody;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications'**
  String get notificationsLoadError;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Due reminders will show up here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get notificationsMarkDone;

  /// No description provided for @notificationsDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get notificationsDismiss;

  /// No description provided for @notificationsRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get notificationsRestore;

  /// No description provided for @notificationsReminderUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming maintenance'**
  String get notificationsReminderUpcomingTitle;

  /// No description provided for @notificationsReminderDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance due'**
  String get notificationsReminderDueTitle;

  /// No description provided for @notificationsReminderBodyDate.
  ///
  /// In en, this message translates to:
  /// **'{name} — due {date}'**
  String notificationsReminderBodyDate(Object date, Object name);

  /// No description provided for @notificationsReminderBodyMileage.
  ///
  /// In en, this message translates to:
  /// **'{name} — due at {mileage}'**
  String notificationsReminderBodyMileage(Object mileage, Object name);

  /// No description provided for @notificationsReminderBodyBoth.
  ///
  /// In en, this message translates to:
  /// **'{name} — due {date} · {mileage}'**
  String notificationsReminderBodyBoth(
    Object date,
    Object mileage,
    Object name,
  );

  /// No description provided for @insuranceTitle.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get insuranceTitle;

  /// No description provided for @insuranceNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get insuranceNoActiveVehicle;

  /// No description provided for @insuranceComingLater.
  ///
  /// In en, this message translates to:
  /// **'Insurance coming later'**
  String get insuranceComingLater;

  /// No description provided for @insuranceNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to keep policies against it.'**
  String get insuranceNoActiveVehicleBody;

  /// No description provided for @insuranceEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Policies for {vehicleName} will live here. For now, store insurance papers in Documents.'**
  String insuranceEmptyBody(Object vehicleName);

  /// No description provided for @vehicleDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'My Vehicle'**
  String get vehicleDetailTitle;

  /// No description provided for @vehicleDetailTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get vehicleDetailTabOverview;

  /// No description provided for @vehicleDetailTabMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get vehicleDetailTabMaintenance;

  /// No description provided for @vehicleDetailTabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get vehicleDetailTabDetails;

  /// No description provided for @vehicleDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found'**
  String get vehicleDetailNotFound;

  /// No description provided for @vehicleDetailNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been archived.'**
  String get vehicleDetailNotFoundBody;

  /// No description provided for @vehicleDetailSetActive.
  ///
  /// In en, this message translates to:
  /// **'Set as active'**
  String get vehicleDetailSetActive;

  /// No description provided for @vehicleDetailNextService.
  ///
  /// In en, this message translates to:
  /// **'Next Service'**
  String get vehicleDetailNextService;

  /// No description provided for @vehicleDetailNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No service plan'**
  String get vehicleDetailNoPlan;

  /// No description provided for @vehicleDetailHealth.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Health'**
  String get vehicleDetailHealth;

  /// No description provided for @vehicleDetailHealthGood.
  ///
  /// In en, this message translates to:
  /// **'All good'**
  String get vehicleDetailHealthGood;

  /// No description provided for @vehicleDetailHealthAttention.
  ///
  /// In en, this message translates to:
  /// **'Attention needed'**
  String get vehicleDetailHealthAttention;

  /// No description provided for @vehicleDetailTire.
  ///
  /// In en, this message translates to:
  /// **'Last tire service'**
  String get vehicleDetailTire;

  /// No description provided for @vehicleDetailNoTireService.
  ///
  /// In en, this message translates to:
  /// **'No tire service yet'**
  String get vehicleDetailNoTireService;

  /// No description provided for @vehicleDetailLicenseDue.
  ///
  /// In en, this message translates to:
  /// **'License Due'**
  String get vehicleDetailLicenseDue;

  /// No description provided for @vehicleDetailAddRegistration.
  ///
  /// In en, this message translates to:
  /// **'Add registration'**
  String get vehicleDetailAddRegistration;

  /// No description provided for @vehicleDetailExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get vehicleDetailExpired;

  /// No description provided for @vehicleDetailName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get vehicleDetailName;

  /// No description provided for @vehicleDetailYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get vehicleDetailYear;

  /// No description provided for @vehicleDetailMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get vehicleDetailMake;

  /// No description provided for @vehicleDetailModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get vehicleDetailModel;

  /// No description provided for @vehicleDetailPlate.
  ///
  /// In en, this message translates to:
  /// **'License Plate'**
  String get vehicleDetailPlate;

  /// No description provided for @vehicleDetailMileage.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get vehicleDetailMileage;

  /// No description provided for @vehicleDetailFuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get vehicleDetailFuelType;

  /// No description provided for @vehicleDetailColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get vehicleDetailColor;

  /// No description provided for @vehicleDetailPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get vehicleDetailPhoto;

  /// No description provided for @vehicleDetailPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get vehicleDetailPhotoAdded;

  /// No description provided for @vehicleDetailPhotoNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get vehicleDetailPhotoNone;

  /// No description provided for @carDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Car Detail'**
  String get carDetailTitle;

  /// No description provided for @carDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not found'**
  String get carDetailNotFound;

  /// No description provided for @carDetailNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This vehicle could not be loaded.'**
  String get carDetailNotFoundBody;

  /// No description provided for @carDetailIdentitySection.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Identity'**
  String get carDetailIdentitySection;

  /// No description provided for @carDetailVinPrefix.
  ///
  /// In en, this message translates to:
  /// **'VIN: '**
  String get carDetailVinPrefix;

  /// No description provided for @carDetailDocumentsSection.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get carDetailDocumentsSection;

  /// No description provided for @carDetailAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get carDetailAddDocument;

  /// No description provided for @carDetailNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get carDetailNoDocuments;

  /// No description provided for @carDetailNoDocumentsBody.
  ///
  /// In en, this message translates to:
  /// **'Add registration, insurance, or other documents.'**
  String get carDetailNoDocumentsBody;

  /// No description provided for @carDetailAddDocumentAction.
  ///
  /// In en, this message translates to:
  /// **'Add Document'**
  String get carDetailAddDocumentAction;

  /// No description provided for @carDetailQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get carDetailQuickActions;

  /// No description provided for @carDetailLogService.
  ///
  /// In en, this message translates to:
  /// **'Log Service'**
  String get carDetailLogService;

  /// No description provided for @carDetailLogFuel.
  ///
  /// In en, this message translates to:
  /// **'Log Fuel'**
  String get carDetailLogFuel;

  /// No description provided for @carDetailAddDocumentButton.
  ///
  /// In en, this message translates to:
  /// **'Add Document'**
  String get carDetailAddDocumentButton;

  /// No description provided for @userDetailProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get userDetailProfileTitle;

  /// No description provided for @userDetailMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Member Detail'**
  String get userDetailMemberTitle;

  /// No description provided for @userDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userDetailNotFound;

  /// No description provided for @userDetailTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get userDetailTakePhoto;

  /// No description provided for @userDetailChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get userDetailChooseGallery;

  /// No description provided for @userDetailUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload: {error}'**
  String userDetailUploadFailed(Object error);

  /// No description provided for @userDetailEditLicenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Driving License'**
  String get userDetailEditLicenseTitle;

  /// No description provided for @userDetailLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'License Number'**
  String get userDetailLicenseNumber;

  /// No description provided for @userDetailLicenseNumberHint.
  ///
  /// In en, this message translates to:
  /// **'D1234567'**
  String get userDetailLicenseNumberHint;

  /// No description provided for @userDetailIssuingCountry.
  ///
  /// In en, this message translates to:
  /// **'Issuing Country (ISO)'**
  String get userDetailIssuingCountry;

  /// No description provided for @userDetailIssuingCountryHint.
  ///
  /// In en, this message translates to:
  /// **'US'**
  String get userDetailIssuingCountryHint;

  /// No description provided for @userDetailExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date (YYYY-MM-DD)'**
  String get userDetailExpiryDate;

  /// No description provided for @userDetailExpiryDateHint.
  ///
  /// In en, this message translates to:
  /// **'2028-12-31'**
  String get userDetailExpiryDateHint;

  /// No description provided for @userDetailCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get userDetailCategories;

  /// No description provided for @userDetailCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'B, BE'**
  String get userDetailCategoriesHint;

  /// No description provided for @userDetailUploadLicensePhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload License Photo'**
  String get userDetailUploadLicensePhoto;

  /// No description provided for @userDetailDrivingLicenseSection.
  ///
  /// In en, this message translates to:
  /// **'Driving License'**
  String get userDetailDrivingLicenseSection;

  /// No description provided for @userDetailEditLicense.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get userDetailEditLicense;

  /// No description provided for @userDetailUploadLicense.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get userDetailUploadLicense;

  /// No description provided for @userDetailNoLicense.
  ///
  /// In en, this message translates to:
  /// **'No license uploaded'**
  String get userDetailNoLicense;

  /// No description provided for @userDetailUploadLicenseAction.
  ///
  /// In en, this message translates to:
  /// **'Upload License'**
  String get userDetailUploadLicenseAction;

  /// No description provided for @userDetailFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get userDetailFront;

  /// No description provided for @userDetailBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get userDetailBack;

  /// No description provided for @userDetailExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get userDetailExpires;

  /// No description provided for @userDetailNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get userDetailNumber;

  /// No description provided for @userDetailCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get userDetailCountry;

  /// No description provided for @userDetailLicenseValid.
  ///
  /// In en, this message translates to:
  /// **'License Valid'**
  String get userDetailLicenseValid;

  /// No description provided for @userDetailLicenseExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring Soon'**
  String get userDetailLicenseExpiringSoon;

  /// No description provided for @userDetailLicenseExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get userDetailLicenseExpired;

  /// No description provided for @userDetailLicenseNone.
  ///
  /// In en, this message translates to:
  /// **'No License'**
  String get userDetailLicenseNone;

  /// No description provided for @drawerUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get drawerUpdate;

  /// No description provided for @drawerQuickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get drawerQuickAccess;

  /// No description provided for @drawerFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get drawerFeatures;

  /// No description provided for @drawerStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get drawerStats;

  /// No description provided for @drawerFamilyFleet.
  ///
  /// In en, this message translates to:
  /// **'Additional'**
  String get drawerFamilyFleet;

  /// No description provided for @drawerSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get drawerSync;

  /// No description provided for @drawerDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get drawerDocuments;

  /// No description provided for @drawerParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get drawerParts;

  /// No description provided for @drawerMaintenancePlan.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Plan'**
  String get drawerMaintenancePlan;

  /// No description provided for @drawerInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get drawerInsurance;

  /// No description provided for @statsReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats Report'**
  String get statsReportTitle;

  /// No description provided for @drawerFleet.
  ///
  /// In en, this message translates to:
  /// **'Fleet'**
  String get drawerFleet;

  /// No description provided for @fuelStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Refuel Stats'**
  String get fuelStatsTitle;

  /// No description provided for @maintenanceStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Stats'**
  String get maintenanceStatsTitle;

  /// No description provided for @expenseStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Stats'**
  String get expenseStatsTitle;

  /// No description provided for @fleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet Mode'**
  String get fleetTitle;

  /// No description provided for @syncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Status'**
  String get syncStatusTitle;

  /// No description provided for @syncAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto Sync'**
  String get syncAutoSync;

  /// No description provided for @syncAutoSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically sync data when connected'**
  String get syncAutoSyncDescription;

  /// No description provided for @syncManualSync.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncManualSync;

  /// No description provided for @syncPendingItems.
  ///
  /// In en, this message translates to:
  /// **'Pending Changes'**
  String get syncPendingItems;

  /// No description provided for @syncPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String syncPendingCount(int count);

  /// No description provided for @syncParkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Rejected changes'**
  String get syncParkedTitle;

  /// No description provided for @syncParkedBody.
  ///
  /// In en, this message translates to:
  /// **'{count} changes rejected — upgrade to keep them syncing'**
  String syncParkedBody(Object count);

  /// No description provided for @syncNoPendingItems.
  ///
  /// In en, this message translates to:
  /// **'No pending changes'**
  String get syncNoPendingItems;

  /// No description provided for @syncPendingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load pending changes'**
  String get syncPendingLoadError;

  /// No description provided for @syncServiceRecords.
  ///
  /// In en, this message translates to:
  /// **'Service records'**
  String get syncServiceRecords;

  /// No description provided for @syncMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get syncMedia;

  /// No description provided for @syncRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get syncRecord;

  /// No description provided for @syncStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get syncStatusConnected;

  /// No description provided for @syncStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get syncStatusOffline;

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get syncLastSynced;

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get syncNever;

  /// No description provided for @syncHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How syncing works'**
  String get syncHowItWorks;

  /// No description provided for @syncHowItWorksDescription.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored locally first, then synced to the server when connected. Offline changes are queued and sent automatically.'**
  String get syncHowItWorksDescription;

  /// No description provided for @syncVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get syncVehicles;

  /// No description provided for @syncMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get syncMaintenance;

  /// No description provided for @syncExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get syncExpenses;

  /// No description provided for @syncDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get syncDocuments;

  /// No description provided for @syncParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get syncParts;

  /// No description provided for @syncFuelLogs.
  ///
  /// In en, this message translates to:
  /// **'Fuel Logs'**
  String get syncFuelLogs;

  /// No description provided for @syncOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get syncOther;

  /// No description provided for @refuelSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Refuel Logged!'**
  String get refuelSuccessTitle;

  /// No description provided for @chargeSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Charge Logged!'**
  String get chargeSuccessTitle;

  /// No description provided for @expenseSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Logged!'**
  String get expenseSuccessTitle;

  /// No description provided for @logSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. Sync will continue when a connection is available.'**
  String get logSuccessSubtitle;

  /// No description provided for @registerSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Logged!'**
  String get registerSuccessTitle;

  /// No description provided for @registerSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your maintenance record has been saved successfully.'**
  String get registerSuccessSubtitle;

  /// No description provided for @registerSuccessDetails.
  ///
  /// In en, this message translates to:
  /// **'Logged Details'**
  String get registerSuccessDetails;

  /// No description provided for @registerSuccessBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get registerSuccessBackHome;

  /// No description provided for @registerErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get registerErrorGeneric;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Capture ideas, checklists, and reminders in one place.'**
  String get notesEmptyBody;

  /// No description provided for @notesNewNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNewNote;

  /// No description provided for @notesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notes'**
  String get notesLoadError;

  /// No description provided for @noteFormAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteFormAddTitle;

  /// No description provided for @noteFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteFormEditTitle;

  /// No description provided for @noteFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteFormTitle;

  /// No description provided for @noteFormTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Note title (optional)'**
  String get noteFormTitleHint;

  /// No description provided for @noteFormBody.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteFormBody;

  /// No description provided for @noteFormBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing…'**
  String get noteFormBodyHint;

  /// No description provided for @noteUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get noteUntitled;

  /// No description provided for @noteEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Note cannot be empty'**
  String get noteEmptyError;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @noteUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get noteUndo;

  /// No description provided for @noteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get noteDelete;

  /// No description provided for @fleetHubModeSection.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get fleetHubModeSection;

  /// No description provided for @fleetModePersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get fleetModePersonalTitle;

  /// No description provided for @fleetModePersonalBody.
  ///
  /// In en, this message translates to:
  /// **'Your own vehicles and records'**
  String get fleetModePersonalBody;

  /// No description provided for @fleetModeFleetTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet mode'**
  String get fleetModeFleetTitle;

  /// No description provided for @fleetModeFleetBody.
  ///
  /// In en, this message translates to:
  /// **'Organization vehicles and operations'**
  String get fleetModeFleetBody;

  /// No description provided for @fleetModeDriverTitle.
  ///
  /// In en, this message translates to:
  /// **'Driver mode'**
  String get fleetModeDriverTitle;

  /// No description provided for @fleetModeDriverBody.
  ///
  /// In en, this message translates to:
  /// **'Your assigned vehicle and reports'**
  String get fleetModeDriverBody;

  /// No description provided for @fleetHubManageSection.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get fleetHubManageSection;

  /// No description provided for @fleetHubOrgManagement.
  ///
  /// In en, this message translates to:
  /// **'Organization management'**
  String get fleetHubOrgManagement;

  /// No description provided for @fleetHubAssignments.
  ///
  /// In en, this message translates to:
  /// **'Driver assignments'**
  String get fleetHubAssignments;

  /// No description provided for @fleetHubWarrantyTemplates.
  ///
  /// In en, this message translates to:
  /// **'Warranty templates'**
  String get fleetHubWarrantyTemplates;

  /// No description provided for @fleetNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'No fleet access'**
  String get fleetNoAccessTitle;

  /// No description provided for @fleetNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Your organization is not active, or you are not a member.'**
  String get fleetNoAccessBody;

  /// No description provided for @fleetHubOrgContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get fleetHubOrgContact;

  /// No description provided for @fleetRoleOrgAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get fleetRoleOrgAdmin;

  /// No description provided for @fleetRoleOrgManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get fleetRoleOrgManager;

  /// No description provided for @fleetRoleOrgMechanic.
  ///
  /// In en, this message translates to:
  /// **'Mechanic'**
  String get fleetRoleOrgMechanic;

  /// No description provided for @fleetRoleOrgDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get fleetRoleOrgDriver;

  /// No description provided for @fleetStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get fleetStatusActive;

  /// No description provided for @fleetStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get fleetStatusPending;

  /// No description provided for @fleetStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get fleetStatusSuspended;

  /// No description provided for @fleetStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get fleetStatusArchived;

  /// No description provided for @fleetOrgTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get fleetOrgTitle;

  /// No description provided for @fleetOrgMembersTab.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get fleetOrgMembersTab;

  /// No description provided for @fleetOrgVehiclesTab.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get fleetOrgVehiclesTab;

  /// No description provided for @fleetOrgWorkshopsTab.
  ///
  /// In en, this message translates to:
  /// **'Workshops'**
  String get fleetOrgWorkshopsTab;

  /// No description provided for @fleetOrgSettingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get fleetOrgSettingsTab;

  /// No description provided for @fleetOrgMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No members yet'**
  String get fleetOrgMembersEmpty;

  /// No description provided for @fleetOrgVehiclesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vehicles in this organization yet'**
  String get fleetOrgVehiclesEmpty;

  /// No description provided for @fleetOrgWorkshopsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No approved workshops yet'**
  String get fleetOrgWorkshopsEmpty;

  /// No description provided for @fleetOrgChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get fleetOrgChangeRole;

  /// No description provided for @fleetOrgRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get fleetOrgRemoveMember;

  /// No description provided for @fleetOrgRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this member?'**
  String get fleetOrgRemoveConfirmTitle;

  /// No description provided for @fleetOrgRemoveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They will lose access to this organization\'s fleet data.'**
  String get fleetOrgRemoveConfirmBody;

  /// No description provided for @fleetOrgNotPermitted.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this list'**
  String get fleetOrgNotPermitted;

  /// No description provided for @fleetOrgNotPermittedBody.
  ///
  /// In en, this message translates to:
  /// **'Ask an org admin or manager for access.'**
  String get fleetOrgNotPermittedBody;

  /// No description provided for @fleetOrgSettingsPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get fleetOrgSettingsPlan;

  /// No description provided for @fleetOrgSettingsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fleetOrgSettingsStatus;

  /// No description provided for @fleetOrgSettingsEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact email'**
  String get fleetOrgSettingsEmail;

  /// No description provided for @fleetOrgSettingsPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact phone'**
  String get fleetOrgSettingsPhone;

  /// No description provided for @fleetOrgSettingsReadonly.
  ///
  /// In en, this message translates to:
  /// **'Contact details are managed by AutoX admin.'**
  String get fleetOrgSettingsReadonly;

  /// No description provided for @fleetInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle inventory'**
  String get fleetInventoryTitle;

  /// No description provided for @fleetInventoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vehicles in this organization'**
  String get fleetInventoryEmpty;

  /// No description provided for @fleetInventoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle or import a CSV to get started.'**
  String get fleetInventoryEmptyBody;

  /// No description provided for @fleetInventoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get fleetInventoryAdd;

  /// No description provided for @fleetInventoryImport.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get fleetInventoryImport;

  /// No description provided for @fleetInventoryUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get fleetInventoryUnassigned;

  /// No description provided for @fleetInventoryImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import vehicles'**
  String get fleetInventoryImportTitle;

  /// No description provided for @fleetInventoryImportBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a CSV with name, make, model, year, plate, vin, fuel_type columns.'**
  String get fleetInventoryImportBody;

  /// No description provided for @fleetInventoryImportStarted.
  ///
  /// In en, this message translates to:
  /// **'Import started for {count} rows'**
  String fleetInventoryImportStarted(Object count);

  /// No description provided for @fleetInventoryImportResult.
  ///
  /// In en, this message translates to:
  /// **'Import finished: {success} added, {failed} failed'**
  String fleetInventoryImportResult(Object failed, Object success);

  /// No description provided for @fleetInventoryImportPending.
  ///
  /// In en, this message translates to:
  /// **'Import is still processing...'**
  String get fleetInventoryImportPending;

  /// No description provided for @fleetVehicleDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get fleetVehicleDetailTitle;

  /// No description provided for @fleetVehicleStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fleetVehicleStatus;

  /// No description provided for @fleetVehicleTemplate.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle'**
  String get fleetVehicleTemplate;

  /// No description provided for @fleetVehicleRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue label'**
  String get fleetVehicleRevenue;

  /// No description provided for @fleetVehicleDriver.
  ///
  /// In en, this message translates to:
  /// **'Assigned driver'**
  String get fleetVehicleDriver;

  /// No description provided for @fleetVehicleTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer to buyer'**
  String get fleetVehicleTransfer;

  /// No description provided for @fleetVehicleTransferHint.
  ///
  /// In en, this message translates to:
  /// **'Showroom vehicles in reserved status only.'**
  String get fleetVehicleTransferHint;

  /// No description provided for @fleetTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer to buyer'**
  String get fleetTransferTitle;

  /// No description provided for @fleetTransferBuyerEmail.
  ///
  /// In en, this message translates to:
  /// **'Buyer email *'**
  String get fleetTransferBuyerEmail;

  /// No description provided for @fleetTransferSaleDate.
  ///
  /// In en, this message translates to:
  /// **'Sale date *'**
  String get fleetTransferSaleDate;

  /// No description provided for @fleetTransferMileage.
  ///
  /// In en, this message translates to:
  /// **'Current odometer (km) *'**
  String get fleetTransferMileage;

  /// No description provided for @fleetTransferWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty template'**
  String get fleetTransferWarranty;

  /// No description provided for @fleetTransferNoWarranty.
  ///
  /// In en, this message translates to:
  /// **'No warranty'**
  String get fleetTransferNoWarranty;

  /// No description provided for @fleetTransferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm transfer'**
  String get fleetTransferConfirm;

  /// No description provided for @fleetTransferSuccess.
  ///
  /// In en, this message translates to:
  /// **'Vehicle transferred to the buyer'**
  String get fleetTransferSuccess;

  /// No description provided for @fleetTransferReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Transfer {name} to {email}?'**
  String fleetTransferReviewBody(Object email, Object name);

  /// No description provided for @fleetVehicleFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Add fleet vehicle'**
  String get fleetVehicleFormTitle;

  /// No description provided for @fleetVehicleLifecycle.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle template *'**
  String get fleetVehicleLifecycle;

  /// No description provided for @fleetVehicleLifecycleShowroom.
  ///
  /// In en, this message translates to:
  /// **'Showroom'**
  String get fleetVehicleLifecycleShowroom;

  /// No description provided for @fleetVehicleLifecycleTaxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi fleet'**
  String get fleetVehicleLifecycleTaxi;

  /// No description provided for @fleetVehicleLifecycleRental.
  ///
  /// In en, this message translates to:
  /// **'Rental'**
  String get fleetVehicleLifecycleRental;

  /// No description provided for @fleetVehicleLifecycleCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get fleetVehicleLifecycleCommercial;

  /// No description provided for @fleetVehicleRevenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue label'**
  String get fleetVehicleRevenueLabel;

  /// No description provided for @fleetVehicleAdded.
  ///
  /// In en, this message translates to:
  /// **'Vehicle added'**
  String get fleetVehicleAdded;

  /// No description provided for @fleetWorkOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get fleetWorkOrdersTitle;

  /// No description provided for @fleetWorkOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No work orders yet'**
  String get fleetWorkOrdersEmpty;

  /// No description provided for @fleetWorkOrdersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Drivers report issues here; they appear for review.'**
  String get fleetWorkOrdersEmptyBody;

  /// No description provided for @fleetWoFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get fleetWoFilterAll;

  /// No description provided for @fleetWoStatusReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get fleetWoStatusReported;

  /// No description provided for @fleetWoStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get fleetWoStatusInProgress;

  /// No description provided for @fleetWoStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get fleetWoStatusCancelled;

  /// No description provided for @fleetIssueSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get fleetIssueSeverity;

  /// No description provided for @fleetIssueOtherRepair.
  ///
  /// In en, this message translates to:
  /// **'Other repair'**
  String get fleetIssueOtherRepair;

  /// No description provided for @fleetIssueBreakdownHint.
  ///
  /// In en, this message translates to:
  /// **'A breakdown opens an incident review and a linked repair.'**
  String get fleetIssueBreakdownHint;

  /// No description provided for @fleetIssueBreakdownSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Breakdown reported and repair opened.'**
  String get fleetIssueBreakdownSubmitted;

  /// No description provided for @fleetIssueLinkedRepairs.
  ///
  /// In en, this message translates to:
  /// **'Linked repairs'**
  String get fleetIssueLinkedRepairs;

  /// No description provided for @fleetIssueRepairNote.
  ///
  /// In en, this message translates to:
  /// **'Incident review and repairs are tracked separately.'**
  String get fleetIssueRepairNote;

  /// No description provided for @fleetWoStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get fleetWoStatusCompleted;

  /// No description provided for @fleetUrgencyLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get fleetUrgencyLow;

  /// No description provided for @fleetUrgencyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get fleetUrgencyMedium;

  /// No description provided for @fleetUrgencyHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get fleetUrgencyHigh;

  /// No description provided for @fleetUrgencyCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get fleetUrgencyCritical;

  /// No description provided for @fleetWoDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Work order'**
  String get fleetWoDetailTitle;

  /// No description provided for @fleetWoStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get fleetWoStart;

  /// No description provided for @fleetWoResolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get fleetWoResolve;

  /// No description provided for @fleetWoResolutionNotes.
  ///
  /// In en, this message translates to:
  /// **'Resolution notes'**
  String get fleetWoResolutionNotes;

  /// No description provided for @fleetWoResolutionNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What fixed it?'**
  String get fleetWoResolutionNotesHint;

  /// No description provided for @fleetWoOdometerKm.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get fleetWoOdometerKm;

  /// No description provided for @fleetWoReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report issue'**
  String get fleetWoReportTitle;

  /// No description provided for @fleetWoIssueType.
  ///
  /// In en, this message translates to:
  /// **'Issue type'**
  String get fleetWoIssueType;

  /// No description provided for @fleetWoDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fleetWoDescription;

  /// No description provided for @fleetWoDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem (at least 10 characters)'**
  String get fleetWoDescriptionHint;

  /// No description provided for @fleetWoUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get fleetWoUrgency;

  /// No description provided for @fleetWoReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get fleetWoReportSubmit;

  /// No description provided for @fleetWoReported.
  ///
  /// In en, this message translates to:
  /// **'Issue reported'**
  String get fleetWoReported;

  /// No description provided for @fleetIssueBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get fleetIssueBreakdown;

  /// No description provided for @fleetIssueAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get fleetIssueAccident;

  /// No description provided for @fleetIssueWearTear.
  ///
  /// In en, this message translates to:
  /// **'Wear and tear'**
  String get fleetIssueWearTear;

  /// No description provided for @fleetIssueScheduledService.
  ///
  /// In en, this message translates to:
  /// **'Scheduled service'**
  String get fleetIssueScheduledService;

  /// No description provided for @fleetIssueOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get fleetIssueOther;

  /// No description provided for @fleetWoVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get fleetWoVehicle;

  /// No description provided for @fleetWoReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by'**
  String get fleetWoReportedBy;

  /// No description provided for @fleetWoAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get fleetWoAssignedTo;

  /// No description provided for @fleetReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get fleetReportsTitle;

  /// No description provided for @fleetReportsTabVehicles.
  ///
  /// In en, this message translates to:
  /// **'Per vehicle'**
  String get fleetReportsTabVehicles;

  /// No description provided for @fleetReportsTabFleet.
  ///
  /// In en, this message translates to:
  /// **'Fleet summary'**
  String get fleetReportsTabFleet;

  /// No description provided for @fleetReportsTabLemons.
  ///
  /// In en, this message translates to:
  /// **'Lemon flags'**
  String get fleetReportsTabLemons;

  /// No description provided for @fleetReportsExport.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get fleetReportsExport;

  /// No description provided for @fleetReportsSpend.
  ///
  /// In en, this message translates to:
  /// **'Total spend'**
  String get fleetReportsSpend;

  /// No description provided for @fleetReportsCostPerKm.
  ///
  /// In en, this message translates to:
  /// **'Avg cost / km'**
  String get fleetReportsCostPerKm;

  /// No description provided for @fleetReportsLemons.
  ///
  /// In en, this message translates to:
  /// **'Lemons'**
  String get fleetReportsLemons;

  /// No description provided for @fleetReportsOpenWorkOrders.
  ///
  /// In en, this message translates to:
  /// **'Open work orders'**
  String get fleetReportsOpenWorkOrders;

  /// No description provided for @fleetReportsAssignments.
  ///
  /// In en, this message translates to:
  /// **'Active assignments'**
  String get fleetReportsAssignments;

  /// No description provided for @fleetReportsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming maintenance'**
  String get fleetReportsUpcoming;

  /// No description provided for @fleetReportsVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get fleetReportsVehicles;

  /// No description provided for @fleetReportsNoLemons.
  ///
  /// In en, this message translates to:
  /// **'No lemon flags'**
  String get fleetReportsNoLemons;

  /// No description provided for @fleetReportsNoLemonsBody.
  ///
  /// In en, this message translates to:
  /// **'No vehicle exceeds the cost-per-km threshold.'**
  String get fleetReportsNoLemonsBody;

  /// No description provided for @fleetReportsThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get fleetReportsThreshold;

  /// No description provided for @fleetReportsTco.
  ///
  /// In en, this message translates to:
  /// **'TCO'**
  String get fleetReportsTco;

  /// No description provided for @fleetReportsCostPerKmShort.
  ///
  /// In en, this message translates to:
  /// **'Cost / km'**
  String get fleetReportsCostPerKmShort;

  /// No description provided for @fleetReportsKm.
  ///
  /// In en, this message translates to:
  /// **'Km driven'**
  String get fleetReportsKm;

  /// No description provided for @fleetReportsUtilization.
  ///
  /// In en, this message translates to:
  /// **'Utilization'**
  String get fleetReportsUtilization;

  /// No description provided for @fleetReportsMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get fleetReportsMaintenance;

  /// No description provided for @fleetReportsFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get fleetReportsFuel;

  /// No description provided for @fleetReportsWear.
  ///
  /// In en, this message translates to:
  /// **'Wear'**
  String get fleetReportsWear;

  /// No description provided for @fleetReportsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No fleet data yet'**
  String get fleetReportsEmpty;

  /// No description provided for @fleetAssignmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet'**
  String get fleetAssignmentsEmpty;

  /// No description provided for @fleetAssignmentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Assign a driver to a vehicle to get started.'**
  String get fleetAssignmentsEmptyBody;

  /// No description provided for @fleetAssignAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign vehicle'**
  String get fleetAssignAssign;

  /// No description provided for @fleetAssignDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get fleetAssignDriverLabel;

  /// No description provided for @fleetAssignVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get fleetAssignVehicleLabel;

  /// No description provided for @fleetAssignUnassign.
  ///
  /// In en, this message translates to:
  /// **'Unassign'**
  String get fleetAssignUnassign;

  /// No description provided for @fleetAssignUnassignConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unassign this vehicle?'**
  String get fleetAssignUnassignConfirmTitle;

  /// No description provided for @fleetAssignUnassignConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The driver will no longer have access to this vehicle.'**
  String get fleetAssignUnassignConfirmBody;

  /// No description provided for @fleetAssignActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get fleetAssignActive;

  /// No description provided for @fleetAssignHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get fleetAssignHistory;

  /// No description provided for @fleetAssignNoDrivers.
  ///
  /// In en, this message translates to:
  /// **'No drivers in this organization'**
  String get fleetAssignNoDrivers;

  /// No description provided for @fleetAssignNoVehicles.
  ///
  /// In en, this message translates to:
  /// **'No vehicles available'**
  String get fleetAssignNoVehicles;

  /// No description provided for @fleetAssignDone.
  ///
  /// In en, this message translates to:
  /// **'Assignment saved'**
  String get fleetAssignDone;

  /// No description provided for @fleetWarrantyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No warranty templates yet'**
  String get fleetWarrantyEmpty;

  /// No description provided for @fleetWarrantyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Templates define duration and mileage coverage for transfers.'**
  String get fleetWarrantyEmptyBody;

  /// No description provided for @fleetWarrantyNew.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get fleetWarrantyNew;

  /// No description provided for @fleetWarrantyFormTitle.
  ///
  /// In en, this message translates to:
  /// **'New warranty template'**
  String get fleetWarrantyFormTitle;

  /// No description provided for @fleetWarrantyName.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get fleetWarrantyName;

  /// No description provided for @fleetWarrantyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Standard 2-year cover'**
  String get fleetWarrantyNameHint;

  /// No description provided for @fleetWarrantyDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (years) *'**
  String get fleetWarrantyDuration;

  /// No description provided for @fleetWarrantyMileageLimit.
  ///
  /// In en, this message translates to:
  /// **'Mileage limit (km) *'**
  String get fleetWarrantyMileageLimit;

  /// No description provided for @fleetWarrantyCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage categories'**
  String get fleetWarrantyCoverage;

  /// No description provided for @fleetWarrantyCoverageHint.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated, e.g. engine, gearbox'**
  String get fleetWarrantyCoverageHint;

  /// No description provided for @fleetWarrantyExclusions.
  ///
  /// In en, this message translates to:
  /// **'Exclusions'**
  String get fleetWarrantyExclusions;

  /// No description provided for @fleetWarrantyExclusionsHint.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated exclusions'**
  String get fleetWarrantyExclusionsHint;

  /// No description provided for @fleetWarrantyCreated.
  ///
  /// In en, this message translates to:
  /// **'Warranty template created'**
  String get fleetWarrantyCreated;

  /// No description provided for @fleetWarrantyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this template?'**
  String get fleetWarrantyDeleteTitle;

  /// No description provided for @fleetWarrantyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Existing warranties keep their coverage.'**
  String get fleetWarrantyDeleteBody;

  /// No description provided for @fleetWarrantyYearsKm.
  ///
  /// In en, this message translates to:
  /// **'{years} yr · {km} km'**
  String fleetWarrantyYearsKm(Object km, Object years);

  /// No description provided for @driverNoVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'No assigned vehicle'**
  String get driverNoVehicleTitle;

  /// No description provided for @driverNoVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Ask your fleet manager to assign you a vehicle.'**
  String get driverNoVehicleBody;

  /// No description provided for @driverLogFuel.
  ///
  /// In en, this message translates to:
  /// **'Log fuel'**
  String get driverLogFuel;

  /// No description provided for @driverVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get driverVehicleDetails;

  /// No description provided for @driverVin.
  ///
  /// In en, this message translates to:
  /// **'VIN'**
  String get driverVin;

  /// No description provided for @driverPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get driverPlate;

  /// No description provided for @driverGarageReadonlyHint.
  ///
  /// In en, this message translates to:
  /// **'Assigned vehicle · read-only'**
  String get driverGarageReadonlyHint;

  /// No description provided for @driverInspectionStart.
  ///
  /// In en, this message translates to:
  /// **'Start inspection'**
  String get driverInspectionStart;

  /// No description provided for @driverInspectionType.
  ///
  /// In en, this message translates to:
  /// **'Inspection type'**
  String get driverInspectionType;

  /// No description provided for @driverInspectionTypePre.
  ///
  /// In en, this message translates to:
  /// **'Pre-trip'**
  String get driverInspectionTypePre;

  /// No description provided for @driverInspectionTypePost.
  ///
  /// In en, this message translates to:
  /// **'Post-trip'**
  String get driverInspectionTypePost;

  /// No description provided for @driverInspectionTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Checklist template'**
  String get driverInspectionTemplateLabel;

  /// No description provided for @driverInspectionNoTemplates.
  ///
  /// In en, this message translates to:
  /// **'No inspection templates'**
  String get driverInspectionNoTemplates;

  /// No description provided for @driverInspectionNoTemplatesBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a fleet admin or manager to create or restore a checklist.'**
  String get driverInspectionNoTemplatesBody;

  /// No description provided for @driverInspectionRequired.
  ///
  /// In en, this message translates to:
  /// **'required'**
  String get driverInspectionRequired;

  /// No description provided for @driverInspectionSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit inspection'**
  String get driverInspectionSubmit;

  /// No description provided for @driverInspectionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get driverInspectionOk;

  /// No description provided for @driverInspectionNotOk.
  ///
  /// In en, this message translates to:
  /// **'Not OK'**
  String get driverInspectionNotOk;

  /// No description provided for @driverInspectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Inspection completed'**
  String get driverInspectionCompleted;

  /// No description provided for @driverInspectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Inspection saved with failed items.'**
  String get driverInspectionFailed;

  /// No description provided for @driverInspectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No inspections yet'**
  String get driverInspectionsEmpty;

  /// No description provided for @driverInspectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get driverInspectionNotes;

  /// No description provided for @driverFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Log fuel'**
  String get driverFuelTitle;

  /// No description provided for @driverFuelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get driverFuelAmount;

  /// No description provided for @driverFuelCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get driverFuelCost;

  /// No description provided for @driverFuelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get driverFuelDate;

  /// No description provided for @driverFuelNoTypes.
  ///
  /// In en, this message translates to:
  /// **'No fuel types yet'**
  String get driverFuelNoTypes;

  /// No description provided for @driverFuelLogged.
  ///
  /// In en, this message translates to:
  /// **'Fuel logged'**
  String get driverFuelLogged;

  /// No description provided for @driverReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get driverReportsTitle;

  /// No description provided for @driverReportsWorkOrders.
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get driverReportsWorkOrders;

  /// No description provided for @driverReportsInspections.
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get driverReportsInspections;

  /// No description provided for @driverReportsInspectionPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get driverReportsInspectionPassed;

  /// No description provided for @driverReportsInspectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get driverReportsInspectionFailed;

  /// No description provided for @driverMyWorkOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get driverMyWorkOrdersEmpty;

  /// No description provided for @driverMyWorkOrdersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Report an issue and track its status here.'**
  String get driverMyWorkOrdersEmptyBody;

  /// No description provided for @driverMaintenancePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance plan'**
  String get driverMaintenancePlanTitle;

  /// No description provided for @driverMaintenancePlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'No maintenance items'**
  String get driverMaintenancePlanEmpty;

  /// No description provided for @driverMaintenancePlanEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Items generated for this vehicle will show up here.'**
  String get driverMaintenancePlanEmptyBody;

  /// No description provided for @driverMaintenancePlanAddSuggested.
  ///
  /// In en, this message translates to:
  /// **'Add suggested'**
  String get driverMaintenancePlanAddSuggested;

  /// No description provided for @driverPlanDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get driverPlanDue;

  /// No description provided for @driverPlanItemAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to plan'**
  String get driverPlanItemAdded;

  /// No description provided for @driverSuggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested items'**
  String get driverSuggestedTitle;

  /// No description provided for @driverSuggestedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No suggested items'**
  String get driverSuggestedEmpty;

  /// No description provided for @driverSuggestedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Suggestions come from the maintenance template assigned to this vehicle.'**
  String get driverSuggestedEmptyBody;

  /// No description provided for @driverSuggestedNoInterval.
  ///
  /// In en, this message translates to:
  /// **'No interval'**
  String get driverSuggestedNoInterval;

  /// No description provided for @driverSuggestedAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get driverSuggestedAdd;

  /// No description provided for @driverQuickReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report Issue'**
  String get driverQuickReportIssue;

  /// No description provided for @driverQuickStartInspection.
  ///
  /// In en, this message translates to:
  /// **'Start Inspection'**
  String get driverQuickStartInspection;

  /// No description provided for @driverQuickRefuel.
  ///
  /// In en, this message translates to:
  /// **'Refuel'**
  String get driverQuickRefuel;

  /// No description provided for @driverQuickNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get driverQuickNotes;

  /// No description provided for @driverRegisterServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Register service'**
  String get driverRegisterServiceTitle;

  /// No description provided for @driverRegisterLogAction.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get driverRegisterLogAction;

  /// No description provided for @driverRegisterBranchLabel.
  ///
  /// In en, this message translates to:
  /// **'How do you want to log it?'**
  String get driverRegisterBranchLabel;

  /// No description provided for @driverRegisterBranchReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get driverRegisterBranchReport;

  /// No description provided for @driverRegisterBranchReportHint.
  ///
  /// In en, this message translates to:
  /// **'Send to your fleet for review'**
  String get driverRegisterBranchReportHint;

  /// No description provided for @driverRegisterBranchDoMyself.
  ///
  /// In en, this message translates to:
  /// **'Do myself'**
  String get driverRegisterBranchDoMyself;

  /// No description provided for @driverRegisterBranchDoMyselfHint.
  ///
  /// In en, this message translates to:
  /// **'Log it as completed yourself'**
  String get driverRegisterBranchDoMyselfHint;

  /// No description provided for @driverRegisterItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Service item'**
  String get driverRegisterItemLabel;

  /// No description provided for @driverRegisterItemHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Oil change'**
  String get driverRegisterItemHint;

  /// No description provided for @driverRegisterPlanLinked.
  ///
  /// In en, this message translates to:
  /// **'From maintenance plan'**
  String get driverRegisterPlanLinked;

  /// No description provided for @driverRegisterFreeText.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get driverRegisterFreeText;

  /// No description provided for @driverRegisterCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get driverRegisterCostLabel;

  /// No description provided for @driverRegisterDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get driverRegisterDateLabel;

  /// No description provided for @driverRegisterOdometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Odometer (km)'**
  String get driverRegisterOdometerLabel;

  /// No description provided for @driverRegisterNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get driverRegisterNotesLabel;

  /// No description provided for @driverRegisterSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Service logged'**
  String get driverRegisterSubmitted;

  /// No description provided for @driverRegisterReportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Maintenance reported to your fleet'**
  String get driverRegisterReportSubmitted;

  /// No description provided for @driverHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance history'**
  String get driverHistoryTitle;

  /// No description provided for @driverFuelTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total fuel spend'**
  String get driverFuelTotalLabel;

  /// No description provided for @driverFuelLogsLabel.
  ///
  /// In en, this message translates to:
  /// **'Fuel logs'**
  String get driverFuelLogsLabel;

  /// No description provided for @driverFuelNoLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'No fuel logged yet'**
  String get driverFuelNoLogsTitle;

  /// No description provided for @driverFuelNoLogsBody.
  ///
  /// In en, this message translates to:
  /// **'Refuels and charges you log for this vehicle will show up here.'**
  String get driverFuelNoLogsBody;

  /// No description provided for @driverHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No maintenance logged yet'**
  String get driverHistoryEmpty;

  /// No description provided for @driverHistoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Services you log or report will show up here.'**
  String get driverHistoryEmptyBody;

  /// No description provided for @fleetActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed. Please try again.'**
  String get fleetActionFailed;

  /// No description provided for @statsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get statsYear;

  /// No description provided for @statsMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get statsMonth;

  /// No description provided for @statsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statsAll;

  /// No description provided for @statsNoActiveVehicle.
  ///
  /// In en, this message translates to:
  /// **'No active vehicle'**
  String get statsNoActiveVehicle;

  /// No description provided for @statsNoActiveVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Register a vehicle to see its stats.'**
  String get statsNoActiveVehicleBody;

  /// No description provided for @statsDefinitionsAction.
  ///
  /// In en, this message translates to:
  /// **'What do these stats mean?'**
  String get statsDefinitionsAction;

  /// No description provided for @statsNoRecordsPeriod.
  ///
  /// In en, this message translates to:
  /// **'No records in this period'**
  String get statsNoRecordsPeriod;

  /// No description provided for @statsNoRecordsPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'Change the year or month, or clear the filters.'**
  String get statsNoRecordsPeriodBody;

  /// No description provided for @statsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get statsClearFilters;

  /// No description provided for @statsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get statsOther;

  /// No description provided for @statsChartNoData.
  ///
  /// In en, this message translates to:
  /// **'No data for this period'**
  String get statsChartNoData;

  /// No description provided for @statsEmptyFuelBodyRefuels.
  ///
  /// In en, this message translates to:
  /// **'Log a refill for {vehicleName} to see its stats.'**
  String statsEmptyFuelBodyRefuels(Object vehicleName);

  /// No description provided for @statsEmptyFuelBodyCharges.
  ///
  /// In en, this message translates to:
  /// **'Log charging for {vehicleName} to see its stats.'**
  String statsEmptyFuelBodyCharges(Object vehicleName);

  /// No description provided for @statsEmptyMaintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'Log a service for {vehicleName} to see its stats.'**
  String statsEmptyMaintenanceBody(Object vehicleName);

  /// No description provided for @statsEmptyExpensesBody.
  ///
  /// In en, this message translates to:
  /// **'Log spend for {vehicleName} to see its stats.'**
  String statsEmptyExpensesBody(Object vehicleName);

  /// No description provided for @statsTotalRefuels.
  ///
  /// In en, this message translates to:
  /// **'Total refuels'**
  String get statsTotalRefuels;

  /// No description provided for @statsTotalCharges.
  ///
  /// In en, this message translates to:
  /// **'Total charges'**
  String get statsTotalCharges;

  /// No description provided for @statsTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get statsTotalCost;

  /// No description provided for @statsTotalVolume.
  ///
  /// In en, this message translates to:
  /// **'Total volume'**
  String get statsTotalVolume;

  /// No description provided for @statsTotalKwh.
  ///
  /// In en, this message translates to:
  /// **'Total kWh'**
  String get statsTotalKwh;

  /// No description provided for @statsTotalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get statsTotalDistance;

  /// No description provided for @statsAvgConsumption.
  ///
  /// In en, this message translates to:
  /// **'Avg consumption'**
  String get statsAvgConsumption;

  /// No description provided for @statsAvgEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Avg efficiency'**
  String get statsAvgEfficiency;

  /// No description provided for @statsCostPer100.
  ///
  /// In en, this message translates to:
  /// **'Cost per 100 {unit}'**
  String statsCostPer100(Object unit);

  /// No description provided for @statsMostExpensiveRefuel.
  ///
  /// In en, this message translates to:
  /// **'Most expensive refuel'**
  String get statsMostExpensiveRefuel;

  /// No description provided for @statsMostExpensiveCharge.
  ///
  /// In en, this message translates to:
  /// **'Most expensive charge'**
  String get statsMostExpensiveCharge;

  /// No description provided for @statsTotalJobs.
  ///
  /// In en, this message translates to:
  /// **'Total jobs'**
  String get statsTotalJobs;

  /// No description provided for @statsTotalServiceItems.
  ///
  /// In en, this message translates to:
  /// **'Total service items'**
  String get statsTotalServiceItems;

  /// No description provided for @statsTopServiceType.
  ///
  /// In en, this message translates to:
  /// **'Top service type'**
  String get statsTopServiceType;

  /// No description provided for @statsMostExpensiveJob.
  ///
  /// In en, this message translates to:
  /// **'Most expensive job'**
  String get statsMostExpensiveJob;

  /// No description provided for @statsTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get statsTotalExpenses;

  /// No description provided for @statsTopCategory.
  ///
  /// In en, this message translates to:
  /// **'Top category'**
  String get statsTopCategory;

  /// No description provided for @statsMostExpensiveExpense.
  ///
  /// In en, this message translates to:
  /// **'Most expensive expense'**
  String get statsMostExpensiveExpense;

  /// No description provided for @statsMonthlyCost.
  ///
  /// In en, this message translates to:
  /// **'Monthly cost'**
  String get statsMonthlyCost;

  /// No description provided for @statsEfficiencyTrend.
  ///
  /// In en, this message translates to:
  /// **'Efficiency trend'**
  String get statsEfficiencyTrend;

  /// No description provided for @statsCostByServiceType.
  ///
  /// In en, this message translates to:
  /// **'Cost by service type'**
  String get statsCostByServiceType;

  /// No description provided for @statsCostByCategory.
  ///
  /// In en, this message translates to:
  /// **'Cost by category'**
  String get statsCostByCategory;

  /// No description provided for @statsDefPeriod.
  ///
  /// In en, this message translates to:
  /// **'Figures follow the selected Year and Month. — means there is not enough data yet.'**
  String get statsDefPeriod;

  /// No description provided for @statsDefFuelCount.
  ///
  /// In en, this message translates to:
  /// **'Number of fuel logs in the period.'**
  String get statsDefFuelCount;

  /// No description provided for @statsDefTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Sum of all costs in the period.'**
  String get statsDefTotalCost;

  /// No description provided for @statsDefAvgCostPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Total cost divided by total volume.'**
  String get statsDefAvgCostPerUnit;

  /// No description provided for @statsDefAvgCostPerKwh.
  ///
  /// In en, this message translates to:
  /// **'Total cost divided by total kWh.'**
  String get statsDefAvgCostPerKwh;

  /// No description provided for @statsDefTotalVolume.
  ///
  /// In en, this message translates to:
  /// **'Fuel volume logged in the period; mixed units show one line per unit.'**
  String get statsDefTotalVolume;

  /// No description provided for @statsDefTotalKwh.
  ///
  /// In en, this message translates to:
  /// **'Energy logged in the period.'**
  String get statsDefTotalKwh;

  /// No description provided for @statsDefTotalDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance between odometer readings in the period; needs at least two segments.'**
  String get statsDefTotalDistance;

  /// No description provided for @statsDefAvgConsumption.
  ///
  /// In en, this message translates to:
  /// **'Fuel used per 100 km (or miles per gallon) between odometer readings; approximate when a tank is not filled to full.'**
  String get statsDefAvgConsumption;

  /// No description provided for @statsDefAvgEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Distance per kWh charged between readings at the same post-charge battery level, including top-ups along the way.'**
  String get statsDefAvgEfficiency;

  /// No description provided for @statsDefCostPer100.
  ///
  /// In en, this message translates to:
  /// **'Cost between odometer readings, scaled to 100 km (or 100 miles).'**
  String get statsDefCostPer100;

  /// No description provided for @statsDefMostExpensiveRefuel.
  ///
  /// In en, this message translates to:
  /// **'The most expensive refuel in the period, with its date.'**
  String get statsDefMostExpensiveRefuel;

  /// No description provided for @statsDefMostExpensiveCharge.
  ///
  /// In en, this message translates to:
  /// **'The most expensive charge in the period, with its date.'**
  String get statsDefMostExpensiveCharge;

  /// No description provided for @statsDefSegments.
  ///
  /// In en, this message translates to:
  /// **'A segment is the distance between two consecutive odometer readings. Distance and consumption KPIs need at least two segments in the period.'**
  String get statsDefSegments;

  /// No description provided for @statsDefUnits.
  ///
  /// In en, this message translates to:
  /// **'Distances follow your Settings length unit; money follows your currency.'**
  String get statsDefUnits;

  /// No description provided for @statsDefMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month labels use MM when a year is selected, and MM/YYYY for All.'**
  String get statsDefMonthLabel;

  /// No description provided for @statsDefMonthlyCostChart.
  ///
  /// In en, this message translates to:
  /// **'One bar per month showing total cost in the period.'**
  String get statsDefMonthlyCostChart;

  /// No description provided for @statsDefEfficiencyChart.
  ///
  /// In en, this message translates to:
  /// **'One point per month with a usable segment; months without one are gaps.'**
  String get statsDefEfficiencyChart;

  /// No description provided for @statsDefTotalJobs.
  ///
  /// In en, this message translates to:
  /// **'Service records saved in the period.'**
  String get statsDefTotalJobs;

  /// No description provided for @statsDefTotalServiceItems.
  ///
  /// In en, this message translates to:
  /// **'Individual service line items on those records.'**
  String get statsDefTotalServiceItems;

  /// No description provided for @statsDefAvgJobCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost divided by the number of jobs.'**
  String get statsDefAvgJobCost;

  /// No description provided for @statsDefTopServiceType.
  ///
  /// In en, this message translates to:
  /// **'The service item name with the highest combined cost.'**
  String get statsDefTopServiceType;

  /// No description provided for @statsDefMostExpensiveJob.
  ///
  /// In en, this message translates to:
  /// **'The most expensive service record in the period, with its date.'**
  String get statsDefMostExpensiveJob;

  /// No description provided for @statsDefDonutService.
  ///
  /// In en, this message translates to:
  /// **'Combined line-item cost grouped by service name; smaller groups combine into Other.'**
  String get statsDefDonutService;

  /// No description provided for @statsDefTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expense records in the period.'**
  String get statsDefTotalExpenses;

  /// No description provided for @statsDefAvgPerExpense.
  ///
  /// In en, this message translates to:
  /// **'Total divided by the number of expenses.'**
  String get statsDefAvgPerExpense;

  /// No description provided for @statsDefTopCategory.
  ///
  /// In en, this message translates to:
  /// **'The category with the highest combined spend.'**
  String get statsDefTopCategory;

  /// No description provided for @statsDefMostExpensiveExpense.
  ///
  /// In en, this message translates to:
  /// **'The single most expensive expense in the period, with its date.'**
  String get statsDefMostExpensiveExpense;

  /// No description provided for @statsDefDonutCategory.
  ///
  /// In en, this message translates to:
  /// **'Spend grouped by category; smaller groups combine into Other.'**
  String get statsDefDonutCategory;

  /// No description provided for @garageOwnedTab.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get garageOwnedTab;

  /// No description provided for @garageSharedBadge.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get garageSharedBadge;

  /// No description provided for @vehicleShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share vehicle'**
  String get vehicleShareTooltip;

  /// No description provided for @drawerShareVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Sharing'**
  String get drawerShareVehicles;

  /// No description provided for @drawerSharedWithMe.
  ///
  /// In en, this message translates to:
  /// **'Shared with Me'**
  String get drawerSharedWithMe;

  /// No description provided for @drawerJoinShare.
  ///
  /// In en, this message translates to:
  /// **'Join Vehicle Share'**
  String get drawerJoinShare;

  /// No description provided for @shareVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Vehicle'**
  String get shareVehicleTitle;

  /// No description provided for @shareEmailTab.
  ///
  /// In en, this message translates to:
  /// **'Invite by Email'**
  String get shareEmailTab;

  /// No description provided for @shareCodeTab.
  ///
  /// In en, this message translates to:
  /// **'Code / QR'**
  String get shareCodeTab;

  /// No description provided for @shareEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get shareEmailLabel;

  /// No description provided for @shareEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get shareEmailHint;

  /// No description provided for @shareEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get shareEmailRequired;

  /// No description provided for @shareEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get shareEmailInvalid;

  /// No description provided for @shareAccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Access level'**
  String get shareAccessLabel;

  /// No description provided for @shareAccessView.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get shareAccessView;

  /// No description provided for @shareAccessAddEditOwn.
  ///
  /// In en, this message translates to:
  /// **'Add & edit own'**
  String get shareAccessAddEditOwn;

  /// No description provided for @shareAccessViewDescription.
  ///
  /// In en, this message translates to:
  /// **'See the vehicle, maintenance, documents, and expenses.'**
  String get shareAccessViewDescription;

  /// No description provided for @shareAccessAddEditOwnDescription.
  ///
  /// In en, this message translates to:
  /// **'Also add and edit their own records on this vehicle.'**
  String get shareAccessAddEditOwnDescription;

  /// No description provided for @shareSendInvite.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get shareSendInvite;

  /// No description provided for @shareInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}'**
  String shareInviteSent(Object email);

  /// No description provided for @shareSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get shareSending;

  /// No description provided for @shareCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get shareCodeLabel;

  /// No description provided for @shareCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Share this code, or let someone scan the QR to join.'**
  String get shareCodeHelper;

  /// No description provided for @shareCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get shareCodeCopied;

  /// No description provided for @shareCodeExpiry.
  ///
  /// In en, this message translates to:
  /// **'Codes expire in 7 days. Regenerating invalidates the old one.'**
  String get shareCodeExpiry;

  /// No description provided for @shareQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan with the AutoX app'**
  String get shareQrHint;

  /// No description provided for @shareRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate code'**
  String get shareRegenerate;

  /// No description provided for @shareRegenerateTitle.
  ///
  /// In en, this message translates to:
  /// **'Regenerate share code?'**
  String get shareRegenerateTitle;

  /// No description provided for @shareRegenerateBody.
  ///
  /// In en, this message translates to:
  /// **'The current code stops working immediately.'**
  String get shareRegenerateBody;

  /// No description provided for @shareRegenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get shareRegenerateAction;

  /// No description provided for @shareManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Share management'**
  String get shareManagementTitle;

  /// No description provided for @shareTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shareTabActive;

  /// No description provided for @shareTabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get shareTabPending;

  /// No description provided for @shareTabCode.
  ///
  /// In en, this message translates to:
  /// **'Code & QR'**
  String get shareTabCode;

  /// No description provided for @shareActiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one has access yet'**
  String get shareActiveEmpty;

  /// No description provided for @shareActiveEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Invite by email or share the code to give someone access.'**
  String get shareActiveEmptyBody;

  /// No description provided for @sharePendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending invitations'**
  String get sharePendingEmpty;

  /// No description provided for @sharePendingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Invitations you send show up here until they are accepted.'**
  String get sharePendingEmptyBody;

  /// No description provided for @shareRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get shareRevoke;

  /// No description provided for @shareRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke access?'**
  String get shareRevokeTitle;

  /// No description provided for @shareRevokeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to this vehicle.'**
  String shareRevokeBody(Object name);

  /// No description provided for @shareRevokeAction.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get shareRevokeAction;

  /// No description provided for @shareRevoked.
  ///
  /// In en, this message translates to:
  /// **'Access revoked'**
  String get shareRevoked;

  /// No description provided for @shareChangeAccess.
  ///
  /// In en, this message translates to:
  /// **'Change access'**
  String get shareChangeAccess;

  /// No description provided for @shareResend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get shareResend;

  /// No description provided for @shareCancelInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get shareCancelInvite;

  /// No description provided for @shareInviteResent.
  ///
  /// In en, this message translates to:
  /// **'Invitation resent'**
  String get shareInviteResent;

  /// No description provided for @shareInviteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invitation cancelled'**
  String get shareInviteCancelled;

  /// No description provided for @shareExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String shareExpiresOn(Object date);

  /// No description provided for @shareJoinedOn.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String shareJoinedOn(Object date);

  /// No description provided for @sharePendingSince.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String sharePendingSince(Object date);

  /// No description provided for @shareLimits.
  ///
  /// In en, this message translates to:
  /// **'{active} of {limit} active shares on this vehicle'**
  String shareLimits(Object active, Object limit);

  /// No description provided for @sharePlanLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Your plan allows {limit} active shares per vehicle'**
  String sharePlanLimitReached(Object limit);

  /// No description provided for @planLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan limit reached'**
  String get planLimitTitle;

  /// No description provided for @planLimitVehicle.
  ///
  /// In en, this message translates to:
  /// **'Your {plan} plan allows {limit} vehicles.'**
  String planLimitVehicle(Object limit, Object plan);

  /// No description provided for @planLimitUpgradeTo.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to {plan} for {limit} vehicles.'**
  String planLimitUpgradeTo(Object limit, Object plan);

  /// No description provided for @planLimitChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking your plan. Please try again in a moment.'**
  String get planLimitChecking;

  /// No description provided for @shareOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the vehicle owner can manage shares.'**
  String get shareOwnerOnly;

  /// No description provided for @shareManage.
  ///
  /// In en, this message translates to:
  /// **'Manage shares'**
  String get shareManage;

  /// No description provided for @shareAcceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle shared with you'**
  String get shareAcceptTitle;

  /// No description provided for @shareAcceptBody.
  ///
  /// In en, this message translates to:
  /// **'{owner} wants to share a vehicle with you.'**
  String shareAcceptBody(Object owner);

  /// No description provided for @shareAcceptVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get shareAcceptVehicleLabel;

  /// No description provided for @shareAcceptAccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Access level'**
  String get shareAcceptAccessLabel;

  /// No description provided for @shareAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get shareAccept;

  /// No description provided for @shareDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get shareDecline;

  /// No description provided for @shareAccepted.
  ///
  /// In en, this message translates to:
  /// **'Access accepted'**
  String get shareAccepted;

  /// No description provided for @shareDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined'**
  String get shareDeclined;

  /// No description provided for @shareAcceptInvalid.
  ///
  /// In en, this message translates to:
  /// **'This invitation is invalid or expired'**
  String get shareAcceptInvalid;

  /// No description provided for @shareJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join vehicle share'**
  String get shareJoinTitle;

  /// No description provided for @shareJoinBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-character code shared with you.'**
  String get shareJoinBody;

  /// No description provided for @shareJoinLabel.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get shareJoinLabel;

  /// No description provided for @shareJoinHint.
  ///
  /// In en, this message translates to:
  /// **'ABCD1234'**
  String get shareJoinHint;

  /// No description provided for @shareJoinAction.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get shareJoinAction;

  /// No description provided for @shareJoining.
  ///
  /// In en, this message translates to:
  /// **'Joining...'**
  String get shareJoining;

  /// No description provided for @shareJoinPreviewVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get shareJoinPreviewVehicle;

  /// No description provided for @shareJoinPreviewOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get shareJoinPreviewOwner;

  /// No description provided for @shareJoinPreviewAccess.
  ///
  /// In en, this message translates to:
  /// **'Access level'**
  String get shareJoinPreviewAccess;

  /// No description provided for @shareJoinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired share code'**
  String get shareJoinInvalid;

  /// No description provided for @shareJoined.
  ///
  /// In en, this message translates to:
  /// **'Vehicle shared with you'**
  String get shareJoined;

  /// No description provided for @shareJoinUnknownCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 8-character code first.'**
  String get shareJoinUnknownCode;

  /// No description provided for @shareScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get shareScanQr;

  /// No description provided for @shareScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan share code'**
  String get shareScanTitle;

  /// No description provided for @shareScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the vehicle share QR code.'**
  String get shareScanHint;

  /// No description provided for @shareScanTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get shareScanTorch;

  /// No description provided for @shareScanEnterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter code instead'**
  String get shareScanEnterManually;

  /// No description provided for @shareScanPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow camera access in Settings, then try again.'**
  String get shareScanPermission;

  /// No description provided for @shareScanCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start. Enter the code instead.'**
  String get shareScanCameraError;

  /// No description provided for @shareScanInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is not a vehicle share code.'**
  String get shareScanInvalid;

  /// No description provided for @sharedWithMeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared with Me'**
  String get sharedWithMeTitle;

  /// No description provided for @sharedWithMeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No shared vehicles yet'**
  String get sharedWithMeEmpty;

  /// No description provided for @sharedWithMeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When someone shares a vehicle with you it appears here.'**
  String get sharedWithMeEmptyBody;

  /// No description provided for @sharedWithMeJoin.
  ///
  /// In en, this message translates to:
  /// **'Join with code'**
  String get sharedWithMeJoin;

  /// No description provided for @shareOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get shareOwnerLabel;

  /// No description provided for @shareAccessViewBadge.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get shareAccessViewBadge;

  /// No description provided for @shareAccessAddEditBadge.
  ///
  /// In en, this message translates to:
  /// **'Add & edit'**
  String get shareAccessAddEditBadge;

  /// No description provided for @shareSectionSharedUsers.
  ///
  /// In en, this message translates to:
  /// **'Shared users'**
  String get shareSectionSharedUsers;

  /// No description provided for @shareErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not share this vehicle'**
  String get shareErrorGeneric;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareAlreadyShared.
  ///
  /// In en, this message translates to:
  /// **'That person already has access to this vehicle.'**
  String get shareAlreadyShared;

  /// No description provided for @shareOwnedBadge.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shareOwnedBadge;

  /// No description provided for @shareSelfBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get shareSelfBadge;

  /// No description provided for @shareAcceptIntro.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been invited to access someone\'s vehicle. Accept to see it in your garage.'**
  String get shareAcceptIntro;

  /// No description provided for @shareAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not accept this invitation'**
  String get shareAcceptFailed;

  /// No description provided for @shareAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'The vehicle is now listed under Shared with Me.'**
  String get shareAcceptedBody;

  /// No description provided for @shareDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'The owner will not see this invitation again.'**
  String get shareDeclinedBody;

  /// No description provided for @shareExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get shareExpiresAt;

  /// No description provided for @introGarageTitle.
  ///
  /// In en, this message translates to:
  /// **'A home for your car'**
  String get introGarageTitle;

  /// No description provided for @introGarageBody.
  ///
  /// In en, this message translates to:
  /// **'Keep vehicle details and important documents together, wherever you go.'**
  String get introGarageBody;

  /// No description provided for @introMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay one step ahead'**
  String get introMaintenanceTitle;

  /// No description provided for @introMaintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'Track service history and get reminders for what is due next.'**
  String get introMaintenanceBody;

  /// No description provided for @introExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Know where your money goes'**
  String get introExpensesTitle;

  /// No description provided for @introExpensesBody.
  ///
  /// In en, this message translates to:
  /// **'Record fuel and expenses, then see your spending clearly.'**
  String get introExpensesBody;

  /// No description provided for @authNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authNext;

  /// No description provided for @authSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get authSkip;

  /// No description provided for @authLater.
  ///
  /// In en, this message translates to:
  /// **'Do this later'**
  String get authLater;

  /// No description provided for @authGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get authGetStarted;

  /// No description provided for @authGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authGoogle;

  /// No description provided for @authApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get authApple;

  /// No description provided for @authAccountChoice.
  ///
  /// In en, this message translates to:
  /// **'Keep your garage in one account'**
  String get authAccountChoice;

  /// No description provided for @authExistingAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authExistingAccount;

  /// No description provided for @authNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get authNewAccount;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the six-digit code from your email. Personal features are available now; verify before creating or accepting a share.'**
  String get authVerifyBody;

  /// No description provided for @authCode.
  ///
  /// In en, this message translates to:
  /// **'Six-digit code'**
  String get authCode;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authSendCode;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResend;

  /// No description provided for @authCheckCode.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get authCheckCode;

  /// No description provided for @authCorrectEmail.
  ///
  /// In en, this message translates to:
  /// **'Correct email address'**
  String get authCorrectEmail;

  /// No description provided for @authRecoveryInfo.
  ///
  /// In en, this message translates to:
  /// **'If this email has a password account, a code will arrive shortly. If you use Google or Apple, sign in with that provider.'**
  String get authRecoveryInfo;

  /// No description provided for @authResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with your new password.'**
  String get authResetDone;

  /// No description provided for @authFirstVehicle.
  ///
  /// In en, this message translates to:
  /// **'Your garage starts here'**
  String get authFirstVehicle;

  /// No description provided for @authFirstVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first vehicle, or explore AutoX and add one later.'**
  String get authFirstVehicleBody;

  /// No description provided for @authAddVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add your first vehicle'**
  String get authAddVehicle;

  /// No description provided for @authConnections.
  ///
  /// In en, this message translates to:
  /// **'Account connections'**
  String get authConnections;

  /// No description provided for @authLinked.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get authLinked;

  /// No description provided for @authConnectGoogle.
  ///
  /// In en, this message translates to:
  /// **'Connect Google'**
  String get authConnectGoogle;

  /// No description provided for @authAppleAndroidAccess.
  ///
  /// In en, this message translates to:
  /// **'To use this AutoX account on Android, connect Google or set a password for your verified email.'**
  String get authAppleAndroidAccess;

  /// No description provided for @authConnectApple.
  ///
  /// In en, this message translates to:
  /// **'Connect Apple'**
  String get authConnectApple;

  /// No description provided for @authFinishLink.
  ///
  /// In en, this message translates to:
  /// **'Connect to this account'**
  String get authFinishLink;

  /// No description provided for @authFirstPassword.
  ///
  /// In en, this message translates to:
  /// **'Add a password'**
  String get authFirstPassword;

  /// No description provided for @authRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For your security, sign in again and return here.'**
  String get authRecentLogin;

  /// No description provided for @authCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect, expired, or already used. Request a new code if needed.'**
  String get authCodeInvalid;

  /// No description provided for @authRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait before trying again.'**
  String get authRateLimited;

  /// No description provided for @authNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This sign-in service is not available yet. Please use email sign-in.'**
  String get authNotConfigured;

  /// No description provided for @authEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in or reset its password before connecting.'**
  String get authEmailTaken;

  /// No description provided for @authDeliveryError.
  ///
  /// In en, this message translates to:
  /// **'We could not send the email. Please try again shortly.'**
  String get authDeliveryError;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete this action. Please try again.'**
  String get authGenericError;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Use at least eight characters and make both passwords match.'**
  String get authPasswordMismatch;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address (up to 254 characters).'**
  String get authInvalidEmail;

  /// No description provided for @authInvalidIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address or username.'**
  String get authInvalidIdentifier;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a password with at least eight characters.'**
  String get authPasswordRequired;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Your email, username, or password is incorrect.'**
  String get authInvalidCredentials;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authSocialHeading.
  ///
  /// In en, this message translates to:
  /// **'Continue with a social account'**
  String get authSocialHeading;

  /// No description provided for @authNewUser.
  ///
  /// In en, this message translates to:
  /// **'New user?'**
  String get authNewUser;

  /// No description provided for @alreadyHaveAccountPrefix.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccountPrefix;

  /// No description provided for @authTermsIntro.
  ///
  /// In en, this message translates to:
  /// **'By signing in with an account, you agree to our'**
  String get authTermsIntro;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @authAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get authAnd;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @syncReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Submission review'**
  String get syncReviewTitle;

  /// No description provided for @syncReviewSubmission.
  ///
  /// In en, this message translates to:
  /// **'Vehicle record submission'**
  String get syncReviewSubmission;

  /// No description provided for @syncReviewAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted by Fleet Admin'**
  String get syncReviewAccepted;

  /// No description provided for @syncReviewRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined by Fleet Admin'**
  String get syncReviewRejected;

  /// No description provided for @syncReviewPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Fleet Admin'**
  String get syncReviewPending;

  /// No description provided for @recordUpdatedByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Updated by Fleet Admin · Read-only'**
  String get recordUpdatedByAdmin;

  /// No description provided for @recordDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete this record and its linked expense? Totals and any linked maintenance schedule will update after synchronization.'**
  String get recordDeleteBody;

  /// No description provided for @fuelFillStatus.
  ///
  /// In en, this message translates to:
  /// **'Tank after refueling'**
  String get fuelFillStatus;

  /// No description provided for @fuelFillUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get fuelFillUnknown;

  /// No description provided for @fuelFillFull.
  ///
  /// In en, this message translates to:
  /// **'Full tank'**
  String get fuelFillFull;

  /// No description provided for @fuelFillPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial fill'**
  String get fuelFillPartial;

  /// No description provided for @fuelFillHelp.
  ///
  /// In en, this message translates to:
  /// **'Full tanks with odometer readings help calculate fuel consumption.'**
  String get fuelFillHelp;

  /// No description provided for @pricingTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans & subscriptions'**
  String get pricingTitle;

  /// No description provided for @pricingViewPlans.
  ///
  /// In en, this message translates to:
  /// **'View plans'**
  String get pricingViewPlans;

  /// No description provided for @pricingCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get pricingCurrent;

  /// No description provided for @pricingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get pricingMonthly;

  /// No description provided for @pricingAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get pricingAnnual;

  /// No description provided for @pricingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Paid subscriptions coming soon'**
  String get pricingComingSoon;

  /// No description provided for @pricingGiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Have a gift code?'**
  String get pricingGiftTitle;

  /// No description provided for @pricingCode.
  ///
  /// In en, this message translates to:
  /// **'Gift code'**
  String get pricingCode;

  /// No description provided for @pricingRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem code'**
  String get pricingRedeem;

  /// No description provided for @pricingGiftTerms.
  ///
  /// In en, this message translates to:
  /// **'Gift access ends automatically. No payment or renewal.'**
  String get pricingGiftTerms;

  /// No description provided for @pricingVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify your email before redeeming a gift.'**
  String get pricingVerify;

  /// No description provided for @pricingActiveGift.
  ///
  /// In en, this message translates to:
  /// **'You already have an active gift. Redeem a different promotion after it expires.'**
  String get pricingActiveGift;

  /// No description provided for @pricingIneligible.
  ///
  /// In en, this message translates to:
  /// **'Gift codes are available to Free accounts only.'**
  String get pricingIneligible;

  /// No description provided for @pricingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This code is invalid, expired, disabled, or fully redeemed.'**
  String get pricingUnavailable;

  /// No description provided for @pricingAlreadyRedeemed.
  ///
  /// In en, this message translates to:
  /// **'You have already redeemed this promotion.'**
  String get pricingAlreadyRedeemed;

  /// No description provided for @pricingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get pricingRetry;

  /// No description provided for @pricingOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Saved information is shown when available. Connect to the internet and retry.'**
  String get pricingOffline;

  /// No description provided for @pricingNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm redemption. Connect and retry the same code safely.'**
  String get pricingNetworkError;

  /// No description provided for @pricingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Gift redeemed. Your access is ready.'**
  String get pricingSuccess;

  /// No description provided for @pricingLicensePending.
  ///
  /// In en, this message translates to:
  /// **'Gift confirmed. Connect and tap Retry to finish updating access on this device.'**
  String get pricingLicensePending;

  /// No description provided for @pricingRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again in a few minutes.'**
  String get pricingRateLimited;

  /// No description provided for @pricingUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get pricingUnlimited;

  /// No description provided for @pricingCoreFeatures.
  ///
  /// In en, this message translates to:
  /// **'Fuel & charging logs · Maintenance & reminders · Expenses · Documents'**
  String get pricingCoreFeatures;

  /// No description provided for @pricingNoPlans.
  ///
  /// In en, this message translates to:
  /// **'Plan information is not available yet.'**
  String get pricingNoPlans;

  /// No description provided for @pricingEnded.
  ///
  /// In en, this message translates to:
  /// **'Your gift has ended. Existing records and shares remain available.'**
  String get pricingEnded;

  /// No description provided for @pricingGiftEnds.
  ///
  /// In en, this message translates to:
  /// **'Gift access ends {date}'**
  String pricingGiftEnds(String date);

  /// No description provided for @pricingVehicleLimit.
  ///
  /// In en, this message translates to:
  /// **'{count} vehicles'**
  String pricingVehicleLimit(String count);

  /// No description provided for @pricingShareLimit.
  ///
  /// In en, this message translates to:
  /// **'{count} active shares'**
  String pricingShareLimit(String count);

  /// No description provided for @pricingStorageLimit.
  ///
  /// In en, this message translates to:
  /// **'{count} MB storage'**
  String pricingStorageLimit(String count);

  /// No description provided for @pricingPrice.
  ///
  /// In en, this message translates to:
  /// **'{amount} MMK / {period}'**
  String pricingPrice(String amount, String period);

  /// No description provided for @pricingHeadline.
  ///
  /// In en, this message translates to:
  /// **'A plan for every garage.'**
  String get pricingHeadline;

  /// No description provided for @pricingIntro.
  ///
  /// In en, this message translates to:
  /// **'More room for your vehicles. Everything you need to keep them moving.'**
  String get pricingIntro;

  /// No description provided for @pricingFreeDescription.
  ///
  /// In en, this message translates to:
  /// **'Your everyday essentials, in one place.'**
  String get pricingFreeDescription;

  /// No description provided for @pricingLiteDescription.
  ///
  /// In en, this message translates to:
  /// **'A little more room for the vehicles you love.'**
  String get pricingLiteDescription;

  /// No description provided for @pricingStandardDescription.
  ///
  /// In en, this message translates to:
  /// **'Your growing garage, beautifully organized.'**
  String get pricingStandardDescription;

  /// No description provided for @pricingFreeForever.
  ///
  /// In en, this message translates to:
  /// **'Free, always'**
  String get pricingFreeForever;

  /// No description provided for @pricingComparePeriods.
  ///
  /// In en, this message translates to:
  /// **'Compare pricing'**
  String get pricingComparePeriods;

  /// No description provided for @pricingMonthlyPrice.
  ///
  /// In en, this message translates to:
  /// **'Price per month'**
  String get pricingMonthlyPrice;

  /// No description provided for @pricingAnnualPrice.
  ///
  /// In en, this message translates to:
  /// **'Price for the full year'**
  String get pricingAnnualPrice;

  /// No description provided for @pricingAnnualSaving.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} MMK per year'**
  String pricingAnnualSaving(String amount);

  /// No description provided for @pricingVehicleBenefit.
  ///
  /// In en, this message translates to:
  /// **'Keep your vehicles together'**
  String get pricingVehicleBenefit;

  /// No description provided for @pricingShareBenefit.
  ///
  /// In en, this message translates to:
  /// **'Share with the people you trust'**
  String get pricingShareBenefit;

  /// No description provided for @pricingStorageBenefit.
  ///
  /// In en, this message translates to:
  /// **'Space for documents and receipts'**
  String get pricingStorageBenefit;

  /// No description provided for @pricingGiftCta.
  ///
  /// In en, this message translates to:
  /// **'Redeem a gift code'**
  String get pricingGiftCta;

  /// No description provided for @pricingGiftWelcome.
  ///
  /// In en, this message translates to:
  /// **'A little gift. More possibilities.'**
  String get pricingGiftWelcome;

  /// No description provided for @pricingGiftIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your code to enjoy time on Lite or Standard.'**
  String get pricingGiftIntro;

  /// No description provided for @pricingGiftReady.
  ///
  /// In en, this message translates to:
  /// **'Your gift is ready.'**
  String get pricingGiftReady;

  /// No description provided for @pricingBackToPlans.
  ///
  /// In en, this message translates to:
  /// **'Back to plans'**
  String get pricingBackToPlans;

  /// No description provided for @playUnavailablePrice.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get playUnavailablePrice;

  /// No description provided for @appleSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe with the App Store'**
  String get appleSubscribe;

  /// No description provided for @appleTerms.
  ///
  /// In en, this message translates to:
  /// **'Apple charges your Apple Account at purchase. Your subscription renews automatically at the displayed price each billing period until you cancel. Manage or cancel it in the App Store. You can also use AutoX Free.'**
  String get appleTerms;

  /// No description provided for @appleCheckoutTerms.
  ///
  /// In en, this message translates to:
  /// **'{price} / {period}. Auto-renews until canceled in the App Store.'**
  String appleCheckoutTerms(String price, String period);

  /// No description provided for @applePending.
  ///
  /// In en, this message translates to:
  /// **'Payment is pending. Access starts when the App Store confirms it.'**
  String get applePending;

  /// No description provided for @appleInactive.
  ///
  /// In en, this message translates to:
  /// **'This subscription is inactive. Check its status in the App Store.'**
  String get appleInactive;

  /// No description provided for @appleUnavailable.
  ///
  /// In en, this message translates to:
  /// **'App Store billing is unavailable. Check your connection and try again.'**
  String get appleUnavailable;

  /// No description provided for @appleDemoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a real account to use App Store billing.'**
  String get appleDemoUnavailable;

  /// No description provided for @billingRestoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active purchases were found in this store account.'**
  String get billingRestoreEmpty;

  /// No description provided for @playSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe with Google Play'**
  String get playSubscribe;

  /// No description provided for @playRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get playRestore;

  /// No description provided for @playManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get playManage;

  /// No description provided for @playTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment is charged to your Google Play account. Your subscription renews automatically at the displayed price each billing period until canceled. Cancel in Google Play. Free remains available without a subscription.'**
  String get playTerms;

  /// No description provided for @playPending.
  ///
  /// In en, this message translates to:
  /// **'Payment is pending. Access will activate after Google Play confirms it.'**
  String get playPending;

  /// No description provided for @playVerifying.
  ///
  /// In en, this message translates to:
  /// **'Confirming your purchase…'**
  String get playVerifying;

  /// No description provided for @playSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is ready. Enjoy your upgraded garage.'**
  String get playSuccess;

  /// No description provided for @playCanceled.
  ///
  /// In en, this message translates to:
  /// **'Purchase canceled. You have not been charged.'**
  String get playCanceled;

  /// No description provided for @playAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the AutoX account used for this purchase, then restore again.'**
  String get playAccountMismatch;

  /// No description provided for @playRestoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Restore finished. Any active purchases will be verified for this account.'**
  String get playRestoreComplete;

  /// No description provided for @playInactive.
  ///
  /// In en, this message translates to:
  /// **'This subscription is not active. Check its status in Google Play.'**
  String get playInactive;

  /// No description provided for @playEligibility.
  ///
  /// In en, this message translates to:
  /// **'Already have paid or gifted access? Manage your existing subscription, or wait until that access ends before subscribing.'**
  String get playEligibility;

  /// No description provided for @playUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play billing is unavailable. Check your connection and try again.'**
  String get playUnavailable;

  /// No description provided for @playVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm your purchase yet. Do not buy again. Use Restore purchases to retry.'**
  String get playVerificationPending;

  /// No description provided for @playCheckoutTerms.
  ///
  /// In en, this message translates to:
  /// **'{price} / {period}. Auto-renews until canceled in Google Play.'**
  String playCheckoutTerms(String price, String period);

  /// No description provided for @playChoosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a paid plan'**
  String get playChoosePlan;

  /// No description provided for @playDemoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play checkout is unavailable in demo mode. Sign in with a real account in a billing-enabled Android build.'**
  String get playDemoUnavailable;

  /// No description provided for @playAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Google Play subscriptions are available in the Android app. Checkout is not available on this platform.'**
  String get playAndroidOnly;

  /// No description provided for @authFlowExpired.
  ///
  /// In en, this message translates to:
  /// **'Sign-in expired or did not complete. Tap the sign-in button to start again.'**
  String get authFlowExpired;

  /// No description provided for @authServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sign-in service is temporarily unavailable. Please try again later.'**
  String get authServiceUnavailable;

  /// No description provided for @helpOfflineIntro.
  ///
  /// In en, this message translates to:
  /// **'Quick answers, even when you are offline.'**
  String get helpOfflineIntro;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get helpFaqTitle;

  /// No description provided for @helpLoginQuestion.
  ///
  /// In en, this message translates to:
  /// **'Why can’t I sign in?'**
  String get helpLoginQuestion;

  /// No description provided for @helpLoginAnswer.
  ///
  /// In en, this message translates to:
  /// **'Sign-in needs an internet connection. Check your connection and try again. If Google sign-in fails, restart it or use email and password if your account has a password. Use Forgot password to reset an existing password.'**
  String get helpLoginAnswer;

  /// No description provided for @helpVehicleQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I set up or switch vehicles?'**
  String get helpVehicleQuestion;

  /// No description provided for @helpVehicleAnswer.
  ///
  /// In en, this message translates to:
  /// **'Open My Garage from the vehicle selector on Garage. Add your vehicle there, or select another vehicle to see its records. Your plan determines how many vehicles you can add.'**
  String get helpVehicleAnswer;

  /// No description provided for @helpDriverVehicleAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your organization assigns your vehicles. Use the vehicle selector to switch between assignments. If no vehicle appears, contact your fleet administrator. Vehicle details and maintenance plans are managed by your organization.'**
  String get helpDriverVehicleAnswer;

  /// No description provided for @helpMaintenanceQuestion.
  ///
  /// In en, this message translates to:
  /// **'How do I record maintenance?'**
  String get helpMaintenanceQuestion;

  /// No description provided for @helpMaintenanceAnswer.
  ///
  /// In en, this message translates to:
  /// **'Choose the correct vehicle, then open Maintenance to view its plan and history. Register a completed service with its date, odometer, and cost. Recording planned work updates the linked plan item. Drivers can log services, while their organization manages the plan.'**
  String get helpMaintenanceAnswer;

  /// No description provided for @helpExpensesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where do I track costs and fuel?'**
  String get helpExpensesQuestion;

  /// No description provided for @helpExpensesAnswer.
  ///
  /// In en, this message translates to:
  /// **'Expenses shows costs for the selected vehicle. Add an expense with its category, date, and amount. Use Refuel or Charge to record fuel quantity or charging energy. Check existing records before entering the same cost again.'**
  String get helpExpensesAnswer;

  /// No description provided for @helpSyncQuestion.
  ///
  /// In en, this message translates to:
  /// **'What happens when I am offline?'**
  String get helpSyncQuestion;

  /// No description provided for @helpSyncAnswer.
  ///
  /// In en, this message translates to:
  /// **'After signing in, core records can be used offline. Changes wait on this device until they sync. Reconnect and check Sync status; use the manual sync action if needed. Do not uninstall or clear app data while changes are waiting. Sign-in, account changes, and some online features still need a connection.'**
  String get helpSyncAnswer;

  /// No description provided for @helpNotesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are my Notes backed up?'**
  String get helpNotesQuestion;

  /// No description provided for @helpNotesAnswer.
  ///
  /// In en, this message translates to:
  /// **'Notes are private to your account on this device. They do not sync or have a server backup. Uninstalling AutoX or clearing app data can remove them. Keep a separate copy of important notes before changing devices.'**
  String get helpNotesAnswer;

  /// No description provided for @helpSyncAction.
  ///
  /// In en, this message translates to:
  /// **'Open sync status'**
  String get helpSyncAction;

  /// No description provided for @helpFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get helpFeedbackTitle;

  /// No description provided for @helpFeedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened and what you expected. You can review the email before sending. Do not include passwords or private vehicle documents.'**
  String get helpFeedbackIntro;

  /// No description provided for @helpFeedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Your feedback'**
  String get helpFeedbackMessage;

  /// No description provided for @helpFeedbackPlatform.
  ///
  /// In en, this message translates to:
  /// **'Include platform information'**
  String get helpFeedbackPlatform;

  /// No description provided for @helpFeedbackEmail.
  ///
  /// In en, this message translates to:
  /// **'Open email draft'**
  String get helpFeedbackEmail;

  /// No description provided for @helpFeedbackCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy feedback'**
  String get helpFeedbackCopy;

  /// No description provided for @helpFeedbackCopied.
  ///
  /// In en, this message translates to:
  /// **'Feedback copied. Paste it into your preferred email app.'**
  String get helpFeedbackCopied;

  /// No description provided for @helpFeedbackUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open an email app. Copy your feedback and send it using your preferred email app.'**
  String get helpFeedbackUnavailable;

  /// No description provided for @helpFeedbackCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy. Your feedback is still here; select and copy the text manually.'**
  String get helpFeedbackCopyFailed;

  /// No description provided for @helpFeedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'AutoX feedback'**
  String get helpFeedbackSubject;

  /// No description provided for @suggestedItemsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Suggestions unavailable'**
  String get suggestedItemsUnavailable;

  /// No description provided for @suggestedItemsRetryBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and let your vehicle sync, then retry. Your maintenance plan has not been changed.'**
  String get suggestedItemsRetryBody;

  /// No description provided for @suggestedItemsNoneAvailable.
  ///
  /// In en, this message translates to:
  /// **'No suggestions for this vehicle yet'**
  String get suggestedItemsNoneAvailable;

  /// No description provided for @suggestedItemsNoneAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'The catalog currently has no suggestions for this vehicle. You can add maintenance items manually or retry later.'**
  String get suggestedItemsNoneAvailableBody;

  /// No description provided for @suggestedItemsCached.
  ///
  /// In en, this message translates to:
  /// **'Showing saved suggestions. Refresh failed.'**
  String get suggestedItemsCached;

  /// No description provided for @apiErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your connection and try again.'**
  String get apiErrorNetwork;

  /// No description provided for @apiErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out. Check your connection and try again.'**
  String get apiErrorTimeout;

  /// No description provided for @apiErrorSecureConnection.
  ///
  /// In en, this message translates to:
  /// **'The connection could not be verified. Try again on a trusted network.'**
  String get apiErrorSecureConnection;

  /// No description provided for @apiErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again.'**
  String get apiErrorSessionExpired;

  /// No description provided for @apiErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to do this.'**
  String get apiErrorForbidden;

  /// No description provided for @apiErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available.'**
  String get apiErrorNotFound;

  /// No description provided for @apiErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'This change conflicts with newer data. Refresh and try again.'**
  String get apiErrorConflict;

  /// No description provided for @apiErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some details are invalid. Check them and try again.'**
  String get apiErrorValidation;

  /// No description provided for @apiErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get apiErrorRateLimited;

  /// No description provided for @apiErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again shortly.'**
  String get apiErrorServer;

  /// No description provided for @apiErrorFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large. Choose a smaller file.'**
  String get apiErrorFileTooLarge;

  /// No description provided for @apiErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get apiErrorGeneric;

  /// No description provided for @apiErrorAccountDeactivated.
  ///
  /// In en, this message translates to:
  /// **'This account is deactivated. Contact support for help.'**
  String get apiErrorAccountDeactivated;

  /// No description provided for @apiErrorEmailVerificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Verify your email before continuing.'**
  String get apiErrorEmailVerificationRequired;

  /// No description provided for @apiErrorInvalidLink.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or has expired. Request a new one.'**
  String get apiErrorInvalidLink;

  /// No description provided for @apiErrorCurrentPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get apiErrorCurrentPasswordIncorrect;

  /// No description provided for @apiErrorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Add an email address to continue.'**
  String get apiErrorEmailRequired;

  /// No description provided for @apiErrorEmailMismatch.
  ///
  /// In en, this message translates to:
  /// **'That email does not match this account.'**
  String get apiErrorEmailMismatch;

  /// No description provided for @apiErrorNoEmailOnAccount.
  ///
  /// In en, this message translates to:
  /// **'This account has no email address. Add one before continuing.'**
  String get apiErrorNoEmailOnAccount;

  /// No description provided for @apiErrorAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is already verified.'**
  String get apiErrorAlreadyVerified;

  /// No description provided for @apiErrorPasswordChangeRequired.
  ///
  /// In en, this message translates to:
  /// **'Change your temporary password to continue.'**
  String get apiErrorPasswordChangeRequired;

  /// No description provided for @apiErrorPortalAccessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Driver accounts cannot use the Fleet Portal.'**
  String get apiErrorPortalAccessRestricted;

  /// No description provided for @apiErrorFleetAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'An active Enterprise organization membership is required.'**
  String get apiErrorFleetAccessRequired;

  /// No description provided for @apiErrorPlanLimit.
  ///
  /// In en, this message translates to:
  /// **'Your plan limit was reached. Upgrade to continue.'**
  String get apiErrorPlanLimit;

  /// No description provided for @apiErrorReadOnlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan makes this record read-only. Upgrade to edit it.'**
  String get apiErrorReadOnlyPlan;

  /// No description provided for @apiErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Your email, username, or password is incorrect.'**
  String get apiErrorInvalidCredentials;

  /// No description provided for @apiErrorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in or reset its password.'**
  String get apiErrorEmailTaken;

  /// No description provided for @apiErrorCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect, expired, or already used. Request a new code.'**
  String get apiErrorCodeInvalid;

  /// No description provided for @apiErrorProviderNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not available yet. Use email sign-in.'**
  String get apiErrorProviderNotConfigured;

  /// No description provided for @apiErrorFlowExpired.
  ///
  /// In en, this message translates to:
  /// **'Sign-in expired or did not complete. Start again.'**
  String get apiErrorFlowExpired;

  /// No description provided for @apiErrorDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not send the email. Try again shortly.'**
  String get apiErrorDeliveryFailed;

  /// No description provided for @apiErrorDuplicatePlate.
  ///
  /// In en, this message translates to:
  /// **'A vehicle with this plate already exists in your garage.'**
  String get apiErrorDuplicatePlate;

  /// No description provided for @apiErrorDuplicateVin.
  ///
  /// In en, this message translates to:
  /// **'A vehicle with this VIN already exists.'**
  String get apiErrorDuplicateVin;

  /// No description provided for @apiErrorMileage.
  ///
  /// In en, this message translates to:
  /// **'Odometer cannot be lower than the last recorded value.'**
  String get apiErrorMileage;

  /// No description provided for @apiErrorCurrency.
  ///
  /// In en, this message translates to:
  /// **'This amount uses a currency that is no longer available. Update it and try again.'**
  String get apiErrorCurrency;

  /// No description provided for @apiErrorVehicleNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'This vehicle is no longer assigned to you.'**
  String get apiErrorVehicleNotAssigned;

  /// No description provided for @apiErrorInvitation.
  ///
  /// In en, this message translates to:
  /// **'This invitation is invalid, expired, or already used.'**
  String get apiErrorInvitation;

  /// No description provided for @apiErrorAccountLinkRequired.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Sign in, then connect this sign-in method from Account connections.'**
  String get apiErrorAccountLinkRequired;

  /// No description provided for @syncErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not sync'**
  String get syncErrorTitle;

  /// No description provided for @syncErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline or the connection is unstable. Your changes are saved on this device and will sync when you connect again.'**
  String get syncErrorNetwork;

  /// No description provided for @syncErrorSession.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to keep syncing. Your changes are saved on this device.'**
  String get syncErrorSession;

  /// No description provided for @syncErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server is unavailable right now. Your changes are saved and will retry automatically.'**
  String get syncErrorServer;

  /// No description provided for @syncErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many sync attempts. Your changes are saved and will retry shortly.'**
  String get syncErrorRateLimited;

  /// No description provided for @syncErrorPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan limit was reached. Some changes are waiting until you upgrade.'**
  String get syncErrorPlan;

  /// No description provided for @syncErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'Your storage is full. Free up space or upgrade to keep syncing.'**
  String get syncErrorStorage;

  /// No description provided for @syncErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to sync these changes. Check your account access.'**
  String get syncErrorForbidden;

  /// No description provided for @syncErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'Some changes conflict with newer data. They are saved and will retry.'**
  String get syncErrorConflict;

  /// No description provided for @syncErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'The server could not accept some changes. They are saved and will retry.'**
  String get syncErrorValidation;

  /// No description provided for @syncErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Some changes have not synced. Your changes are saved on this device. Tap Retry to try again.'**
  String get syncErrorGeneric;

  /// No description provided for @authLoadAccessFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load account access. Check your connection and try again.'**
  String get authLoadAccessFailed;

  /// No description provided for @settingsSyncBeforeLogout.
  ///
  /// In en, this message translates to:
  /// **'Sync required before logout'**
  String get settingsSyncBeforeLogout;

  /// No description provided for @settingsLogoutPendingSummary.
  ///
  /// In en, this message translates to:
  /// **'{changes} changes and {uploads} uploads have not synced. Retry syncing before logging out. If a change cannot be synced, you can explicitly discard it. Discarded data cannot be restored.'**
  String settingsLogoutPendingSummary(int changes, int uploads);

  /// No description provided for @settingsDiscardAndLogout.
  ///
  /// In en, this message translates to:
  /// **'Discard changes and log out'**
  String get settingsDiscardAndLogout;

  /// No description provided for @settingsDiscardLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'Permanently discard all unsynced changes and uploads, delete local-only Notes, and clear every app preference on this device? Synced server records will remain available.'**
  String get settingsDiscardLogoutBody;

  /// No description provided for @settingsClearLocalData.
  ///
  /// In en, this message translates to:
  /// **'Clear local data'**
  String get settingsClearLocalData;

  /// No description provided for @settingsAccountLockedBody.
  ///
  /// In en, this message translates to:
  /// **'This device still holds data from the previous account. Sign in to that same account to finish syncing, or explicitly discard the local data before using another account.'**
  String get settingsAccountLockedBody;

  /// No description provided for @suggestedItemsSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get suggestedItemsSetUp;

  /// No description provided for @planItemFormNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get planItemFormNextDate;

  /// No description provided for @planItemFormNextOdometer.
  ///
  /// In en, this message translates to:
  /// **'Next due odometer'**
  String get planItemFormNextOdometer;

  /// No description provided for @planDueTargetRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a due date or odometer reading.'**
  String get planDueTargetRequired;

  /// No description provided for @planRepeatTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a repeat time of at least 1 month.'**
  String get planRepeatTimeRequired;

  /// No description provided for @planRepeatDistanceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a repeat distance greater than zero.'**
  String get planRepeatDistanceRequired;

  /// No description provided for @suggestedItemsAlreadySetUp.
  ///
  /// In en, this message translates to:
  /// **'Already set up'**
  String get suggestedItemsAlreadySetUp;

  /// No description provided for @dashboardChooseVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an active vehicle'**
  String get dashboardChooseVehicleTitle;

  /// No description provided for @dashboardChooseVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Go to Garage and activate a vehicle to see its dashboard.'**
  String get dashboardChooseVehicleBody;

  /// No description provided for @dashboardChooseVehicleAction.
  ///
  /// In en, this message translates to:
  /// **'Go to Garage'**
  String get dashboardChooseVehicleAction;

  /// No description provided for @dashboardVehicleLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your vehicles'**
  String get dashboardVehicleLoadFailed;

  /// No description provided for @dashboardVehicleLoadRetryBody.
  ///
  /// In en, this message translates to:
  /// **'Retry to check your account’s vehicles.'**
  String get dashboardVehicleLoadRetryBody;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @moreManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get moreManagement;

  /// No description provided for @morePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get morePreferences;

  /// No description provided for @moreSupport.
  ///
  /// In en, this message translates to:
  /// **'Support & Information'**
  String get moreSupport;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String aboutVersion(String version, String build);

  /// No description provided for @aboutLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Please try again.'**
  String get aboutLinkError;

  /// No description provided for @sharedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared Users'**
  String get sharedUsersTitle;

  /// No description provided for @sharedUsersPending.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get sharedUsersPending;

  /// No description provided for @sharedUsersExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get sharedUsersExpired;

  /// No description provided for @sharedUsersUsed.
  ///
  /// In en, this message translates to:
  /// **'{count} vehicle shares used'**
  String sharedUsersUsed(int count);

  /// No description provided for @sharedUsersRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} sharing slots remaining'**
  String sharedUsersRemaining(int count);

  /// No description provided for @sharedUsersUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited sharing'**
  String get sharedUsersUnlimited;

  /// No description provided for @sharedUsersVehicleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} vehicles'**
  String sharedUsersVehicleCount(int count);

  /// No description provided for @sharedUsersQuotaHelp.
  ///
  /// In en, this message translates to:
  /// **'Each active vehicle share uses one slot, even for the same person. Pending invitations do not use slots. Per-vehicle limits still apply.'**
  String get sharedUsersQuotaHelp;

  /// No description provided for @sharedUsersUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Need more sharing slots?'**
  String get sharedUsersUpgradeTitle;

  /// No description provided for @sharedUsersUpgradeBody.
  ///
  /// In en, this message translates to:
  /// **'Explore premium plans to share with more people.'**
  String get sharedUsersUpgradeBody;

  /// No description provided for @sharedUsersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open a vehicle in My Garage to manage sharing and invite someone.'**
  String get sharedUsersEmptyBody;

  /// No description provided for @sharedUsersCached.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Showing the last saved overview.'**
  String get sharedUsersCached;

  /// No description provided for @sharedUsersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Connect to load your shared users, then try again.'**
  String get sharedUsersLoadError;

  /// No description provided for @sharedUsersUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String sharedUsersUpdated(String date);

  /// No description provided for @dashboardVehiclesNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Your vehicles are not on this device yet'**
  String get dashboardVehiclesNotDownloaded;

  /// No description provided for @dashboardVehiclesNotDownloadedBody.
  ///
  /// In en, this message translates to:
  /// **'Open Sync Status to download your account’s vehicles.'**
  String get dashboardVehiclesNotDownloadedBody;

  /// No description provided for @attachmentProcessing.
  ///
  /// In en, this message translates to:
  /// **'Preparing attachment…'**
  String get attachmentProcessing;

  /// No description provided for @attachmentImageError.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare this image. Please choose another image.'**
  String get attachmentImageError;

  /// No description provided for @documentsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get documentsFilterAll;

  /// No description provided for @documentsFilterPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get documentsFilterPhotos;

  /// No description provided for @documentsFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching documents'**
  String get documentsFilterEmpty;

  /// No description provided for @documentsFilterEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose another file type or add a document.'**
  String get documentsFilterEmptyBody;

  /// No description provided for @planItemInitialServiceRequired.
  ///
  /// In en, this message translates to:
  /// **'Initial service required'**
  String get planItemInitialServiceRequired;

  /// No description provided for @vehicleDetailWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get vehicleDetailWarranty;

  /// No description provided for @vehicleDetailWarrantyActive.
  ///
  /// In en, this message translates to:
  /// **'Active warranty'**
  String get vehicleDetailWarrantyActive;

  /// No description provided for @vehicleDetailWarrantyMileage.
  ///
  /// In en, this message translates to:
  /// **'{mileage} km limit'**
  String vehicleDetailWarrantyMileage(String mileage);

  /// No description provided for @vehicleDetailHandoverReceipt.
  ///
  /// In en, this message translates to:
  /// **'Handover receipt'**
  String get vehicleDetailHandoverReceipt;

  /// No description provided for @vehicleDetailReceiptCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get vehicleDetailReceiptCompleted;

  /// No description provided for @vehicleDetailReceiptView.
  ///
  /// In en, this message translates to:
  /// **'View what you received'**
  String get vehicleDetailReceiptView;

  /// No description provided for @handoverReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover receipt'**
  String get handoverReceiptTitle;

  /// No description provided for @handoverReceiptNotFound.
  ///
  /// In en, this message translates to:
  /// **'No handover receipt'**
  String get handoverReceiptNotFound;

  /// No description provided for @handoverReceiptNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This vehicle was not received through a showroom handover.'**
  String get handoverReceiptNotFoundBody;

  /// No description provided for @handoverReceiptSaleDate.
  ///
  /// In en, this message translates to:
  /// **'Sale date'**
  String get handoverReceiptSaleDate;

  /// No description provided for @handoverReceiptMileage.
  ///
  /// In en, this message translates to:
  /// **'Odometer at handover'**
  String get handoverReceiptMileage;

  /// No description provided for @handoverReceiptStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get handoverReceiptStatus;

  /// No description provided for @handoverReceiptCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get handoverReceiptCompleted;

  /// No description provided for @handoverReceiptCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on'**
  String get handoverReceiptCompletedOn;

  /// No description provided for @handoverReceiptPlan.
  ///
  /// In en, this message translates to:
  /// **'Maintenance plan'**
  String get handoverReceiptPlan;

  /// No description provided for @handoverReceiptPlanItem.
  ///
  /// In en, this message translates to:
  /// **'Plan item'**
  String get handoverReceiptPlanItem;

  /// No description provided for @handoverReceiptNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No maintenance plan was copied.'**
  String get handoverReceiptNoPlan;

  /// No description provided for @handoverReceiptInitialService.
  ///
  /// In en, this message translates to:
  /// **'Initial service'**
  String get handoverReceiptInitialService;

  /// No description provided for @handoverReceiptWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get handoverReceiptWarranty;

  /// No description provided for @handoverReceiptWarrantyDuration.
  ///
  /// In en, this message translates to:
  /// **'{years} year warranty'**
  String handoverReceiptWarrantyDuration(int years);

  /// No description provided for @handoverReceiptWarrantyMileage.
  ///
  /// In en, this message translates to:
  /// **'{mileage} km mileage limit'**
  String handoverReceiptWarrantyMileage(String mileage);

  /// No description provided for @handoverReceiptWarrantyCoverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get handoverReceiptWarrantyCoverage;

  /// No description provided for @handoverReceiptWarrantyExclusions.
  ///
  /// In en, this message translates to:
  /// **'Exclusions'**
  String get handoverReceiptWarrantyExclusions;

  /// No description provided for @handoverReceiptWarrantyWorkshops.
  ///
  /// In en, this message translates to:
  /// **'Approved workshops'**
  String get handoverReceiptWarrantyWorkshops;

  /// No description provided for @handoverReceiptHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'This receipt covers the vehicle and plan you received. The seller’s service and expense records stay private.'**
  String get handoverReceiptHistoryNote;

  /// No description provided for @accountCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Account code'**
  String get accountCodeTitle;

  /// No description provided for @accountCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy account ID'**
  String get accountCodeCopy;

  /// No description provided for @accountCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Account ID copied'**
  String get accountCodeCopied;

  /// No description provided for @accountCodeExplanation.
  ///
  /// In en, this message translates to:
  /// **'This code identifies your account only. It is not a login or consent, and it does not give anyone access to your garage.'**
  String get accountCodeExplanation;

  /// No description provided for @profileAccountCode.
  ///
  /// In en, this message translates to:
  /// **'Account code'**
  String get profileAccountCode;

  /// No description provided for @profileAccountCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show or scan to identify your account'**
  String get profileAccountCodeSubtitle;

  /// No description provided for @incidentTitle.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get incidentTitle;

  /// No description provided for @incidentReport.
  ///
  /// In en, this message translates to:
  /// **'Report incident'**
  String get incidentReport;

  /// No description provided for @incidentDetails.
  ///
  /// In en, this message translates to:
  /// **'Incident details'**
  String get incidentDetails;

  /// No description provided for @incidentAccident.
  ///
  /// In en, this message translates to:
  /// **'Accident'**
  String get incidentAccident;

  /// No description provided for @incidentBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get incidentBreakdown;

  /// No description provided for @incidentDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get incidentDamage;

  /// No description provided for @incidentOther.
  ///
  /// In en, this message translates to:
  /// **'Other incident'**
  String get incidentOther;

  /// No description provided for @incidentOpen.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get incidentOpen;

  /// No description provided for @incidentClosed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get incidentClosed;

  /// No description provided for @incidentAccess.
  ///
  /// In en, this message translates to:
  /// **'Fleet access is required.'**
  String get incidentAccess;

  /// No description provided for @incidentRetryList.
  ///
  /// In en, this message translates to:
  /// **'Retry loading incidents'**
  String get incidentRetryList;

  /// No description provided for @incidentRetryDetails.
  ///
  /// In en, this message translates to:
  /// **'Retry loading incident'**
  String get incidentRetryDetails;

  /// No description provided for @incidentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No incidents to show.'**
  String get incidentEmpty;

  /// No description provided for @incidentPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get incidentPrevious;

  /// No description provided for @incidentNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get incidentNext;

  /// No description provided for @incidentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Incident submitted.'**
  String get incidentSubmitted;

  /// No description provided for @incidentReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get incidentReviewNote;

  /// No description provided for @incidentPhotoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get incidentPhotoUnavailable;

  /// No description provided for @incidentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Incident photo'**
  String get incidentPhoto;

  /// No description provided for @incidentPickerError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the photo picker.'**
  String get incidentPickerError;

  /// No description provided for @incidentSubmissionConflict.
  ///
  /// In en, this message translates to:
  /// **'This report may already have been submitted. Check Reports before submitting again.'**
  String get incidentSubmissionConflict;

  /// No description provided for @incidentSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Could not submit your report. Check your connection and try again.'**
  String get incidentSubmitError;

  /// No description provided for @incidentEventTime.
  ///
  /// In en, this message translates to:
  /// **'Event time'**
  String get incidentEventTime;

  /// No description provided for @incidentCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get incidentCategory;

  /// No description provided for @incidentDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get incidentDescription;

  /// No description provided for @incidentDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a description.'**
  String get incidentDescriptionRequired;

  /// No description provided for @incidentRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get incidentRemovePhoto;

  /// No description provided for @incidentAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get incidentAddPhotos;

  /// No description provided for @incidentSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get incidentSubmitting;

  /// No description provided for @incidentSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit incident'**
  String get incidentSubmit;

  /// No description provided for @tripLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip Log'**
  String get tripLogTitle;

  /// No description provided for @tripStart.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get tripStart;

  /// No description provided for @tripEnd.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get tripEnd;

  /// No description provided for @tripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip in progress'**
  String get tripInProgress;

  /// No description provided for @tripCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel trip'**
  String get tripCancel;

  /// No description provided for @tripLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load trips. Tap to retry.'**
  String get tripLoadFailed;

  /// No description provided for @tripEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get tripEmpty;

  /// No description provided for @tripEmptyHelp.
  ///
  /// In en, this message translates to:
  /// **'Start a trip now or log one you already finished.'**
  String get tripEmptyHelp;

  /// No description provided for @tripNoVehicle.
  ///
  /// In en, this message translates to:
  /// **'Choose an owned or assigned vehicle to log a trip.'**
  String get tripNoVehicle;

  /// No description provided for @tripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip history'**
  String get tripHistory;

  /// No description provided for @tripPending.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get tripPending;

  /// No description provided for @tripReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get tripReview;

  /// No description provided for @tripRejected.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get tripRejected;

  /// No description provided for @tripSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get tripSynced;

  /// No description provided for @tripAdd.
  ///
  /// In en, this message translates to:
  /// **'Add trip'**
  String get tripAdd;

  /// No description provided for @tripUseReading.
  ///
  /// In en, this message translates to:
  /// **'Use {reading}'**
  String tripUseReading(String reading);

  /// No description provided for @tripOrigin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get tripOrigin;

  /// No description provided for @tripClock.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get tripClock;

  /// No description provided for @tripMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get tripMoreDetails;

  /// No description provided for @tripReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get tripReason;

  /// No description provided for @tripEnergyCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated energy cost'**
  String get tripEnergyCost;

  /// No description provided for @tripEstimateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get tripEstimateUnavailable;

  /// No description provided for @tripDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get tripDeparture;

  /// No description provided for @tripFinishLater.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to finish the trip later.'**
  String get tripFinishLater;

  /// No description provided for @tripArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get tripArrival;

  /// No description provided for @tripAlreadyCompleted.
  ///
  /// In en, this message translates to:
  /// **'Trip already completed'**
  String get tripAlreadyCompleted;

  /// No description provided for @tripSaveCompleted.
  ///
  /// In en, this message translates to:
  /// **'Save completed trip'**
  String get tripSaveCompleted;

  /// No description provided for @tripOdometerDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance: {distance}'**
  String tripOdometerDistance(String distance);

  /// No description provided for @tripDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard trip'**
  String get tripDiscard;

  /// No description provided for @tripDiscardHelp.
  ///
  /// In en, this message translates to:
  /// **'The saved details for this trip will be removed from this device.'**
  String get tripDiscardHelp;

  /// No description provided for @tripKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep trip'**
  String get tripKeep;

  /// No description provided for @tripPurposePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get tripPurposePersonal;

  /// No description provided for @tripPurposeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get tripPurposeBusiness;

  /// No description provided for @tripPurposeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get tripPurposeDelivery;

  /// No description provided for @tripPurposeClient.
  ///
  /// In en, this message translates to:
  /// **'Client visit'**
  String get tripPurposeClient;

  /// No description provided for @tripPurposeBranch.
  ///
  /// In en, this message translates to:
  /// **'Inter-branch'**
  String get tripPurposeBranch;

  /// No description provided for @tripPurposeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get tripPurposeOther;

  /// No description provided for @tripVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get tripVehicle;

  /// No description provided for @tripDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination or route name'**
  String get tripDestination;

  /// No description provided for @tripPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get tripPurpose;

  /// No description provided for @tripRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter or choose a value.'**
  String get tripRequired;

  /// No description provided for @tripBillable.
  ///
  /// In en, this message translates to:
  /// **'Billable status'**
  String get tripBillable;

  /// No description provided for @tripBillableUnset.
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get tripBillableUnset;

  /// No description provided for @tripBillableYes.
  ///
  /// In en, this message translates to:
  /// **'Billable'**
  String get tripBillableYes;

  /// No description provided for @tripBillableNo.
  ///
  /// In en, this message translates to:
  /// **'Non-billable'**
  String get tripBillableNo;

  /// No description provided for @tripStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start date and time'**
  String get tripStartTime;

  /// No description provided for @tripEndTime.
  ///
  /// In en, this message translates to:
  /// **'End date and time'**
  String get tripEndTime;

  /// No description provided for @tripStartReading.
  ///
  /// In en, this message translates to:
  /// **'Starting odometer'**
  String get tripStartReading;

  /// No description provided for @tripEndReading.
  ///
  /// In en, this message translates to:
  /// **'Ending odometer'**
  String get tripEndReading;

  /// No description provided for @tripOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'Check the reading on your vehicle.'**
  String get tripOdometerHint;

  /// No description provided for @tripReadingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a reading with at most one decimal place.'**
  String get tripReadingInvalid;

  /// No description provided for @tripReadingLower.
  ///
  /// In en, this message translates to:
  /// **'The ending reading must be at least the starting reading.'**
  String get tripReadingLower;

  /// No description provided for @tripSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check the vehicle, readings, and times, then try again.'**
  String get tripSaveFailed;

  /// No description provided for @tripEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit trip'**
  String get tripEdit;

  /// No description provided for @tripSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get tripSaveChanges;

  /// No description provided for @tripVoid.
  ///
  /// In en, this message translates to:
  /// **'Void trip'**
  String get tripVoid;

  /// No description provided for @tripVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get tripVoided;

  /// No description provided for @tripVoidReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for voiding this trip'**
  String get tripVoidReason;

  /// No description provided for @tripLinkedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Linked expenses'**
  String get tripLinkedExpenses;

  /// No description provided for @tripNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No linked expenses.'**
  String get tripNoExpenses;

  /// No description provided for @tripAttachExpenses.
  ///
  /// In en, this message translates to:
  /// **'Choose linked expenses'**
  String get tripAttachExpenses;

  /// No description provided for @tripAddFuel.
  ///
  /// In en, this message translates to:
  /// **'Refuel or charge'**
  String get tripAddFuel;

  /// No description provided for @tripAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Log toll or parking'**
  String get tripAddExpense;

  /// No description provided for @tripParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get tripParking;

  /// No description provided for @tripTolls.
  ///
  /// In en, this message translates to:
  /// **'Tolls'**
  String get tripTolls;

  /// No description provided for @tripAttachToTrip.
  ///
  /// In en, this message translates to:
  /// **'Link this record to the trip'**
  String get tripAttachToTrip;

  /// No description provided for @tripLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved the record. Open Trip Log to link it again.'**
  String get tripLinkFailed;

  /// No description provided for @tripGpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip GPS'**
  String get tripGpsTitle;

  /// No description provided for @tripGpsTracking.
  ///
  /// In en, this message translates to:
  /// **'GPS recording is active'**
  String get tripGpsTracking;

  /// No description provided for @tripGpsRecord.
  ///
  /// In en, this message translates to:
  /// **'Record GPS path'**
  String get tripGpsRecord;

  /// No description provided for @tripGpsConsent.
  ///
  /// In en, this message translates to:
  /// **'Tracks this trip until you end it, even with the screen locked. Only you can view the path. AutoX keeps raw points for up to 30 days.'**
  String get tripGpsConsent;

  /// No description provided for @tripGpsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS is unavailable. You can still use the odometer.'**
  String get tripGpsUnavailable;

  /// No description provided for @tripGpsResume.
  ///
  /// In en, this message translates to:
  /// **'Resume GPS recording'**
  String get tripGpsResume;

  /// No description provided for @tripGpsPending.
  ///
  /// In en, this message translates to:
  /// **'GPS upload pending'**
  String get tripGpsPending;

  /// No description provided for @tripGpsComplete.
  ///
  /// In en, this message translates to:
  /// **'GPS coverage complete'**
  String get tripGpsComplete;

  /// No description provided for @tripGpsPartial.
  ///
  /// In en, this message translates to:
  /// **'GPS coverage incomplete'**
  String get tripGpsPartial;

  /// No description provided for @tripGpsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove GPS path'**
  String get tripGpsRemove;

  /// No description provided for @routesDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get routesDestination;

  /// No description provided for @routesStopsOnly.
  ///
  /// In en, this message translates to:
  /// **'Stops only · No saved path'**
  String get routesStopsOnly;

  /// No description provided for @routesPlannedPath.
  ///
  /// In en, this message translates to:
  /// **'Planned path · North up · Pinch to zoom'**
  String get routesPlannedPath;

  /// No description provided for @routesCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Path coordinates'**
  String get routesCoordinates;

  /// No description provided for @routesTitle.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get routesTitle;

  /// No description provided for @routesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Sync routes'**
  String get routesRefresh;

  /// No description provided for @routesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assigned routes. Connect to download your assignments.'**
  String get routesEmpty;

  /// No description provided for @routesProgressReview.
  ///
  /// In en, this message translates to:
  /// **'Some stop or route updates need review.'**
  String get routesProgressReview;

  /// No description provided for @routesInspection.
  ///
  /// In en, this message translates to:
  /// **'Pre-trip inspection'**
  String get routesInspection;

  /// No description provided for @routesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get routesCompleted;

  /// No description provided for @routesSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get routesSkipped;

  /// No description provided for @routesArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get routesArrived;

  /// No description provided for @routesStopPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get routesStopPending;

  /// No description provided for @routesFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish route'**
  String get routesFinish;

  /// No description provided for @routesSkipReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for skipping'**
  String get routesSkipReason;

  /// No description provided for @receiptScan.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get receiptScan;

  /// No description provided for @receiptReview.
  ///
  /// In en, this message translates to:
  /// **'Review receipt'**
  String get receiptReview;

  /// No description provided for @receiptSource.
  ///
  /// In en, this message translates to:
  /// **'Choose a source'**
  String get receiptSource;

  /// No description provided for @receiptShare.
  ///
  /// In en, this message translates to:
  /// **'People with access to this vehicle can see saved receipts.'**
  String get receiptShare;

  /// No description provided for @receiptCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop or rotate'**
  String get receiptCrop;

  /// No description provided for @receiptRead.
  ///
  /// In en, this message translates to:
  /// **'Read receipt'**
  String get receiptRead;

  /// No description provided for @receiptManual.
  ///
  /// In en, this message translates to:
  /// **'Choose log type'**
  String get receiptManual;

  /// No description provided for @receiptUnreadable.
  ///
  /// In en, this message translates to:
  /// **'No usable details found. Choose a log type to attach the receipt and enter details yourself.'**
  String get receiptUnreadable;

  /// No description provided for @receiptDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This receipt is already attached'**
  String get receiptDuplicate;

  /// No description provided for @receiptView.
  ///
  /// In en, this message translates to:
  /// **'View existing'**
  String get receiptView;

  /// No description provided for @receiptAnyway.
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get receiptAnyway;

  /// No description provided for @receiptResume.
  ///
  /// In en, this message translates to:
  /// **'Resume receipt'**
  String get receiptResume;

  /// No description provided for @receiptDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard receipt draft?'**
  String get receiptDiscard;

  /// No description provided for @receiptProblem.
  ///
  /// In en, this message translates to:
  /// **'Could not open this receipt. Check the file and connection, or choose another file.'**
  String get receiptProblem;

  /// No description provided for @receiptCheck.
  ///
  /// In en, this message translates to:
  /// **'Check highlighted values against the receipt before saving.'**
  String get receiptCheck;

  /// No description provided for @receiptMerchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get receiptMerchant;

  /// No description provided for @receiptTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get receiptTax;

  /// No description provided for @receiptPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get receiptPrice;

  /// No description provided for @receiptRows.
  ///
  /// In en, this message translates to:
  /// **'Line items'**
  String get receiptRows;

  /// No description provided for @receiptContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get receiptContinue;

  /// No description provided for @receiptEmpty.
  ///
  /// In en, this message translates to:
  /// **'No eligible documents for this vehicle.'**
  String get receiptEmpty;

  /// No description provided for @receiptNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Select a vehicle you can add records to.'**
  String get receiptNoAccess;

  /// No description provided for @receiptPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get receiptPage;

  /// No description provided for @receiptUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get receiptUnit;

  /// No description provided for @receiptDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get receiptDescription;

  /// No description provided for @receiptGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get receiptGallery;

  /// No description provided for @receiptCheckField.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get receiptCheckField;

  /// No description provided for @receiptPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview receipt'**
  String get receiptPreview;

  /// No description provided for @receiptLimit.
  ///
  /// In en, this message translates to:
  /// **'Select a PDF up to 15 MB.'**
  String get receiptLimit;

  /// No description provided for @receiptInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the date and numeric fields.'**
  String get receiptInvalid;

  /// No description provided for @receiptReading.
  ///
  /// In en, this message translates to:
  /// **'Reading receipt…'**
  String get receiptReading;

  /// No description provided for @receiptConfirm.
  ///
  /// In en, this message translates to:
  /// **'I checked the highlighted values'**
  String get receiptConfirm;

  /// No description provided for @receiptNote.
  ///
  /// In en, this message translates to:
  /// **'Tax and unit price are for review only. The original receipt stays attached.'**
  String get receiptNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'my'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'my':
      return AppLocalizationsMy();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
