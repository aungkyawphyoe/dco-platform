import 'dart:io';

import 'package:dco_mobile/core/media/attachment_image_compressor.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_handoff.dart';
import 'package:dco_mobile/core/media/draft_attachment_files.dart';
import 'package:dco_mobile/generated/app_localizations.dart';

import 'package:dco_mobile/core/media/media_api.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/router/routes.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';
import 'package:dco_mobile/features/documents/providers.dart';
import 'package:dco_mobile/features/garage/access_provider.dart';
import 'package:dco_mobile/features/garage/providers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Keep the attachment editor mounted even when the driver saves from the
/// top of a long form. Its state owns unsaved files and link changes.
class LogFormBody extends StatelessWidget {
  const LogFormBody({
    super.key,
    required this.padding,
    required this.children,
    required this.scanning,
  });
  final bool scanning;
  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => scanning
      ? SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        )
      : ListView(padding: padding, children: children);
}

/// A draft attachment editor. File bytes stay local until the enclosing form
/// saves; linking existing files never makes another copy.
class LogAttachments extends ConsumerStatefulWidget {
  const LogAttachments({
    super.key,
    required this.kind,
    required this.category,
    required this.vehicleId,
    required this.onChanged,
    this.recordId,
    this.receipt,
    this.readOnly = false,
  });
  final String kind;
  final DocumentCategory category;
  final String vehicleId;
  final String? recordId;
  final ReceiptHandoff? receipt;
  final bool readOnly;
  final VoidCallback onChanged;

  @override
  ConsumerState<LogAttachments> createState() => LogAttachmentsState();
}

class LogAttachmentsState extends ConsumerState<LogAttachments>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final List<DocumentDraft> _files = [];
  final Map<String, Document> _selected = {};
  final Set<String> _removed = {};
  final _draftFiles = DraftAttachmentFiles();
  bool _processing = false;
  bool get isProcessing => _processing;
  String? _error;

  bool get hasChanges =>
      widget.receipt == null &&
      (_files.isNotEmpty || _selected.isNotEmpty || _removed.isNotEmpty);

  @override
  void initState() {
    super.initState();
    final receipt = widget.receipt;
    if (receipt == null) return;
    final doc = receipt.document;
    if (doc != null) {
      _selected[doc.id] = doc;
    } else {
      // The scan checkpoint owns this path until the form transaction commits.
      final merchant = receipt.draft.merchant?.trim() ?? '';
      _files.add(
        DocumentDraft(
          name: merchant.isNotEmpty && merchant.length <= 120
              ? merchant
              : widget.category == DocumentCategory.invoice
              ? 'Invoice'
              : 'Receipt',
          category: widget.category,
          localFilePath: receipt.localPath!,
        ),
      );
    }
  }

  bool _isLinked(Document doc) => doc.links.any(
    (link) => link.kind == widget.kind && link.recordId == widget.recordId,
  );

  void beginSave() => _draftFiles.beginSave();
  Future<void> endSave() => _draftFiles.endSave();
  void markSaved() {
    for (final draft in _files) {
      _draftFiles.retain(draft.localFilePath);
    }
  }

  Future<void> save(String userId, String recordId) async {
    if (_processing) throw StateError('Attachment is still being prepared');
    final receipt = widget.receipt;
    if (receipt != null && !receipt.validFor(ref, widget.vehicleId)) {
      throw StateError('Receipt context changed');
    }
    final repo = ref.read(documentRepositoryProvider);
    final target = DocumentLink(kind: widget.kind, recordId: recordId);
    for (final id in {..._selected.keys, ..._removed}) {
      final doc = await repo.getById(id);
      if (doc == null || doc.vehicleId != widget.vehicleId) {
        throw StateError('An attachment is no longer available');
      }
      final links = doc.links.where((link) => !link.matches(target)).toList();
      if (!_removed.contains(id)) links.add(target);
      await repo.update(
        userId: userId,
        documentId: id,
        draft: DocumentDraft(
          name: doc.name,
          category: doc.category,
          notes: doc.notes,
          expiresOn: doc.expiresOn,
          localFilePath: doc.localFilePath,
          links: links,
        ),
      );
    }
    for (final draft in _files) {
      await repo.add(
        userId: userId,
        vehicleId: widget.vehicleId,
        draft: DocumentDraft(
          name: draft.name,
          category: draft.category,
          localFilePath: draft.localFilePath,
          links: [target],
        ),
      );
    }
  }

  Future<bool> confirmDiscard() async {
    if (!hasChanges) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard unsaved attachments?'),
            content: const Text(
              'New files will be discarded. Existing documents will remain in Documents.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Keep editing'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  void dispose() {
    _draftFiles.dispose();
    super.dispose();
  }

  bool _canChange(Document doc) {
    if (widget.readOnly) return false;
    final vehicle = ref.read(vehicleByIdProvider(widget.vehicleId)).valueOrNull;
    final access = ref.read(vehicleAccessProvider(vehicle));
    final org = ref.read(driverOrganizationIdProvider);
    return (access.isOwner || org != null) &&
        access.canEditRecord(doc.createdBy) &&
        !(ref.read(recordAdminLockProvider('document:${doc.id}')).valueOrNull ??
            org != null);
  }

  Future<void> _pick(String source) async {
    if (_processing || widget.readOnly) return;
    final picker = ref.read(attachmentImagePickerProvider);
    setState(() {
      _processing = true;
      _error = null;
    });
    widget.onChanged();
    try {
      File? file;
      if (source == 'pdf') {
        final files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        final path = files.isEmpty ? null : files.single.path;
        if (path == null) return;
        if (await File(path).length() > MediaApi.maxBytes) {
          throw StateError('File exceeds the 15 MB limit');
        }
        final directory = await getApplicationDocumentsDirectory();
        file = File('${directory.path}/documents/${const Uuid().v4()}.pdf');
        await file.parent.create(recursive: true);
        await _draftFiles.add(file.path);
        await File(path).copy(file.path);
      } else {
        file = await picker.pick(
          source == 'camera' ? ImageSource.camera : ImageSource.gallery,
          folder: 'documents',
        );
      }
      if (file == null) return;
      await _draftFiles.add(file.path);
      if (!mounted) return;
      setState(() {
        _files.add(
          DocumentDraft(
            name:
                '${widget.category == DocumentCategory.invoice ? 'Invoice' : 'Receipt'} ${_files.length + 1}',
            category: widget.category,
            localFilePath: file!.path,
          ),
        );
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = source == 'pdf'
              ? '$error'
              : AppLocalizations.of(context)!.attachmentImageError,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _processing = false);
        widget.onChanged();
      }
    }
  }

  Future<void> _editDraft(DocumentDraft draft) async {
    final name = TextEditingController(text: draft.name);
    var category = draft.category;
    final updated = await showDialog<DocumentDraft>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Attachment details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              DropdownButtonFormField<DocumentCategory>(
                elevation: 0,
                initialValue: category,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!
                      .documentFormCategorySheetTitle,
                ),
                isExpanded: true,
                items: DocumentCategory.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => category = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (name.text.trim().isNotEmpty) {
                  Navigator.pop(
                    context,
                    DocumentDraft(
                      name: name.text.trim(),
                      category: category,
                      localFilePath: draft.localFilePath,
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    if (updated == null || !mounted) return;
    setState(() => _files[_files.indexOf(draft)] = updated);
    widget.onChanged();
  }

  Future<void> _chooseExisting(List<Document> documents) async {
    final candidates = documents
        .where(
          (doc) =>
              (!_isLinked(doc) || _removed.contains(doc.id)) &&
              !_selected.containsKey(doc.id) &&
              _canChange(doc),
        )
        .toList();
    final picked = await showModalBottomSheet<Document>(
      context: context,
      builder: (context) => SafeArea(
        child: candidates.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No other documents are available for this vehicle.',
                ),
              )
            : ListView(
                shrinkWrap: true,
                children: candidates
                    .map(
                      (doc) => ListTile(
                        title: Text(doc.name),
                        subtitle: Text(doc.category.name),
                        onTap: () => Navigator.pop(context, doc),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selected[picked.id] = picked;
      _removed.remove(picked.id);
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final documents =
        ref.watch(documentsForVehicleProvider(widget.vehicleId)).valueOrNull ??
        [];
    final existing = {
      ...{for (final doc in documents.where(_isLinked)) doc.id: doc},
      ..._selected,
    };
    final receipt = widget.receipt;
    if (receipt != null) {
      final document = receipt.document;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.receipt_long_outlined),
        title: Text(document?.name ?? _files.single.name),
        subtitle: Text(AppLocalizations.of(context)!.expenseFormReceiptSection),
        onTap: document == null
            ? null
            : () => context.push(AppRoutes.documentView(document.id)),
      );
    }
    final isExpense = widget.kind == 'expense';
    if (isExpense && !widget.readOnly) {
      ref.watch(vehicleByIdProvider(widget.vehicleId));
      for (final doc in existing.values) {
        ref.watch(recordAdminLockProvider('document:${doc.id}'));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_processing) ...[
          const LinearProgressIndicator(),
          Text(AppLocalizations.of(context)!.attachmentProcessing),
        ],
        if (!isExpense) ...[
          Text('Attachments', style: Theme.of(context).textTheme.titleMedium),
          const Text(
            'Images or PDF · up to 15 MB each. Files also appear in Documents.',
          ),
        ],
        for (final doc in existing.values.where(
          (doc) => !_removed.contains(doc.id),
        ))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.attach_file),
            title: Text(doc.name),
            onTap: () => context.push(AppRoutes.documentView(doc.id)),
            trailing: !_canChange(doc)
                ? const Icon(Icons.lock_outline)
                : IconButton(
                    tooltip: isExpense
                        ? AppLocalizations.of(context)!.remove
                        : 'Remove from this log',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _selected.remove(doc.id);
                        if (_isLinked(doc)) _removed.add(doc.id);
                      });
                      widget.onChanged();
                    },
                  ),
          ),
        for (final draft in _files)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(draft.name),
            subtitle: Text('${draft.category.name} · Not saved yet'),
            onTap: widget.readOnly || _processing
                ? null
                : () => _editDraft(draft),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Discard file',
              onPressed: widget.readOnly || _processing
                  ? null
                  : () {
                      setState(() => _files.remove(draft));
                      _draftFiles.discard(draft.localFilePath);
                      widget.onChanged();
                    },
            ),
          ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (!widget.readOnly && !isExpense)
          Wrap(
            spacing: 8,
            children: [
              MenuAnchor(
                menuChildren: [
                  MenuItemButton(
                    onPressed: () => _pick('camera'),
                    child: const Text('Take photo'),
                  ),
                  MenuItemButton(
                    onPressed: () => _pick('gallery'),
                    child: const Text('Choose image'),
                  ),
                  MenuItemButton(
                    onPressed: () => _pick('pdf'),
                    child: const Text('Choose PDF'),
                  ),
                ],
                builder: (context, controller, child) => TextButton(
                  onPressed: _processing
                      ? null
                      : controller.isOpen
                      ? controller.close
                      : controller.open,
                  child: const Text('Upload file'),
                ),
              ),
              TextButton(
                onPressed: () => _chooseExisting(documents),
                child: const Text('Choose from Documents'),
              ),
            ],
          ),
      ],
    );
  }
}
