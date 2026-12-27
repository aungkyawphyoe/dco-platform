import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_filter_chip.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/domain/entities/vehicle.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/domain/due_calculator.dart';
import 'package:dco_mobile/features/maintenance/domain/entities/plan_item.dart';
import 'package:dco_mobile/features/maintenance/domain/maintenance_failure.dart';
import 'package:dco_mobile/features/maintenance/domain/plan_item_validators.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/sticky_actions.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

Future<void> showPlanItemForm(
  BuildContext context, {
  String? planItemId,
  String? initialName,
  String? catalogKey,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: context.tokens.background.card,
  builder: (_) => _PlanItemSheet(
    child: PlanItemFormScreen(
      planItemId: planItemId,
      initialName: initialName,
      catalogKey: catalogKey,
    ),
  ),
);

class PlanItemFormPage extends Page<void> {
  const PlanItemFormPage({super.key, this.planItemId});
  final String? planItemId;

  @override
  Route<void> createRoute(BuildContext context) => ModalBottomSheetRoute<void>(
    settings: this,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.tokens.background.card,
    builder: (_) =>
        _PlanItemSheet(child: PlanItemFormScreen(planItemId: planItemId)),
  );
}

class _PlanItemSheet extends StatelessWidget {
  const _PlanItemSheet({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final keyboard = MediaQuery.viewInsetsOf(context).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SizedBox(
          height:
              (constraints.maxHeight - keyboard).clamp(
                0,
                constraints.maxHeight,
              ) *
              .95,
          child: child,
        ),
      );
    },
  );
}

class PlanItemFormScreen extends ConsumerStatefulWidget {
  const PlanItemFormScreen({
    super.key,
    this.planItemId,
    this.initialName,
    this.catalogKey,
  });

  final String? planItemId;
  final String? initialName;
  final String? catalogKey;

  bool get isEditing => planItemId != null;

  @override
  ConsumerState<PlanItemFormScreen> createState() => _PlanItemFormScreenState();
}

class _PlanItemFormScreenState extends ConsumerState<PlanItemFormScreen> {
  final _name = TextEditingController();
  final _date = TextEditingController();
  final _mileage = TextEditingController();
  final _notes = TextEditingController();
  final _intervalCount = TextEditingController();
  final _intervalDistance = TextEditingController();
  bool _nameTouched = false;
  bool _scheduleTouched = false;

  void _scheduleChanged([String? _]) => setState(() {
    _scheduleTouched = true;
    _formError = null;
  });

  bool _enabled = true;
  bool _recurring = true;
  TimeIntervalUnit _unit = TimeIntervalUnit.months;
  DateTime? _dateValue;
  String? _formError;
  bool _loading = true;
  bool _saving = false;
  bool _removing = false;
  PlanItem? _item;

  bool get _busy => _saving || _removing;

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  Future<void> _hydrate() async {
    _name.text = widget.initialName ?? '';
    if (widget.planItemId == null) {
      setState(() => _loading = false);
      return;
    }
    final item = await ref
        .read(maintenanceRepositoryProvider)
        .getPlanItem(widget.planItemId!);
    if (!mounted) return;
    final length = ref.read(lengthUnitProvider);
    _item = item;
    if (item != null) {
      _name.text = item.name;
      _enabled = item.enabled;
      _recurring = item.recurring;
      _notes.text = item.notes ?? '';
      if (item.nextDueOn != null) {
        _dateValue = item.nextDueOn;
        _date.text = DateFormat.yMMMd(AppLocalizations.of(context)!.localeName)
            .format(item.nextDueOn!);
      }
      if (item.nextDueMileage != null) {
        _mileage.text = MileageFormat.input(item.nextDueMileage!, length);
      }
      if (item.timeCount != null && item.timeUnit != null) {
        _intervalCount.text = '${item.timeCount}';
        _unit = TimeIntervalUnit.values.byName(item.timeUnit!);
      } else if (item.intervalDays != null) {
        final decoded = TimeIntervalUnit.fromDays(item.intervalDays!);
        _intervalCount.text = '${decoded.value}';
        _unit = decoded.unit;
      }
      if (item.intervalDistance != null) {
        _intervalDistance.text = MileageFormat.input(
          item.intervalDistance!,
          length,
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _date.dispose();
    _mileage.dispose();
    _notes.dispose();
    _intervalCount.dispose();
    _intervalDistance.dispose();
    super.dispose();
  }

  ({PlanItemDraft draft, Map<String, String?> errors}) _evaluate() {
    final s = AppLocalizations.of(context)!;
    final length = ref.read(lengthUnitProvider);
    final hasDate = _dateValue != null;
    final hasOdometer = _mileage.text.trim().isNotEmpty;
    final intervalCount = PlanItemValidators.parseIntervalCount(
      hasDate ? _intervalCount.text : '',
    );
    final intervalDays = !_recurring || intervalCount == null
        ? null
        : _unit.toDays(intervalCount);
    final parsedDistance = _recurring && hasOdometer
        ? PlanItemValidators.parseMileage(_intervalDistance.text)
        : null;
    final intervalDistance = parsedDistance == null
        ? null
        : MileageFormat.fromInput(
            parsedDistance,
            length,
            original: _item?.intervalDistance,
          );
    final parsedMileage = PlanItemValidators.parseMileage(_mileage.text);
    final mileage = parsedMileage == null
        ? null
        : MileageFormat.fromInput(
            parsedMileage,
            length,
            original: _item?.nextDueMileage,
          );

    final missing = !hasDate && !hasOdometer;
    final errors = <String, String?>{
      'name': PlanItemValidators.name(_name.text) == null
          ? null
          : s.servicePlanNameError,
      'date': missing ? s.planDueTargetRequired : null,
      'mileage': missing
          ? s.planDueTargetRequired
          : hasOdometer && !_wholeReading(_mileage.text)
          ? s.servicePlanReadingError
          : null,
      'distance':
          _recurring &&
              hasOdometer &&
              (!_wholeReading(_intervalDistance.text) ||
                  (parsedDistance ?? 0) <= 0)
          ? s.planRepeatDistanceRequired
          : null,
      'interval':
          _recurring &&
              hasDate &&
              (intervalCount == null ||
                  !RegExp(r'^[0-9]+$').hasMatch(_intervalCount.text.trim()) ||
                  intervalCount <= 0 ||
                  intervalDays! <= 0)
          ? s.planRepeatTimeRequired
          : null,
    };
    return (
      errors: errors,
      draft: PlanItemDraft(
        name: _name.text,
        recurring: _recurring,
        timeCount: _recurring ? intervalCount : null,
        timeUnit: _recurring && intervalCount != null ? _unit.name : null,
        intervalDays: intervalDays,
        intervalDistance: intervalDistance,
        date: _dateValue,
        mileage: mileage,
        notes: _notes.text,
        enabled: _enabled,
        catalogKey: widget.catalogKey,
      ),
    );
  }

  bool _wholeReading(String text) =>
      RegExp(r'^(?:[0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)$').hasMatch(text.trim()) &&
      PlanItemValidators.mileage(text, required: true) == null;

  Widget _presets(
    List<int> values,
    TextEditingController controller,
    String Function(int) label, {
    bool months = false,
  }) {
    return Wrap(
      spacing: context.tokens.space.s2,
      children: [
        for (final n in values)
          DcoFilterChip(
            label: label(n),
            selected:
                (!months || _unit == TimeIntervalUnit.months) &&
                PlanItemValidators.parseMileage(controller.text) == n,
            onTap: () {
              if (months) _unit = TimeIntervalUnit.months;
              controller.text = n.toString();
              _scheduleChanged();
            },
          ),
      ],
    );
  }

  Widget _preview(AppLocalizations s, PlanItemDraft draft, Vehicle? vehicle) {
    final tokens = context.tokens;
    final length = ref.watch(lengthUnitProvider);
    final day = draft.date == null ? null : DueCalculator.dateOnly(draft.date!);
    final today = DueCalculator.dateOnly(DateTime.now());
    final date = day == null
        ? null
        : DateFormat.yMMMd(s.localeName).format(day);
    final distance = draft.mileage == null
        ? null
        : MileageFormat.labeled(draft.mileage!, length);
    final remaining = vehicle == null || draft.mileage == null
        ? null
        : length.toDisplay(draft.mileage!).round() -
              length.toDisplay(vehicle.mileage).round();
    final late = (day?.isBefore(today) ?? false) || (remaining ?? 0) < 0;
    final status = late
        ? s.overdue
        : remaining == 0
        ? s.servicePlanNow
        : day == today
        ? s.servicePlanToday
        : null;
    final due = date == null
        ? s.servicePlanDistanceDue(distance!)
        : distance == null
        ? s.servicePlanDateDue(date)
        : s.servicePlanBothDue(date, distance);
    final count = draft.timeCount;
    final time = count == null
        ? null
        : switch (_unit) {
            TimeIntervalUnit.days => s.servicePlanDays(count),
            TimeIntervalUnit.months => s.servicePlanMonths(count),
            TimeIntervalUnit.years => s.servicePlanYears(count),
          };
    final repeat = draft.intervalDistance == null
        ? null
        : MileageFormat.labeled(draft.intervalDistance!, length);
    final warning = draft.enabled && status != null;
    return Container(
      key: const Key('plan-item-preview'),
      padding: EdgeInsets.all(tokens.space.s3),
      decoration: BoxDecoration(
        color: warning ? tokens.status.warningBg : tokens.status.infoBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!draft.enabled)
            Text(s.servicePlanInactive)
          else ...[
            if (status != null)
              Text(status, style: Theme.of(context).textTheme.titleSmall),
            Text(due),
            if (draft.recurring)
              Text(
                time != null && repeat != null
                    ? s.servicePlanRepeatBoth(repeat, time)
                    : s.servicePlanRepeat((repeat ?? time)!),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_busy) return;
    final (:draft, :errors) = _evaluate();
    if (errors.values.any((error) => error != null)) return;
    final vehicle = ref.read(activeVehicleProvider).valueOrNull;
    if (vehicle == null || (widget.isEditing && _item?.vehicleId != vehicle.id)) {
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(maintenanceRepositoryProvider);
      if (widget.isEditing) {
        await repo.updatePlanItem(
          userId: vehicle.userId,
          vehicle: vehicle,
          planItemId: widget.planItemId!,
          draft: draft,
        );
      } else {
        await repo.addPlanItem(
          userId: vehicle.userId,
          vehicle: vehicle,
          draft: draft,
        );
        ref
            .read(analyticsProvider)
            .track(AnalyticsEvent.maintenancePlanItemAdded);
      }
      if (mounted) Navigator.of(context).pop();
    } on MaintenanceFailure catch (failure) {
      if (mounted) setState(() => _formError = failure.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(PlanItem item, Vehicle vehicle) async {
    if (_busy) return;
    final s = AppLocalizations.of(context)!;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.planItemRemoveTitle(item.name)),
        content: Text(s.planItemRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          DcoButton(
            label: s.planItemRemoveAction,
            variant: DcoButtonVariant.destructive,
            expanded: false,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _busy) return;
    if (ref.read(currentUserIdProvider) != userId ||
        ref.read(driverOrganizationIdProvider) != null ||
        ref.read(activeVehicleProvider).valueOrNull?.id != vehicle.id ||
        !ref.read(vehicleAccessProvider(vehicle)).canManagePlan) {
      return;
    }
    setState(() {
      _removing = true;
      _formError = null;
    });
    try {
      await ref
          .read(maintenanceRepositoryProvider)
          .removePlanItem(
            userId: userId,
            vehicleId: vehicle.id,
            planItemId: item.id,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _formError = s.planItemRemoveError);
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateValue ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _scheduleTouched = true;
      _dateValue = picked;
      _formError = null;
      _date.text = DateFormat.yMMMd(AppLocalizations.of(context)!.localeName)
          .format(picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final vehicle = ref.watch(activeVehicleProvider).valueOrNull;
    final item = _item;
    final canRemove =
        vehicle != null &&
        item != null &&
        item.vehicleId == vehicle.id &&
        ref.watch(currentUserIdProvider) == vehicle.userId &&
        ref.watch(driverOrganizationIdProvider) == null &&
        ref.watch(vehicleAccessProvider(vehicle)).canManagePlan;
    final lengthUnit = ref.watch(lengthUnitProvider);
    final unit = lengthUnit.label;
    final (:draft, :errors) = _evaluate();
    final scheduleValid = errors.entries.every(
      (e) => e.key == 'name' || e.value == null,
    );
    final canSave =
        scheduleValid &&
        errors['name'] == null &&
        vehicle != null &&
        (!widget.isEditing || item?.vehicleId == vehicle.id);
    final timeLabels = {
      TimeIntervalUnit.days: s.servicePlanUnitDays,
      TimeIntervalUnit.months: s.servicePlanUnitMonths,
      TimeIntervalUnit.years: s.servicePlanUnitYears,
    };
    return PopScope(
      canPop: !_busy,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: tokens.space.s4,
              right: tokens.space.s2,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isEditing
                        ? s.planItemFormEditTitle
                        : s.planItemFormCreateTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: tokens.text.accent),
                  )
                : ListView(
                    padding: EdgeInsets.all(tokens.space.s4),
                    children: [
                      if (!widget.isEditing) ...[
                        Text(
                          s.servicePlanIntro,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: tokens.space.s1),
                        Text(
                          s.servicePlanHint,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: tokens.text.caption),
                        ),
                        SizedBox(height: tokens.space.s4),
                      ],
                      DcoTextField(
                        key: const Key('plan-item-name'),
                        label: s.planItemFormName,
                        controller: _name,
                        errorText: _nameTouched ? errors['name'] : null,
                        maxLength: PlanItemValidators.maxNameLength,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {
                          _nameTouched = true;
                          _formError = null;
                        }),
                      ),
                      SizedBox(height: tokens.space.s4),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: DcoTextField(
                              key: const Key('plan-item-date'),
                              label: s.planItemFormNextDate,
                              controller: _date,
                              hint: 'dd/mm/yyyy',
                              errorText: _scheduleTouched
                                  ? errors['date']
                                  : null,
                              readOnly: true,
                              onTap: _pickDate,
                              suffix: _dateValue == null
                                  ? Icon(
                                      Icons.calendar_today_outlined,
                                      color: tokens.icon.inactive,
                                      size: 18,
                                    )
                                  : IconButton(
                                      key: const Key('plan-item-clear-date'),
                                      tooltip:
                                          '${s.remove} ${s.planItemFormNextDate}',
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () => setState(() {
                                        _scheduleTouched = true;
                                        _dateValue = null;
                                        _date.clear();
                                        _formError = null;
                                      }),
                                    ),
                            ),
                          ),
                          SizedBox(width: tokens.space.s3),
                          Expanded(
                            child: DcoTextField(
                              key: const Key('plan-item-mileage'),
                              label: '${s.planItemFormNextOdometer} ($unit)',
                              controller: _mileage,
                              hint: '*** ${lengthUnit.label}',
                              errorText: _scheduleTouched
                                  ? errors['mileage']
                                  : null,
                              helperText: s.registerServiceCurrentMileage(
                                MileageFormat.labeled(
                                  vehicle?.mileage ?? 0,
                                  lengthUnit,
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              onChanged: _scheduleChanged,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: tokens.space.s4),
                      SwitchListTile(
                        key: const Key('plan-item-recurring'),
                        value: _recurring,
                        onChanged: (value) => setState(() {
                          _scheduleTouched = true;
                          _recurring = value;
                          _formError = null;
                        }),
                        activeThumbColor: tokens.text.accent,
                        title: Text(s.planItemFormRecurring),
                        subtitle: Text(s.planItemFormRecurringHelper),
                        contentPadding: EdgeInsets.zero,
                      ),
                      if (_recurring &&
                          (_dateValue != null ||
                              _mileage.text.trim().isNotEmpty)) ...[
                        SizedBox(height: tokens.space.s3),
                        if (_dateValue != null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: DcoTextField(
                                  key: const Key('plan-item-repeat-time'),
                                  label: s.planItemFormRepeatEvery,
                                  controller: _intervalCount,
                                  hint: '1',
                                  errorText: _scheduleTouched
                                      ? errors['interval']
                                      : null,
                                  keyboardType: TextInputType.number,
                                  onChanged: _scheduleChanged,
                                ),
                              ),
                              SizedBox(width: tokens.space.s3),
                              Expanded(
                                child:
                                    DropdownButtonFormField<TimeIntervalUnit>(
                                      elevation: 0,
                                      isExpanded: true,
                                      key: ValueKey(_unit),
                                      initialValue: _unit,
                                      items: TimeIntervalUnit.values
                                          .where(
                                            (unit) =>
                                                unit != TimeIntervalUnit.days ||
                                                _unit == TimeIntervalUnit.days,
                                          )
                                          .map(
                                            (unit) => DropdownMenuItem(
                                              value: unit,
                                              enabled:
                                                  unit != TimeIntervalUnit.days,
                                              child: Text(timeLabels[unit]!),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (value) {
                                        if (value == null) return;
                                        setState(() => _unit = value);
                                      },
                                      decoration: InputDecoration(
                                        labelText: s.planItemFormUnit,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: tokens.text.primary,
                                          ),
                                      dropdownColor: tokens.background.card,
                                    ),
                              ),
                            ],
                          ),
                        if (_dateValue != null)
                          _presets(
                            [3, 6, 12],
                            _intervalCount,
                            s.servicePlanMonths,
                            months: true,
                          ),
                        SizedBox(height: tokens.space.s4),
                        if (_mileage.text.trim().isNotEmpty)
                          DcoTextField(
                            key: const Key('plan-item-repeat-distance'),
                            label: s.planItemFormEveryMileage,
                            controller: _intervalDistance,
                            hint: '15000',
                            errorText: _scheduleTouched
                                ? errors['distance']
                                : null,
                            keyboardType: TextInputType.number,
                            suffix: Padding(
                              padding: const EdgeInsets.only(
                                right: 12,
                                top: 12,
                              ),
                              child: Text(
                                unit,
                                style: TextStyle(color: tokens.text.caption),
                              ),
                            ),
                            onChanged: _scheduleChanged,
                          ),
                        if (_mileage.text.trim().isNotEmpty)
                          _presets(
                            [3000, 5000, 7500, 10000, 15000],
                            _intervalDistance,
                            (n) => '${NumberFormat('#,###').format(n)} $unit',
                          ),
                      ],
                      if (scheduleValid && !_loading) ...[
                        SizedBox(height: tokens.space.s3),
                        _preview(s, draft, vehicle),
                      ],
                      SizedBox(height: tokens.space.s4),
                      DcoTextField(
                        key: const Key('plan-item-notes'),
                        label: s.planItemFormNotes,
                        controller: _notes,
                        maxLines: 4,
                        minLines: 3,
                      ),
                      SizedBox(height: tokens.space.s3),
                      if (widget.isEditing)
                        SwitchListTile(
                          key: const Key('plan-item-active'),
                          value: _enabled,
                          onChanged: (value) =>
                              setState(() => _enabled = value),
                          activeThumbColor: tokens.text.accent,
                          title: Text(s.planItemFormActive),
                          subtitle: Text(s.planItemFormActiveHelper),
                          contentPadding: EdgeInsets.zero,
                        ),
                      if (canRemove) ...[
                        SizedBox(height: tokens.space.s3),
                        DcoButton(
                          key: const Key('plan-item-remove'),
                          label: s.planItemRemoveAction,
                          variant: DcoButtonVariant.destructive,
                          loading: _removing,
                          onPressed: _busy
                              ? null
                              : () => _remove(item, vehicle),
                        ),
                      ],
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
          SafeArea(
            top: false,
            child: DcoStickyActions(
              primaryLabel: s.save,
              onPrimary: _loading || _busy || !canSave ? null : _save,
              primaryLoading: _saving,
              primaryKey: const Key('plan-item-save'),
            ),
          ),
        ],
      ),
    );
  }
}
