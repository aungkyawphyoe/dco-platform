import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/fleet/domain/entities/issue_report.dart';
import 'package:dco_mobile/features/fleet/presentation/fleet_labels.dart';
import 'package:dco_mobile/features/fleet/providers.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import 'driver_incidents_screen.dart' show refreshDriverIncidents;

class DriverReportIssueScreen extends ConsumerWidget {
  const DriverReportIssueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final org = ref.watch(entitlementsProvider);
    final activeVehicle = ref.watch(activeVehicleProvider);
    final orgId = org.valueOrNull?.organization?.id;
    final vehicle = activeVehicle.valueOrNull;
    if (orgId != null && vehicle != null) {
      return _ReportForm(
        key: ValueKey((ref.watch(currentUserIdProvider), orgId, vehicle.id)),
        orgId: orgId,
        vehicleId: vehicle.id,
        vehicleName: vehicle.displayName,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.fleetWoReportTitle)),
      body: org.isLoading || activeVehicle.isLoading
          ? const Center(child: CircularProgressIndicator())
          : DcoEmptyState(
              title: orgId == null
                  ? s.fleetNoAccessTitle
                  : s.driverNoVehicleTitle,
              body: orgId == null ? s.fleetNoAccessBody : s.driverNoVehicleBody,
            ),
    );
  }
}

class _ReportForm extends ConsumerStatefulWidget {
  const _ReportForm({
    super.key,
    required this.orgId,
    required this.vehicleId,
    required this.vehicleName,
  });

  final String orgId;
  final String vehicleId;
  final String vehicleName;

  @override
  ConsumerState<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends ConsumerState<_ReportForm> {
  static const _issueTypes = {
    IssueCategory.accident: Icons.car_crash_outlined,
    IssueCategory.breakdown: Icons.build_outlined,
    IssueCategory.damage: Icons.broken_image_outlined,
    IssueCategory.otherEvent: Icons.report_problem_outlined,
    IssueCategory.wearTear: Icons.tire_repair_outlined,
    IssueCategory.scheduledService: Icons.event_outlined,
    IssueCategory.other: Icons.more_horiz,
  };
  static const _photoLimit = 5;

  final _odometer = TextEditingController();
  final _description = TextEditingController();
  final _submissionId = const Uuid().v4();
  final _photos = <({String id, XFile file})>[];
  DateTime _event = DateTime.now();
  IssueCategory? _issueType;
  String _severity = 'medium';
  String? _descriptionError, _odometerError, _requestError;
  bool _saving = false;
  bool _picking = false;

  @override
  void dispose() {
    _odometer.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _chooseTime() async {
    final initial = _event;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(
      () => _event = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _pickPhotos() async {
    final s = AppLocalizations.of(context)!;
    final remaining = _photoLimit - _photos.length;
    if (_picking || remaining <= 0) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final List<XFile> files;
      if (remaining == 1) {
        final file = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 2048,
          maxHeight: 2048,
        );
        files = [?file];
      } else {
        files = await picker.pickMultiImage(
          imageQuality: 85,
          maxWidth: 2048,
          maxHeight: 2048,
          limit: remaining,
        );
      }
      if (!mounted) return;
      setState(() {
        _photos.addAll(
          files
              .take(remaining)
              .map((file) => (id: const Uuid().v4(), file: file)),
        );
        _requestError = null;
      });
    } catch (_) {
      if (mounted) setState(() => _requestError = s.incidentPickerError);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _submit() async {
    final issue = _issueType;
    if (issue == null || _saving || _picking) return;
    final s = AppLocalizations.of(context)!;
    final description = _description.text.trim();
    final odometer = int.tryParse(_odometer.text.trim());
    setState(() {
      _descriptionError = description.length < (issue.isIncident ? 1 : 10)
          ? (issue.isIncident
                ? s.incidentDescriptionRequired
                : s.fleetWoDescriptionHint)
          : null;
      _odometerError =
          issue.opensRepair &&
              (odometer == null || odometer < 0 || odometer > 2147483647)
          ? s.required
          : null;
      _requestError = null;
    });
    if (_descriptionError != null || _odometerError != null) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref
          .read(fleetRepositoryProvider)
          .submitIssueReport(
            widget.orgId,
            IssueReport(
              id: _submissionId,
              vehicleId: widget.vehicleId,
              category: issue,
              severity: _severity,
              description: description,
              eventAt: _event,
              odometerKm: issue.opensRepair ? odometer : null,
              photos: [
                if (issue.isIncident)
                  for (final photo in _photos)
                    (id: photo.id, path: photo.file.path),
              ],
            ),
          );
      if (!mounted) return;
      if (issue.isIncident) refreshDriverIncidents(ref);
      if (issue.opensRepair) ref.invalidate(driverWorkOrdersProvider);
      final message = issue == IssueCategory.breakdown
          ? s.fleetIssueBreakdownSubmitted
          : issue.isIncident
          ? s.incidentSubmitted
          : s.fleetWoReported;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _requestError = error is IssueReportConflict
            ? s.incidentSubmissionConflict
            : s.incidentSubmitError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final gap = SizedBox(height: tokens.space.s4);
    final dateLabels = MaterialLocalizations.of(context);
    final event = _event;
    final issue = _issueType;
    final eventLabel =
        '${dateLabels.formatMediumDate(event)}, '
        '${dateLabels.formatTimeOfDay(TimeOfDay.fromDateTime(event))}';

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(s.fleetWoReportTitle)),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: EdgeInsets.all(tokens.space.s5),
              children: [
                DcoCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_car_outlined,
                        color: tokens.text.accent,
                      ),
                      SizedBox(width: tokens.space.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.fleetWoVehicle,
                              style: theme.textTheme.labelMedium,
                            ),
                            Text(
                              widget.vehicleName,
                              style: theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                gap,
                Text(s.fleetWoIssueType, style: theme.textTheme.titleMedium),
                SizedBox(height: tokens.space.s2),
                Wrap(
                  spacing: tokens.space.s2,
                  runSpacing: tokens.space.s2,
                  children: [
                    for (final entry in _issueTypes.entries)
                      ChoiceChip(
                        showCheckmark: false,
                        selectedColor: tokens.button.primary.background,
                        labelStyle: TextStyle(
                          color: _issueType == entry.key
                              ? tokens.text.onAccent
                              : tokens.text.primary,
                        ),
                        label: Text(
                          entry.key == IssueCategory.other
                              ? s.fleetIssueOtherRepair
                              : issueTypeLabel(s, entry.key.code),
                        ),
                        avatar: Icon(
                          entry.value,
                          size: 18,
                          color: _issueType == entry.key
                              ? tokens.text.onAccent
                              : tokens.icon.inactive,
                        ),
                        selected: _issueType == entry.key,
                        onSelected: _saving || _picking
                            ? null
                            : (selected) {
                                if (!selected) return;
                                setState(() {
                                  _issueType = entry.key;
                                  _descriptionError = null;
                                  _odometerError = null;
                                  _requestError = null;
                                });
                              },
                      ),
                  ],
                ),
                if (issue != null) ...[
                  gap,
                  DcoTextField(
                    controller: _description,
                    label: s.fleetWoDescription,
                    hint: issue.isIncident ? null : s.fleetWoDescriptionHint,
                    errorText: _descriptionError,
                    readOnly: _saving,
                    maxLength: 2000,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                  ),
                  gap,
                  DropdownButtonFormField<String>(
                    elevation: 0,
                    isExpanded: true,
                    initialValue: _severity,
                    decoration: InputDecoration(
                      labelText: s.fleetIssueSeverity,
                    ),
                    items: [
                      for (final urgency in const [
                        'low',
                        'medium',
                        'high',
                        'critical',
                      ])
                        DropdownMenuItem(
                          value: urgency,
                          child: Text(urgencyLabel(s, urgency)),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) =>
                              setState(() => _severity = value ?? 'medium'),
                  ),
                  gap,
                  DcoCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: Text(s.incidentEventTime),
                      subtitle: Text(eventLabel),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: _saving ? null : _chooseTime,
                    ),
                  ),
                  SizedBox(height: tokens.space.s2),
                  if (issue == IssueCategory.breakdown) ...[
                    Text(
                      s.fleetIssueBreakdownHint,
                      style: theme.textTheme.bodySmall,
                    ),
                    SizedBox(height: tokens.space.s2),
                  ],
                  if (issue.opensRepair) ...[
                    DcoTextField(
                      controller: _odometer,
                      label: s.fleetWoOdometerKm,
                      errorText: _odometerError,
                      readOnly: _saving,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: tokens.space.s3),
                  ],
                  if (issue.isIncident) ...[
                    for (final photo in _photos)
                      ListTile(
                        leading: const Icon(Icons.photo_outlined),
                        title: Text(
                          photo.file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          tooltip: s.incidentRemovePhoto,
                          icon: const Icon(Icons.close),
                          onPressed: _saving || _picking
                              ? null
                              : () => setState(() => _photos.remove(photo)),
                        ),
                      ),
                    DcoButton(
                      label:
                          '${s.incidentAddPhotos} (${_photos.length}/$_photoLimit)',
                      icon: Icons.add_photo_alternate_outlined,
                      variant: DcoButtonVariant.secondary,
                      loading: _picking,
                      onPressed: _saving || _photos.length >= _photoLimit
                          ? null
                          : _pickPhotos,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: EdgeInsets.all(tokens.space.s4),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_requestError case final error?) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                    SizedBox(height: tokens.space.s2),
                  ],
                  DcoButton(
                    label: s.fleetWoReportSubmit,
                    loading: _saving,
                    onPressed: _issueType == null || _picking ? null : _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
