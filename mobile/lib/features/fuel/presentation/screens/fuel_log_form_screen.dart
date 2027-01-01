import 'package:dco_mobile/features/receipts/domain/receipt_mileage.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/features/trips/trip_repository.dart';
import 'package:dco_mobile/features/documents/presentation/widgets/log_attachments.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_catalog_type.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_log.dart';
import 'package:dco_mobile/features/fuel/domain/fuel_failure.dart';
import 'package:dco_mobile/features/fuel/domain/fuel_validators.dart';
import 'package:dco_mobile/features/fuel/providers.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/sticky_actions.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/features/settings/domain/entities/user_preferences.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class RefuelFormScreen extends ConsumerWidget {
  const RefuelFormScreen({super.key, this.logId});

  final String? logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FuelLogForm(kind: FuelLogKind.refuel, logId: logId);
  }
}

class ChargeFormScreen extends ConsumerWidget {
  const ChargeFormScreen({super.key, this.logId});

  final String? logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FuelLogForm(kind: FuelLogKind.charge, logId: logId);
  }
}

class FuelLogEntryScreen extends ConsumerWidget {
  final String? tripId;
  const FuelLogEntryScreen({
    super.key,
    this.logId,
    this.tripId,
    this.vehicleId,
    this.receipt,
  });

  final ReceiptHandoff? receipt;

  final String? vehicleId;

  final String? logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(
      vehicleId == null
          ? activeVehicleProvider
          : vehicleByIdProvider(vehicleId!),
    );
    if (vehicleId != null && selection.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final vehicle = selection.valueOrNull;
    if (vehicleId != null && (vehicle == null || vehicle.archived)) {
      final s = AppLocalizations.of(context)!;
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(s.vehicleNotFound)),
      );
    }
    return FuelLogForm(
      kind: vehicle == null ? FuelLogKind.refuel : fuelLogKindFor(vehicle),
      logId: logId,
      tripId: tripId,
      receipt: receipt,
      vehicleId: vehicleId,
    );
  }
}

class FuelLogForm extends ConsumerStatefulWidget {
  const FuelLogForm({
    super.key,
    required this.kind,
    this.logId,
    this.tripId,
    this.vehicleId,
    this.receipt,
  });

  final ReceiptHandoff? receipt;

  final String? vehicleId;

  final String? tripId;
  final FuelLogKind kind;
  final String? logId;

  bool get isEditing => logId != null;

  @override
  ConsumerState<FuelLogForm> createState() => _FuelLogFormState();
}

class _FuelLogFormState extends ConsumerState<FuelLogForm> {
  ProviderListenable<AsyncValue<Vehicle?>> get _vehicleProvider =>
      widget.vehicleId == null
      ? activeVehicleProvider
      : vehicleByIdProvider(widget.vehicleId!);

  String? _recordCurrency;
  bool _attachTrip = true;
  final _attachments = GlobalKey<LogAttachmentsState>();
  bool _allowPop = false;
  Future<void> _cancelAttachments() async {
    if (_saving) return;
    if (await _attachments.currentState?.confirmDiscard() ?? true) {
      if (!mounted) return;
      setState(() => _allowPop = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) context.pop();
    }
  }

  final _date = TextEditingController();
  final _fuelTypeLabel = TextEditingController();
  final _amount = TextEditingController();
  final _cost = TextEditingController();
  final _odometer = TextEditingController();
  int? _batteryBefore;
  int? _batteryAfter;
  final _errors = <String, String?>{};

  DateTime _loggedOn = DateTime.now();
  String? _fuelTypeId;
  String _fillStatus = 'unknown';
  String? _formError;
  bool _loading = true;
  bool _saving = false;
  String? _createdBy;

  @override
  void initState() {
    super.initState();
    _date.text = DateFormat.yMMMd().format(_loggedOn);
    _hydrate();
  }

  Future<void> _hydrate() async {
    final vehicle = ref.read(_vehicleProvider).valueOrNull;
    final catalogUserId = ref.read(currentUserIdProvider);
    if (catalogUserId != null) {
      await ref
          .read(fuelRepositoryProvider)
          .ensureDefaultFuelTypes(catalogUserId);
    }

    if (!mounted) return;
    if (widget.logId != null) {
      final log = await ref.read(fuelRepositoryProvider).getLog(widget.logId!);
      if (log != null && mounted) {
        _recordCurrency = log.currency;
        _batteryBefore = log.batteryLevelBefore;
        _batteryAfter = log.batteryLevel;
        _createdBy = log.userId;
        _fillStatus = log.fillStatus;
        _loggedOn = log.loggedOn;
        _date.text = DateFormat.yMMMd().format(log.loggedOn);
        _fuelTypeId = log.fuelTypeId;
        _fuelTypeLabel.text = log.fuelTypeName;
        _amount.text = _formatNumber(log.amount);
        _cost.text = MoneyFormat.input(log.cost, log.currency);
        if (log.odometer != null) {
          final display = ref.read(lengthUnitProvider).toDisplay(log.odometer!);
          _odometer.text = display.round().toString();
        }
      }
    } else if (vehicle != null) {
      final types = await ref
          .read(fuelRepositoryProvider)
          .watchFuelTypes(catalogUserId ?? '', kind: widget.kind.catalogKind)
          .first;
      if (!mounted) return;
      final draft = widget.receipt?.draft;
      if (draft != null) {
        _loggedOn = draft.date ?? _loggedOn;
        _date.text = DateFormat.yMMMd().format(_loggedOn);
        final fuel = types
            .where((type) => type.id == draft.fuelTypeId)
            .firstOrNull;
        _fuelTypeId = fuel?.id;
        _fuelTypeLabel.text = fuel?.name ?? '';
        if (draft.unit == null || fuel?.unit == draft.unit) {
          _amount.text = draft.amount ?? '';
        }
        _cost.text = draft.cost ?? '';
        _odometer.text = draft.mileageInput(ref.read(lengthUnitProvider));
      } else if (types.isNotEmpty) {
        _fuelTypeId = types.first.id;
        _fuelTypeLabel.text = types.first.name;
      }
    }

    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _date.dispose();
    _fuelTypeLabel.dispose();
    _amount.dispose();
    _cost.dispose();
    _odometer.dispose();
    super.dispose();
  }

  String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  String _percent(int? value) => value == null ? '—' : '$value%';

  FuelLogDraft? _draftOrNull() {
    // Sync can reconcile a seeded ID while this form is open.
    final types = ref.read(matchingFuelTypesProvider);
    if (!types.any((type) => type.id == _fuelTypeId)) {
      _fuelTypeId = null;
      for (final type in types) {
        if (type.name == _fuelTypeLabel.text) {
          _fuelTypeId = type.id;
          break;
        }
      }
    }

    setState(() {
      _errors
        ..['date'] = FuelLogValidators.date(_loggedOn, now: DateTime.now())
        ..['type'] = FuelLogValidators.fuelTypeId(_fuelTypeId)
        ..['amount'] = FuelLogValidators.amount(_amount.text)
        ..['cost'] = FuelLogValidators.cost(_cost.text)
        ..['odometer'] = _odometer.text.trim().isEmpty
            ? AppLocalizations.of(context)!.vehicleMileageRequired
            : FuelLogValidators.odometer(_odometer.text)
        ..['battery'] =
            widget.kind == FuelLogKind.charge &&
                (_batteryAfter == null ||
                    (!widget.isEditing && _batteryBefore == null))
            ? AppLocalizations.of(context)!.fuelBatteryLevelError
            : null;
      _formError = null;
    });
    if (_errors.values.any((error) => error != null)) return null;
    final odometerDisplay = FuelLogValidators.parseOdometer(_odometer.text);
    return FuelLogDraft(
      currency: _recordCurrency ?? ref.read(currencyProvider).code,
      fillStatus: widget.kind == FuelLogKind.charge ? 'unknown' : _fillStatus,
      batteryLevel: widget.kind == FuelLogKind.charge ? _batteryAfter : null,
      batteryLevelBefore: widget.kind == FuelLogKind.charge
          ? _batteryBefore
          : null,
      loggedOn: _loggedOn,
      fuelTypeId: _fuelTypeId!,
      amount: FuelLogValidators.parseDecimal(_amount.text)!,
      cost: FuelLogValidators.parseDecimal(_cost.text)!,
      odometer: odometerDisplay == null
          ? null
          : ref.read(lengthUnitProvider).toStorage(odometerDisplay),
    );
  }

  bool _canWrite() {
    final access = ref.read(
      vehicleAccessProvider(ref.read(_vehicleProvider).valueOrNull),
    );
    return widget.isEditing
        ? (access.canEditRecord(_createdBy) &&
              !(ref
                      .read(recordAdminLockProvider('fuel_log:${widget.logId}'))
                      .valueOrNull ??
                  (ref.read(driverOrganizationIdProvider) != null)))
        : access.canCreate;
  }

  Future<void> _save() async {
    if (_saving || (_attachments.currentState?.isProcessing ?? false)) return;
    final attachments = _attachments.currentState;
    if (widget.receipt != null && attachments == null) return;
    final draft = _draftOrNull();
    if (draft == null) return;
    final vehicle = ref.read(_vehicleProvider).valueOrNull;
    if (vehicle == null) return;
    final currentUserId = ref
        .read(sessionControllerProvider)
        .valueOrNull
        ?.user
        .id;
    if (currentUserId == null) return;
    if (!_canWrite()) return;
    setState(() => _saving = true);
    attachments?.beginSave();
    try {
      final saved = await ref.read(recordDatabaseProvider).transaction(
        () async {
          await widget.receipt?.consume(ref, vehicle.id);
          final repo = ref.read(fuelRepositoryProvider);
          final log = widget.isEditing
              ? await repo.updateLog(
                  userId: currentUserId,
                  logId: widget.logId!,
                  kind: widget.kind,
                  draft: draft,
                )
              : await repo.addLog(
                  userId: currentUserId,
                  vehicleId: vehicle.id,
                  kind: widget.kind,
                  draft: draft,
                );
          await attachments?.save(currentUserId, log.id);
          return log;
        },
      );
      attachments?.markSaved();
      if (_attachTrip && widget.tripId != null && mounted) {
        try {
          final trips = ref.read(tripRepositoryProvider);
          final trip = await trips?.read(widget.tripId!);
          if (trip?.vehicleId != vehicle.id) {
            throw StateError('Trip vehicle changed');
          }
          await trips!.linkCreated(widget.tripId!, 'fuel_log', saved.id);
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.tripLinkFailed),
              ),
            );
          }
        }
      }
      ref
          .read(analyticsProvider)
          .track(
            widget.isEditing
                ? AnalyticsEvent.fuelLogUpdated
                : AnalyticsEvent.fuelLogAdded,
          );
      if (mounted) setState(() => _allowPop = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        if (widget.isEditing) {
          context.pop();
        } else {
          context.pushReplacement(AppRoutes.fuelLogSuccess, extra: saved);
        }
      }
    } on FuelFailure catch (failure) {
      if (mounted) setState(() => _formError = failure.message);
    } catch (error) {
      if (mounted) setState(() => _formError = '$error');
    } finally {
      await attachments?.endSave();
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _loggedOn.isAfter(now) || _loggedOn.year < 1900
          ? now
          : _loggedOn,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked == null) return;
    setState(() {
      _loggedOn = picked;
      _date.text = DateFormat.yMMMd().format(picked);
      _errors['date'] = null;
    });
  }

  Future<void> _pickFuelType(List<FuelCatalogType> types) async {
    if (types.isEmpty) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.tokens.background.card,
      builder: (context) {
        final tokens = context.tokens;
        final s = AppLocalizations.of(context)!;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.space.s4,
                    tokens.space.s4,
                    tokens.space.s4,
                    tokens.space.s2,
                  ),
                  child: Text(
                    s.fuelLogFormTypeSheetTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                for (final type in types)
                  ListTile(
                    title: Text(type.name),
                    subtitle: Text(
                      type.unit,
                      style: TextStyle(color: tokens.text.caption),
                    ),
                    trailing: type.id == _fuelTypeId
                        ? Icon(Icons.check, color: tokens.text.accent)
                        : null,
                    onTap: () => Navigator.pop(context, type.id),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || selected == null) return;

    FuelCatalogType? type;
    for (final item in types) {
      if (item.id == selected) {
        type = item;
        break;
      }
    }
    setState(() {
      _fuelTypeId = selected;
      _fuelTypeLabel.text = type?.name ?? '';
      _errors['type'] = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.logId != null) {
      ref.watch(recordAdminLockProvider('fuel_log:${widget.logId}'));
    }
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final vehicleId = widget.vehicleId;
    final types = vehicleId == null
        ? ref.watch(matchingFuelTypesProvider)
        : ref.watch(fuelTypesForCatalogProvider(widget.kind.catalogKind));
    final selectedCurrency = vehicleId == null
        ? ref.watch(currencyProvider)
        : AppCurrency.parse(
            (ref.watch(vehicleCurrencyForProvider(vehicleId)).valueOrNull ??
                        ref
                            .watch(selectedCurrencyStateProvider)
                            .valueOrNull)?['currency']
                    as String? ??
                'MMK',
          );
    final currency = _recordCurrency ?? selectedCurrency.code;
    final lengthUnit = ref.watch(lengthUnitProvider);
    FuelCatalogType? selected;
    for (final type in types) {
      if (type.id == _fuelTypeId) {
        selected = type;
        break;
      }
    }
    final unit = selected?.unit ?? widget.kind.catalogKind.defaultUnit;
    final canWrite = _canWrite();

    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? widget.kind.editLabel : widget.kind.addLabel,
          ),
        ),
        body: Center(
          child: CircularProgressIndicator(color: tokens.text.accent),
        ),
      );
    }

    final vehicle = ref.watch(_vehicleProvider).valueOrNull;
    final access = ref.watch(vehicleAccessProvider(vehicle));
    if (widget.receipt != null &&
        (vehicle == null ||
            widget.kind != FuelLogKind.refuel ||
            !widget.receipt!.validFor(ref, vehicle.id) ||
            !canWrite)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(s.receiptNoAccess)),
      );
    }
    return PopScope(
      canPop:
          _allowPop ||
          (!_saving && !(_attachments.currentState?.hasChanges ?? false)),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_saving) _cancelAttachments();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? widget.kind.editLabel : widget.kind.addLabel,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: LogFormBody(
                scanning: widget.receipt != null,
                padding: EdgeInsets.all(tokens.space.s5),
                children: [
                  if (vehicleId != null && vehicle != null) ...[
                    Text(
                      vehicle.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: tokens.space.s3),
                  ],
                  if (widget.tripId != null)
                    CheckboxListTile(
                      value: _attachTrip,
                      title: Text(s.tripAttachToTrip),
                      onChanged: (value) =>
                          setState(() => _attachTrip = value ?? false),
                    ),
                  DcoTextField(
                    key: const Key('fuel-log-date'),
                    label: s.fuelLogFormDate,
                    controller: _date,
                    readOnly: true,
                    onTap: _pickDate,
                    errorText: _errors['date'],
                    suffix: Icon(
                      Icons.calendar_today_outlined,
                      color: tokens.icon.inactive,
                    ),
                  ),
                  SizedBox(height: tokens.space.s4),
                  DcoTextField(
                    key: const Key('fuel-log-type'),
                    label: s.fuelLogFormFuelType,
                    controller: _fuelTypeLabel,
                    hint: types.isEmpty
                        ? s.fuelLogFormFuelTypeHint
                        : s.fuelLogFormSelect,
                    readOnly: true,
                    onTap: () => _pickFuelType(types),
                    errorText: _errors['type'],
                    suffix: Icon(
                      Icons.expand_more,
                      color: tokens.icon.inactive,
                    ),
                  ),
                  SizedBox(height: tokens.space.s4),
                  if (widget.kind == FuelLogKind.charge) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: tokens.space.s2,
                          runSpacing: tokens.space.s1,
                          children: [
                            Text(
                              s.fuelBatteryRange,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const Text(': '),
                            Text(
                              '${_percent(_batteryBefore)} → ${_percent(_batteryAfter)}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                        RangeSlider(
                          key: const Key('fuel-log-battery-level'),
                          values: RangeValues(
                            (_batteryBefore ?? 20).toDouble(),
                            (_batteryAfter ?? 80).toDouble(),
                          ),
                          min: 0,
                          max: 100,
                          divisions: 100,
                          activeColor: tokens.button.primary.background,
                          labels: RangeLabels(
                            '${_batteryBefore ?? 20}%',
                            '${_batteryAfter ?? 80}%',
                          ),
                          semanticFormatterCallback: (value) =>
                              '${value.round()}%',
                          onChanged: !canWrite || _saving
                              ? null
                              : (range) => setState(() {
                                  final before = range.start.round();
                                  final after = range.end.round();
                                  if (before != (_batteryBefore ?? 0)) {
                                    _batteryBefore = before;
                                  }
                                  if (after != (_batteryAfter ?? 100)) {
                                    _batteryAfter = after;
                                  }
                                  _errors['battery'] = null;
                                }),
                        ),
                        Text(
                          _errors['battery'] ?? s.fuelBatteryRangeHint,
                          key: const Key('fuel-log-battery-hint'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: _errors['battery'] != null
                                    ? tokens.status.dangerFg
                                    : tokens.text.secondary,
                              ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.space.s4),
                  ],
                  if (widget.kind == FuelLogKind.refuel) ...[
                    DropdownButtonFormField<String>(
                      elevation: 0,
                      key: const Key('fuel-log-fill-status'),
                      isExpanded: true,
                      initialValue: _fillStatus,
                      decoration: InputDecoration(labelText: s.fuelFillStatus),
                      items: [
                        DropdownMenuItem(
                          value: 'unknown',
                          child: Text(s.fuelFillUnknown),
                        ),
                        DropdownMenuItem(
                          value: 'full',
                          child: Text(s.fuelFillFull),
                        ),
                        DropdownMenuItem(
                          value: 'partial',
                          child: Text(s.fuelFillPartial),
                        ),
                      ],
                      onChanged: canWrite
                          ? (value) =>
                                setState(() => _fillStatus = value ?? 'unknown')
                          : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.fuelFillHelp,
                      style: TextStyle(color: tokens.text.caption),
                    ),
                    SizedBox(height: tokens.space.s4),
                  ],
                  DcoTextField(
                    key: const Key('fuel-log-amount'),
                    label: s.fuelLogFormAmount,
                    controller: _amount,
                    hint: widget.kind == FuelLogKind.charge ? '32' : '40',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    errorText: _errors['amount'],
                    suffix: Padding(
                      padding: const EdgeInsets.only(right: 12, top: 12),
                      child: Text(
                        unit,
                        style: TextStyle(color: tokens.text.caption),
                      ),
                    ),
                    onChanged: (_) => setState(() => _errors['amount'] = null),
                  ),
                  SizedBox(height: tokens.space.s4),
                  DcoTextField(
                    key: const Key('fuel-log-cost'),
                    label: s.fuelLogFormCost,
                    controller: _cost,
                    hint: MoneyFormat.isMmk(currency) ? '0' : '0.00',
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: !MoneyFormat.isMmk(currency),
                    ),
                    textInputAction: TextInputAction.next,
                    errorText: _errors['cost'],
                    suffix: Padding(
                      padding: const EdgeInsets.only(right: 12, top: 12),
                      child: Text(
                        currency,
                        style: TextStyle(color: tokens.text.caption),
                      ),
                    ),
                    onChanged: (_) => setState(() => _errors['cost'] = null),
                  ),
                  SizedBox(height: tokens.space.s4),
                  DcoTextField(
                    key: const Key('fuel-log-odometer'),
                    label: '${s.fuelLogFormOdometer} *',
                    controller: _odometer,
                    hint: '0',
                    helperText: vehicle == null
                        ? null
                        : s.registerServiceCurrentMileage(
                            MileageFormat.labeled(vehicle.mileage, lengthUnit),
                          ),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    errorText: _errors['odometer'],
                    suffix: Padding(
                      padding: const EdgeInsets.only(right: 12, top: 12),
                      child: Text(
                        lengthUnit.label,
                        style: TextStyle(color: tokens.text.caption),
                      ),
                    ),
                    onChanged: (_) =>
                        setState(() => _errors['odometer'] = null),
                  ),
                  if (vehicle != null)
                    LogAttachments(
                      key: _attachments,
                      receipt: widget.receipt,
                      kind: 'fuel_log',
                      category: DocumentCategory.receipt,
                      vehicleId: vehicle.id,
                      recordId: widget.logId,
                      readOnly:
                          !canWrite ||
                          _saving ||
                          (!access.isOwner &&
                              ref.watch(driverOrganizationIdProvider) == null),
                      onChanged: () => setState(() {}),
                    ),
                  if (_formError != null) ...[
                    SizedBox(height: tokens.space.s4),
                    Text(
                      _formError!,
                      style: TextStyle(color: tokens.status.dangerFg),
                    ),
                  ],
                ],
              ),
            ),
            DcoStickyActions(
              secondaryLabel: s.cancel,
              onSecondary: _cancelAttachments,
              primaryLabel: s.save,
              primaryKey: const Key('fuel-log-save'),
              onPrimary:
                  canWrite &&
                      !_saving &&
                      !(_attachments.currentState?.isProcessing ?? false)
                  ? _save
                  : null,
              primaryLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }
}
