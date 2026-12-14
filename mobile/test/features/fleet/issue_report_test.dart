import 'package:dco_mobile/core/database/app_database.dart';
import 'package:dco_mobile/features/fleet/data/repositories/fleet_repository_impl.dart';
import 'package:dco_mobile/features/fleet/domain/entities/issue_report.dart';
import 'package:dco_mobile/features/fleet/domain/entities/work_order.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a cancelled breakdown is no longer open and retains its incident', () {
    final repair = WorkOrder.fromJson({
      'id': 'repair',
      'status': 'cancelled',
      'incident_id': 'report',
      'severity': 'high',
      'urgency': 'low',
    });
    expect(repair.isOpen, isFalse);
    expect(repair.incidentId, 'report');
    expect(repair.severity, 'high');
    expect(repair.urgency, 'low');
  });

  for (final category in IssueCategory.values) {
    test(
      '${category.code} sends only relevant fields and stable evidence IDs',
      () {
        final report = IssueReport(
          id: 'draft',
          vehicleId: 'car',
          severity: 'critical',
          description: 'Vehicle stopped',
          category: category,
          eventAt: DateTime.utc(2026, 12, 14),
          odometerKm: 45120,
          photos: const [(id: 'photo', path: 'local')],
        );
        final incident = [
          'breakdown',
          'accident',
          'damage',
          'other_event',
        ].contains(category.code);
        final repair = [
          'breakdown',
          'wear_tear',
          'scheduled_service',
          'other',
        ].contains(category.code);
        final payload = report.toJson();
        expect(report.toJson(), payload);
        expect(payload, {
          'id': 'draft',
          'vehicle_id': 'car',
          'severity': 'critical',
          'description': 'Vehicle stopped',
          'category': category.code,
          'event_at': '2026-12-14T00:00:00.000Z',
          if (incident) 'photo_ids': ['photo'],
          if (repair) 'odometer_km': 45120,
        });
      },
    );
  }

  test(
    'one breakdown request per attempt, with the same body after a timeout',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final dio = Dio();
      final calls = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            calls.add(request);
            handler.reject(
              DioException(
                requestOptions: request,
                type: calls.length == 1
                    ? DioExceptionType.receiveTimeout
                    : DioExceptionType.badResponse,
                response: calls.length == 1
                    ? null
                    : Response(
                        requestOptions: request,
                        statusCode: 409,
                        data: {
                          'error': {'code': 'issue_report_conflict'},
                        },
                      ),
              ),
            );
          },
        ),
      );
      final repo = FleetRepositoryImpl(dio, db, 'driver');
      final report = IssueReport(
        id: 'draft',
        vehicleId: 'car',
        category: IssueCategory.breakdown,
        severity: 'high',
        description: 'Stopped',
        eventAt: DateTime.utc(2026),
        odometerKm: 123,
      );
      await expectLater(
        repo.submitIssueReport('org', report),
        throwsA(isA<DioException>()),
      );
      await expectLater(
        repo.submitIssueReport('org', report),
        throwsA(isA<IssueReportConflict>()),
      );
      expect(
        calls.map((request) => request.path),
        List.filled(2, '/organizations/org/issue-reports'),
      );
      expect(calls.first.data, calls.last.data);
    },
  );
}
