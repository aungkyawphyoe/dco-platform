import 'dart:async';

import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/app_router.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/storage/account_lifecycle.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/features/fleet/providers.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/notifications/data/reminder_sync_service.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/document_phone_reminders.dart';
import '../data/vehicle_phone_alerts.dart';
import '../domain/entities/notification.dart';
import '../domain/vehicle_alerts.dart';
import '../vehicle_alert_providers.dart';
import 'vehicle_alert_routes.dart';
import '../expiry_providers.dart';

/// Keeps local phone alerts in sync with maintenance and document deadlines.
class ReminderSyncController {
  ReminderSyncController(this._ref);

  final Ref _ref;
  Timer? _debounce;
  StreamSubscription<String>? _taps;
  bool _started = false;
  bool _disposed = false;
  bool _ready = false;
  bool _running = false;
  bool _rerun = false;

  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    final client = _ref.read(localNotificationClientProvider);
    await client.initialize();
    if (_disposed) return;
    _ready = true;
    _taps = client.taps.listen(openPayload);
    schedule();
    final launch = await client.consumeLaunchPayload();
    if (_disposed) return;
    if (launch != null) {
      await openPayload(launch);
    }
  }

  void schedule() {
    if (_disposed || !_ready) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(_run());
    });
  }

  Future<void> _run() async {
    if (_disposed) return;
    if (_running) {
      _rerun = true;
      return;
    }
    _running = true;
    try {
      await _sync();
    } catch (error) {
      debugPrint('Phone reminder refresh failed: ${error.runtimeType}');
    } finally {
      _running = false;
      if (_rerun) {
        _rerun = false;
        schedule();
      }
    }
  }

  Future<void> _sync() async {
    final userId = _ref.read(currentUserIdProvider);
    if (userId == null || _ref.read(accountTransitionProvider)) return;
    final epoch = _ref.read(accountEpochProvider);
    bool isCurrent() =>
        !_disposed &&
        !_ref.read(accountTransitionProvider) &&
        _ref.read(accountEpochProvider) == epoch &&
        _ref.read(currentUserIdProvider) == userId;

    final garage = await _ref
        .read(vehicleRepositoryProvider)
        .watchGarage(userId)
        .first;
    if (!isCurrent()) return;
    final items = await _ref
        .read(maintenanceRepositoryProvider)
        .watchAllPlans(userId)
        .first;
    if (!isCurrent()) return;

    final time = _ref.read(reminderTimeProvider).asData?.value;
    if (time == null) return;
    final expiry = _ref.read(documentExpirySourcesProvider);
    final store = _ref.read(documentExpiryStoreProvider);
    final leadDays = _ref.read(documentExpiryLeadDaysProvider).asData?.value;
    final locale = _ref.read(localeProvider);
    final scopeReady =
        _ref.read(appConfigProvider).mockAuth ||
        _ref.read(entitlementsProvider).valueOrNull != null;
    final tracked = scopeReady
        ? expiry.tracked
        : expiry.tracked.where((source) => source.vehicleId == null).toList();

    final vehicleAlerts = _ref.read(vehicleAlertCandidatesProvider);
    final vehicleStore = _ref.read(vehicleAlertStoreProvider);
    final phoneKinds = _ref
        .read(vehicleAlertPhonePreferencesProvider)
        .asData
        ?.value;
    final now = DateTime.now();
    if (vehicleStore != null && vehicleAlerts != null) {
      await vehicleStore.record(
        vehicleAlerts.where((alert) => !alert.fireAt.isAfter(now)).toList(),
        now,
      );
    }
    if (!isCurrent()) return;

    final allowed = await _ref
        .read(reminderSyncServiceProvider)
        .sync(
          userId: userId,
          garage: garage,
          items: items,
          lengthUnit: _ref.read(lengthUnitProvider),
          thresholds: _ref.read(reminderThresholdsProvider),
          time: time,
          locale: locale,
          hasAdditionalReminders:
              tracked.any((source) => source.expiresOn != null) ||
              (vehicleAlerts?.any(
                    (alert) =>
                        phoneKinds?.contains(alert.kind) == true &&
                        (alert.kind != VehicleAlertKind.monthlyRecap ||
                            alert.fireAt.isAfter(now)),
                  ) ??
                  false),
        );
    if (!isCurrent()) return;
    final client = _ref.read(localNotificationClientProvider);
    if (store != null && leadDays != null) {
      try {
        await DocumentPhoneReminders(client).sync(
          store: store,
          userId: userId,
          sources: tracked,
          vehiclesReady: expiry.vehiclesReady && scopeReady,
          licenseReady: expiry.licenseReady,
          leadDays: leadDays,
          time: time,
          allowed: allowed,
          locale: locale,
          isCurrent: isCurrent,
        );
      } catch (error) {
        debugPrint(
          'Document phone reminder refresh failed: ${error.runtimeType}',
        );
      }
    }
    if (vehicleStore != null &&
        vehicleAlerts != null &&
        phoneKinds != null &&
        isCurrent()) {
      await VehiclePhoneAlerts(client).sync(
        alerts: vehicleAlerts,
        enabled: allowed ? phoneKinds : const {},
        store: vehicleStore,
        userId: userId,
        locale: locale,
        now: DateTime.now(),
        isCurrent: isCurrent,
      );
    }
  }

  Future<void> openPayload(String payload) async {
    if (_disposed) return;
    final vehicleTap = VehiclePhoneAlerts.parseTap(payload);
    if (vehicleTap != null) {
      final userId = await _waitForUserId();
      if (_disposed || userId != vehicleTap.userId) return;
      if (!_ref.read(appConfigProvider).mockAuth &&
          _ref.read(entitlementsProvider).valueOrNull == null) {
        try {
          final entitlements = await _ref.read(entitlementsProvider.future);
          if (entitlements == null) return;
        } catch (_) {
          return;
        }
      }
      if (_disposed ||
          _ref.read(currentUserIdProvider) != userId ||
          _ref.read(accountTransitionProvider) ||
          _ref.read(driverOrganizationIdProvider) != null) {
        return;
      }
      final alert = vehicleTap.alert;
      if (alert.vehicleId case final vehicleId?) {
        final vehicle = await _ref
            .read(vehicleRepositoryProvider)
            .getById(vehicleId);
        if (vehicle == null || vehicle.archived || vehicle.userId != userId) {
          return;
        }
      }
      if (_disposed ||
          _ref.read(currentUserIdProvider) != userId ||
          _ref.read(accountTransitionProvider) ||
          _ref.read(driverOrganizationIdProvider) != null) {
        return;
      }
      final store = _ref.read(vehicleAlertStoreProvider);
      if (store != null) {
        await store.record([alert], DateTime.now());
        await store.setStatus(alert.key, NotificationStatus.read);
      }
      if (!_disposed && _ref.read(currentUserIdProvider) == userId) {
        _ref.read(goRouterProvider).go(vehicleAlertRoute(alert));
      }
      return;
    }
    final documentUser = DocumentPhoneReminders.tapUser(payload);
    if (documentUser != null) {
      final userId = await _waitForUserId();
      if (_disposed || userId != documentUser) return;
      if (!_ref.read(appConfigProvider).mockAuth &&
          _ref.read(entitlementsProvider).valueOrNull == null) {
        try {
          await _ref.read(entitlementsProvider.future);
        } catch (_) {
          return;
        }
      }
      if (!_disposed && _ref.read(currentUserIdProvider) == userId) {
        _ref.read(goRouterProvider).go(AppRoutes.notifications);
      }
      return;
    }
    final tap = ReminderTap.tryParse(payload);
    if (tap == null) return;
    _ref.read(analyticsProvider).track(AnalyticsEvent.notificationOpened, {
      'plan_item_id': tap.planItemId,
    });
    final userId = await _waitForUserId();
    if (_disposed || userId == null) return;
    final active = await _ref
        .read(vehicleRepositoryProvider)
        .watchActive(userId)
        .first;
    if (_disposed) return;
    if (active?.id != tap.vehicleId) {
      await _ref
          .read(vehicleRepositoryProvider)
          .setActive(userId: userId, vehicleId: tap.vehicleId);
    }
    if (_disposed) return;
    _ref.read(goRouterProvider).go(AppRoutes.maintenance);
  }

  /// The router redirects while the session resolves on cold start, so tap
  /// navigation must wait for a signed-in session or it bounces to splash.
  /// Returns null when the user is signed out or the session fails.
  Future<String?> _waitForUserId({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!_disposed) {
      final session = _ref.read(sessionControllerProvider);
      if (session.hasValue) return session.valueOrNull?.user.id;
      if (session.hasError) return null;
      if (!DateTime.now().isBefore(deadline)) return null;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return null;
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _taps?.cancel();
  }
}

final reminderSyncControllerProvider =
    Provider.autoDispose<ReminderSyncController>((ref) {
      final controller = ReminderSyncController(ref);
      ref.onDispose(controller.dispose);
      ref.listen(sessionControllerProvider, (_, _) => controller.schedule());
      ref.listen(garageVehiclesProvider, (_, _) => controller.schedule());
      ref.listen(allPlanItemsProvider, (_, _) => controller.schedule());
      ref.listen(lengthUnitProvider, (_, _) => controller.schedule());
      ref.listen(localeProvider, (_, _) => controller.schedule());
      ref.listen(reminderTimeProvider, (_, _) => controller.schedule());
      ref.listen(reminderThresholdsProvider, (_, _) => controller.schedule());
      ref.listen(accountTransitionProvider, (_, _) => controller.schedule());
      ref.listen(entitlementsProvider, (_, _) => controller.schedule());
      ref.listen(
        documentExpirySourcesProvider,
        (_, _) => controller.schedule(),
      );
      ref.listen(
        documentExpiryLeadDaysProvider,
        (_, _) => controller.schedule(),
      );
      ref.listen(
        vehicleAlertCandidatesProvider,
        (_, _) => controller.schedule(),
      );
      ref.listen(
        vehicleAlertPhonePreferencesProvider,
        (_, _) => controller.schedule(),
      );
      unawaited(controller.start());
      return controller;
    });
