import '../../features/receipts/domain/receipt_handoff.dart';
import '../../features/receipts/presentation/receipt_screen.dart';
import '../../features/fleet_routes/driver_routes_screen.dart';
import '../../features/trips/trip_log_screen.dart';
import '../storage/account_lifecycle.dart';
import '../../features/pricing/presentation/gift_redemption_screen.dart';
import '../../features/pricing/presentation/pricing_screen.dart';
import '../analytics/analytics.dart';
import '../providers.dart';
import '../../features/fleet/providers.dart';
import '../storage/entry_preferences.dart';
import '../../features/auth/presentation/screens/introduction_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/auth/presentation/screens/first_vehicle_screen.dart';
import '../../features/auth/presentation/screens/account_connections_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/forced_change_password_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/auth_loading_screen.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/dashboard/presentation/screens/activity_history_screen.dart';
import '../../features/documents/domain/entities/document.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/documents/presentation/screens/document_form_screen.dart';
import '../../features/documents/presentation/screens/document_viewer_screen.dart';
import '../../features/expenses/presentation/screens/expense_detail_screen.dart';
import '../../features/expenses/presentation/screens/expense_form_screen.dart';
import '../../features/fleet/presentation/screens/driver_inspection_screen.dart';
import '../../features/fleet/presentation/screens/driver_report_issue_screen.dart';
import '../../features/fleet/presentation/screens/driver_reports_screen.dart';
import '../../features/fuel/domain/entities/fuel_catalog_type.dart';
import '../../features/fuel/presentation/screens/fuel_log_detail_screen.dart';
import '../../features/fuel/presentation/screens/fuel_log_form_screen.dart';
import '../../features/fuel/presentation/screens/fuel_logs_screen.dart';
import '../../features/fuel/presentation/screens/fuel_type_form_screen.dart';
import '../../features/fuel/presentation/screens/fuel_types_screen.dart';
import 'garage_overview_screen.dart';
import '../../features/garage/presentation/screens/vehicle_detail_screen.dart';
import '../../features/garage/presentation/screens/vehicle_form_screen.dart';
import '../../features/handover/presentation/screens/handover_receipt_screen.dart';
import '../../features/insurance/presentation/screens/insurance_screen.dart';
import '../../features/maintenance/domain/entities/service_record.dart';
import '../../features/maintenance/presentation/screens/maintenance_plan_screen.dart';
import '../../features/maintenance/presentation/screens/maintenance_success_screen.dart';
import '../../features/maintenance/presentation/screens/plan_item_form_screen.dart';
import '../../features/maintenance/presentation/screens/register_service_screen.dart';
import '../../features/maintenance/presentation/screens/service_detail_screen.dart';
import '../../features/maintenance/presentation/screens/service_history_screen.dart';
import '../../features/maintenance/presentation/screens/suggested_items_screen.dart';
import '../../features/notifications/presentation/screens/notification_feed_screen.dart';
import '../../features/notifications/presentation/screens/vehicle_recap_screen.dart';
import '../../features/notes/presentation/screens/note_form_screen.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/onboarding/presentation/screens/help_screen.dart';
import '../../features/parts/presentation/screens/part_form_screen.dart';
import '../../features/parts/presentation/screens/parts_screen.dart';
import '../../features/profile/presentation/screens/profile_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_form_screen.dart';
import '../../features/profile/presentation/screens/account_code_screen.dart';
import '../../features/settings/presentation/screens/appearance_screen.dart';
import '../../features/settings/presentation/screens/localization_screen.dart';
import '../../features/settings/presentation/screens/reminders_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/preferences_screen.dart';
import '../../features/settings/presentation/screens/about_screen.dart';
import '../../features/vehicle_sharing/presentation/screens/shared_users_screen.dart';
import '../../features/settings/presentation/screens/units_formats_screen.dart';
import '../../features/stats/presentation/screens/stats_report_screen.dart';
import '../../features/vehicle_sharing/domain/share_invite_link.dart';
import '../../features/vehicle_sharing/presentation/screens/accept_invite_screen.dart';
import '../../features/vehicle_sharing/presentation/screens/join_by_code_screen.dart';
import '../../features/vehicle_sharing/presentation/screens/scan_share_qr_screen.dart';
import '../../features/vehicle_sharing/presentation/screens/share_management_screen.dart';
import '../../features/vehicle_sharing/presentation/screens/share_vehicle_screen.dart';
import '../../features/vehicle_sharing/presentation/screens/shared_vehicles_screen.dart';
import '../../features/sync/presentation/screens/pending_changes_screen.dart';
import '../../features/sync/presentation/screens/sync_status_screen.dart';
import 'app_shell.dart';
import 'deep_links.dart';
import 'routes.dart';
import 'tab_switchers.dart';
import '../../features/fuel/domain/entities/fuel_log.dart';
import '../../features/fuel/presentation/screens/fuel_log_success_screen.dart';
import '../../features/expenses/domain/entities/expense.dart';
import '../../features/expenses/presentation/screens/expense_success_screen.dart';

/// Root navigator. Nested screens set [GoRoute.parentNavigatorKey] to this
/// so they cover the tab shell instead of sitting above the bottom bar.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final goRouterProvider = Provider<GoRouter>((ref) {
  ref.watch(accountEpochProvider);
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  ref.listen(entitlementsProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      // A QR scanned by the system camera opens `dco://vehicle/share/join`.
      // Normalize it first so the usual sign-in/verification guards below
      // apply to the join screen it maps to.
      final deepLink = deepLinkLocation(state.uri);
      if (deepLink != null) return deepLink;

      final session = ref.read(sessionControllerProvider);
      final location = state.matchedLocation;
      final onAuth = AppRoutes.authPaths.contains(location);
      final onSplash = location == AppRoutes.splash;
      final onChangePassword = location == AppRoutes.changePassword;

      if (session.error is SessionRestoreFailure) {
        return onSplash ? null : AppRoutes.splash;
      }
      if (session.isLoading) {
        // Keep entered credentials and validation feedback mounted during login/signup.
        if (onAuth) return null;
        return onSplash ? null : AppRoutes.splash;
      }

      final signedIn = session.valueOrNull != null;
      final collaboration =
          location == AppRoutes.vehicleShareAccept ||
          location == AppRoutes.vehicleShareJoin ||
          location == AppRoutes.vehicleShareScan ||
          RegExp(r'^/vehicle/[^/]+/share/new$').hasMatch(location);
      if (!signedIn) {
        if (collaboration) {
          ref.read(pendingCollaborationProvider.notifier).state = state.uri
              .toString();
        }
        if (onAuth) return null;
        final introHandled =
            ref.read(entryPreferencesProvider).valueOrNull?.completed ?? false;
        return introHandled ? AppRoutes.login : AppRoutes.introduction;
      }

      final user = session.valueOrNull?.user;
      final mustChange = user?.mustChangePassword ?? false;

      if (mustChange && !onChangePassword) return AppRoutes.changePassword;

      if (!ref.read(appConfigProvider).mockAuth &&
          !mustChange &&
          ref.read(entitlementsProvider).valueOrNull == null) {
        return onSplash ? null : AppRoutes.splash;
      }
      if (ref.read(driverOrganizationIdProvider) != null &&
          (location == AppRoutes.pricing ||
              location == AppRoutes.redeemGift ||
              location == AppRoutes.vehicleNew ||
              collaboration ||
              location.contains('/share') ||
              location == AppRoutes.firstVehicle ||
              RegExp(r'^/dashboard/garage/[^/]+/edit$').hasMatch(location) ||
              location == AppRoutes.maintenancePlanNew ||
              location == AppRoutes.maintenanceSuggested ||
              RegExp(r'^/maintenance-plan/[^/]+/edit$').hasMatch(location))) {
        return AppRoutes.dashboard;
      }
      if (onAuth || onSplash) {
        return ref.read(postAuthRouteProvider) ??
            ref.read(pendingCollaborationProvider) ??
            AppRoutes.dashboard;
      }

      if (collaboration && user?.emailVerified != true) {
        ref.read(pendingCollaborationProvider.notifier).state = state.uri
            .toString();
        return AppRoutes.verifyEmail;
      }

      return null;
    },
    routes: [
      if (receiptScanningEnabled)
        GoRoute(path: AppRoutes.receiptScan, builder: (context,state)=>const ReceiptScreen()),
      GoRoute(
        path: AppRoutes.pricing,
        builder: (context, state) => const PricingScreen(),
        routes: [
          GoRoute(
            path: 'redeem',
            builder: (context, state) => const GiftRedemptionScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.firstVehicle,
        builder: (context, state) => const FirstVehicleScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountConnections,
        builder: (context, state) => const AccountConnectionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const AuthLoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.introduction,
        builder: (context, state) => const IntroductionScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ForcedChangePasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const GarageTabScreen(),
                routes: [
                  GoRoute(
                    path: 'garage',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const GarageOverviewScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const VehicleFormScreen(),
                      ),
                      GoRoute(
                        path: ':vehicleId/edit',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => VehicleFormScreen(
                          vehicleId: state.pathParameters['vehicleId'],
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'notifications',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const NotificationFeedScreen(),
                    routes: [
                      GoRoute(
                        path: 'recap',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => VehicleRecapScreen(
                          month: state.uri.queryParameters['month'],
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'history',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ActivityHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'services',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ServiceHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'fuel',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const FuelLogsScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => FuelLogEntryScreen(
                      receipt: state.extra is ReceiptHandoff ? state.extra as ReceiptHandoff : null,
                          tripId: state.extra is String ? state.extra as String : null,
                          vehicleId: state.uri.queryParameters['vehicle'],
                        ),
                      ),
                      GoRoute(
                        path: 'success',
                        parentNavigatorKey: rootNavigatorKey,
                        redirect: (context, state) =>
                            state.extra is FuelLog ? null : AppRoutes.fuelLogs,
                        builder: (context, state) =>
                            FuelLogSuccessScreen(log: state.extra as FuelLog),
                      ),
                      GoRoute(
                        path: 'types',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const FuelTypesScreen(),
                        routes: [
                          GoRoute(
                            path: 'new',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => FuelTypeFormScreen(
                              initialKind: state.extra is FuelCatalogKind
                                  ? state.extra as FuelCatalogKind
                                  : null,
                            ),
                          ),
                          GoRoute(
                            path: ':fuelTypeId/edit',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => FuelTypeFormScreen(
                              fuelTypeId: state.pathParameters['fuelTypeId'],
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: ':logId/edit',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => FuelLogEntryScreen(
                          logId: state.pathParameters['logId'],
                        ),
                      ),
                      GoRoute(
                        path: ':logId',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => FuelLogDetailScreen(
                          logId: state.pathParameters['logId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.maintenance,
                builder: (context, state) => const MaintenanceTabScreen(),
                routes: [
                  GoRoute(
                    path: 'register',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => RegisterServiceScreen(
                      receipt: state.extra is ReceiptHandoff ? state.extra as ReceiptHandoff : null,
                      preselectedPlanItemId: state.uri.queryParameters['item'],
                      readingVehicleId: state.uri.queryParameters['reading'],
                    ),
                  ),
                  GoRoute(
                    path: 'success',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => MaintenanceSuccessScreen(
                      record: state.extra! as ServiceRecord,
                    ),
                  ),
                  GoRoute(
                    path: 'history/:serviceId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ServiceDetailScreen(
                      serviceId: state.pathParameters['serviceId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => RegisterServiceScreen(
                          editServiceId: state.pathParameters['serviceId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.expenses,
                builder: (context, state) => const ExpensesTabScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ExpenseFormScreen(
                      receipt: state.extra is ReceiptHandoff ? state.extra as ReceiptHandoff : null,
                      tripId: state.extra is String ? state.extra as String : null,
                      renewal: state.extra is Document ? state.extra as Document : null,
                    ),
                  ),
                  GoRoute(
                    path: 'success',
                    parentNavigatorKey: rootNavigatorKey,
                    redirect: (context, state) =>
                        state.extra is Expense ? null : AppRoutes.expenses,
                    builder: (context, state) =>
                        ExpenseSuccessScreen(expense: state.extra as Expense),
                  ),
                  GoRoute(
                    path: ':expenseId/edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ExpenseFormScreen(
                      expenseId: state.pathParameters['expenseId'],
                    ),
                  ),
                  GoRoute(
                    path: ':expenseId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ExpenseDetailScreen(
                      expenseId: state.pathParameters['expenseId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'preferences',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const PreferencesScreen(),
                  ),
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'shared-users',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const SharedUsersScreen(),
                  ),

                  GoRoute(
                    path: 'localization',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const LocalizationScreen(),
                  ),
                  GoRoute(
                    path: 'units',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const UnitsFormatsScreen(),
                  ),
                  GoRoute(
                    path: 'reminders',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const RemindersScreen(),
                  ),
                  GoRoute(
                    path: 'appearance',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AppearanceScreen(),
                  ),
                  GoRoute(
                    path: 'help',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const HelpScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // ── Drawer routes (top-level, overlay shell) ──

      // Documents
      GoRoute(
        path: AppRoutes.documents,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DocumentsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final rawCategory = state.uri.queryParameters['category'];
              return DocumentFormScreen(
                vehicleId: state.uri.queryParameters['vehicle'],
                category: rawCategory == null
                    ? null
                    : DocumentCategory.fromString(rawCategory),
              );
            },
          ),
          GoRoute(
            path: ':documentId/edit',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => DocumentFormScreen(
              renewing: state.uri.queryParameters['renew'] == 'true',
              documentId: state.pathParameters['documentId'],
            ),
          ),
          GoRoute(
            path: ':documentId/view',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => DocumentViewerScreen(
              documentId: state.pathParameters['documentId']!,
            ),
          ),
        ],
      ),

      // Parts
      GoRoute(
        path: AppRoutes.parts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PartsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const PartFormScreen(),
          ),
          GoRoute(
            path: ':partId/edit',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) =>
                PartFormScreen(partId: state.pathParameters['partId']),
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.tripLog,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => TripLogScreen(route: state.extra is Map<String, dynamic> ? state.extra as Map<String, dynamic> : null),
      ),

      GoRoute(
        path: AppRoutes.driverRoutes,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DriverRoutesScreen(),
      ),

      // Notes (local-only notebook)
      GoRoute(
        path: AppRoutes.notes,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotesScreen(),
        routes: [
          GoRoute(
            path: 'new',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const NoteFormScreen(),
          ),
          GoRoute(
            path: ':noteId',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) =>
                NoteFormScreen(noteId: state.pathParameters['noteId']),
          ),
        ],
      ),

      // Maintenance Plan
      GoRoute(
        path: AppRoutes.maintenancePlan,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MaintenancePlanScreen(
          showDone: state.uri.queryParameters['registered'] == '1',
        ),
        routes: [
          GoRoute(
            path: 'new',
            parentNavigatorKey: rootNavigatorKey,
            pageBuilder: (context, state) =>
                PlanItemFormPage(key: state.pageKey),
          ),
          GoRoute(
            path: 'suggested',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const SuggestedItemsScreen(),
          ),
          GoRoute(
            path: ':planItemId/edit',
            parentNavigatorKey: rootNavigatorKey,
            pageBuilder: (context, state) => PlanItemFormPage(
              key: state.pageKey,
              planItemId: state.pathParameters['planItemId'],
            ),
          ),
        ],
      ),

      // Insurance
      GoRoute(
        path: AppRoutes.insurance,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const InsuranceScreen(),
      ),

      // Stats
      GoRoute(
        path: AppRoutes.statsReport,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final tabName = state.uri.queryParameters['tab'];
          final tab = StatsReportTab.values
              .where((tab) => tab.name == tabName)
              .firstOrNull;
          return StatsReportScreen(
            key: ValueKey(tab),
            initialTab: tab ?? StatsReportTab.expense,
          );
        },
      ),
      for (final (path, tab) in [
        (AppRoutes.refuelStats, StatsReportTab.fuel),
        (AppRoutes.maintenanceStats, StatsReportTab.maintenance),
        (AppRoutes.expenseStats, StatsReportTab.expense),
      ])
        GoRoute(
          path: path,
          redirect: (_, _) => '${AppRoutes.statsReport}?tab=${tab.name}',
        ),

      // Sync
      GoRoute(
        path: AppRoutes.sync,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SyncStatusScreen(),
        routes: [
          GoRoute(
            path: 'pending',
            builder: (context, state) => const PendingChangesScreen(),
          ),
        ],
      ),

      // Vehicle sharing
      GoRoute(
        path: AppRoutes.sharedWithMe,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SharedVehiclesScreen(),
      ),
      GoRoute(
        path: AppRoutes.vehicleShareJoin,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => JoinByCodeScreen(
          initialCode: ShareInviteLink.tryParse(
            state.uri.queryParameters['code'] ?? '',
          )?.code,
        ),
        routes: [
          GoRoute(
            path: 'scan',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const ScanShareQrScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.vehicleShareAccept,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            AcceptInviteScreen(token: state.uri.queryParameters['token'] ?? ''),
      ),
      GoRoute(
        path: '/vehicle/:vehicleId/share',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => ShareManagementScreen(
          vehicleId: state.pathParameters['vehicleId']!,
        ),
        routes: [
          GoRoute(
            path: 'new',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => ShareVehicleScreen(
              vehicleId: state.pathParameters['vehicleId']!,
            ),
          ),
        ],
      ),

      // Driver flows
      GoRoute(
        path: AppRoutes.driverReportIssue,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DriverReportIssueScreen(),
      ),
      GoRoute(
        path: AppRoutes.driverFuelLog,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) => AppRoutes.fuelLogNew,
      ),
      GoRoute(
        path: AppRoutes.driverInspectionNew,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => DriverInspectionScreen(preTripOnly: state.extra == true),
      ),
      GoRoute(
        path: AppRoutes.driverMaintenancePlan,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) => AppRoutes.maintenancePlan,
      ),
      GoRoute(
        path: AppRoutes.driverMaintenanceSuggested,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) => AppRoutes.maintenancePlan,
      ),
      GoRoute(
        path: AppRoutes.driverRegisterService,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) => state.uri.queryParameters['plan'] == null
            ? AppRoutes.maintenanceRegister
            : AppRoutes.maintenanceRegisterItem(
                state.uri.queryParameters['plan']!,
              ),
      ),
      GoRoute(
        path: AppRoutes.driverReports,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DriverReportsScreen(),
      ),

      // Detail screens
      GoRoute(
        path: AppRoutes.vehicleDetail(':id'),
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            VehicleDetailScreen(vehicleId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.vehicleReceipt(':id'),
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            HandoverReceiptScreen(vehicleId: state.pathParameters['id']!),
      ),
      // /profile/edit and /profile/account-code must be registered before
      // /profile/:id or they are shadowed by the detail route.
      GoRoute(
        path: AppRoutes.profileEdit,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ProfileFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountCode,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AccountCodeScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileDetail(':id'),
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ProfileDetailScreen(userId: state.pathParameters['id']!),
      ),
    ],
  );
  AnalyticsEvent? previousVisit;
  router.routerDelegate.addListener(() {
    final match = router.routerDelegate.currentConfiguration.lastOrNull;
    final visit = switch (match?.matchedLocation) {
      AppRoutes.dashboard => AnalyticsEvent.dashboardOpened,
      AppRoutes.garage => AnalyticsEvent.garageOpened,
      _ => null,
    };
    if (visit == previousVisit) return;
    previousVisit = visit;
    if (visit != null) ref.read(analyticsProvider).track(visit);
  });
  ref.onDispose(router.dispose);
  return router;
});
