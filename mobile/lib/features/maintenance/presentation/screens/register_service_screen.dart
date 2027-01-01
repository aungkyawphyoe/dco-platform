import 'package:dco_mobile/features/receipts/domain/receipt_mileage.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/documents/presentation/widgets/log_attachments.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/service_record.dart';
import 'package:dco_mobile/features/maintenance/domain/maintenance_failure.dart';
import 'package:dco_mobile/features/maintenance/domain/plan_item_validators.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/sticky_actions.dart';
import 'package:dco_mobile/features/maintenance/providers.dart';
import 'package:dco_mobile/features/parts/domain/entities/part.dart';
import 'package:dco_mobile/features/parts/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class RegisterServiceScreen extends ConsumerStatefulWidget {
  const RegisterServiceScreen({
    super.key,
    this.preselectedPlanItemId,
    this.editServiceId,
    this.readingVehicleId,
    this.receipt,
  });

  final ReceiptHandoff? receipt;
  final String? preselectedPlanItemId;
  final String? readingVehicleId;

  /// When set, the screen loads and updates this existing record instead of
  /// creating a new one.
  final String? editServiceId;

  @override
  ConsumerState<RegisterServiceScreen> createState() =>
      _RegisterServiceScreenState();
}

class _RegisterServiceScreenState extends ConsumerState<RegisterServiceScreen> {
  String? _recordCurrency;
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

  final _title = TextEditingController();
  final _date = TextEditingController();
  final _mileage = TextEditingController();
  final _notes = TextEditingController();
  final _total = TextEditingController();
  final _errors = <String, String?>{};
  final _lines = <_ServiceLineInput>[];
  final _parts = <AssignedPartDraft>[];

  DateTime _servicedOn = DateTime.now();
  String? _formError;
  bool _saving = false;
  bool _totalTouched = false;
  bool _mileagePrefill = false;
  bool _itemPrefill = false;
  bool _hydrated = false;
  bool _recordIsReading = false;
  double? _readingOdometer;
  String? _recordCreatedBy;

  bool get _isEdit => widget.editServiceId != null;
  bool get _isReading => widget.readingVehicleId != null || _recordIsReading;

  @override
  void initState() {
    super.initState();
    final receipt = widget.receipt;
    if (receipt != null) {
      final draft = receipt.draft;
      _servicedOn = draft.date ?? _servicedOn;
      _notes.text = draft.merchant ?? '';
      _total.text = draft.cost ?? '';
      _totalTouched = _total.text.isNotEmpty;
      _mileage.text = draft.mileageInput(ref.read(lengthUnitProvider));
      _mileagePrefill = _mileage.text.isNotEmpty;
      for (final item in draft.items) {
        final line = _ServiceLineInput(name: item.description);
        line.costController.text = item.total;
        _lines.add(line);
      }
      _syncTitleAndTotal();
    }
    _date.text = DateFormat.yMMMd().format(_servicedOn);
    _hydrateEdit();
  }

  @override
  void dispose() {
    _title.dispose();
    _date.dispose();
    _mileage.dispose();
    _notes.dispose();
    _total.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _prefill(Vehicle vehicle, List<PlanItem> plan) {
    if (!_mileagePrefill) {
      _mileagePrefill = true;
      _readingOdometer = vehicle.mileage;
      _mileage.text = MileageFormat.input(
        vehicle.mileage,
        ref.read(lengthUnitProvider),
      );
    }
    final preselected = widget.preselectedPlanItemId;
    if (!_itemPrefill && preselected != null) {
      final match = plan.where((item) => item.id == preselected);
      if (match.isNotEmpty) {
        _itemPrefill = true;
        _addLine(match.first);
      }
    }
  }

  Future<void> _hydrateEdit() async {
    final id = widget.editServiceId;
    if (id == null || _hydrated) return;
    _hydrated = true;
    final record = await ref
        .read(maintenanceRepositoryProvider)
        .getServiceRecord(id);
    if (!mounted) return;
    if (record == null) {
      context.pop();
      return;
    }
    setState(() {
      _recordIsReading = record.isReading;
      _readingOdometer = record.odometer;
      _recordCurrency = record.currency;
      _recordCreatedBy = record.createdBy;
      _title.text = record.title;
      _servicedOn = record.servicedOn;
      _date.text = DateFormat.yMMMd().format(record.servicedOn);
      _mileagePrefill = true;
      _itemPrefill = true;
      _mileage.text = record.odometer == null
          ? ''
          : MileageFormat.input(record.odometer!, ref.read(lengthUnitProvider));
      _notes.text = record.notes ?? '';
      _total.text = _formatAmount(record.totalCost);
      _totalTouched = true;
      for (final item in record.items) {
        final line = _ServiceLineInput(
          name: item.name,
          planItemId: item.planItemId,
        );
        if (item.lineCost != null) {
          line.costController.text = _formatAmount(item.lineCost!);
        }
        _lines.add(line);
      }
      _parts.addAll(
        record.parts.map(
          (part) => AssignedPartDraft(partId: part.partId, name: part.name),
        ),
      );
    });
  }

  String _formatAmount(double value) {
    if (value == 0) return '';
    return value.truncateToDouble() == value
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  void _addLine(PlanItem item) {
    if (_lines.any((line) => line.planItemId == item.id)) return;
    setState(() {
      _lines.add(_ServiceLineInput(name: item.name, planItemId: item.id));
      _syncTitleAndTotal();
    });
  }

  void _addCustomLine(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _lines.add(_ServiceLineInput(name: trimmed));
      _syncTitleAndTotal();
    });
  }

  void _removeLine(_ServiceLineInput line) {
    setState(() {
      _lines.remove(line);
      line.dispose();
      _syncTitleAndTotal();
    });
  }

  void _syncTitleAndTotal() {
    if (_title.text.trim().isEmpty) {
      _title.text = _lines.map((line) => line.name).join(', ');
    }
    if (!_totalTouched) {
      final sum = _lines.fold<double>(
        0,
        (total, line) => total + (line.cost ?? 0),
      );
      _total.text = sum == 0
          ? ''
          : (sum.truncateToDouble() == sum
                ? sum.toStringAsFixed(0)
                : sum.toString());
    }
  }

  ServiceRecordDraft? _draftOrNull() {
    final parsed = PlanItemValidators.parseMileage(_mileage.text);
    final lengthUnit = ref.read(lengthUnitProvider);
    final odometer = parsed == null
        ? null
        : MileageFormat.fromInput(
            parsed,
            lengthUnit,
            original: _isReading ? _readingOdometer : null,
          );
    final total = _isReading
        ? 0.0
        : ServiceRecordValidators.parseCost(_total.text) ??
              _lines.fold<double>(0, (sum, line) => sum + (line.cost ?? 0));
    final items = _lines
        .map(
          (line) => ServiceLineDraft(
            name: line.name,
            planItemId: line.planItemId,
            lineCost: line.cost,
          ),
        )
        .toList();
    setState(() {
      _errors
        ..['date'] = ServiceRecordValidators.date(_servicedOn)
        ..['mileage'] = PlanItemValidators.mileage(
          _mileage.text,
          required:
              _isReading ||
              (ref.read(maintenancePlanProvider).valueOrNull ??
                      const <PlanItem>[])
                  .any(
                    (plan) =>
                        plan.intervalDistance != null &&
                        items.any((line) => line.planItemId == plan.id),
                  ),
        )
        ..['items'] = _isReading ? null : ServiceRecordValidators.items(items)
        ..['total'] = _isReading
            ? null
            : ServiceRecordValidators.totalCost(total.toString());
      _formError = _errors['items'];
    });
    if (_errors.values.any((error) => error != null)) {
      return null;
    }

    return ServiceRecordDraft(
      isReading: _isReading,
      currency: _isEdit || _isReading ? null : ref.read(currencyProvider).code,
      title: _isReading ? 'Reading' : _title.text,
      servicedOn: _servicedOn,
      odometer: odometer,
      totalCost: total,
      notes: _notes.text,
      items: items,
      parts: List.of(_parts),
    );
  }

  Future<void> _save() async {
    if (_saving || (_attachments.currentState?.isProcessing ?? false)) return;
    final attachments = _attachments.currentState;
    if (widget.receipt != null && attachments == null) return;
    final draft = _draftOrNull();
    if (draft == null) return;
    final vehicle = ref.read(activeVehicleProvider).valueOrNull;
    if (vehicle == null ||
        (widget.readingVehicleId != null &&
            vehicle.id != widget.readingVehicleId)) {
      return;
    }
    final currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null) return;
    setState(() => _saving = true);
    attachments?.beginSave();
    try {
      final record = await ref.read(recordDatabaseProvider).transaction(
        () async {
          await widget.receipt?.consume(ref, vehicle.id);
          final repo = ref.read(maintenanceRepositoryProvider);
          final record = _isEdit
              ? await repo.updateService(
                  userId: currentUserId,
                  vehicle: vehicle,
                  serviceRecordId: widget.editServiceId!,
                  draft: draft,
                )
              : await repo.registerService(
                  userId: currentUserId,
                  vehicle: vehicle,
                  draft: draft,
                );
          await attachments?.save(currentUserId, record.id);
          return record;
        },
      );
      attachments?.markSaved();
      if (mounted) setState(() => _allowPop = true);
      await WidgetsBinding.instance.endOfFrame;
      if (_isEdit || _isReading) {
        if (mounted) context.pop();
        return;
      }
      ref.read(analyticsProvider).track(AnalyticsEvent.maintenanceRecordAdded);
      if (draft.items.any((item) => item.planItemId != null)) {
        ref
            .read(analyticsProvider)
            .track(AnalyticsEvent.maintenanceReminderCompleted);
      }
      if (mounted) {
        context.pushReplacement(AppRoutes.maintenanceSuccess, extra: record);
      }
    } on MaintenanceFailure catch (failure) {
      if (mounted) {
        final message = failure is MileageDecreaseFailure
            ? AppLocalizations.of(context)!.maintenanceMileageDecrease
            : failure.message;
        setState(() => _formError = message);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (mounted) {
        final message = AppLocalizations.of(context)!.registerErrorGeneric;
        setState(() => _formError = message);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      await attachments?.endSave();
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _servicedOn.year < 1900 ||
              _servicedOn.year > ServiceRecordValidators.maxServiceYear()
          ? DateTime.now()
          : _servicedOn,
      firstDate: DateTime(1900),
      lastDate: DateTime(ServiceRecordValidators.maxServiceYear(), 12, 31),
    );
    if (picked == null) return;
    setState(() {
      _servicedOn = picked;
      _date.text = DateFormat.yMMMd().format(picked);
      _errors['date'] = null;
    });
  }

  Future<void> _openAddService(Vehicle vehicle, List<PlanItem> plan) async {
    final scope = (
      userId: ref.read(currentUserIdProvider) ?? '',
      vehicleId: vehicle.id,
    );
    final catalog = ref.read(suggestedItemsProvider(scope)).asData?.value ?? [];
    final available =
        <({String name, PlanItem? plan})>[
              for (final suggestion in catalog)
                (
                  name: suggestion.name,
                  plan: plan
                      .where(
                        (item) =>
                            item.enabled &&
                            item.catalogKey == suggestion.catalogKey,
                      )
                      .firstOrNull,
                ),
              for (final item in plan.where(
                (item) =>
                    item.enabled &&
                    !catalog.any(
                      (suggestion) => suggestion.catalogKey == item.catalogKey,
                    ),
              ))
                (name: item.name, plan: item),
            ]
            .where(
              (item) => !_lines.any(
                (line) => item.plan != null
                    ? line.planItemId == item.plan!.id
                    : line.name == item.name,
              ),
            )
            .toList();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.tokens.background.card,
      builder: (context) => _AddServiceSheet(
        available: available,
        onSelect: (name, item) {
          if (!mounted) return;
          if (item != null) {
            _addLine(item);
          } else {
            _addCustomLine(name);
          }
        },
      ),
    );
  }

  Future<void> _openAssignPart() async {
    final catalog =
        ref.read(vehiclePartsProvider).valueOrNull ?? const <Part>[];
    final assigned = _parts.map((part) => part.partId).toSet();
    final available = catalog
        .where((part) => !assigned.contains(part.id))
        .toList();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.tokens.background.card,
      builder: (context) {
        final tokens = context.tokens;
        final s = AppLocalizations.of(context)!;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space.s4,
            tokens.space.s4,
            tokens.space.s4,
            MediaQuery.viewInsetsOf(context).bottom + tokens.space.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.registerServiceAssignPartTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: tokens.space.s3),
              if (catalog.isEmpty)
                Text(
                  s.registerServiceAssignPartEmpty,
                  style: TextStyle(color: tokens.text.caption),
                )
              else if (available.isEmpty)
                Text(
                  s.registerServiceAssignPartAllAssigned,
                  style: TextStyle(color: tokens.text.caption),
                )
              else
                ...available.map(
                  (part) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(part.name),
                    subtitle: part.detailLine == null
                        ? null
                        : Text(part.detailLine!),
                    onTap: () {
                      setState(() {
                        _parts.add(
                          AssignedPartDraft(partId: part.id, name: part.name),
                        );
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
              SizedBox(height: tokens.space.s3),
              DcoButton(
                label: s.registerServiceAddNewPart,
                variant: DcoButtonVariant.secondary,
                onPressed: () {
                  Navigator.pop(context);
                  context.push(AppRoutes.partNew);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final lengthUnit = ref.watch(lengthUnitProvider);
    final currency = _isReading
        ? ''
        : _recordCurrency ?? ref.watch(currencyProvider).code;
    final vehicle = ref.watch(activeVehicleProvider).valueOrNull;
    final plan = _isReading
        ? const <PlanItem>[]
        : ref.watch(maintenancePlanProvider).valueOrNull ?? const <PlanItem>[];
    if (!_isReading) {
      ref.watch(maintenanceCatalogRefreshProvider);
      ref.watch(
        suggestedItemsProvider((
          userId: ref.watch(currentUserIdProvider) ?? '',
          vehicleId: vehicle?.id ?? '',
        )),
      );
      ref.watch(vehiclePartsProvider);
    }
    final title = _isReading
        ? s.odometerReadingTitle
        : _isEdit
        ? s.registerServiceEditTitle
        : s.registerServiceTitle;
    if (vehicle != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _prefill(vehicle, plan);
      });
    }

    if (vehicle == null ||
        (widget.readingVehicleId != null &&
            vehicle.id != widget.readingVehicleId)) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: DcoEmptyState(
          title: s.maintenanceNoActiveVehicle,
          body: s.registerServiceNoActiveVehicleBody,
        ),
      );
    }

    final access = ref.watch(vehicleAccessProvider(vehicle));
    final canWrite = !_isEdit
        ? access.canCreate
        : access.canEditRecord(_recordCreatedBy) &&
              !(ref
                      .watch(
                        recordAdminLockProvider(
                          'service_record:${widget.editServiceId}',
                        ),
                      )
                      .valueOrNull ??
                  ref.watch(driverOrganizationIdProvider) != null);
    if (widget.receipt != null &&
        (!widget.receipt!.validFor(ref, vehicle.id) || !canWrite)) {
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
        appBar: AppBar(title: Text(title)),
        body: Column(
          children: [
            Expanded(
              child: LogFormBody(
                scanning: widget.receipt != null,
                padding: EdgeInsets.all(tokens.space.s5),
                children: [
                  if (!_isReading) ...[
                    DcoTextField(
                      label: s.registerServiceJobTitle,
                      controller: _title,
                      hint: 'ABC123',
                    ),
                    SizedBox(height: tokens.space.s4),
                  ],
                  DcoTextField(
                    label: s.registerServiceDate,
                    controller: _date,
                    hint: 'dd/mm/yyyy',
                    errorText: _errors['date'],
                    readOnly: true,
                    onTap: _pickDate,
                    suffix: Icon(
                      Icons.calendar_today_outlined,
                      color: tokens.icon.inactive,
                      size: 18,
                    ),
                  ),
                  SizedBox(height: tokens.space.s4),
                  DcoTextField(
                    key: const Key('register-mileage'),
                    label: s.registerServiceMileage,
                    controller: _mileage,
                    hint: '*** ${lengthUnit.label}',
                    helperText: s.registerServiceCurrentMileage(
                      MileageFormat.labeled(vehicle.mileage, lengthUnit),
                    ),
                    errorText: _errors['mileage'],
                    keyboardType: TextInputType.number,
                    suffix: Padding(
                      padding: const EdgeInsets.only(right: 12, top: 12),
                      child: Text(
                        lengthUnit.label,
                        style: TextStyle(color: tokens.text.caption),
                      ),
                    ),
                    onChanged: (_) {
                      setState(() {
                        _errors['mileage'] = null;
                      });
                    },
                  ),
                  SizedBox(height: tokens.space.s4),
                  DcoTextField(
                    label: s.registerServiceNotes,
                    controller: _notes,
                    hint: 'write a message',
                    maxLines: 4,
                    minLines: 3,
                  ),
                  if (!_isReading) ...[
                    SizedBox(height: tokens.space.s5),
                    Text(
                      s.registerServiceSection,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    SizedBox(height: tokens.space.s3),
                    ..._lines.map(
                      (line) => Padding(
                        padding: EdgeInsets.only(bottom: tokens.space.s3),
                        child: Material(
                          color: tokens.background.card,
                          borderRadius: BorderRadius.circular(tokens.radius.md),
                          child: Padding(
                            padding: EdgeInsets.all(tokens.space.s3),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        line.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove',
                                      padding: EdgeInsets.zero,
                                      onPressed: () => _removeLine(line),
                                      icon: Icon(
                                        Icons.close,
                                        color: tokens.icon.inactive,
                                      ),
                                    ),
                                  ],
                                ),
                                TextField(
                                  controller: line.costController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: InputDecoration(
                                    labelText: s.registerServiceCostHint,
                                    suffixIcon: Padding(
                                      padding: const EdgeInsets.only(
                                        right: 12,
                                        top: 12,
                                      ),
                                      child: Text(
                                        currency,
                                        style: TextStyle(
                                          color: tokens.text.caption,
                                        ),
                                      ),
                                    ),
                                  ),
                                  onChanged: (_) =>
                                      setState(_syncTitleAndTotal),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openAddService(vehicle, plan),
                      icon: Icon(Icons.add, color: tokens.icon.active),
                      label: Text(
                        s.registerServiceAddService,
                        style: TextStyle(color: tokens.text.link),
                      ),
                    ),
                    if (_errors['items'] != null) ...[
                      SizedBox(height: tokens.space.s2),
                      Text(
                        _errors['items']!,
                        style: TextStyle(color: tokens.status.dangerFg),
                      ),
                    ],
                    SizedBox(height: tokens.space.s5),
                    Text(
                      s.registerServicePartsSection,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    SizedBox(height: tokens.space.s3),
                    ..._parts.map(
                      (part) => Padding(
                        padding: EdgeInsets.only(bottom: tokens.space.s3),
                        child: Material(
                          color: tokens.background.card,
                          borderRadius: BorderRadius.circular(tokens.radius.md),
                          child: Padding(
                            padding: EdgeInsets.all(tokens.space.s3),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    part.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove',
                                  onPressed: () =>
                                      setState(() => _parts.remove(part)),
                                  icon: Icon(
                                    Icons.close,
                                    color: tokens.icon.inactive,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _openAssignPart,
                      icon: Icon(Icons.add, color: tokens.icon.active),
                      label: Text(
                        s.registerServiceAssignPart,
                        style: TextStyle(color: tokens.text.link),
                      ),
                    ),
                    SizedBox(height: tokens.space.s5),
                    DcoTextField(
                      label: s.registerServiceTotal,
                      controller: _total,
                      hint: '***',
                      errorText: _errors['total'],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      suffix: Padding(
                        padding: const EdgeInsets.only(right: 12, top: 12),
                        child: Text(
                          currency,
                          style: TextStyle(color: tokens.text.caption),
                        ),
                      ),
                      onChanged: (_) {
                        _totalTouched = true;
                        setState(() => _errors['total'] = null);
                      },
                    ),
                  ],
                  SizedBox(height: tokens.space.s4),
                  LogAttachments(
                    key: _attachments,
                    receipt: widget.receipt,
                    kind: 'service_record',
                    category: DocumentCategory.invoice,
                    vehicleId: vehicle.id,
                    recordId: widget.editServiceId,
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
              onPrimary:
                  canWrite &&
                      !_saving &&
                      !(_attachments.currentState?.isProcessing ?? false)
                  ? _save
                  : null,
              primaryLoading: _saving,
              primaryKey: const Key('register-service-save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceLineInput {
  _ServiceLineInput({required this.name, this.planItemId})
    : costController = TextEditingController();

  final String name;
  final String? planItemId;
  final TextEditingController costController;

  double? get cost => ServiceRecordValidators.parseCost(costController.text);

  void dispose() => costController.dispose();
}

class _AddServiceSheet extends StatefulWidget {
  const _AddServiceSheet({required this.available, required this.onSelect});

  final List<({String name, PlanItem? plan})> available;
  final void Function(String name, PlanItem? plan) onSelect;

  @override
  State<_AddServiceSheet> createState() => _AddServiceSheetState();
}

class _AddServiceSheetState extends State<_AddServiceSheet> {
  final custom = TextEditingController();

  @override
  void dispose() {
    custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final s = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.s4,
        tokens.space.s4,
        tokens.space.s4,
        MediaQuery.viewInsetsOf(context).bottom + tokens.space.s4,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.registerServiceAddServiceTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: tokens.space.s3),
            if (widget.available.isEmpty)
              Text(
                s.registerServiceAddServiceEmpty,
                style: TextStyle(color: tokens.text.caption),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in widget.available)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item.name),
                        onTap: () {
                          widget.onSelect(item.name, item.plan);
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
              ),
            SizedBox(height: tokens.space.s3),
            DcoTextField(
              label: s.registerServiceCustomService,
              controller: custom,
              hint: s.registerServiceCustomHint,
            ),
            SizedBox(height: tokens.space.s3),
            DcoButton(
              label: s.registerServiceAddCustom,
              onPressed: () {
                widget.onSelect(custom.text, null);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
