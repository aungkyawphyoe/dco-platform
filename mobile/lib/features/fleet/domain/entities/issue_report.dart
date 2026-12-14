enum IssueCategory {
  accident('accident'),
  breakdown('breakdown'),
  damage('damage'),
  otherEvent('other_event'),
  wearTear('wear_tear'),
  scheduledService('scheduled_service'),
  other('other');

  const IssueCategory(this.code);
  final String code;

  bool get isIncident => switch (this) {
    accident || breakdown || damage || otherEvent => true,
    wearTear || scheduledService || other => false,
  };

  bool get opensRepair => !isIncident || this == breakdown;
}

class IssueReportConflict implements Exception {
  const IssueReportConflict();
}

/// A single submission ID and event time survive retries of the same draft.
class IssueReport {
  const IssueReport({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.severity,
    required this.description,
    required this.eventAt,
    this.odometerKm,
    this.photos = const [],
  });

  final String id, vehicleId, severity, description;
  final IssueCategory category;
  final DateTime eventAt;
  final int? odometerKm;
  final List<({String id, String path})> photos;

  Map<String, dynamic> toJson() => {
    'id': id,
    'vehicle_id': vehicleId,
    'category': category.code,
    'severity': severity,
    'description': description,
    'event_at': eventAt.toUtc().toIso8601String(),
    if (category.opensRepair) 'odometer_km': odometerKm!,
    if (category.isIncident) 'photo_ids': photos.map((p) => p.id).toList(),
  };
}
