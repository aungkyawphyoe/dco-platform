import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../generated/app_localizations.dart';
import '../garage/domain/entities/vehicle.dart';
import '../garage/providers.dart';
import 'trip_repository.dart';
import 'trip_cost.dart';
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

    void open({TripRecord? ending, TripRecord? editing}) {
      final choices = ending != null || editing != null
          ? vehicles
          : routeVehicles;
      if (repository == null || choices.isEmpty) return;
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => _TripForm(
            repository: repository,
            vehicles: choices,
            initialVehicleId: currentVehicle?.id,
            ending: ending,
            editing: editing,
            route: ending == null && editing == null ? route : null,
          ),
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
                            active.destination.isEmpty
                                ? active.origin ?? strings.tripInProgress
                                : active.destination,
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
                  Padding(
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
          child: FilledButton.icon(
            onPressed:
                (active == null ? routeVehicles.isEmpty : vehicles.isEmpty) ||
                    history.isLoading
                ? null
                : () => open(ending: active),
            icon: Icon(active == null ? Icons.add : Icons.flag_outlined),
            label: Text(
              active != null
                  ? strings.tripEnd
                  : route == null
                  ? strings.tripAdd
                  : strings.tripStart,
            ),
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

class _TripForm extends ConsumerStatefulWidget {
  const _TripForm({
    required this.repository,
    required this.vehicles,
    required this.initialVehicleId,
    required this.ending,
    this.editing,
    this.route,
  });

  final TripRepository repository;
  final List<Vehicle> vehicles;
  final String? initialVehicleId;
  final TripRecord? ending;
  final TripRecord? editing;
  final RouteRun? route;

  @override
  ConsumerState<_TripForm> createState() => _TripFormState();
}

class _TripFormState extends ConsumerState<_TripForm> {
  final form = GlobalKey<FormState>();
  final origin = TextEditingController();
  final driverLabel = TextEditingController();
  final note = TextEditingController();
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

  final openedAt = DateTime.now();
  bool get completeOnSave =>
      widget.ending == null && last.text.trim().isNotEmpty;

  bool get completesTrip =>
      completeOnSave || widget.editing != null || widget.ending != null;
  bool get canRecordGps => !completesTrip && startedAt == null;

  @override
  void initState() {
    super.initState();
    purpose = widget.repository.fleet ? 'other' : 'personal';
    final id =
        widget.editing?.vehicleId ??
        widget.ending?.vehicleId ??
        widget.initialVehicleId;
    vehicle =
        widget.vehicles.where((item) => item.id == id).firstOrNull ??
        widget.vehicles.first;
    origin.text = (widget.editing ?? widget.ending)?.origin ?? '';
    driverLabel.text =
        (widget.editing ?? widget.ending)?.driverLabel ??
        ref.read(authUserProvider)?.displayName ??
        ref.read(authUserProvider)?.username ??
        '';
    note.text = (widget.editing ?? widget.ending)?.note ?? '';
    if (widget.editing case final edit?) {
      destination.text = edit.destination;
      purpose = edit.purpose;
      billable = edit.billable;
      first.text = edit.startOdometer.toStringAsFixed(1);
      last.text = edit.endOdometer!.toStringAsFixed(1);
      startedAt = edit.startedAt.toLocal();
      endedAt = edit.endedAt!.toLocal();
    } else {
      destination.text = widget.ending?.destination ?? '';
      final plan = widget.route?['plan'] as Map?;
      if (plan != null) destination.text = plan['name'] as String;
      _prefill();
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
    origin.dispose();
    driverLabel.dispose();
    note.dispose();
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

  Future<void> _chooseDate(bool start, bool chooseTime) async {
    final now = DateTime.now();
    final initial = (start ? startedAt : endedAt) ?? now;
    final day = chooseTime
        ? initial
        : await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: DateTime(1900),
            lastDate: now,
          );
    if (day == null || !mounted) return;
    final time = !chooseTime
        ? TimeOfDay.fromDateTime(initial)
        : await showTimePicker(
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
        if (widget.editing == null &&
            startedAt == null &&
            chosen.isBefore(DateUtils.dateOnly(now)) &&
            first.text ==
                MileageUnit.km.toDisplay(vehicle.mileage).toStringAsFixed(1)) {
          first.clear();
        }
        startedAt = chosen;
        recordGps = false;
      } else {
        endedAt = chosen;
      }
    });
  }

  Future<void> _save() async {
    if (!form.currentState!.validate() || saving) return;
    final now = DateTime.now();
    final startTime = widget.ending?.startedAt ?? startedAt ?? openedAt;
    final endTime = endedAt ?? now;
    if (startTime.isAfter(now) ||
        (completesTrip &&
            (!endTime.isAfter(startTime) || endTime.isAfter(now)))) {
      setState(() => failed = true);
      return;
    }
    setState(() {
      saving = true;
      failed = false;
    });
    try {
      if (widget.ending case final trip?) {
        await widget.repository.finish(
          trip,
          _reading(last)!,
          endedAt: endTime,
          note: note.text.trim(),
          destination: destination.text.trim(),
        );
      } else if (widget.editing case final trip?) {
        await widget.repository.amend(trip, {
          'origin': origin.text.trim(),
          'driver_label': driverLabel.text.trim(),
          'note': note.text.trim(),
          'destination': destination.text.trim(),
          'purpose': purpose!,
          'billable': billable,
          'start_odometer': _reading(first)!,
          'end_odometer': _reading(last)!,
          'started_at': startTime.toUtc().toIso8601String(),
          'ended_at': endTime.toUtc().toIso8601String(),
        });
      } else if (completeOnSave) {
        await widget.repository.logPast(
          origin: origin.text.trim(),
          driverLabel: driverLabel.text.trim(),
          note: note.text.trim(),
          vehicle: vehicle.id,
          destination: destination.text.trim(),
          purpose: purpose!,
          billable: billable,
          startedAt: startTime,
          endedAt: endTime,
          startReading: _reading(first)!,
          endReading: _reading(last)!,
        );
      } else {
        final strings = AppLocalizations.of(context)!;
        final id = await widget.repository.start(
          origin: origin.text.trim(),
          driverLabel: driverLabel.text.trim(),
          note: note.text.trim(),
          vehicle: vehicle.id,
          destination: destination.text.trim(),
          purpose: purpose!,
          billable: billable,
          reading: _reading(first)!,
          route: widget.route,
          startedAt: startTime,
        );
        if (recordGps && canRecordGps) {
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
        : widget.route != null
        ? strings.tripStart
        : strings.tripAdd;
    final saveLabel = widget.editing != null
        ? strings.tripSaveChanges
        : ending != null
        ? strings.tripEnd
        : completeOnSave
        ? strings.tripSaveCompleted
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
        suffixText:
            ending?.odometerUnit ?? widget.editing?.odometerUnit ?? 'km',
        helperText: finalReading && widget.editing == null && ending == null
            ? strings.tripFinishLater
            : !finalReading && startedAt == null
            ? strings.tripOdometerHint
            : null,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      validator: (_) {
        if (finalReading && !completesTrip && controller.text.trim().isEmpty) {
          return null;
        }
        final reading = _reading(controller);
        if (reading == null) return strings.tripReadingInvalid;
        final start = ending?.startOdometer ?? _reading(first);
        if (finalReading && start != null && reading < start) {
          return strings.tripReadingLower;
        }
        return null;
      },
    );

    Widget stamp(bool start) {
      final value = start ? startedAt ?? openedAt : endedAt ?? DateTime.now();
      final disabled = saving || (start && widget.route != null);
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: disabled ? null : () => _chooseDate(start, false),
              child: Text(
                '${strings.planItemFormDate} · ${format.formatShortDate(value)}',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: disabled ? null : () => _chooseDate(start, true),
              child: Text(
                '${strings.tripClock} · ${format.formatTimeOfDay(TimeOfDay.fromDateTime(value))}',
              ),
            ),
          ),
        ],
      );
    }

    final startReading = ending?.startOdometer ?? _reading(first);
    final endReading = _reading(last);
    final unit = ending?.odometerUnit ?? widget.editing?.odometerUnit ?? 'km';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (ending != null ||
                        widget.editing != null ||
                        widget.vehicles.length == 1)
                      Text(
                        vehicle.displayName,
                        style: Theme.of(context).textTheme.titleMedium,
                      )
                    else
                      DropdownButtonFormField<Vehicle>(
                        elevation: 0,
                        initialValue: vehicle,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: strings.tripVehicle,
                        ),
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
                            if (startedAt == null) {
                              _prefill();
                            } else {
                              first.clear();
                            }
                            last.clear();
                          });
                        },
                      ),
                    const SizedBox(height: 16),
                    if (canRecordGps && TripGpsRecorder.supported)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: recordGps,
                        title: Text(strings.tripGpsRecord),
                        subtitle: Text(strings.tripGpsConsent),
                        onChanged: saving
                            ? null
                            : (value) => setState(() => recordGps = value),
                      ),
                    Text(
                      strings.tripDeparture,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (ending == null) ...[
                      TextFormField(
                        controller: origin,
                        maxLength: 200,
                        decoration: InputDecoration(
                          labelText: strings.tripOrigin,
                        ),
                      ),
                      stamp(true),
                      if (widget.editing == null)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: saving ? null : () => setState(_prefill),
                            child: Text(
                              strings.tripUseReading(
                                '${MileageUnit.km.toDisplay(vehicle.mileage).toStringAsFixed(1)} km',
                              ),
                            ),
                          ),
                        ),
                      readingField(
                        first,
                        strings.tripStartReading,
                        finalReading: false,
                      ),
                    ] else ...[
                      Text(origin.text),
                      Text(
                        when(ending.startedAt.toLocal(), strings.tripStartTime),
                      ),
                      Text(
                        '${strings.tripStartReading}: ${ending.startOdometer} ${ending.odometerUnit}',
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      strings.tripArrival,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: destination,
                      maxLength: 200,
                      decoration: InputDecoration(
                        labelText: strings.tripDestination,
                      ),
                      validator: (value) =>
                          completesTrip &&
                              (value == null || value.trim().isEmpty)
                          ? strings.tripRequired
                          : null,
                    ),
                    if (widget.route == null || completesTrip) ...[
                      stamp(false),
                      const SizedBox(height: 8),
                      readingField(
                        last,
                        strings.tripEndReading,
                        finalReading: true,
                      ),
                    ],
                    TripCost(
                      vehicle: vehicle,
                      end: endedAt ?? DateTime.now(),
                      distance:
                          startReading != null &&
                              endReading != null &&
                              endReading >= startReading
                          ? endReading - startReading
                          : null,
                      unit: unit,
                    ),
                    ExpansionTile(
                      title: Text(strings.tripMoreDetails),
                      maintainState: true,
                      children: [
                        TextFormField(
                          controller: driverLabel,
                          maxLength: 120,
                          readOnly: widget.repository.fleet || ending != null,
                          decoration: InputDecoration(
                            labelText: strings.fleetRoleOrgDriver,
                          ),
                        ),
                        if (ending != null)
                          Text(_purposeLabel(strings, ending.purpose)),
                        const SizedBox(height: 12),
                        if (ending == null) ...[
                          DropdownButtonFormField<String>(
                            elevation: 0,
                            initialValue: purpose,
                            decoration: InputDecoration(
                              labelText: strings.tripReason,
                            ),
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
                          if (widget.repository.fleet) ...[
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              elevation: 0,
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
                              onChanged: (value) => billable = value == 'unset'
                                  ? null
                                  : value == 'yes',
                            ),
                          ],
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: note,
                          maxLength: 1000,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: strings.planItemFormNotes,
                          ),
                        ),
                      ],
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: saving ? null : _save,
            child: Text(saveLabel),
          ),
        ),
      ),
    );
  }
}
