import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/fleet/domain/entities/inspection.dart';
import 'package:dco_mobile/features/fleet/providers.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Driver inspection flow: pick type + template, then work the checklist.
class DriverInspectionScreen extends ConsumerStatefulWidget {
  const DriverInspectionScreen({super.key, this.preTripOnly = false});

  final bool preTripOnly;

  @override
  ConsumerState<DriverInspectionScreen> createState() =>
      _DriverInspectionScreenState();
}

class _DriverInspectionScreenState
    extends ConsumerState<DriverInspectionScreen> {
  String _inspectionType = 'pre_trip';
  InspectionTemplate? _template;
  Inspection? _started;
  final _results = <String, bool>{}; // itemName → ok
  final _notes = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _start(String orgId, String vehicleId) async {
    final s = AppLocalizations.of(context)!;
    final template = _template;
    if (template == null) return;
    setState(() => _saving = true);
    try {
      final inspection = await ref
          .read(fleetRepositoryProvider)
          .startInspection(
            orgId,
            vehicleId: vehicleId,
            templateId: template.id,
            inspectionType: _inspectionType,
          );
      if (!mounted) return;
      setState(() {
        _started = inspection;
        _template = inspection.checklist ?? template;
        _results.clear();
      });
      ref.invalidate(driverInspectionsProvider);
    } catch (_) {
      if (mounted) {
        ref.invalidate(inspectionTemplatesProvider(orgId));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.fleetActionFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submit(String orgId) async {
    final s = AppLocalizations.of(context)!;
    final template = _template;
    final inspection = _started;
    if (template == null || inspection == null || !template.canSubmit(_results)) {
      return;
    }

    setState(() => _saving = true);
    try {
      final items = template.results(_results);
      final completed = await ref
          .read(fleetRepositoryProvider)
          .completeInspection(
            orgId,
            inspection.id,
            items: items,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      if (!mounted) return;
      ref.invalidate(driverInspectionsProvider);
      final failed = completed.status == 'failed';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failed ? s.driverInspectionFailed : s.driverInspectionCompleted,
          ),
        ),
      );
      context.pop(completed.id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.fleetActionFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final orgCtx = ref.watch(entitlementsProvider).valueOrNull?.organization;
    final vehicle = ref.watch(activeVehicleProvider).valueOrNull;
    if (orgCtx == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.driverInspectionStart)),
        body: DcoEmptyState(
          title: s.fleetNoAccessTitle,
          body: s.fleetNoAccessBody,
        ),
      );
    }
    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.driverInspectionStart)),
        body: DcoEmptyState(
          title: s.driverNoVehicleTitle,
          body: s.driverNoVehicleBody,
        ),
      );
    }

    // ── Stage 2: checklist ──
    if (_started != null) {
      final template = _template!;
      return Scaffold(
        appBar: AppBar(title: Text(s.driverInspectionStart)),
        body: ListView(
          padding: EdgeInsets.all(tokens.space.s3),
          children: [
            Text(
              '${vehicle.displayName} · ${template.name} · '
              '${_inspectionType == 'post_trip' ? s.driverInspectionTypePost : s.driverInspectionTypePre}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.space.s3),
            for (final item in template.items)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.space.s2),
                child: DcoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        item.required ? s.driverInspectionRequired : s.optional,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Wrap(
                        spacing: tokens.space.s2,
                        children: [
                          for (final ok in [true, false])
                            ChoiceChip(
                              label: Text(
                                ok
                                    ? s.driverInspectionOk
                                    : s.driverInspectionNotOk,
                              ),
                              selected: _results[item.itemName] == ok,
                              onSelected: _saving
                                  ? null
                                  : (selected) => setState(() {
                                      if (selected) {
                                        _results[item.itemName] = ok;
                                      } else {
                                        _results.remove(item.itemName);
                                      }
                                    }),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: tokens.space.s2),
            DcoTextField(
              controller: _notes,
              label: s.driverInspectionNotes,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
            ),
            SizedBox(height: tokens.space.s4),
            DcoButton(
              label: s.driverInspectionSubmit,
              loading: _saving,
              onPressed: template.canSubmit(_results)
                  ? () => _submit(orgCtx.id)
                  : null,
            ),
          ],
        ),
      );
    }

    final provider = inspectionTemplatesProvider(orgCtx.id);
    final state = ref.watch(provider);
    final templates = state.valueOrNull ?? const <InspectionTemplate>[];
    final selectedId = templates.any((t) => t.id == _template?.id)
        ? _template?.id
        : null;
    return Scaffold(
      appBar: AppBar(title: Text(s.driverInspectionStart)),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.hasError
          ? Center(
              child: DcoButton(
                label: s.retry,
                onPressed: () => ref.invalidate(provider),
              ),
            )
          : templates.isEmpty
          ? DcoEmptyState(
              title: s.driverInspectionNoTemplates,
              body: s.driverInspectionNoTemplatesBody,
            )
          : ListView(
              padding: EdgeInsets.all(tokens.space.s3),
              children: [
                Text(
                  vehicle.displayName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: tokens.space.s3),
                DropdownButtonFormField<String>(
                  elevation: 0,
                  initialValue: _inspectionType,
                  decoration: InputDecoration(
                    labelText: s.driverInspectionType,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'pre_trip',
                      child: Text(s.driverInspectionTypePre),
                    ),
                    if (!widget.preTripOnly)
                      DropdownMenuItem(
                        value: 'post_trip',
                        child: Text(s.driverInspectionTypePost),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) =>
                            setState(() => _inspectionType = v ?? 'pre_trip'),
                ),
                SizedBox(height: tokens.space.s3),
                DropdownButtonFormField<String>(
                  elevation: 0,
                  key: ValueKey(selectedId),
                  isExpanded: true,
                  initialValue: selectedId,
                  decoration: InputDecoration(
                    labelText: s.driverInspectionTemplateLabel,
                  ),
                  items: [
                    for (final template in templates)
                      DropdownMenuItem(
                        value: template.id,
                        child: Text(template.name),
                      ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) => setState(
                          () => _template = templates
                              .where((t) => t.id == v)
                              .firstOrNull,
                        ),
                ),
                SizedBox(height: tokens.space.s5),
                DcoButton(
                  label: s.driverInspectionStart,
                  loading: _saving,
                  onPressed: selectedId == null
                      ? null
                      : () => _start(orgCtx.id, vehicle.id),
                ),
              ],
            ),
    );
  }
}
