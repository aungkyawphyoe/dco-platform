import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/core/widgets/swipe_to_reveal.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/reminder_copy.dart';
import '../../domain/document_expiry.dart';
import '../../domain/entities/notification.dart';
import '../../domain/reminder_policy.dart';
import '../../domain/vehicle_alerts.dart';
import '../../expiry_providers.dart';
import '../../providers.dart';
import '../../vehicle_alert_providers.dart';
import 'notification_detail_screen.dart';

typedef _AttentionRow = ({bool urgent, int priority, Widget tile});
typedef _RecentRow = ({DateTime time, Widget tile});

class NotificationFeedScreen extends ConsumerWidget {
  const NotificationFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final userId = ref.watch(currentUserIdProvider);
    final date = DateFormat.yMMMd(s.localeName).format;
    final today = ref.watch(notificationDayProvider);
    final thresholds = ref.watch(reminderThresholdsProvider);
    final lengthUnit = ref.watch(lengthUnitProvider);
    final garage = ref.watch(garageVehiclesProvider);
    final plans = ref.watch(allPlanItemsProvider);
    final vehicles = {
      for (final vehicle in garage.asData?.value ?? <Vehicle>[])
        vehicle.id: vehicle,
    };
    final planItems = {
      for (final item in plans.asData?.value ?? []) item.id: item,
    };
    final expirySources = ref.watch(documentExpirySourcesProvider);
    final leadDays = ref.watch(documentExpiryLeadDaysProvider);
    final maintenanceAlerts = ref.watch(notificationsProvider);
    final expiryAlerts = ref.watch(documentExpiryAlertsProvider);
    final attention = <_AttentionRow>[];
    final recent = <_RecentRow>[];

    void showDetails({
      required String title,
      String? description,
      String? vehicleName,
      DateTime? received,
      List<(String, String)> fields = const [],
    }) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => NotificationDetailScreen(
            title: title,
            description: description,
            fields: [
              if (vehicleName != null)
                (s.notificationsDetailVehicle, vehicleName),
              ...fields,
              if (received != null)
                (s.notificationsDetailReceived, date(received.toLocal())),
            ],
          ),
        ),
      );
    }

    void showVehicleAlert(VehicleAlert alert, {DateTime? received}) {
      if (alert.kind == VehicleAlertKind.monthlyRecap) {
        context.push(AppRoutes.vehicleRecap(alert.recapMonth));
        return;
      }
      final estimatedRefuel = alert.kind == VehicleAlertKind.estimatedRefuel;
      final day = alert.fireAt;
      showDetails(
        title: ReminderCopy.vehicleTitle(s, alert.kind),
        description: ReminderCopy.vehicleBody(s, alert.kind),
        vehicleName: vehicles[alert.vehicleId]?.displayName,
        received: received,
        fields: [
          if (estimatedRefuel)
            (
              s.notificationsDetailEstimatedRefuel,
              date(DateTime(day.year, day.month, day.day + 1)),
            )
          else
            (s.notificationsDetailReminderDate, date(day)),
        ],
      );
    }

    for (final item in planItems.values) {
      final vehicle = vehicles[item.vehicleId];
      if (vehicle == null || vehicle.archived) continue;
      final urgency = DueCalculator.urgency(
        item: item,
        vehicleMileage: vehicle.mileage,
        now: today,
        thresholds: thresholds,
      );
      if (!DueCalculator.isUpcoming(urgency)) continue;
      final urgent = urgency == PlanUrgency.overdue;
      final dueOn = item.nextDueOn;
      final dueMileage = item.nextDueMileage;
      attention.add((
        urgent: urgent,
        priority: DueCalculator.remainingScore(item, vehicle.mileage, today),
        tile: _AttentionTile(
          icon: Icons.build_outlined,
          title: item.name,
          details: [
            vehicle.displayName,
            urgent
                ? s.notificationsReminderDueTitle
                : s.notificationsReminderUpcomingTitle,
            if (dueOn != null) date(dueOn),
            if (dueMileage != null)
              MileageFormat.labeled(dueMileage, lengthUnit),
          ],
          urgent: urgent,
          onTap: () => showDetails(
            title: item.name,
            description: urgent
                ? s.notificationsReminderDueTitle
                : s.notificationsReminderUpcomingTitle,
            vehicleName: vehicle.displayName,
            fields: [
              if (dueOn != null) (s.notificationsDetailDueDate, date(dueOn)),
              if (dueMileage != null)
                (
                  s.notificationsDetailDueMileage,
                  MileageFormat.labeled(dueMileage, lengthUnit),
                ),
            ],
          ),
        ),
      ));
    }

    for (final source in expirySources.tracked) {
      final days = source.daysUntil(today);
      final lead = leadDays.asData?.value;
      if (days == null || lead == null || days > lead) continue;
      final urgent = days <= 0;
      final status = days < 0
          ? s.notificationsDocumentExpired
          : days == 0
          ? s.notificationsDocumentDue
          : s.notificationsDocumentUpcoming;
      final name = source.name ?? s.profileLicenseSection;
      final vehicleName = vehicles[source.vehicleId]?.displayName;
      final expiryDate = date(source.expiresOn!);
      attention.add((
        urgent: urgent,
        priority: days,
        tile: _AttentionTile(
          icon: source.vehicleId == null
              ? Icons.badge_outlined
              : Icons.description_outlined,
          title: name,
          details: [?vehicleName, status, expiryDate],
          urgent: urgent,
          onTap: () => showDetails(
            title: name,
            description: status,
            vehicleName: vehicleName,
            fields: [(s.documentFormExpiryDate, expiryDate)],
          ),
        ),
      ));
    }
    final ownerAlerts = ref.watch(vehicleAlertCandidatesProvider) ?? const [];
    for (final alert in ownerAlerts) {
      if (alert.kind == VehicleAlertKind.monthlyRecap ||
          alert.fireAt.isAfter(DateTime.now())) {
        continue;
      }
      final vehicle = vehicles[alert.vehicleId];
      if (vehicle == null) continue;
      attention.add((
        urgent: false,
        priority: 0,
        tile: _AttentionTile(
          icon: _vehicleAlertIcon(alert.kind),
          title: ReminderCopy.vehicleTitle(s, alert.kind),
          details: [
            vehicle.displayName,
            ReminderCopy.vehicleBody(s, alert.kind),
          ],
          urgent: false,
          onTap: () => showVehicleAlert(alert),
        ),
      ));
    }
    attention.sort((a, b) {
      if (a.urgent != b.urgent) return a.urgent ? -1 : 1;
      return a.priority.compareTo(b.priority);
    });

    for (final item
        in maintenanceAlerts.asData?.value ?? <NotificationItem>[]) {
      final vehicle = vehicles[item.vehicleId];
      Future<void> setStatus(NotificationStatus status) async {
        if (userId == null) return;
        final analytics = ref.read(analyticsProvider);
        await ref
            .read(notificationRepositoryProvider)
            .setStatus(userId: userId, notificationId: item.id, status: status);
        if (status == NotificationStatus.dismissed) {
          analytics.track(AnalyticsEvent.maintenanceReminderDismissed);
        }
      }

      recent.add((
        time: item.createdAt,
        tile: _RecentTile(
          key: ValueKey('maintenance:${item.id}'),
          icon: switch (item.dueReason) {
            NotificationDueReason.mileage => Icons.speed_outlined,
            NotificationDueReason.both => Icons.event_repeat_outlined,
            _ => Icons.build_outlined,
          },
          title: item.title,
          subtitle: item.body,
          sourceLabel: vehicle?.displayName,
          time: date(item.createdAt.toLocal()),
          status: item.status,
          setStatus: setStatus,
          onTap: () async {
            if (item.status == NotificationStatus.unread) {
              await setStatus(NotificationStatus.read);
            }
            if (!context.mounted) return;
            showDetails(
              title: item.title,
              description: item.body,
              vehicleName: vehicle?.displayName,
              received: item.createdAt,
            );
          },
        ),
      ));
    }

    for (final alert in expiryAlerts.asData?.value ?? <ExpiryAlert>[]) {
      final source = expirySources.available[alert.source];
      if (source == null) continue;
      final vehicle = vehicles[source.vehicleId];
      Future<void> setStatus(NotificationStatus status) async {
        await ref
            .read(documentExpiryStoreProvider)
            ?.setStatus(alert.key, status);
      }

      recent.add((
        time: alert.createdAt,
        tile: _RecentTile(
          key: ValueKey(alert.key),
          icon: source.vehicleId == null
              ? Icons.badge_outlined
              : Icons.description_outlined,
          title: alert.phase == ReminderPhase.upcoming
              ? s.notificationsDocumentUpcoming
              : s.notificationsDocumentDeadline,
          subtitle: [
            source.name ?? s.profileLicenseSection,
            date(alert.expiry),
          ].join(' · '),
          sourceLabel: vehicle?.displayName,
          time: date(alert.createdAt.toLocal()),
          status: alert.status,
          setStatus: setStatus,
          onTap: () async {
            if (alert.status == NotificationStatus.unread) {
              await setStatus(NotificationStatus.read);
            }
            if (!context.mounted) return;
            showDetails(
              title: source.name ?? s.profileLicenseSection,
              description: alert.phase == ReminderPhase.upcoming
                  ? s.notificationsDocumentUpcoming
                  : s.notificationsDocumentDeadline,
              vehicleName: vehicle?.displayName,
              fields: [(s.documentFormExpiryDate, date(alert.expiry))],
              received: alert.createdAt,
            );
          },
        ),
      ));
    }
    for (final event in ref.watch(vehicleAlertEventsProvider)) {
      final alert = event.alert;
      Future<void> setStatus(NotificationStatus status) async {
        await ref.read(vehicleAlertStoreProvider)?.setStatus(alert.key, status);
      }

      recent.add((
        time: event.createdAt,
        tile: _RecentTile(
          key: ValueKey(alert.key),
          icon: _vehicleAlertIcon(alert.kind),
          title: ReminderCopy.vehicleTitle(s, alert.kind),
          subtitle: alert.kind == VehicleAlertKind.monthlyRecap
              ? DateFormat.yMMMM(s.localeName).format(alert.recapMonth)
              : ReminderCopy.vehicleBody(s, alert.kind),
          sourceLabel: vehicles[alert.vehicleId]?.displayName,
          time: date(event.createdAt.toLocal()),
          status: event.status,
          setStatus: setStatus,
          onTap: () async {
            if (event.status == NotificationStatus.unread) {
              await setStatus(NotificationStatus.read);
            }
            if (context.mounted) {
              showVehicleAlert(alert, received: event.createdAt);
            }
          },
        ),
      ));
    }
    recent.sort((a, b) => b.time.compareTo(a.time));

    return Scaffold(
      appBar: AppBar(title: Text(s.notificationsTitle)),
      body: ListView(
        padding: EdgeInsets.all(tokens.space.s4),
        children: [
          _SectionTitle(s.notificationsAttentionTitle),
          if (attention.isEmpty)
            Text(s.notificationsAttentionEmpty)
          else
            for (final row in attention) row.tile,
          SizedBox(height: tokens.space.s5),
          _SectionTitle(s.notificationsRecentTitle),
          if (maintenanceAlerts.hasError || expiryAlerts.hasError)
            Text(s.notificationsLoadError)
          else if (maintenanceAlerts.isLoading || expiryAlerts.isLoading)
            const LinearProgressIndicator(),
          if (recent.isEmpty &&
              maintenanceAlerts.hasValue &&
              expiryAlerts.hasValue)
            Text(s.notificationsEmptyTitle),
          for (final row in recent) row.tile,
        ],
      ),
    );
  }
}

IconData _vehicleAlertIcon(VehicleAlertKind kind) => switch (kind) {
  VehicleAlertKind.monthlyRecap => Icons.bar_chart_outlined,
  VehicleAlertKind.estimatedRefuel => Icons.local_gas_station_outlined,
  VehicleAlertKind.updateOdometer => Icons.speed_outlined,
};

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.tokens.space.s3),
    child: Semantics(
      header: true,
      child: Text(label, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({
    required this.icon,
    required this.title,
    required this.details,
    required this.urgent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final List<String> details;
  final bool urgent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space.s2),
      child: DcoCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(
            icon,
            color: urgent ? tokens.status.dangerFg : tokens.status.warningFg,
          ),
          title: Text(title),
          subtitle: Text(details.join(' · ')),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.status,
    required this.setStatus,
    required this.onTap,
    this.sourceLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final String? sourceLabel;
  final NotificationStatus status;
  final ValueChanged<NotificationStatus> setStatus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final open =
        status == NotificationStatus.unread ||
        status == NotificationStatus.read;
    final tile = DcoCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: tokens.icon.active),
        title: Text(
          title,
          style: status == NotificationStatus.unread
              ? const TextStyle(fontWeight: FontWeight.bold)
              : null,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$subtitle\n$time'),
            if (sourceLabel case final label?) _SourceBadge(label: label),
          ],
        ),
        trailing: open
            ? const Icon(Icons.chevron_right)
            : TextButton(
                onPressed: () => setStatus(NotificationStatus.unread),
                child: Text(s.notificationsRestore),
              ),
        onTap: onTap,
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space.s2),
      child: open
          ? SwipeToReveal(
              child: tile,
              actionsBuilder: (close) => [
                IconButton(
                  tooltip: s.notificationsDismiss,
                  onPressed: () {
                    close();
                    setStatus(NotificationStatus.dismissed);
                  },
                  icon: Icon(Icons.close, color: tokens.text.tertiary),
                ),
              ],
            )
          : tile,
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: tokens.space.s2, vertical: 2),
      decoration: BoxDecoration(
        color: tokens.background.input,
        borderRadius: BorderRadius.circular(tokens.radius.full),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: tokens.text.caption, fontSize: 11),
      ),
    );
  }
}
