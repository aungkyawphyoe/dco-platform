import 'dart:io';

import 'package:dco_mobile/core/media/attachment_image_compressor.dart';
import 'package:dco_mobile/core/media/draft_attachment_files.dart';

import 'package:dco_mobile/features/maintenance/presentation/widgets/sticky_actions.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dco_mobile/core/media/media_api.dart';

import 'package:dco_mobile/core/analytics/analytics.dart';

import '../widgets/document_actions.dart';
import '../widgets/document_confirmation.dart';

import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/core/widgets/dco_text_field.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/documents/domain/document_failure.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:flutter/material.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class DocumentFormScreen extends ConsumerStatefulWidget {
  const DocumentFormScreen({
    super.key,
    this.documentId,
    this.vehicleId,
    this.category,
    this.renewing = false,
  }) : assert(!renewing || documentId != null);

  final bool renewing;

  final String? documentId;
  final String? vehicleId;
  final DocumentCategory? category;

  bool get isEditing => documentId != null;

  @override
  ConsumerState<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends ConsumerState<DocumentFormScreen> {
  final _name = TextEditingController();
  final _notes = TextEditingController();
  final _categoryLabel = TextEditingController();
  final _expiry = TextEditingController();
  final _errors = <String, String?>{};

  DocumentCategory? _category;
  Document? _original;
  String? _localFilePath;
  DateTime? _expiresOn;
  String? _formError;
  bool _loading = true;
  bool _saving = false;
  bool _processing = false;
  final _draftFiles = DraftAttachmentFiles();
  bool _missing = false;

  String? get _vehicleId =>
      widget.isEditing ? _original?.vehicleId : widget.vehicleId;

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  Future<void> _hydrate() async {
    if (widget.documentId != null) {
      final doc = await ref
          .read(documentRepositoryProvider)
          .getById(widget.documentId!);
      if (doc != null && mounted) {
        _original = doc;
        _missing = widget.renewing && doc.expiresOn == null;
        _name.text = doc.name;
        _category = doc.category;
        _categoryLabel.text = _categoryLabelFor(doc.category);
        _notes.text = doc.notes ?? '';
        _expiresOn = widget.renewing ? null : doc.expiresOn;
        if (_expiresOn != null) {
          _expiry.text = DateFormat.yMMMd().format(doc.expiresOn!);
        }
        _localFilePath = doc.localFilePath;
      } else if (mounted) {
        _missing = true;
      }
    } else if (widget.category != null) {
      _category = widget.category;
      _categoryLabel.text = _categoryLabelFor(widget.category!);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _draftFiles.dispose();
    _name.dispose();
    _notes.dispose();
    _categoryLabel.dispose();
    _expiry.dispose();
    super.dispose();
  }

  bool _canWrite() {
    final vehicle = ref
        .read(
          _vehicleId != null
              ? vehicleByIdProvider(_vehicleId!)
              : activeVehicleProvider,
        )
        .valueOrNull;
    final access = ref.read(vehicleAccessProvider(vehicle));
    if (!access.isOwner && ref.read(driverOrganizationIdProvider) == null) {
      return false;
    }
    return widget.isEditing
        ? _original != null && ref.read(canChangeDocumentProvider(_original!))
        : access.canCreate;
  }

  DateTime get _firstRenewalDate {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = DateUtils.dateOnly(_original!.expiresOn!);
    return DateUtils.addDaysToDate(current.isAfter(today) ? current : today, 1);
  }

  bool _validate() {
    setState(() {
      _errors
        ..['expiry'] =
            widget.renewing &&
                (_expiresOn == null || _expiresOn!.isBefore(_firstRenewalDate))
            ? AppLocalizations.of(context)!.documentRenewInvalid
            : null
        ..['name'] = _validateName(_name.text)
        ..['category'] = _category == null ? 'Required' : null;
      _formError = null;
    });
    if (_localFilePath == null && !widget.isEditing) {
      _formError = AppLocalizations.of(context)!.documentFormFileRequired;
      return false;
    }
    return _errors.values.every((error) => error == null);
  }

  DocumentDraft _draft(Document? current) {
    return DocumentDraft(
      name: _name.text.trim(),
      links: current?.links ?? const [],
      category: _category!,
      notes: _notes.text,
      expiresOn: _expiresOn,
      localFilePath: _localFilePath,
    );
  }

  Future<void> _save() async {
    if (_saving || _processing || !_validate()) return;
    final vehicleId =
        _vehicleId ?? ref.read(activeVehicleProvider).valueOrNull?.id;
    final userId = ref.read(currentUserIdProvider);
    if (vehicleId == null || userId == null) return;
    if (!_canWrite()) return;
    setState(() => _saving = true);
    _draftFiles.beginSave();
    try {
      final repo = ref.read(documentRepositoryProvider);
      final current = widget.isEditing
          ? await repo.getById(widget.documentId!)
          : null;
      if (!mounted) return;
      if (widget.isEditing &&
          (current == null ||
              current.vehicleId != vehicleId ||
              current.updatedAt != _original!.updatedAt)) {
        setState(
          () => _formError = AppLocalizations.of(context)!.documentChanged,
        );
        return;
      }
      final draft = _draft(current);
      if (current != null &&
          _localFilePath != null &&
          _localFilePath != _original?.localFilePath) {
        if (!await confirmDocumentChange(
          context,
          ref,
          current,
          replacing: true,
        )) {
          return;
        }
      }
      if (!mounted ||
          !_canWrite() ||
          ref.read(currentUserIdProvider) != userId ||
          ref.read(documentRepositoryProvider) != repo) {
        return;
      }
      if (widget.isEditing) {
        final updated = await repo.update(
          userId: userId,
          documentId: widget.documentId!,
          draft: draft,
        );
        _draftFiles.retain(draft.localFilePath);
        if (mounted) {
          if (widget.renewing) {
            context.pop(updated);
          } else {
            context.pop();
          }
        }
      } else {
        await repo.add(userId: userId, vehicleId: vehicleId, draft: draft);
        _draftFiles.retain(_localFilePath);
        if (mounted) {
          ref.read(analyticsProvider).track(AnalyticsEvent.documentUploaded);
          context.pop();
        }
      }
    } on DocumentFailure catch (failure) {
      if (mounted) {
        setState(
          () => _formError = switch (failure) {
            DocumentValidationFailure(:final message) => message,
            DocumentTooLargeFailure() => 'File is too large',
            DocumentNotFoundFailure() => 'Document not found',
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _formError = AppLocalizations.of(context)!
                  .somethingWentWrongTryAgain,
        );
      }
    } finally {
      await _draftFiles.endSave();
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    if (_saving || _processing || _original == null) return;
    setState(() => _saving = true);
    final deleted = await deleteDocument(context, ref, _original!);
    if (!mounted) return;
    setState(() => _saving = false);
    if (deleted) context.pop();
  }

  Future<void> _pickFile() async {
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
                title: Text(s.documentFormCameraOption),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: tokens.icon.active,
                ),
                title: Text(s.documentFormGalleryOption),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.picture_as_pdf_outlined,
                  color: tokens.icon.active,
                ),
                title: Text(s.documentFormPdfOption),
                onTap: () {
                  Navigator.pop(context);
                  _pickPdf();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_processing || _saving) return;
    final picker = ref.read(attachmentImagePickerProvider);
    setState(() {
      _processing = true;
      _formError = null;
    });
    try {
      final file = await picker.pick(source, folder: 'documents');
      if (file == null) return;
      await _draftFiles.add(file.path);
      if (!mounted) return;
      await _draftFiles.discard(_localFilePath);
      if (!mounted) return;
      setState(() {
        _localFilePath = file.path;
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

  Future<void> _pickPdf() async {
    if (_processing || _saving) return;
    setState(() => _processing = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      final path = result.isEmpty ? null : result.single.path;
      if (path == null) return;
      final file = File(path);
      if (await file.length() > MediaApi.maxBytes) {
        if (mounted) {
          setState(() => _formError = 'File exceeds the 15 MB limit');
        }
        return;
      }
      final directory = await getApplicationDocumentsDirectory();
      final dest = File('${directory.path}/documents/${const Uuid().v4()}.pdf');
      await dest.parent.create(recursive: true);
      await _draftFiles.add(dest.path);
      await file.copy(dest.path);
      if (!mounted) {
        await _draftFiles.add(dest.path);
        return;
      }
      await _draftFiles.discard(_localFilePath);
      if (!mounted) return;
      setState(() {
        _localFilePath = dest.path;
        _formError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _formError = AppLocalizations.of(context)!.documentFormPickError;
      });
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _pickCategory() async {
    final selected = await showModalBottomSheet<DocumentCategory>(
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
                  s.documentFormCategorySheetTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final category in DocumentCategory.values)
                ListTile(
                  title: Text(_categoryLabelFor(category)),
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
      _categoryLabel.text = _categoryLabelFor(selected);
      _errors['category'] = null;
    });
  }

  String? _validateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Required';
    if (trimmed.length > 120) return 'Must be 120 characters or less';
    return null;
  }

  Future<void> _pickExpiry() async {
    final first = widget.renewing ? _firstRenewalDate : DateTime(1900);
    final initial = _expiresOn ?? (widget.renewing ? first : DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: DateTime(
        (DateTime.now().year + 20).clamp(initial.year + 1, 9999),
        12,
        31,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _errors['expiry'] = null;
      _expiresOn = picked;
      _expiry.text = DateFormat.yMMMd().format(picked);
    });
  }

  void _clearExpiry() {
    setState(() {
      _expiresOn = null;
      _expiry.clear();
    });
  }

  String _categoryLabelFor(DocumentCategory category) => switch (category) {
    DocumentCategory.insurance => 'Insurance',
    DocumentCategory.registration => 'Registration',
    DocumentCategory.invoice => 'Invoice',
    DocumentCategory.warranty => 'Warranty',
    DocumentCategory.receipt => 'Receipt',
    DocumentCategory.other => 'Other',
  };

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final title = widget.renewing
        ? s.documentRenew
        : widget.isEditing
        ? s.documentFormEditTitle
        : s.documentFormAddTitle;
    final vehicleId = _vehicleId;
    final vehicleAsync = vehicleId != null
        ? ref.watch(vehicleByIdProvider(vehicleId))
        : ref.watch(activeVehicleProvider);

    if (_loading || vehicleAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: CircularProgressIndicator(color: tokens.text.accent),
        ),
      );
    }

    final vehicle = vehicleAsync.valueOrNull;

    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: DcoEmptyState(
          title: s.documentsNoActiveVehicle,
          body: s.documentFormNoActiveVehicleBody,
        ),
      );
    }

    final access = ref.watch(vehicleAccessProvider(vehicle));
    final canWrite = widget.isEditing
        ? _original != null && ref.watch(canChangeDocumentProvider(_original!))
        : access.canCreate;

    if (_missing) {
      return Scaffold(
        appBar: AppBar(title: Text(s.documentFormEditTitle)),
        body: DcoEmptyState(
          title: s.documentFormNotFound,
          body: s.documentFormNotFoundBody,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(tokens.space.s5),
              children: [
                Text(
                  vehicle.displayName,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: tokens.text.caption),
                ),
                SizedBox(height: tokens.space.s4),
                if (widget.renewing) ...[
                  Text(
                    _original!.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: tokens.space.s2),
                  Text(
                    '${s.documentFormExpiryDate} · ${MaterialLocalizations.of(context).formatMediumDate(_original!.expiresOn!)}',
                  ),
                  SizedBox(height: tokens.space.s5),
                ] else ...[
                  DcoTextField(
                    key: const Key('document-name'),
                    label: s.documentFormName,
                    controller: _name,
                    hint: s.documentFormNameHint,
                    errorText: _errors['name'],
                    onChanged: (_) => setState(() => _errors['name'] = null),
                  ),
                  SizedBox(height: tokens.space.s4),
                  DcoTextField(
                    key: const Key('document-category'),
                    label: s.documentFormCategory,
                    controller: _categoryLabel,
                    readOnly: true,
                    hint: s.documentFormCategoryHint,
                    onTap: _pickCategory,
                    errorText: _errors['category'],
                    suffix: Icon(
                      Icons.expand_more,
                      color: tokens.icon.inactive,
                    ),
                  ),
                  SizedBox(height: tokens.space.s4),
                ],
                DcoTextField(
                  key: const Key('document-expiry'),
                  label: widget.renewing
                      ? s.documentRenewDate
                      : s.documentFormExpiryDate,
                  errorText: _errors['expiry'],
                  controller: _expiry,
                  readOnly: true,
                  hint: widget.renewing ? null : s.documentFormNotesHint,
                  onTap: _pickExpiry,
                  suffix: _expiresOn == null
                      ? Icon(Icons.expand_more, color: tokens.icon.inactive)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: const Key('document-expiry-clear'),
                              tooltip: s.remove,
                              icon: Icon(
                                Icons.close,
                                color: tokens.icon.inactive,
                                size: 20,
                              ),
                              onPressed: _clearExpiry,
                            ),
                            Icon(
                              Icons.expand_more,
                              color: tokens.icon.inactive,
                            ),
                          ],
                        ),
                ),
                SizedBox(height: tokens.space.s4),
                DcoTextField(
                  key: const Key('document-notes'),
                  label: s.documentFormNotes,
                  controller: _notes,
                  hint: s.documentFormNotesHint,
                  maxLines: 3,
                  minLines: 2,
                ),
                SizedBox(height: tokens.space.s5),
                Text(
                  s.documentFormFileSection,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                SizedBox(height: tokens.space.s3),
                if (widget.renewing) ...[
                  Text(s.documentRenewFile),
                  SizedBox(height: tokens.space.s3),
                ],
                if (_processing) ...[
                  const LinearProgressIndicator(),
                  Text(s.attachmentProcessing),
                ],
                IgnorePointer(
                  ignoring: _processing || _saving,
                  child: _FilePicker(
                    path: _localFilePath,
                    onAdd: _pickFile,
                    onRemove:
                        widget.isEditing &&
                            _localFilePath == _original?.localFilePath
                        ? null
                        : () => setState(() {
                            _draftFiles.discard(_localFilePath);
                            _localFilePath = _original?.localFilePath;
                          }),
                  ),
                ),
                if (_formError != null) ...[
                  SizedBox(height: tokens.space.s4),
                  Text(
                    _formError!,
                    style: TextStyle(color: tokens.status.dangerFg),
                  ),
                ],
                if (widget.isEditing && !widget.renewing && canWrite) ...[
                  SizedBox(height: tokens.space.s5),
                  DcoButton(
                    key: const Key('document-delete'),
                    label: s.documentFormDeleteButton,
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
            primaryLabel: widget.renewing ? s.documentRenewAction : s.save,
            onPrimary: canWrite && !_processing && !_saving ? _save : null,
            primaryLoading: _saving,
          ),
        ],
      ),
    );
  }
}

class _FilePicker extends StatelessWidget {
  const _FilePicker({
    required this.path,
    required this.onAdd,
    required this.onRemove,
  });

  final String? path;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final s = AppLocalizations.of(context)!;
    if (path == null) {
      return OutlinedButton.icon(
        onPressed: onAdd,
        icon: Icon(Icons.attach_file_outlined, color: tokens.icon.active),
        label: Text(
          s.documentFormAttachFile,
          style: TextStyle(color: tokens.text.link),
        ),
      );
    }
    final isImage =
        path!.endsWith('.jpg') ||
        path!.endsWith('.jpeg') ||
        path!.endsWith('.png');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isImage)
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radius.md),
            child: Image.file(
              File(path!),
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          )
        else
          Container(
            padding: EdgeInsets.all(tokens.space.s3),
            decoration: BoxDecoration(
              color: tokens.background.card,
              borderRadius: BorderRadius.circular(tokens.radius.md),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.picture_as_pdf_outlined,
                  color: tokens.status.dangerFg,
                  size: 32,
                ),
                SizedBox(width: tokens.space.s3),
                Expanded(
                  child: Text(
                    path!.split('/').last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: tokens.space.s2),
        Row(
          children: [
            TextButton(
              onPressed: onAdd,
              child: Text(
                s.documentFormReplace,
                style: TextStyle(color: tokens.text.link),
              ),
            ),
            if (onRemove != null)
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
