import 'dart:io';

import 'package:dco_mobile/core/analytics/analytics.dart';
import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_button.dart';
import 'package:dco_mobile/core/widgets/dco_empty_state.dart';
import 'package:dco_mobile/features/documents/domain/entities/document.dart';

import '../widgets/document_actions.dart';
import '../widgets/document_info_bar.dart';

import 'package:dco_mobile/features/garage/providers.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:open_file/open_file.dart';
import 'package:dco_mobile/core/router/routes.dart';

class DocumentViewerScreen extends ConsumerStatefulWidget {
  const DocumentViewerScreen({super.key, required this.documentId});

  final String documentId;

  @override
  ConsumerState<DocumentViewerScreen> createState() =>
      _DocumentViewerScreenState();
}

class _DocumentViewerScreenState extends ConsumerState<DocumentViewerScreen> {
  Document? _document;
  bool _loading = true;
  bool _missing = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  Future<void> _hydrate() async {
    final doc = await ref
        .read(documentRepositoryProvider)
        .getById(widget.documentId);
    if (doc != null && mounted) {
      setState(() {
        _document = doc;
        _loading = false;
      });
      ref.read(analyticsProvider).track(AnalyticsEvent.documentOpened);
    } else if (mounted) {
      setState(() {
        _missing = true;
        _loading = false;
      });
    }
  }

  Future<Document?> _refreshDocument() async {
    if (!mounted) return null;
    final current = await ref
        .read(documentRepositoryProvider)
        .getById(widget.documentId);
    if (!mounted) return null;
    if (current == null) {
      context.pop();
    } else {
      setState(() => _document = current);
    }
    return current;
  }

  Future<void> _edit(Document doc, {bool renew = false}) async {
    final path = AppRoutes.documentEdit(doc.id);
    final renewed = await context.push<Document>(
      renew ? '$path?renew=true' : path,
    );
    final current = await _refreshDocument();
    if (!mounted || current == null) return;
    if (renewed == null ||
        ref.read(activeVehicleProvider).valueOrNull?.id != current.vehicleId ||
        !ref.read(canChangeDocumentProvider(current))) {
      return;
    }
    final s = AppLocalizations.of(context)!;
    final addExpense = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.documentRenewed),
        content: Text(s.documentRenewExpense),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.done),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.expenseFormAddTitle),
          ),
        ],
      ),
    );
    if (mounted &&
        addExpense == true &&
        ref.read(activeVehicleProvider).valueOrNull?.id == current.vehicleId) {
      context.push(AppRoutes.expenseNew, extra: current);
    }
  }

  (String, String)? _linkTarget(AppLocalizations s, DocumentLink link) =>
      switch (link.kind) {
        'service_record' => (
          s.serviceDetailTitle,
          AppRoutes.serviceDetail(link.recordId),
        ),
        'fuel_log' => (
          s.documentConfirmFuel,
          AppRoutes.fuelLogDetail(link.recordId),
        ),
        'expense' => (
          s.documentConfirmExpense,
          AppRoutes.expenseDetail(link.recordId),
        ),
        _ => null,
      };

  Future<void> _delete(Document doc) async {
    if (_deleting) return;
    setState(() => _deleting = true);
    final deleted = await deleteDocument(context, ref, doc);
    if (!mounted) return;
    setState(() => _deleting = false);
    if (deleted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final tokens = context.tokens;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(s.documentViewerTitle)),
        body: Center(
          child: CircularProgressIndicator(color: tokens.text.accent),
        ),
      );
    }

    if (_missing || _document == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.documentViewerTitle)),
        body: DcoEmptyState(
          title: s.documentViewerNotFound,
          body: s.documentViewerNotFoundBody,
        ),
      );
    }

    final doc = _document!;
    final canEdit = ref.watch(canChangeDocumentProvider(doc));
    final isImage =
        doc.localFilePath != null &&
        (doc.localFilePath!.endsWith('.jpg') ||
            doc.localFilePath!.endsWith('.jpeg') ||
            doc.localFilePath!.endsWith('.png'));

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.name),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: s.documentViewerEdit,
              onPressed: _deleting ? null : () => _edit(doc),
              icon: Icon(Icons.edit_outlined, color: tokens.icon.active),
            ),
          if (canEdit)
            IconButton(
              key: const Key('document-view-delete'),
              tooltip: s.documentFormDeleteButton,
              onPressed: _deleting ? null : () => _delete(doc),
              icon: Icon(Icons.delete_outline, color: tokens.status.dangerFg),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: doc.hasLocalFile
                ? isImage
                      ? InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: Center(
                            child: Image.file(
                              File(doc.localFilePath!),
                              fit: BoxFit.contain,
                            ),
                          ),
                        )
                      : _PdfViewer(path: doc.localFilePath!)
                : doc.mediaId != null
                ? _RemoteDocument(doc: doc)
                : DcoEmptyState(
                    title: s.documentViewerNoFile,
                    body: s.documentViewerNoFileBody,
                  ),
          ),
          if (doc.links.isNotEmpty)
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final link in doc.links)
                    if (_linkTarget(s, link) case (final label, final route))
                      TextButton.icon(
                        icon: const Icon(Icons.link),
                        label: Text(
                          '$label · ${link.recordId.split('-').first}',
                        ),
                        onPressed: () async {
                          await context.push(route);
                          await _refreshDocument();
                        },
                      ),
                ],
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .4,
            ),
            child: SingleChildScrollView(
              child: DocumentInfoBar(
                document: doc,
                onRenew: canEdit && !_deleting
                    ? () => _edit(doc, renew: true)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PdfViewer extends StatelessWidget {
  const _PdfViewer({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.picture_as_pdf_outlined,
            size: 64,
            color: tokens.status.dangerFg,
          ),
          SizedBox(height: tokens.space.s4),
          Text(
            path.split('/').last,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: tokens.space.s4),
          DcoButton(
            label: 'Open PDF',
            onPressed: () async {
              await OpenFile.open(path);
            },
          ),
        ],
      ),
    );
  }
}

class _RemoteDocument extends ConsumerWidget {
  const _RemoteDocument({required this.doc});
  final Document doc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    return ref
        .watch(documentFileProvider(doc.id))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => DcoEmptyState(
            title: s.documentViewerRemote,
            body: s.documentViewerRemoteBody,
            actionLabel: s.retry,
            onAction: () => ref.invalidate(documentFileProvider(doc.id)),
          ),
          data: (path) => path == null
              ? DcoEmptyState(
                  title: s.documentViewerNoFile,
                  body: s.documentViewerNoFileBody,
                )
              : path.endsWith('.pdf')
              ? _PdfViewer(path: path)
              : InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4,
                  child: Center(
                    child: Image.file(File(path), fit: BoxFit.contain),
                  ),
                ),
        );
  }
}
