import 'package:dco_mobile/features/documents/presentation/widgets/history_attachments.dart';
import 'package:dco_mobile/core/widgets/delete_record_action.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/features/vehicle_sharing/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final lengthUnit = ref.watch(lengthUnitProvider);
    final vehicle = ref.watch(activeVehicleProvider).valueOrNull;
    final currentUserId = ref.watch(currentUserIdProvider);
    final recordAsync = ref.watch(serviceDetailProvider(serviceId));
    final record = recordAsync.valueOrNull;

    final canEdit =
        !(ref
                .watch(recordAdminLockProvider('service_record:$serviceId'))
                .valueOrNull ??
            (ref.watch(driverOrganizationIdProvider) != null)) &&
        record != null &&
        vehicle != null &&
        ref
            .read(vehicleAccessProvider(vehicle))
            .canEditRecord(record.createdBy);

    return Scaffold(
      appBar: AppBar(
        bottom:
            ref
                    .watch(
                      adminCorrectedRecordProvider('service_record:$serviceId'),
                    )
                    .valueOrNull ==
                true
            ? PreferredSize(
                preferredSize: const Size.fromHeight(32),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(s.recordUpdatedByAdmin),
                ),
              )
            : null,
        title: Text(
          record?.isReading == true
              ? s.odometerReadingTitle
              : s.serviceDetailTitle,
        ),
        actions: [
          if (canEdit && currentUserId != null)
            DeleteRecordAction(
              onDelete: () => ref
                  .read(maintenanceRepositoryProvider)
                  .deleteService(
                    userId: currentUserId,
                    serviceRecordId: serviceId,
                  ),
            ),
          if (canEdit)
            IconButton(
              tooltip: s.edit,
              icon: Icon(Icons.edit_outlined, color: tokens.icon.inactive),
              onPressed: () async {
                await context.push(AppRoutes.serviceEdit(serviceId));
                if (context.mounted) {
                  ref.invalidate(serviceDetailProvider(serviceId));
                }
              },
            ),
        ],
      ),
      body: recordAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: tokens.text.accent)),
        error: (error, stackTrace) => DcoEmptyState(
          title: s.serviceDetailNotFound,
          body: s.serviceDetailNotFoundBody,
        ),
        data: (record) {
          if (record == null) {
            return DcoEmptyState(
              title: s.serviceDetailNotFound,
              body: s.serviceDetailNotFoundBody,
            );
          }
          final nameAsync = record.createdBy == null
              ? null
              : ref.watch(userNameProvider(record.createdBy!));
          final money = MoneyFormat.labeled(record.totalCost, record.currency);
          final odometer = record.odometer == null
              ? '—'
              : MileageFormat.labeled(record.odometer!, lengthUnit);
          return ListView(
            padding: EdgeInsets.all(tokens.space.s5),
            children: [
              Text(
                record.isReading ? s.odometerReadingTitle : record.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: tokens.space.s2),
              Text(
                DateFormat.yMMMd().format(record.servicedOn),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: tokens.text.secondary),
              ),
              SizedBox(height: tokens.space.s5),
              _kv(context, s.serviceDetailMileage, odometer),
              if (!record.isReading) _kv(context, s.serviceDetailTotal, money),
              if (record.workshopName != null)
                _kv(context, s.serviceDetailWorkshop, record.workshopName!),
              if (record.notes != null)
                _kv(context, s.serviceDetailNotes, record.notes!),
              _kv(context, s.loggedBy, nameAsync?.valueOrNull ?? '—'),
              if (!record.isReading) ...[
                SizedBox(height: tokens.space.s5),
                Text(
                  s.serviceDetailServices,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: tokens.space.s3),
                ...record.items.map((item) {
                  final cost = item.lineCost == null
                      ? '—'
                      : MoneyFormat.labeled(item.lineCost!, record.currency);
                  return Padding(
                    padding: EdgeInsets.only(bottom: tokens.space.s3),
                    child: Row(
                      children: [
                        Expanded(child: Text(item.name)),
                        Text(
                          cost,
                          style: GoogleFonts.ibmPlexMono(
                            color: tokens.text.secondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              if (record.parts.isNotEmpty) ...[
                SizedBox(height: tokens.space.s5),
                Text(
                  s.serviceDetailParts,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: tokens.space.s3),
                ...record.parts.map(
                  (part) => Padding(
                    padding: EdgeInsets.only(bottom: tokens.space.s3),
                    child: Text(part.name),
                  ),
                ),
              ],
              HistoryAttachments(
                vehicleId: record.vehicleId,
                kind: 'service_record',
                recordId: record.id,
                receiptPath: record.receiptLocalPath,
                receiptMediaId: record.receiptMediaId,
                createdAt: record.createdAt,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kv(BuildContext context, String label, String value) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          SizedBox(height: tokens.space.s1),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
