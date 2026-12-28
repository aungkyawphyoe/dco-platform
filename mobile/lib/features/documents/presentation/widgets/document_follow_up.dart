import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../generated/app_localizations.dart';
import '../../../notifications/expiry_providers.dart';
import '../../../notifications/presentation/reminder_sync_controller.dart';
import '../../../settings/providers.dart';
import '../../domain/entities/document.dart';

class DocumentFollowUp extends ConsumerWidget {
  const DocumentFollowUp({super.key, required this.document});
  final Document document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(documentExpirySourcesProvider);
    final source = sources.tracked
        .where(
          (item) =>
              item.id == document.id &&
              item.vehicleId == document.vehicleId &&
              DateUtils.isSameDay(item.expiresOn, document.expiresOn),
        )
        .firstOrNull;
    final days = ref.watch(documentExpiryLeadDaysProvider).valueOrNull;
    final today = DateUtils.dateOnly(ref.watch(notificationDayProvider));
    if (source == null || days == null || source.phaseOn(today, days) == null) {
      return const SizedBox.shrink();
    }
    final remaining = source.daysUntil(today)!;
    // Tomorrow's regular expiry alarm already covers the last available day.
    if (remaining == 1) return const SizedBox.shrink();
    final s = AppLocalizations.of(context)!;
    final time = ref.watch(reminderTimeProvider).asData?.value;
    if (time == null) return const SizedBox.shrink();
    final label = TimeOfDay(
      hour: time.hour,
      minute: time.minute,
    ).format(context);
    return TextButton.icon(
      icon: const Icon(Icons.notifications_outlined),
      label: Text(s.documentRemindLater),
      onPressed: () async {
        final store = ref.read(documentExpiryStoreProvider);
        if (store == null) return;
        final tomorrow = DateUtils.addDaysToDate(today, 1);
        final day = await showDatePicker(
          context: context,
          helpText: s.documentReminderTime(label),
          initialDate: tomorrow,
          firstDate: tomorrow,
          lastDate: DateUtils.addDaysToDate(
            today,
            remaining > 1 ? remaining - 1 : 365,
          ),
        );
        if (day == null || !context.mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        try {
          final allowed = await ref
              .read(localNotificationClientProvider)
              .requestPermissionIfNeeded();
          if (!context.mounted ||
              ref.read(documentExpiryStoreProvider) != store) {
            return;
          }
          if (!allowed) {
            messenger.showSnackBar(
              SnackBar(content: Text(s.documentReminderDenied)),
            );
            return;
          }
          final current = ref.read(documentExpirySourcesProvider).tracked;
          if (!current.any(
            (item) =>
                item.identity == source.identity &&
                DateUtils.isSameDay(item.expiresOn, source.expiresOn),
          )) {
            messenger.showSnackBar(SnackBar(content: Text(s.documentChanged)));
            return;
          }
          await store.remindLater(source, day);
          if (!context.mounted ||
              ref.read(documentExpiryStoreProvider) != store) {
            return;
          }
          ref.read(reminderSyncControllerProvider).schedule();
          final date = MaterialLocalizations.of(context).formatMediumDate(day);
          messenger.showSnackBar(
            SnackBar(content: Text(s.documentReminderSaved(date, label))),
          );
        } catch (_) {
          if (context.mounted) {
            messenger.showSnackBar(
              SnackBar(content: Text(s.somethingWentWrongTryAgain)),
            );
          }
        }
      },
    );
  }
}
