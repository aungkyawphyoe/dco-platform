import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/features/notifications/domain/entities/notification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'expiry_providers.dart';
import 'vehicle_alert_providers.dart';

final notificationsProvider = StreamProvider<List<NotificationItem>>((ref) {
  final userId = ref.watch(sessionControllerProvider).valueOrNull?.user.id;
  if (userId == null) return Stream.value(const <NotificationItem>[]);
  return ref.watch(notificationRepositoryProvider).watch(userId);
});

final unreadNotificationsCountProvider = Provider.autoDispose<int>((ref) {
  final items = ref.watch(notificationsProvider).valueOrNull ?? const [];
  final sources = ref.watch(documentExpirySourcesProvider).available;
  final expiryAlerts =
      ref.watch(documentExpiryAlertsProvider).asData?.value ?? const [];
  final vehicleAlerts = ref.watch(vehicleAlertEventsProvider);
  return vehicleAlerts
          .where((event) => event.status == NotificationStatus.unread)
          .length +
      items.where((item) => item.status == NotificationStatus.unread).length +
      expiryAlerts
          .where(
            (alert) =>
                alert.status == NotificationStatus.unread &&
                sources.containsKey(alert.source),
          )
          .length;
});
