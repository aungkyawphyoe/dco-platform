enum LocalNotificationKind { maintenance, documentExpiry, vehicleUpdate }

const firstVehicleUpdateNotificationId = -0x80000000;
const vehicleUpdateNotificationIdCount = 0x10000;

bool isVehicleUpdateNotificationId(int id) =>
    id >= firstVehicleUpdateNotificationId &&
    id < firstVehicleUpdateNotificationId + vehicleUpdateNotificationIdCount;

/// Platform-agnostic local OS notifications. Implementations must work offline.
abstract class LocalNotificationClient {
  Stream<String> get taps;

  Future<void> initialize();

  /// Prompts once. Later calls return the current grant without re-prompting.
  Future<bool> requestPermissionIfNeeded();

  Future<bool> get notificationsAllowed;

  int? get pendingLimit;

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
    LocalNotificationKind kind = LocalNotificationKind.maintenance,
  });

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    String? payload,
    LocalNotificationKind kind = LocalNotificationKind.maintenance,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<List<int>> pendingIds();

  Future<String?> consumeLaunchPayload();
}

/// Used in tests and when the OS plugin is unavailable.
class NoopLocalNotificationClient implements LocalNotificationClient {
  NoopLocalNotificationClient();

  final List<int> shown = [];
  final List<int> scheduled = [];
  bool permissionGranted = true;
  bool askedPermission = false;

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<void> cancelAll() async {
    shown.clear();
    scheduled.clear();
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> get notificationsAllowed async => permissionGranted;

  @override
  int? get pendingLimit => null;

  @override
  Future<bool> requestPermissionIfNeeded() async {
    askedPermission = true;
    return permissionGranted;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
    LocalNotificationKind kind = LocalNotificationKind.maintenance,
  }) async {
    shown.add(id);
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime fireAt,
    String? payload,
    LocalNotificationKind kind = LocalNotificationKind.maintenance,
  }) async {
    scheduled.add(id);
  }

  @override
  Future<void> cancel(int id) async {
    shown.remove(id);
    scheduled.remove(id);
  }

  @override
  Future<List<int>> pendingIds() async => List.of(scheduled);

  @override
  Future<String?> consumeLaunchPayload() async => null;
}
