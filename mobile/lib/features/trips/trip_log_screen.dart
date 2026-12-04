import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../generated/app_localizations.dart';
import '../garage/domain/entities/vehicle.dart';
import '../garage/providers.dart';
import 'trip_repository.dart';
import 'trip_details.dart';
import 'trip_gps.dart';
import '../fleet_routes/route_workspace.dart';
import '../../core/router/routes.dart';

class TripLogScreen extends ConsumerWidget {
  const TripLogScreen({super.key, this.route});

  final RouteRun? route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final history = ref.watch(tripLogProvider);
    final fleet = ref.watch(driverOrganizationIdProvider) != null;
    final user = ref.watch(currentUserIdProvider);
    final vehicles = (ref.watch(garageVehiclesProvider).valueOrNull ?? [])
        .where(
          (vehicle) =>
              fleet ||
              (vehicle.source == VehicleSource.owned && vehicle.userId == user),
        )
        .toList();
    final currentVehicle = ref.watch(activeVehicleProvider).valueOrNull;
    final entries = (history.valueOrNull ?? [])
        .where(
          (trip) => vehicles.any((vehicle) => vehicle.id == trip.vehicleId),
        )
        .toList();
    final active = entries.where((trip) => trip.endedAt == null).firstOrNull;
    final repository = ref.watch(tripRepositoryProvider);
    final routeVehicles = route == null
        ? vehicles
        : vehicles
              .where((vehicle) => vehicle.id == route?['vehicle_id'])
              .toList();

    void open({bool past = false, TripRecord? ending, TripRecord? editing}) {
      final choices = ending != null || editing != null
          ? vehicles
          : routeVehicles;
      if (repository == null || choices.isEmpty) return;
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _TripForm(
          repository: repository,
          vehicles: choices,
          initialVehicleId: currentVehicle?.id,
          past: past,
          ending: ending,
          editing: editing,
          route: route,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(strings.tripLogTitle)),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (active != null)
                  Card.outlined(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(strings.tripInProgress),
                          const SizedBox(height: 8),
                          Text(
                            active.destination,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${vehicles.firstWhere((vehicle) => vehicle.id == active.vehicleId).displayName} • ${active.startOdometer.toStringAsFixed(1)} ${active.odometerUnit}',
                          ),
                          if (repository != null) ...[
                            TripGpsStatus(
                              tripId: active.id,
                              repository: repository,
                            ),
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      showTripDetails(context, active.id),
                                  child: Text(strings.tripLinkedExpenses),
                                ),
                                TextButton(
                                  onPressed: () => _openLog(
                                    context,
                                    ref,
                                    active,
                                    AppRoutes.fuelLogNew,
                                  ),
                                  child: Text(strings.tripAddFuel),
                                ),
                                TextButton(
                                  onPressed: () => _openLog(
                                    context,
                                    ref,
                                    active,
                                    AppRoutes.expenseNew,
                                  ),
                                  child: Text(strings.tripAddExpense),
                                ),
                              ],
                            ),
                          ],
                          TextButton(
                            onPressed: repository == null
                                ? null
                                : () => _discard(context, repository, active),
                            child: Text(strings.tripCancel),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (history.isLoading) const LinearProgressIndicator(),
                if (history.hasError)
                  TextButton(
                    onPressed: () => ref.invalidate(tripLogProvider),
                    child: Text(strings.tripLoadFailed),
                  ),
                if (!history.isLoading && !history.hasError && entries.isEmpty)
                  Card.outlined(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.signpost_outlined),
                          const SizedBox(height: 12),
                          Text(
                            strings.tripEmpty,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            vehicles.isEmpty
                                ? strings.tripNoVehicle
                                : strings.tripEmptyHelp,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (entries.any((trip) => trip.endedAt != null)) ...[
                  const SizedBox(height: 16),
                  Text(
                    strings.tripHistory,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  for (final trip in entries.where(
                    (trip) => trip.endedAt != null,
                  ))
                    ListTile(
                      key: ValueKey(trip.id),
                      contentPadding: EdgeInsets.zero,
                      title: Text(trip.destination),
                      onTap: () => showTripDetails(
                        context,
                        trip.id,
                        edit: () => open(editing: trip),
                      ),
                      subtitle: Text(
                        [
                          MaterialLocalizations.of(
                            context,
                          ).formatShortDate(trip.startedAt.toLocal()),
                          vehicles
                              .firstWhere(
                                (vehicle) => vehicle.id == trip.vehicleId,
                              )
                              .displayName,
                          _purposeLabel(strings, trip.purpose),
                          if (trip.voidedAt != null)
                            strings.tripVoided
                          else
                            switch (trip.syncStatus) {
                              'pending' => strings.tripPending,
                              'review' => strings.tripReview,
                              'rejected' => strings.tripRejected,
                              _ => strings.tripSynced,
                            },
                        ].join(' • '),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(trip.endOdometer! - trip.startOdometer).toStringAsFixed(1)} ${trip.odometerUnit}',
                          ),
                          if (trip.syncStatus == 'rejected' &&
                              repository != null)
                            InkWell(
                              onTap: () => _discard(context, repository, trip),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Text(strings.tripDiscard),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (active == null && route == null)
                TextButton(
                  onPressed: vehicles.isEmpty ? null : () => open(past: true),
                  child: Text(strings.tripLogPast),
                ),
              FilledButton.icon(
                onPressed:
                    (active == null
                            ? routeVehicles.isEmpty
                            : vehicles.isEmpty) ||
                        history.isLoading
                    ? null
                    : () => open(ending: active),
                icon: Icon(
                  active == null ? Icons.play_arrow : Icons.flag_outlined,
                ),
                label: Text(
                  active == null ? strings.tripStart : strings.tripEnd,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLog(
    BuildContext context,
    WidgetRef ref,
    TripRecord trip,
    String path,
  ) async {
    try {
      await ref.read(setActiveVehicleProvider)(trip.vehicleId);
      if (context.mounted) context.push(path, extra: trip.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.tripSaveFailed)),
        );
      }
    }
  }

  Future<void> _discard(
    BuildContext context,
    TripRepository repository,
    TripRecord trip,
  ) async {
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          trip.endedAt == null ? strings.tripCancel : strings.tripDiscard,
        ),
        content: Text(strings.tripDiscardHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.tripKeep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.tripDiscard),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) await repository.discard(trip.id);
  }
}

String _purposeLabel(AppLocalizations strings, String purpose) =>
    switch (purpose) {
      'personal' => strings.tripPurposePersonal,
      'business' => strings.tripPurposeBusiness,
      'delivery' => strings.tripPurposeDelivery,
      'client_visit' => strings.tripPurposeClient,
      'inter_branch' => strings.tripPurposeBranch,
      _ => strings.tripPurposeOther,
    };

class _TripForm extends StatefulWidget {
  const _TripForm({
    required this.repository,
    required this.vehicles,
    required this.initialVehicleId,
    required this.past,
    required this.ending,
    this.editing,
    this.route,
  });

  final TripRepository repository;
  final List<Vehicle> vehicles;
  final String? initialVehicleId;
  final bool past;
  final TripRecord? ending;
  final TripRecord? editing;
  final RouteRun? route;

  @override
  State<_TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<_TripForm> {
  final form = GlobalKey<FormState>();
  final destination = TextEditingController();
  final first = TextEditingController();
  final last = TextEditingController();
  late Vehicle vehicle;
  String? purpose;
  bool? billable;
  DateTime? startedAt;
  DateTime? endedAt;
  bool saving = false;
  bool failed = false;
  bool recordGps = false;

  bool get isBackdated => widget.past || widget.editing != null;

  @override
  void initState() {
    super.initState();
    final id =
        widget.editing?.vehicleId ??
        widget.ending?.vehicleId ??
        widget.initialVehicleId;
    vehicle =
        widget.vehicles.where((item) => item.id == id).firstOrNull ??
        widget.vehicles.first;
    if (widget.editing case final edit?) {
      destination.text = edit.destination;
      purpose = edit.purpose;
      billable = edit.billable;
      first.text = edit.startOdometer.toStringAsFixed(1);
      last.text = edit.endOdometer!.toStringAsFixed(1);
      startedAt = edit.startedAt.toLocal();
      endedAt = edit.endedAt!.toLocal();
    } else {
      final plan = widget.route?['plan'] as Map?;
      if (plan != null) destination.text = plan['name'] as String;
      if (!widget.past) _prefill();
    }
  }

  void _prefill() {
    final kilometers = MileageUnit.km.toDisplay(vehicle.mileage);
    if (widget.ending case final trip?) {
      last.text =
          (kilometers < trip.startOdometer ? trip.startOdometer : kilometers)
              .toStringAsFixed(1);
    } else {
      first.text = kilometers.toStringAsFixed(1);
    }
  }

  @override
  void dispose() {
    destination.dispose();
    first.dispose();
    last.dispose();
    super.dispose();
  }

  double? _reading(TextEditingController controller) {
    final input = controller.text.trim();
    if (!RegExp(r'^\d+(?:[.,]\d)?$').hasMatch(input)) return null;
    final value = double.tryParse(input.replaceAll(',', '.'));
    return value != null && value <= 60000000000 ? value : null;
  }

  Future<void> _chooseDate(bool start) async {
    final now = DateTime.now();
    final initial = (start ? startedAt : endedAt) ?? now;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final chosen = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (start) {
        startedAt = chosen;
      } else {
        endedAt = chosen;
      }
    });
  }

  Future<void> _save() async {
    if (!form.currentState!.validate() || saving) return;
    final startTime = startedAt;
    final endTime = endedAt;
    if (isBackdated &&
        (startTime == null ||
            endTime == null ||
            !endTime.isAfter(startTime) ||
            endTime.isAfter(DateTime.now()))) {
      setState(() => failed = true);
      return;
    }
    setState(() {
      saving = true;
      failed = false;
    });
    try {
      if (widget.ending case final trip?) {
        await widget.repository.finish(trip, _reading(last)!);
      } else if (widget.editing case final trip?) {
        await widget.repository.amend(trip, {
          'destination': destination.text.trim(),
          'purpose': purpose!,
          'billable': billable,
          'start_odometer': _reading(first)!,
          'end_odometer': _reading(last)!,
          'started_at': startTime!.toUtc().toIso8601String(),
          'ended_at': endTime!.toUtc().toIso8601String(),
        });
      } else if (widget.past) {
        await widget.repository.logPast(
          vehicle: vehicle.id,
          destination: destination.text.trim(),
          purpose: purpose!,
          billable: billable,
          startedAt: startTime!,
          endedAt: endTime!,
          startReading: _reading(first)!,
          endReading: _reading(last)!,
        );
      } else {
        final strings = AppLocalizations.of(context)!;
        final id = await widget.repository.start(
          vehicle: vehicle.id,
          destination: destination.text.trim(),
          purpose: purpose!,
          billable: billable,
          reading: _reading(first)!,
          route: widget.route,
        );
        if (recordGps) {
          var started = false;
          try {
            started =
                await widget.repository.gps?.start(
                  id,
                  title: strings.tripGpsTitle,
                  notification: strings.tripGpsTracking,
                ) ??
                false;
          } catch (_) {
            // The odometer trip is already saved.
          }
          if (!started && mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(strings.tripGpsUnavailable)));
          }
        }
      }
      if (mounted) Navigator.pop(context);
    } on Exception {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    } on StateError {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final ending = widget.ending;
    final title = widget.editing != null
        ? strings.tripEdit
        : ending != null
        ? strings.tripEnd
        : widget.past
        ? strings.tripLogPast
        : strings.tripStart;
    final purposes = widget.repository.fleet
        ? ['delivery', 'client_visit', 'inter_branch', 'other']
        : ['personal', 'business'];
    final format = MaterialLocalizations.of(context);
    String when(DateTime? value, String label) => value == null
        ? label
        : '$label: ${format.formatShortDate(value)} ${format.formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
    Widget readingField(
      TextEditingController controller,
      String label, {
      required bool finalReading,
    }) => TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        suffixText: widget.editing?.odometerUnit ?? 'km',
        helperText: isBackdated ? null : strings.tripOdometerHint,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (_) {
        final reading = _reading(controller);
        if (reading == null) return strings.tripReadingInvalid;
        final start = ending?.startOdometer ?? _reading(first);
        if (finalReading && start != null && reading < start) {
          return strings.tripReadingLower;
        }
        return null;
      },
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                if (ending != null ||
                    widget.editing != null ||
                    widget.vehicles.length == 1)
                  Text(
                    vehicle.displayName,
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                else
                  DropdownButtonFormField<Vehicle>(
                    initialValue: vehicle,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: strings.tripVehicle),
                    items: [
                      for (final item in widget.vehicles)
                        DropdownMenuItem(
                          value: item,
                          child: Text(item.displayName),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        vehicle = value;
                        if (!widget.past) _prefill();
                      });
                    },
                  ),
                const SizedBox(height: 16),
                if (ending != null) ...[
                  Text(ending.destination),
                  const SizedBox(height: 12),
                ] else ...[
                  TextFormField(
                    controller: destination,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: strings.tripDestination,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? strings.tripRequired
                        : null,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: purpose,
                    decoration: InputDecoration(labelText: strings.tripPurpose),
                    items: [
                      for (final code in purposes)
                        DropdownMenuItem(
                          value: code,
                          child: Text(_purposeLabel(strings, code)),
                        ),
                    ],
                    onChanged: (value) => purpose = value,
                    validator: (value) =>
                        value == null ? strings.tripRequired : null,
                  ),
                  if (widget.repository.fleet)
                    DropdownButtonFormField<String>(
                      initialValue: billable == null
                          ? 'unset'
                          : billable!
                          ? 'yes'
                          : 'no',
                      decoration: InputDecoration(
                        labelText: strings.tripBillable,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'unset',
                          child: Text(strings.tripBillableUnset),
                        ),
                        DropdownMenuItem(
                          value: 'yes',
                          child: Text(strings.tripBillableYes),
                        ),
                        DropdownMenuItem(
                          value: 'no',
                          child: Text(strings.tripBillableNo),
                        ),
                      ],
                      onChanged: (value) =>
                          billable = value == 'unset' ? null : value == 'yes',
                    ),
                  if (isBackdated) ...[
                    OutlinedButton(
                      onPressed: () => _chooseDate(true),
                      child: Text(when(startedAt, strings.tripStartTime)),
                    ),
                    OutlinedButton(
                      onPressed: () => _chooseDate(false),
                      child: Text(when(endedAt, strings.tripEndTime)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  readingField(
                    first,
                    strings.tripStartReading,
                    finalReading: false,
                  ),
                ],
                if (ending != null || isBackdated) ...[
                  const SizedBox(height: 12),
                  readingField(
                    last,
                    strings.tripEndReading,
                    finalReading: true,
                  ),
                ],
                if (ending == null && !isBackdated && TripGpsRecorder.supported)
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: recordGps,
                    title: Text(strings.tripGpsRecord),
                    subtitle: Text(strings.tripGpsConsent),
                    onChanged: saving
                        ? null
                        : (value) => setState(() => recordGps = value),
                  ),
                if (failed)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      strings.tripSaveFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: saving ? null : _save,
                  child: Text(title),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
