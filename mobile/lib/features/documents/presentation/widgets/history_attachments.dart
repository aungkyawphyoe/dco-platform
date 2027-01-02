import 'dart:io';

import 'package:dco_mobile/core/providers.dart';
import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/core/widgets/dco_card.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/document.dart';
import '../../providers.dart';
import 'document_info_bar.dart';

class HistoryAttachments extends ConsumerWidget {
  const HistoryAttachments({
    super.key,
    required this.vehicleId,
    required this.kind,
    required this.recordId,
    this.receiptPath,
    this.receiptMediaId,
    required this.createdAt,
  });

  final String vehicleId, kind, recordId;
  final String? receiptPath, receiptMediaId;
  final DateTime createdAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final provider = documentsForVehicleProvider(vehicleId);
    final documents = ref.watch(provider);
    final source = kind == 'expense'
        ? ref.watch(expenseDocumentSourceProvider(recordId)).valueOrNull
        : null;
    final path = receiptPath?.isNotEmpty == true ? receiptPath : null;
    final media = receiptMediaId?.isNotEmpty == true ? receiptMediaId : null;
    bool legacyMatch(Document doc) =>
        (media != null && doc.mediaId == media) ||
        (path != null && doc.localFilePath == path);
    bool matches(DocumentLink link) {
      if (link.recordId == recordId && link.kind == kind) return true;
      if (kind != 'expense') return false;
      if (source != null) return link.matches(source);
      // Personal service and fuel expenses share their source ID.
      return link.recordId == recordId &&
          (link.kind == 'service_record' || link.kind == 'fuel_log');
    }

    final linked = (documents.valueOrNull ?? const <Document>[])
        .where(
          (doc) =>
              doc.vehicleId == vehicleId &&
              (legacyMatch(doc) || doc.links.any(matches)),
        )
        .toList();
    final legacy = (path != null || media != null) && !linked.any(legacyMatch);
    if (linked.isEmpty && !legacy && !documents.hasError) {
      return const SizedBox.shrink();
    }
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: tokens.space.s3),
        Text(s.documentsTitle, style: Theme.of(context).textTheme.titleMedium),
        for (final doc in linked)
          _Attachment(key: ValueKey(doc.id), document: doc),
        if (legacy)
          _Attachment(
            legacy: true,
            document: Document(
              id: recordId,
              vehicleId: vehicleId,
              name: s.expenseFormReceiptSection,
              category: DocumentCategory.receipt,
              localFilePath: path,
              mediaId: media,
              createdAt: createdAt,
              updatedAt: createdAt,
            ),
          ),
        if (documents.hasError)
          TextButton.icon(
            onPressed: () => ref.invalidate(provider),
            icon: const Icon(Icons.refresh),
            label: Text(s.documentsLoadError),
          ),
      ],
    );
  }
}

class _Attachment extends ConsumerWidget {
  const _Attachment({super.key, required this.document, this.legacy = false});
  final Document document;
  final bool legacy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = document;
    final tokens = context.tokens;
    final type =
        DocumentFileType.fromPath(doc.localFilePath) ??
        (doc.mediaId == null
            ? null
            : ref.watch(documentFileTypeProvider(doc.mediaId!)).valueOrNull);
    final photo = type == DocumentFileType.photo;
    final pdf = type == DocumentFileType.pdf;
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.s3),
      child: DcoCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: Icon(
                photo
                    ? Icons.image_outlined
                    : pdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.insert_drive_file_outlined,
              ),
              title: Text(doc.name),
              trailing: pdf ? const Text('PDF') : null,
            ),
            if (photo) _ReceiptImage(document: doc, legacy: legacy),
            DocumentInfoBar(document: doc),
          ],
        ),
      ),
    );
  }
}

class _ReceiptImage extends ConsumerWidget {
  const _ReceiptImage({required this.document, required this.legacy});
  final Document document;
  final bool legacy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = document;
    final s = AppLocalizations.of(context)!;
    Widget unavailable() => TextButton.icon(
      icon: const Icon(Icons.refresh),
      label: Text(s.retry),
      onPressed: () {
        if (legacy) {
          ref.invalidate(legacyReceiptImageProvider(doc.mediaId!));
        } else {
          ref.invalidate(documentFileProvider(doc.id));
        }
      },
    );
    Widget preview(ImageProvider image) => InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(title: Text(doc.name), leading: const CloseButton()),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: InteractiveViewer(
                      maxScale: 6,
                      child: Center(
                        child: Image(
                          image: image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              Text(s.documentViewerNoFile),
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(ctx).height * .35,
                    ),
                    child: SingleChildScrollView(
                      child: DocumentInfoBar(document: doc),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Image(
              image: ResizeImage.resizeIfNeeded(null, 540, image),
              semanticLabel: doc.name,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  Center(child: Text(s.documentViewerNoFile)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.fullscreen),
          ),
        ],
      ),
    );
    if (doc.hasLocalFile && File(doc.localFilePath!).existsSync()) {
      return preview(FileImage(File(doc.localFilePath!)));
    }
    if (doc.mediaId == null) return Center(child: Text(s.documentViewerNoFile));
    if (legacy) {
      return ref
          .watch(legacyReceiptImageProvider(doc.mediaId!))
          .when(
            data: (bytes) => preview(MemoryImage(bytes)),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => unavailable(),
          );
    }
    return ref
        .watch(documentFileProvider(doc.id))
        .when(
          data: (path) =>
              path == null ? unavailable() : preview(FileImage(File(path))),
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => unavailable(),
        );
  }
}
