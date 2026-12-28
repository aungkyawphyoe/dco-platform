import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/mobile_release.dart';

class MobileReleaseRepository {
  MobileReleaseRepository(this.db, this.dio, this.platform);

  final AppDatabase db;
  final Dio dio;
  final ReleasePlatform platform;
  String get _key => 'mobile_release.v1:${platform.name}';
  int _generation = 0;

  Stream<MobileRelease?> watch() =>
      (db.select(
        db.appMeta,
      )..where((row) => row.key.equals(_key))).watchSingleOrNull().map((row) {
        final cached = row?.value;
        if (cached == null) return null;
        try {
          return MobileRelease.parse(platform, jsonDecode(cached));
        } on FormatException {
          return null;
        }
      });

  Future<void> refresh() async {
    final generation = ++_generation;
    final response = await dio.get<Map<String, dynamic>>(
      '/mobile-releases/${platform.name}',
    );
    if (generation != _generation) return;
    final data = response.data;
    if (data == null || !data.containsKey('release')) return;
    final release = data['release'];
    if (release == null) {
      await (db.delete(db.appMeta)..where((row) => row.key.equals(_key))).go();
    } else if (MobileRelease.parse(platform, release) != null) {
      await db
          .into(db.appMeta)
          .insert(
            AppMetaCompanion.insert(
              key: _key,
              value: Value(jsonEncode(release)),
            ),
            mode: InsertMode.insertOrReplace,
          );
    }
  }
}
