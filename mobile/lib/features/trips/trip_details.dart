import 'dart:math' as math;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import '../garage/providers.dart';
import 'trip_cost.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../generated/app_localizations.dart';
import 'trip_gps.dart';
import 'trip_repository.dart';

Future<void> showTripDetails(
  BuildContext context,
  String id, {
  VoidCallback? edit,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _TripDetails(id: id, edit: edit),
);

final _tripGpsJobProvider = StreamProvider.family<TripGpsJob?, String>((
  ref,
  id,
) {
  final db = ref.watch(recordDatabaseProvider);
  final user = ref.watch(currentUserIdProvider);
  if (user == null) return Stream.value(null);
  return (db.select(db.tripGpsJobs)
        ..where((row) => row.tripId.equals(id) & row.userId.equals(user)))
      .watchSingleOrNull();
});

class TripGpsStatus extends ConsumerWidget {
  const TripGpsStatus({
    super.key,
    required this.tripId,
    required this.repository,
  });
  final String tripId;
  final TripRepository repository;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final job = ref.watch(_tripGpsJobProvider(tripId)).valueOrNull;
    if (job == null || job.state == 'removed') return const SizedBox.shrink();
    if (repository.gps?.recording(tripId) == true && job.state == 'recording') {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.gps_fixed),
        title: Text(s.tripGpsTracking),
      );
    }
    return TextButton.icon(
      icon: const Icon(Icons.gps_not_fixed),
      label: Text(s.tripGpsResume),
      onPressed: () async {
        var started = false;
        try {
          started =
              await repository.gps?.start(
                tripId,
                title: s.tripGpsTitle,
                notification: s.tripGpsTracking,
              ) ??
              false;
        } catch (_) {}
        if (!started && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(s.tripGpsUnavailable)));
        }
        ref.invalidate(_tripGpsJobProvider(tripId));
      },
    );
  }
}

final _trackProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, id) async {
      final org = ref.watch(driverOrganizationIdProvider);
      final dio = ref.watch(dioProvider);
      return (await dio.get<Map<String, dynamic>>(trackPath(id, org))).data;
    });

class _TripDetails extends ConsumerWidget {
  const _TripDetails({required this.id, this.edit});
  final String id;
  final VoidCallback? edit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final jobs = ref.watch(_tripGpsJobProvider(id)).valueOrNull;
    final items = ref.watch(tripLogProvider).valueOrNull ?? [];
    final trip = items.where((item) => item.id == id).firstOrNull;
    final repository = ref.watch(tripRepositoryProvider);
    if (trip == null || repository == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(s.tripLoadFailed),
      );
    }
    final editable = trip.syncStatus == 'synced' && trip.voidedAt == null;
    final links = tripLinks(trip);
    final track =
        TripGpsRecorder.supported &&
            trip.endedAt != null &&
            editable &&
            jobs?.state != 'removed'
        ? ref.watch(_trackProvider(id))
        : null;
    final summary = track?.valueOrNull?['summary'] as Map?;
    final points = (track?.valueOrNull?['points'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    final vehicle = ref
        .watch(garageVehiclesProvider)
        .valueOrNull
        ?.where((v) => v.id == trip.vehicleId)
        .firstOrNull;
    final locale = MaterialLocalizations.of(context);
    String stamp(DateTime value) {
      final local = value.toLocal();
      return '${locale.formatShortDate(local)} · ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [trip.origin, trip.destination]
                  .whereType<String>()
                  .where((name) => name.isNotEmpty)
                  .join(' → '),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '${s.tripDeparture}: ${stamp(trip.startedAt)} · ${trip.startOdometer} ${trip.odometerUnit}',
            ),
            if (trip.endedAt case final end?)
              Text(
                '${s.tripArrival}: ${stamp(end)} · ${trip.endOdometer} ${trip.odometerUnit}',
              ),
            if (vehicle != null)
              TripCost(
                vehicle: vehicle,
                end: trip.endedAt?.toLocal() ?? DateTime.now(),
                distance: trip.endOdometer == null
                    ? null
                    : trip.endOdometer! - trip.startOdometer,
                unit: trip.odometerUnit,
              ),
            if (trip.driverLabel?.isNotEmpty == true)
              Text('${s.fleetRoleOrgDriver}: ${trip.driverLabel}'),
            if (trip.note?.isNotEmpty == true)
              Text('${s.planItemFormNotes}: ${trip.note}'),
            const SizedBox(height: 12),
            Text(
              s.tripLinkedExpenses,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (links.isEmpty) Text(s.tripNoExpenses),
            for (final link in links)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  link['kind'] == 'fuel_log'
                      ? Icons.local_gas_station_outlined
                      : Icons.receipt_outlined,
                ),
                title: Text(_expenseLabel(s, link)),
                subtitle: link['amount'] == null
                    ? null
                    : Text('${link['amount']} ${link['currency']}'),
              ),
            if (editable || trip.syncStatus == 'active')
              TextButton.icon(
                icon: const Icon(Icons.link),
                label: Text(s.tripAttachExpenses),
                onPressed: () => _showChoices(context, repository, trip),
              ),
            if (jobs?.state == 'ready' || jobs?.state == 'failed')
              Text(
                jobs?.state == 'failed'
                    ? s.tripGpsUnavailable
                    : s.tripGpsPending,
              ),
            if (summary != null) ...[
              const SizedBox(height: 12),
              Text(
                s.tripGpsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (summary['distance_km'] is num)
                Text(
                  '${(summary['distance_km'] as num).toStringAsFixed(2)} km',
                ),
              Text(
                summary['complete'] == true
                    ? s.tripGpsComplete
                    : s.tripGpsPartial,
              ),
              if (points.length > 1)
                Semantics(
                  label: s.tripGpsTitle,
                  child: SizedBox(
                    height: 200,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _TripTrack(
                        points,
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
            if (summary != null || jobs?.state == 'ready')
              TextButton(
                onPressed: () async {
                  await repository.removeTrack(id);
                  ref.invalidate(_trackProvider(id));
                },
                child: Text(s.tripGpsRemove),
              ),
            if (editable)
              Wrap(
                spacing: 8,
                children: [
                  if (edit != null)
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        edit!();
                      },
                      child: Text(s.tripEdit),
                    ),
                  TextButton(
                    onPressed: () => _void(context, repository, trip),
                    child: Text(s.tripVoid),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _void(
    BuildContext context,
    TripRepository repository,
    TripRecord trip,
  ) async {
    final s = AppLocalizations.of(context)!;
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _VoidDialog(),
    );
    if (reason == null || !context.mounted) return;
    try {
      await repository.amend(trip, {'void': true, 'reason': reason});
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.tripSaveFailed)));
      }
    }
  }

  Future<void> _showChoices(
    BuildContext context,
    TripRepository repository,
    TripRecord trip,
  ) async {
    final s = AppLocalizations.of(context)!;
    final selected = await showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (_) => _ExpensePicker(repository: repository, trip: trip),
    );
    if (selected == null || !context.mounted) return;
    try {
      await repository.updateLinks(trip.id, selected);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(s.tripSaveFailed)));
      }
    }
  }
}

String _expenseLabel(AppLocalizations s, Map<String, dynamic> link) =>
    switch (link['category']) {
      'parking' => s.tripParking,
      'tolls' => s.tripTolls,
      _ => link['kind'] == 'fuel_log' ? s.tripAddFuel : s.tripAddExpense,
    };

class _VoidDialog extends StatefulWidget {
  const _VoidDialog();
  @override
  State<_VoidDialog> createState() => _VoidDialogState();
}

class _VoidDialogState extends State<_VoidDialog> {
  String reason = '';
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(s.tripVoid),
      content: TextField(
        onChanged: (value) => setState(() => reason = value.trim()),
        maxLength: 500,
        decoration: InputDecoration(labelText: s.tripVoidReason),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.tripKeep),
        ),
        FilledButton(
          onPressed: reason.isEmpty
              ? null
              : () => Navigator.pop(context, reason),
          child: Text(s.tripVoid),
        ),
      ],
    );
  }
}

class _ExpensePicker extends StatefulWidget {
  const _ExpensePicker({required this.repository, required this.trip});
  final TripRepository repository;
  final TripRecord trip;

  @override
  State<_ExpensePicker> createState() => _ExpensePickerState();
}

class _ExpensePickerState extends State<_ExpensePicker> {
  late final choices = _load();
  late final selected = {
    for (final link in tripLinks(widget.trip)) _key(link): link,
  };
  String _key(Map<String, dynamic> link) =>
      '${link['kind']}:${link['source_id']}';

  Future<List<Map<String, dynamic>>> _load() async {
    final repository = widget.repository;
    final db = repository.db;
    final vehicle = widget.trip.vehicleId;
    final fuel =
        await (db.select(db.fuelLogRecords)
              ..where(
                (row) =>
                    row.vehicleId.equals(vehicle) &
                    (repository.fleet
                        ? row.userId.equals(repository.user)
                        : row.id.isNotNull()),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.loggedOn)]))
            .get();
    final expenses =
        await (db.select(db.expenseRecords)
              ..where(
                (row) =>
                    row.vehicleId.equals(vehicle) &
                    row.category.isIn(['parking', 'tolls']) &
                    (repository.fleet
                        ? row.createdBy.equals(repository.user)
                        : row.id.isNotNull()),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.incurredOn)]))
            .get();
    return [
      for (final row in fuel)
        {
          'kind': 'fuel_log',
          'source_id': row.id,
          'category': row.kind,
          'amount': row.cost,
          'currency': row.currency,
          'date': row.loggedOn,
        },
      for (final row in expenses)
        {
          'kind': 'expense',
          'source_id': row.id,
          'category': row.category,
          'amount': row.amount,
          'currency': row.currency,
          'date': row.incurredOn,
        },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return FutureBuilder(
      future: choices,
      builder: (context, snapshot) {
        final byId = {
          for (final link in snapshot.data ?? const <Map<String, dynamic>>[])
            _key(link): link,
        };
        return AlertDialog(
          scrollable: true,
          title: Text(s.tripAttachExpenses),
          content: SizedBox(
            width: 450,
            child: Column(
              children: [
                if (snapshot.connectionState != ConnectionState.done)
                  const LinearProgressIndicator(),
                if (snapshot.hasError) Text(s.tripLoadFailed),
                if (snapshot.hasData && byId.isEmpty) Text(s.tripNoExpenses),
                for (final entry in {...selected, ...byId}.entries)
                  CheckboxListTile(
                    value: selected.containsKey(entry.key),
                    contentPadding: EdgeInsets.zero,
                    title: Text(_expenseLabel(s, entry.value)),
                    subtitle: Text(
                      [
                        if (entry.value['date'] case final DateTime date)
                          MaterialLocalizations.of(
                            context,
                          ).formatShortDate(date),
                        if (entry.value['amount'] != null)
                          '${entry.value['amount']} ${entry.value['currency']}',
                      ].join(' • '),
                    ),
                    onChanged: (enabled) => setState(() {
                      if (enabled == true) {
                        selected[entry.key] = entry.value;
                      } else {
                        selected.remove(entry.key);
                      }
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.tripKeep),
            ),
            FilledButton(
              onPressed: snapshot.hasData
                  ? () => Navigator.pop(context, selected.values.toList())
                  : null,
              child: Text(s.tripSaveChanges),
            ),
          ],
        );
      },
    );
  }
}

class _TripTrack extends CustomPainter {
  const _TripTrack(this.points, this.color);
  final List<Map<String, dynamic>> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final values = points
        .map(
          (point) => Offset(
            (point['lon'] as num).toDouble(),
            -(point['lat'] as num).toDouble(),
          ),
        )
        .toList();
    final minX = values.map((p) => p.dx).reduce(math.min);
    final maxX = values.map((p) => p.dx).reduce(math.max);
    final minY = values.map((p) => p.dy).reduce(math.min);
    final maxY = values.map((p) => p.dy).reduce(math.max);
    final scale = math.min(
      (size.width - 24) / math.max(1e-8, maxX - minX),
      (size.height - 24) / math.max(1e-8, maxY - minY),
    );
    final stroke = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    Offset project(Offset value) =>
        Offset(12 + (value.dx - minX) * scale, 12 + (value.dy - minY) * scale);
    for (var index = 1; index < values.length; index++) {
      final gap = DateTime.parse(
        points[index]['at'] as String,
      ).difference(DateTime.parse(points[index - 1]['at'] as String));
      if (gap.inSeconds <= 120) {
        canvas.drawLine(
          project(values[index - 1]),
          project(values[index]),
          stroke,
        );
      }
    }
    canvas.drawCircle(project(values.first), 4, stroke);
    canvas.drawCircle(project(values.last), 4, stroke);
  }

  @override
  bool shouldRepaint(_TripTrack oldDelegate) =>
      points != oldDelegate.points || color != oldDelegate.color;
}
