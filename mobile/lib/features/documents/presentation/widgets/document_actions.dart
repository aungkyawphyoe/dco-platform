import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/document.dart';
import 'document_confirmation.dart';

final canChangeDocumentProvider = Provider.autoDispose.family<bool, Document>((
  ref,
  doc,
) {
  final vehicle = ref.watch(vehicleByIdProvider(doc.vehicleId)).valueOrNull;
  final access = ref.watch(vehicleAccessProvider(vehicle));
  final driver = ref.watch(driverOrganizationIdProvider) != null;
  final locked =
      ref.watch(recordAdminLockProvider('document:${doc.id}')).valueOrNull ??
      driver;
  return (access.isOwner || driver) &&
      access.canEditRecord(doc.createdBy) &&
      !locked;
});

Future<bool> deleteDocument(
  BuildContext context,
  WidgetRef ref,
  Document doc,
) async {
  final userId = ref.read(currentUserIdProvider);
  final repo = ref.read(documentRepositoryProvider);
  if (userId == null || !ref.read(canChangeDocumentProvider(doc))) return false;
  try {
    final confirmed = await confirmDocumentChange(
      context,
      ref,
      doc,
      replacing: false,
    );
    if (!confirmed ||
        !context.mounted ||
        ref.read(currentUserIdProvider) != userId ||
        ref.read(documentRepositoryProvider) != repo ||
        !ref.read(canChangeDocumentProvider(doc))) {
      return false;
    }
    await repo.delete(userId: userId, documentId: doc.id);
    if (context.mounted) {
      ref.read(analyticsProvider).track(AnalyticsEvent.documentDeleted);
    }
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.somethingWentWrongTryAgain,
          ),
        ),
      );
    }
    return false;
  }
}
