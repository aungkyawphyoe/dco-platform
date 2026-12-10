import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';

bool get tripGpsEnabled =>
    defaultTargetPlatform != TargetPlatform.iOS &&
    const bool.fromEnvironment('DCO_TRIP_GPS');

String trackPath(String tripId, String? organization) => organization == null
    ? '/trips/$tripId/track'
    : '/organizations/$organization/records/trips/$tripId/track';

class TripGpsRecorder {
  TripGpsRecorder(this.db, this.user);

  final AppDatabase db;
  final String user;
  StreamSubscription<Position>? _subscription;
  StreamSubscription<TripRecord?>? _activeTrip;
  String? _id;
  bool _disposed = false;
  Future<void> _writes = Future.value();

  static bool get supported =>
      tripGpsEnabled &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> start(
    String id, {
    required String title,
    required String notification,
  }) async {
    if (!supported ||
        _disposed ||
        !await Geolocator.isLocationServiceEnabled()) {
      return false;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (_disposed ||
        (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always)) {
      return false;
    }
    await stop();
    if (_disposed) return false;
    final resumed = await (db.select(
      db.tripGpsJobs,
    )..where((row) => row.tripId.equals(id))).getSingleOrNull();
    await db
        .into(db.tripGpsJobs)
        .insertOnConflictUpdate(
          TripGpsJobsCompanion.insert(
            tripId: id,
            userId: user,
            state: 'recording',
            createdAt: resumed?.createdAt ?? DateTime.now(),
            interrupted: Value(resumed != null),
          ),
        );
    if (_disposed) return false;
    final LocationSettings settings =
        defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            intervalDuration: const Duration(seconds: 12),
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: title,
              notificationText: notification,
              setOngoing: true,
            ),
          )
        : AppleSettings(
            accuracy: LocationAccuracy.high,
            activityType: ActivityType.automotiveNavigation,
            pauseLocationUpdatesAutomatically: false,
            showBackgroundLocationIndicator: true,
            allowBackgroundLocationUpdates: true,
          );
    _id = id;
    _activeTrip =
        (db.select(db.tripRecords)..where(
              (row) =>
                  row.id.equals(id) &
                  row.userId.equals(user) &
                  row.endedAt.isNull(),
            ))
            .watchSingleOrNull()
            .listen((active) {
              if (active == null) unawaited(stop());
            });
    _subscription = Geolocator.getPositionStream(locationSettings: settings)
        .listen(
          (position) {
            if (_id != id ||
                _disposed ||
                position.isMocked ||
                position.accuracy > 80) {
              return;
            }
            _writes = _writes
                .then((_) async {
                  if (_disposed || _id != id) return;
                  final last =
                      await (db.select(db.tripGpsPoints)
                            ..where((row) => row.tripId.equals(id))
                            ..orderBy([(row) => OrderingTerm.desc(row.id)])
                            ..limit(1))
                          .getSingleOrNull();
                  final timestamp = position.timestamp.millisecondsSinceEpoch;
                  if (last != null && timestamp - last.capturedMillis < 8000) {
                    return;
                  }
                  final count = db.tripGpsPoints.id.count();
                  final countRow =
                      await (db.selectOnly(db.tripGpsPoints)
                            ..addColumns([count])
                            ..where(db.tripGpsPoints.tripId.equals(id)))
                          .getSingle();
                  if ((countRow.read(count) ?? 0) >= 20000) {
                    await (db.update(
                      db.tripGpsJobs,
                    )..where((row) => row.tripId.equals(id))).write(
                      const TripGpsJobsCompanion(interrupted: Value(true)),
                    );
                    return;
                  }
                  await db
                      .into(db.tripGpsPoints)
                      .insert(
                        TripGpsPointsCompanion.insert(
                          tripId: id,
                          capturedMillis: timestamp,
                          latitude: position.latitude,
                          longitude: position.longitude,
                          accuracy: position.accuracy,
                        ),
                      );
                })
                .catchError((Object _) {});
          },
          onError: (Object _) {
            unawaited(
              (db.update(db.tripGpsJobs)..where((row) => row.tripId.equals(id)))
                  .write(
                    const TripGpsJobsCompanion(
                      state: Value('interrupted'),
                      interrupted: Value(true),
                    ),
                  )
                  .then((_) => stop()),
            );
          },
        );
    return true;
  }

  bool recording(String id) => _id == id;

  Future<void> stop() async {
    _id = null;
    final location = _subscription;
    final trip = _activeTrip;
    _subscription = null;
    _activeTrip = null;
    await location?.cancel();
    await trip?.cancel();
    await _writes;
  }

  void dispose() {
    _disposed = true;
    unawaited(stop());
  }
}

Future<void> uploadTripTracks(
  AppDatabase db,
  Dio dio,
  String user,
  String? organization,
) async {
  if (!tripGpsEnabled) return;
  final expiry = DateTime.now().subtract(const Duration(days: 30));
  final expired =
      await (db.select(db.tripGpsJobs)..where(
            (row) =>
                row.userId.equals(user) &
                row.createdAt.isSmallerThanValue(expiry) &
                row.state.isNotValue('recording'),
          ))
          .get();
  await db.transaction(() async {
    for (final job in expired) {
      await (db.delete(
        db.tripGpsPoints,
      )..where((row) => row.tripId.equals(job.tripId))).go();
      await (db.delete(
        db.tripGpsJobs,
      )..where((row) => row.tripId.equals(job.tripId))).go();
    }
  });
  final candidates =
      await (db.select(db.tripGpsJobs)..where(
            (row) =>
                row.userId.equals(user) & row.state.isIn(['ready', 'remove']),
          ))
          .get();
  for (final job in candidates) {
    final url = trackPath(job.tripId, organization);
    try {
      if (job.state == 'remove') {
        await dio.delete<void>(url);
        await _finish(db, job.tripId, 'removed', null);
        continue;
      }
      final trip =
          await (db.select(db.tripRecords)..where(
                (row) =>
                    row.id.equals(job.tripId) &
                    row.userId.equals(user) &
                    row.syncStatus.equals('synced') &
                    row.voidedAt.isNull(),
              ))
              .getSingleOrNull();
      if (trip?.endedAt == null) continue;
      final points =
          await (db.select(db.tripGpsPoints)
                ..where(
                  (row) =>
                      row.tripId.equals(job.tripId) &
                      row.capturedMillis.isBiggerOrEqualValue(
                        trip!.startedAt.millisecondsSinceEpoch,
                      ) &
                      row.capturedMillis.isSmallerOrEqualValue(
                        trip.endedAt!.millisecondsSinceEpoch,
                      ),
                )
                ..orderBy([(row) => OrderingTerm.asc(row.id)]))
              .get();
      final batchIds = <String>[];
      for (var index = 0; index < points.length; index += 200) {
        final id = const Uuid().v5(
          Namespace.url.value,
          'autox:trip:${job.tripId}:$index',
        );
        batchIds.add(id);
        await dio.put<void>(
          '$url/batches/$id',
          data: {
            'points': points
                .skip(index)
                .take(200)
                .map(
                  (point) => {
                    'at': DateTime.fromMillisecondsSinceEpoch(
                      point.capturedMillis,
                      isUtc: true,
                    ).toIso8601String(),
                    'lat': point.latitude,
                    'lon': point.longitude,
                    'accuracy': point.accuracy,
                  },
                )
                .toList(),
          },
        );
      }
      final done = await dio.post<Map<String, dynamic>>(
        '$url/complete',
        data: {'batch_ids': batchIds, 'interrupted': job.interrupted},
      );
      await _finish(db, job.tripId, 'uploaded', jsonEncode(done.data));
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 404 && job.state == 'remove') {
        await _finish(db, job.tripId, 'removed', null);
      } else if (status == 409 || status == 422) {
        await _finish(db, job.tripId, 'failed', null);
      }
      // A separate location upload never blocks vehicle or trip sync.
    }
  }
}

Future<void> _finish(
  AppDatabase db,
  String id,
  String state,
  String? summary,
) => db.transaction(() async {
  await (db.delete(
    db.tripGpsPoints,
  )..where((row) => row.tripId.equals(id))).go();
  await (db.update(db.tripGpsJobs)..where(
        (row) =>
            row.tripId.equals(id) &
            row.state.equals(state == 'removed' ? 'remove' : 'ready'),
      ))
      .write(
        TripGpsJobsCompanion(state: Value(state), summary: Value(summary)),
      );
});
