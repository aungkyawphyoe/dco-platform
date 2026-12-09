import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/storage/account_lifecycle.dart';
import '../documents/domain/entities/document.dart';
import '../documents/domain/registration_expiry.dart';
import '../documents/providers.dart';
import '../garage/domain/entities/vehicle.dart';
import '../garage/providers.dart';
import 'data/document_expiry_store.dart';
import 'domain/document_expiry.dart';

final documentExpiryStoreProvider = Provider<DocumentExpiryStore?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null || ref.watch(accountTransitionProvider)) return null;
  ref.watch(accountEpochProvider);
  return DocumentExpiryStore(ref.watch(appDatabaseProvider), userId);
});

final documentExpiryLeadDaysProvider = StreamProvider<int>((ref) {
  return ref.watch(documentExpiryStoreProvider)?.watchLeadDays() ??
      Stream.value(DocumentExpiryStore.defaultLeadDays);
});

final _cachedLicenseExpiryProvider = StreamProvider<ExpirySource?>((ref) {
  return ref.watch(documentExpiryStoreProvider)?.watchLicense() ??
      Stream.value(null);
});

final documentExpiryAlertsProvider = StreamProvider<List<ExpiryAlert>>((ref) {
  return ref.watch(documentExpiryStoreProvider)?.watchAlerts() ??
      Stream.value(const []);
});

final notificationDayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = DateTime.now();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(tomorrow.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return now;
});

typedef ExpirySources = ({
  Map<ExpirySourceId, ExpirySource> available,
  List<ExpirySource> tracked,
  bool vehiclesReady,
  bool licenseReady,
});

final documentExpirySourcesProvider = Provider.autoDispose<ExpirySources>((
  ref,
) {
  final available = <ExpirySourceId, ExpirySource>{};
  final tracked = <ExpirySource>[];
  if (ref.watch(documentExpiryStoreProvider) == null) {
    return (
      available: available,
      tracked: tracked,
      vehiclesReady: false,
      licenseReady: false,
    );
  }

  final licenseResult = ref.watch(myDrivingLicenseProvider);
  final license = licenseResult.asData?.value;
  final licenseSource = licenseResult is AsyncData
      ? (license == null
            ? null
            : ExpirySource(id: license.id, expiresOn: license.expiryDate))
      : ref.watch(_cachedLicenseExpiryProvider).asData?.value;
  if (licenseSource != null) {
    available[licenseSource.identity] = licenseSource;
    tracked.add(licenseSource);
  }

  final licenseReady = licenseResult is AsyncData || licenseSource != null;
  if (ref.watch(driverOrganizationIdProvider) != null) {
    return (
      available: available,
      tracked: tracked,
      vehiclesReady: true,
      licenseReady: licenseReady,
    );
  }

  final garage = ref.watch(garageVehiclesProvider).asData?.value;
  var vehiclesReady = garage != null;
  for (final vehicle in garage ?? <Vehicle>[]) {
    if (vehicle.source != VehicleSource.owned || vehicle.archived) continue;
    final documents = ref
        .watch(documentsForVehicleProvider(vehicle.id))
        .asData
        ?.value;
    if (documents == null) {
      vehiclesReady = false;
      continue;
    }
    final registrationId = RegistrationExpiryFinder.summarize(documents)
        .document
        ?.id;

    for (final document in documents) {
      final category = document.category;
      if (category != DocumentCategory.insurance &&
          category != DocumentCategory.registration) {
        continue;
      }
      final source = ExpirySource(
        id: document.id,
        vehicleId: vehicle.id,
        name: document.name,
        expiresOn: document.expiresOn,
      );
      available[source.identity] = source;
      if (category == DocumentCategory.insurance ||
          document.id == registrationId) {
        tracked.add(source);
      }
    }
  }
  return (
    available: available,
    tracked: tracked,
    vehiclesReady: vehiclesReady,
    licenseReady: licenseReady,
  );
});

/// Kept active by the app so due alerts reach the bell without opening it.
final documentExpirySyncProvider = FutureProvider.autoDispose<void>((
  ref,
) async {
  final store = ref.watch(documentExpiryStoreProvider);
  if (store == null) return;
  final sources = ref.watch(documentExpirySourcesProvider).tracked;
  final leadDays = ref.watch(documentExpiryLeadDaysProvider).asData?.value;
  ref.watch(notificationDayProvider);
  if (leadDays == null) return;

  await store.recordEligible(sources, now: DateTime.now(), leadDays: leadDays);
});

final cacheLicenseExpiryProvider = FutureProvider.autoDispose<void>((
  ref,
) async {
  final store = ref.watch(documentExpiryStoreProvider);
  if (store == null) return;
  final result = ref.watch(myDrivingLicenseProvider);
  if (result is AsyncData) await store.cacheLicense(result.value);
});
