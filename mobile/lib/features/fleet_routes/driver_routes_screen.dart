import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../core/providers.dart';
import '../../generated/app_localizations.dart';
import '../garage/providers.dart';
import '../trips/trip_repository.dart';
import 'route_workspace.dart';
import 'route_path.dart';

class DriverRoutesScreen extends ConsumerWidget {
  const DriverRoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final cached = ref.watch(driverRoutesProvider);
    final items = (cached.valueOrNull?['items'] as List? ?? [])
        .cast<RouteRun>();
    final reviews = (cached.valueOrNull?['review'] as List? ?? []).length;
    final errors = ref.watch(routeErrorsProvider).valueOrNull ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.routesTitle),
        actions: [
          IconButton(
            tooltip: s.routesRefresh,
            icon: const Icon(Icons.sync),
            onPressed: () => ref.read(syncEngineProvider).syncNow(force: true),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (reviews > 0 || errors > 0)
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(s.routesProgressReview),
                    trailing: Text('${reviews + errors}'),
                  ),
                if (cached.isLoading) const LinearProgressIndicator(),
                if (items.isEmpty && !cached.isLoading)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(s.routesEmpty),
                  ),
                for (final run in items)
                  _RouteCard(key: ValueKey(run['id']), run: run),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteCard extends ConsumerWidget {
  const _RouteCard({super.key, required this.run});
  final RouteRun run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final plan = run['plan'] as Map<String, dynamic>;
    final id = run['id'] as String;
    final revision = run['revision'] as int;
    final pending = (ref.watch(pendingRouteEventsProvider).valueOrNull ?? [])
        .where(
          (event) => event['run_id'] == id && event['revision'] == revision,
        );
    final synced = (run['events'] as List).cast<RouteRun>();
    final events = [...synced, ...pending];
    final legStarted = events.any(
      (event) =>
          (event['action'] as Map)['kind'] == 'start' &&
          event['revision'] == revision,
    );
    final finishing = events.any(
      (event) => (event['action'] as Map)['kind'] == 'finish',
    );
    final stops = (plan['stops'] as List).cast<RouteRun>();
    final points = plannedPoints(plan);
    final locations = {
      for (final point in points)
        if (point.stopId != null) point.stopId!: point,
    };
    final states = <String, String>{
      for (final event in events)
        if ((event['action'] as Map)['kind'] == 'stop')
          (event['action'] as Map)['stop_id'] as String:
              (event['action'] as Map)['state'] as String,
    };
    final trips = ref.watch(tripLogProvider).valueOrNull ?? [];
    final segment = trips
        .where(
          (trip) =>
              trip.routeRunId == id &&
              trip.routeRunRevision == revision &&
              trip.endedAt != null &&
              trip.voidedAt == null &&
              ['pending', 'synced'].contains(trip.syncStatus),
        )
        .firstOrNull;
    final active = trips.where((trip) => trip.endedAt == null).firstOrNull;
    final local = MaterialLocalizations.of(context);
    final scheduled = DateTime.parse(run['scheduled_at'] as String).toLocal();
    final linkedInspection = events.any(
      (event) =>
          (event['action'] as Map)['kind'] == 'inspection' &&
          event['revision'] == revision,
    );

    Future<void> submit(Map<String, Object> action) async {
      try {
        await queueRouteEvent(ref, run, action);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(s.tripSaveFailed)));
        }
      }
    }

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plan['name'] as String,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${local.formatShortDate(scheduled)} ${local.formatTimeOfDay(TimeOfDay.fromDateTime(scheduled))}',
            ),
            Text('${plan['expected_distance_km']} km'),
            RoutePathPreview(
              key: ValueKey((id, revision)),
              points: points,
              destination: stops.last['name'] as String,
            ),
            if (pending.isNotEmpty) Text(s.tripPending),
            const SizedBox(height: 12),
            if (!linkedInspection && !finishing)
              OutlinedButton.icon(
                icon: const Icon(Icons.fact_check_outlined),
                label: Text(s.routesInspection),
                onPressed: () async {
                  try {
                    await ref.read(setActiveVehicleProvider)(
                      run['vehicle_id'] as String,
                    );
                    if (!context.mounted) return;
                    final inspectionId = await context.push<String>(
                      AppRoutes.driverInspectionNew,
                      extra: true,
                    );
                    if (inspectionId != null && context.mounted) {
                      await submit({
                        'kind': 'inspection',
                        'inspection_id': inspectionId,
                      });
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(s.tripSaveFailed)));
                    }
                  }
                },
              ),
            if (!finishing &&
                segment == null &&
                (active == null ||
                    (active.routeRunId == id &&
                        active.routeRunRevision == revision)))
              FilledButton.icon(
                icon: Icon(
                  active == null ? Icons.play_arrow : Icons.flag_outlined,
                ),
                label: Text(active == null ? s.tripStart : s.tripEnd),
                onPressed: () => context.push(
                  AppRoutes.tripLog,
                  extra: {...run, 'leg_started': legStarted},
                ),
              ),
            const SizedBox(height: 12),
            for (final (index, stop) in stops.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(switch (states[stop['id']]) {
                  'completed' => Icons.check_circle_outline,
                  'skipped' => Icons.block,
                  'arrived' => Icons.place,
                  _ => Icons.radio_button_unchecked,
                }),
                title: Text('${index + 1}. ${stop['name']}'),
                subtitle: Text(
                  [
                    if (stop['address'] case final String address) address,
                    if (locations[stop['id']] case final point?)
                      '${point.lat}, ${point.lng}',
                    switch (states[stop['id']]) {
                      'completed' => s.routesCompleted,
                      'skipped' => s.routesSkipped,
                      'arrived' => s.routesArrived,
                      _ => s.routesStopPending,
                    },
                  ].join('\n'),
                ),
                onTap:
                    !finishing &&
                        legStarted &&
                        !['completed', 'skipped'].contains(states[stop['id']])
                    ? () async {
                        final action = await showDialog<Map<String, Object>>(
                          context: context,
                          builder: (_) => _StopAction(
                            stop: stop,
                            arrived: states[stop['id']] == 'arrived',
                          ),
                        );
                        if (action != null && context.mounted) {
                          await submit(action);
                        }
                      }
                    : null,
              ),
            const SizedBox(height: 12),
            if (!finishing &&
                segment != null &&
                stops.every(
                  (stop) =>
                      ['completed', 'skipped'].contains(states[stop['id']]),
                ))
              FilledButton(
                onPressed: () => submit({'kind': 'finish'}),
                child: Text(s.routesFinish),
              ),
          ],
        ),
      ),
    );
  }
}

class _StopAction extends StatefulWidget {
  const _StopAction({required this.stop, required this.arrived});
  final RouteRun stop;
  final bool arrived;
  @override
  State<_StopAction> createState() => _StopActionState();
}

class _StopActionState extends State<_StopAction> {
  String reason = '';
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    void choose(String state) => Navigator.pop(context, <String, Object>{
      'kind': 'stop',
      'stop_id': widget.stop['id'] as String,
      'state': state,
      if (state == 'skipped') 'reason': reason,
    });
    return AlertDialog(
      title: Text(widget.stop['name'] as String),
      content: TextField(
        maxLength: 500,
        decoration: InputDecoration(labelText: s.routesSkipReason),
        onChanged: (value) => setState(() => reason = value.trim()),
      ),
      actions: [
        if (!widget.arrived)
          TextButton(
            onPressed: () => choose('arrived'),
            child: Text(s.routesArrived),
          ),
        TextButton(
          onPressed: reason.isEmpty ? null : () => choose('skipped'),
          child: Text(s.routesSkipped),
        ),
        FilledButton(
          onPressed: () => choose('completed'),
          child: Text(s.routesCompleted),
        ),
      ],
    );
  }
}
