import 'package:dco_mobile/core/analytics/analytics.dart';

class RecordingAnalyticsSink implements AnalyticsSink {
  final events = <(String, Map<String, Object?>)>[];
  String? userId;
  (String, String?)? userProperty;
  bool? collectionEnabled;

  @override
  Future<void> logEvent(String name, Map<String, Object?> parameters) async {
    events.add((name, parameters));
  }

  @override
  Future<void> setUserId(String? userId) async {
    this.userId = userId;
  }

  @override
  Future<void> setUserProperty(String name, String? value) async {
    userProperty = (name, value);
  }

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    collectionEnabled = enabled;
  }
}
