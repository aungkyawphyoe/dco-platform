import 'package:dco_mobile/features/documents/presentation/widgets/log_attachments.dart';
import 'package:dco_mobile/features/documents/providers.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/features/trips/trip_repository.dart';

import 'dart:io';

import 'package:dco_mobile/core/media/attachment_image_compressor.dart';
import 'package:dco_mobile/core/media/draft_attachment_files.dart';

import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/features/auth/presentation/session_controller.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/units/money_format.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/expenses/domain/expense_failure.dart';
import 'package:dco_mobile/features/expenses/domain/expense_validators.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/features/maintenance/presentation/widgets/sticky_actions.dart';
import 'package:dco_mobile/features/parts/domain/entities/part.dart';
import 'package:dco_mobile/features/parts/providers.dart';
import 'package:dco_mobile/features/settings/providers.dart';
import 'package:flutter/material.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({
    super.key,
    this.expenseId,
    this.tripId,
    this.renewal,
    this.receipt,
  }) : assert(renewal == null || (expenseId == null && tripId == null));

  final String? expenseId;
  final String? tripId;
  final Document? renewal;
  final ReceiptHandoff? receipt;

  bool get isEditing => expenseId != null;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _attachments = GlobalKey<LogAttachmentsState>();
  bool _attachTrip = true;
  bool get _eligibleTripCategory =>
      _category == ExpenseCategory.tolls ||
      _category == ExpenseCategory.parking;
  String? _recordCurrency;
  final _categoryLabel = TextEditingController();
  final _amount = TextEditingController();
  final _date = TextEditingController();
  final _notes = TextEditingController();
  final _errors = <String, String?>{};
  final _parts = <ExpenseAssignedPartDraft>[];

  ExpenseCategory? _category;
  DateTime _incurredOn = DateTime.now();
  String? _receiptPath;
  String? _receiptMediaId;
  String? _formError;
  bool _loading = true;
  String? _createdBy;
  bool _saving = false;
  bool _processing = false;
  final _draftFiles = DraftAttachmentFiles();
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    _date.text = DateFormat.yMMMd().format(_incurredOn);
    _hydrate();
  }

  Future<void> _hydrate() async {
    final renewal = widget.renewal;
    final scan = widget.receipt?.draft;
    if (scan != null) {
      _incurredOn = scan.date ?? _incurredOn;
      _date.text = DateFormat.yMMMd().format(_incurredOn);
      _category = scan.expenseCategory;
      _categoryLabel.text = _category?.label ?? '';
      _notes.text = scan.merchant ?? '';
      _amount.text = scan.cost ?? '';
    } else if (renewal != null) {
      _notes.text = renewal.name;
      _category = renewal.category == DocumentCategory.insurance
          ? ExpenseCategory.insurance
          : ExpenseCategory.other;
      _categoryLabel.text = _category!.label;
    } else if (widget.expenseId != null) {
      final expense = await ref
          .read(expenseRepositoryProvider)
          .getById(widget.expenseId!);
      if (expense != null && mounted) {
        _recordCurrency = expense.currency;
        _createdBy = expense.createdBy;
        _category = expense.category;
        _categoryLabel.text = expense.category.label;
        _amount.text = MoneyFormat.input(expense.amount, expense.currency);
        _incurredOn = expense.incurredOn;
        _date.text = DateFormat.yMMMd().format(expense.incurredOn);
        _notes.text = expense.notes ?? '';
        _receiptPath = expense.receiptLocalPath;
        _receiptMediaId = expense.receiptMediaId;
        _parts
          ..clear()
          ..addAll(
            expense.parts.map(
              (part) => ExpenseAssignedPartDraft(
                partId: part.partId,
                name: part.name,
              ),
            ),
          );
      } else if (mounted) {
        _missing = true;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _draftFiles.dispose();
    _categoryLabel.dispose();
    _amount.dispose();
    _date.dispose();
    _notes.dispose();
    super.dispose();
  }

  ExpenseDraft? _draftOrNull() {
    setState(() {
      _errors
        ..['category'] = ExpenseValidators.category(_category)
        ..['amount'] = ExpenseValidators.amount(_amount.text)
        ..['date'] = ExpenseValidators.date(_incurredOn, now: DateTime.now())
        ..['notes'] = ExpenseValidators.notes(_notes.text);
      _formError = null;
    });
    if (_errors.values.any((error) => error != null)) return null;
    return ExpenseDraft(
      currency: _recordCurrency ?? ref.read(currencyProvider).code,
      category: _category!,
      amount: ExpenseValidators.parseDecimal(_amount.text)!,
      incurredOn: _incurredOn,
      notes: _notes.text,
      receiptLocalPath: _receiptPath,
      receiptMediaId: _receiptMediaId,
      parts: List.of(_parts),
    );
  }

  Future<void> _save() async {
    if (_saving || _processing) return;
    final attachments = _attachments.currentState;
    if (widget.receipt != null && attachments == null) return;
    final draft = _draftOrNull();
    if (draft == null) return;
    final vehicle = ref.read(activeVehicleProvider).valueOrNull;
    if (vehicle == null) return;
    if (widget.renewal != null &&
        (widget.renewal!.vehicleId != vehicle.id ||
            !ref.read(vehicleAccessProvider(vehicle)).canCreate)) {
      return;
    }
    final currentUserId = ref
        .read(sessionControllerProvider)
        .valueOrNull
        ?.user
        .id;
    if (currentUserId == null) return;
    setState(() => _saving = true);
    _draftFiles.beginSave();
    try {
      final repo = ref.read(expenseRepositoryProvider);
      Future<Expense?> writeExpense() async {
        await widget.receipt?.consume(ref, vehicle.id);
        if (widget.isEditing) {
          await repo.update(
            userId: currentUserId,
            expenseId: widget.expenseId!,
            draft: draft,
          );
          await attachments?.save(currentUserId, widget.expenseId!);
          return null;
        }
        final created = await repo.add(
          userId: currentUserId,
          vehicleId: vehicle.id,
          draft: draft,
        );
        await attachments?.save(currentUserId, created.id);
        return created;
      }

      final created = attachments == null
          ? await writeExpense()
          : await ref.read(recordDatabaseProvider).transaction(writeExpense);
      _draftFiles.retain(_receiptPath);
      if (created == null) {
        if (mounted) {
          ref.read(analyticsProvider).track(AnalyticsEvent.expenseUpdated);
        }
      } else {
        if (_attachTrip &&
            _eligibleTripCategory &&
            widget.tripId != null &&
            mounted) {
          try {
            final trips = ref.read(tripRepositoryProvider);
            final trip = await trips?.read(widget.tripId!);
            if (trip?.vehicleId != vehicle.id) {
              throw StateError('Trip vehicle changed');
            }
            await trips!.linkCreated(widget.tripId!, 'expense', created.id);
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
        if (mounted) {
          ref.read(analyticsProvider).track(AnalyticsEvent.expenseAdded);
        }
      }
      if (mounted) {
        if (created == null) {
          context.pop();
        } else {
          context.pushReplacement(AppRoutes.expenseSuccess, extra: created);
        }
      }
    } on ExpenseFailure catch (failure) {
      if (mounted) setState(() => _formError = failure.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _formError = AppLocalizations.of(context)!.registerErrorGeneric,
        );
      }
    } finally {
      await _draftFiles.endSave();
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final vehicle = ref.read(activeVehicleProvider).valueOrNull;
    final currentUserId = ref
        .read(sessionControllerProvider)
        .valueOrNull
        ?.user
        .id;
    if (vehicle == null || currentUserId == null || widget.expenseId == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final s = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(s.expenseFormDeleteTitle),
          content: Text(s.expenseFormDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(expenseRepositoryProvider)
          .delete(userId: currentUserId, expenseId: widget.expenseId!);
      ref.read(analyticsProvider).track(AnalyticsEvent.expenseDeleted);
      if (mounted) context.pop();
    } on ExpenseFailure catch (failure) {
      if (mounted) setState(() => _formError = failure.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final lastDate = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final initial = _incurredOn.isAfter(lastDate) ? lastDate : _incurredOn;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.year < 1900 ? now : initial,
      firstDate: DateTime(1900),
      lastDate: lastDate,
    );
    if (picked == null) return;
    setState(() {
      _incurredOn = picked;
      _date.text = DateFormat.yMMMd().format(picked);
      _errors['date'] = null;
    });
  }

  Future<void> _pickCategory() async {
    final selected = await showModalBottomSheet<ExpenseCategory>(
      context: context,
      backgroundColor: context.tokens.background.card,
      builder: (context) {
        final tokens = context.tokens;
        final s = AppLocalizations.of(context)!;
        return SafeArea(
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
                  s.expenseFormCategorySheetTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final category in ExpenseCategory.values)
                ListTile(
                  title: Text(category.label),
                  trailing: category == _category
                      ? Icon(Icons.check, color: tokens.text.accent)
                      : null,
                  onTap: () => Navigator.pop(context, category),
                ),
            ],
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    setState(() {
      _category = selected;
      _categoryLabel.text = selected.label;
      _errors['category'] = null;
    });
  }

  Future<void> _pickReceipt(ImageSource source) async {
    if (_processing || _saving) return;
    final picker = ref.read(attachmentImagePickerProvider);
    setState(() {
      _processing = true;
      _formError = null;
    });
    try {
      final file = await picker.pick(source, folder: 'expenses');
      if (file == null) return;
      await _draftFiles.add(file.path);
      if (!mounted) return;
      await _draftFiles.discard(_receiptPath);
      if (!mounted) return;
      setState(() {
        _receiptPath = file.path;
        _receiptMediaId = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _formError = AppLocalizations.of(context)!.attachmentImageError,
        );
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _chooseReceiptSource() async {
    if (_processing || _saving) return;
    final tokens = context.tokens;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.background.card,
      builder: (context) {
        final s = AppLocalizations.of(context)!;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.photo_camera_outlined,
                  color: tokens.icon.active,
                ),
                title: Text(s.expenseFormCameraOption),
                onTap: () {
                  Navigator.pop(context);
                  _pickReceipt(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: tokens.icon.active,
                ),
                title: Text(s.expenseFormPhotoLibraryOption),
                onTap: () {
                  Navigator.pop(context);
                  _pickReceipt(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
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
                s.expenseFormAssignPartTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: tokens.space.s3),
              if (catalog.isEmpty)
                Text(
                  s.expenseFormAssignPartEmpty,
                  style: TextStyle(color: tokens.text.caption),
                )
              else if (available.isEmpty)
                Text(
                  s.expenseFormAssignPartAllAssigned,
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
                          ExpenseAssignedPartDraft(
                            partId: part.id,
                            name: part.name,
                          ),
                        );
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
              SizedBox(height: tokens.space.s3),
              DcoButton(
                label: s.expenseFormAddNewPart,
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
    if (widget.expenseId != null) {
      ref.watch(recordAdminLockProvider('expense:${widget.expenseId}'));
    }
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final vehicle = ref.watch(activeVehicleProvider).valueOrNull;
    final access = ref.watch(vehicleAccessProvider(vehicle));
    final canWrite = widget.isEditing
        ? (access.canEditRecord(_createdBy) &&
              !(ref
                      .read(
                        recordAdminLockProvider('expense:${widget.expenseId}'),
                      )
                      .valueOrNull ??
                  (ref.read(driverOrganizationIdProvider) != null)))
        : access.canCreate;
    final currency = _recordCurrency ?? ref.watch(currencyProvider).code;
    ref.watch(vehiclePartsProvider);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? s.expenseFormEditTitle : s.expenseFormAddTitle,
          ),
        ),
        body: Center(
          child: CircularProgressIndicator(color: tokens.text.accent),
        ),
      );
    }

    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? s.expenseFormEditTitle : s.expenseFormAddTitle,
          ),
        ),
        body: DcoEmptyState(
          title: s.expensesNoActiveVehicle,
          body: s.expenseFormNoActiveVehicleBody,
        ),
      );
    }

    if (widget.receipt != null &&
        (!widget.receipt!.validFor(ref, vehicle.id) || !canWrite)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(s.receiptNoAccess)),
      );
    }
    if (widget.renewal != null && widget.renewal!.vehicleId != vehicle.id) {
      return Scaffold(
        appBar: AppBar(title: Text(s.expenseFormAddTitle)),
        body: DcoEmptyState(
          title: s.expenseRenewalVehicleChanged,
          body: s.expenseRenewalSelectVehicle,
        ),
      );
    }

    if (_missing) {
      return Scaffold(
        appBar: AppBar(title: Text(s.expenseFormEditTitle)),
        body: DcoEmptyState(
          title: s.expenseFormNotFound,
          body: s.expenseFormNotFoundBody,
        ),
      );
    }

    final documents = widget.isEditing
        ? ref.watch(documentsForVehicleProvider(vehicle.id))
        : null;
    final linked =
        documents?.valueOrNull?.any(
          (doc) => doc.links.any(
            (link) =>
                link.kind == 'expense' && link.recordId == widget.expenseId,
          ),
        ) ??
        false;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? s.expenseFormEditTitle : s.expenseFormAddTitle,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: LogFormBody(
                scanning: widget.receipt != null,
              padding: EdgeInsets.all(tokens.space.s5),
              children: [
                Text(
                  vehicle.displayName,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: tokens.text.caption),
                ),
                SizedBox(height: tokens.space.s4),
                if (widget.tripId != null && _eligibleTripCategory)
                  CheckboxListTile(
                    value: _attachTrip,
                    title: Text(s.tripAttachToTrip),
                    onChanged: (value) =>
                        setState(() => _attachTrip = value ?? false),
                  ),
                DcoTextField(
                  key: const Key('expense-category'),
                  label: s.expenseFormCategory,
                  controller: _categoryLabel,
                  readOnly: true,
                  hint: s.expenseFormCategoryHint,
                  onTap: _pickCategory,
                  errorText: _errors['category'],
                  suffix: Icon(Icons.expand_more, color: tokens.icon.inactive),
                ),
                SizedBox(height: tokens.space.s4),
                DcoTextField(
                  key: const Key('expense-amount'),
                  label: s.expenseFormAmount,
                  controller: _amount,
                  hint: MoneyFormat.isMmk(currency) ? '0' : '0.00',
                  errorText: _errors['amount'],
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: !MoneyFormat.isMmk(currency),
                  ),
                  suffix: Padding(
                    padding: const EdgeInsets.only(right: 12, top: 12),
                    child: Text(
                      currency,
                      style: TextStyle(color: tokens.text.caption),
                    ),
                  ),
                  onChanged: (_) => setState(() => _errors['amount'] = null),
                ),
                SizedBox(height: tokens.space.s4),
                DcoTextField(
                  key: const Key('expense-date'),
                  label: s.expenseFormDate,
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
                  key: const Key('expense-notes'),
                  label: s.expenseFormNotes,
                  controller: _notes,
                  hint: s.expenseFormNotesHint,
                  maxLength: ExpenseValidators.maxNotesLength,
                  maxLines: 3,
                  minLines: 2,
                  errorText: _errors['notes'],
                  onChanged: (_) => setState(() => _errors['notes'] = null),
                ),
                SizedBox(height: tokens.space.s5),
                Text(
                  s.expenseFormReceiptSection,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                SizedBox(height: tokens.space.s3),
                if (_processing) ...[
                  const LinearProgressIndicator(),
                  Text(s.attachmentProcessing),
                ],
                if (widget.receipt != null || linked)
                  LogAttachments(
                    key: _attachments,
                    kind: 'expense',
                    category: DocumentCategory.receipt,
                    vehicleId: vehicle.id,
                    recordId: widget.expenseId,
                    receipt: widget.receipt,
                    readOnly: _saving || !canWrite,
                    onChanged: () => setState(() {}),
                  )
                else if (documents != null && !documents.hasValue)
                  Text(
                    documents.hasError
                        ? s.documentsLoadError
                        : s.attachmentProcessing,
                  )
                else
                  IgnorePointer(
                    ignoring: _processing || _saving,
                    child: _ReceiptPicker(
                      path: _receiptPath,
                      onAdd: _chooseReceiptSource,
                      onRemove: () => setState(() {
                        _draftFiles.discard(_receiptPath);
                        _receiptPath = null;
                        _receiptMediaId = null;
                      }),
                    ),
                  ),
                SizedBox(height: tokens.space.s5),
                Text(
                  s.expenseFormPartsSection,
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
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            IconButton(
                              tooltip: s.remove,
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
                    s.expenseFormAssignPart,
                    style: TextStyle(color: tokens.text.link),
                  ),
                ),
                if (_formError != null) ...[
                  SizedBox(height: tokens.space.s4),
                  Text(
                    _formError!,
                    style: TextStyle(color: tokens.status.dangerFg),
                  ),
                ],
                if (widget.isEditing && canWrite) ...[
                  SizedBox(height: tokens.space.s5),
                  DcoButton(
                    key: const Key('expense-delete'),
                    label: s.expenseFormDeleteButton,
                    variant: DcoButtonVariant.destructive,
                    onPressed: _saving || _processing ? null : _delete,
                  ),
                ],
              ],
            ),
          ),
          DcoStickyActions(
            secondaryLabel: s.cancel,
            onSecondary: () => context.pop(),
            primaryLabel: s.save,
            primaryKey: const Key('expense-save'),
            onPrimary: canWrite && !_processing && !_saving ? _save : null,
            primaryLoading: _saving,
          ),
        ],
      ),
    );
  }
}

class _ReceiptPicker extends StatelessWidget {
  const _ReceiptPicker({
    required this.path,
    required this.onAdd,
    required this.onRemove,
  });

  final String? path;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final s = AppLocalizations.of(context)!;
    if (path == null) {
      return OutlinedButton.icon(
        onPressed: onAdd,
        icon: Icon(Icons.photo_outlined, color: tokens.icon.active),
        label: Text(
          s.expenseFormAddReceipt,
          style: TextStyle(color: tokens.text.link),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tokens.radius.md),
          child: Image.file(
            File(path!),
            height: 140,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(height: tokens.space.s2),
        Row(
          children: [
            TextButton(
              onPressed: onAdd,
              child: Text(
                s.expenseFormReplace,
                style: TextStyle(color: tokens.text.link),
              ),
            ),
            TextButton(
              onPressed: onRemove,
              child: Text(
                s.remove,
                style: TextStyle(color: tokens.status.dangerFg),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
