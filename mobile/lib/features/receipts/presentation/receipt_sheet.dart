import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/media/attachment_image_compressor.dart';
import '../../../core/media/draft_attachment_files.dart';
import '../../../core/providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/dco_button.dart';
import '../../../generated/app_localizations.dart';
import '../../documents/domain/entities/document.dart';
import '../../documents/providers.dart';
import '../../fuel/domain/entities/fuel_catalog_type.dart';
import '../../fuel/domain/entities/fuel_log.dart';
import '../../fuel/providers.dart';
import '../../garage/access_provider.dart';
import '../../garage/domain/entities/vehicle.dart';
import '../../garage/providers.dart';
import '../data/receipt_files.dart';
import '../data/receipt_scanner.dart';
import '../domain/receipt_handoff.dart';
import 'receipt_review.dart';

const receiptScanningEnabled = bool.fromEnvironment(
  'DCO_RECEIPT_SCANNING',
  defaultValue: true,
);

Future<void> showReceiptSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: const SafeArea(top: false, child: _ReceiptSheet()),
      ),
    );

class _ReceiptSheet extends ConsumerWidget {
  const _ReceiptSheet();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context)!;
    final active = ref.watch(activeVehicleProvider);
    final vehicle = active.valueOrNull;
    final user = ref.watch(currentUserIdProvider);
    final org = ref.watch(driverOrganizationIdProvider);
    if (user == null ||
        vehicle == null ||
        vehicle.archived ||
        !ref.watch(vehicleAccessProvider(vehicle)).canCreate) {
      final vehicles = ref.watch(garageVehiclesProvider).valueOrNull ?? [];
      return active.isLoading
          ? const LinearProgressIndicator()
          : ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                Text(s.receiptNoAccess),
                for (final v in vehicles)
                  if (!v.archived &&
                      ref.watch(vehicleAccessProvider(v)).canCreate)
                    ListTile(
                      title: Text(v.displayName),
                      onTap: () => ref.read(setActiveVehicleProvider)(v.id),
                    ),
                TextButton(
                  onPressed: () => context.push(AppRoutes.garage),
                  child: Text(s.navGarage),
                ),
              ],
            );
    }
    final db = ref.watch(recordDatabaseProvider);
    return _Scan(
      key: ValueKey((db, user, org, vehicle.id)),
      store: ReceiptStore(db, user, org, vehicle.id),
      vehicle: vehicle,
    );
  }
}

class _Scan extends ConsumerStatefulWidget {
  const _Scan({super.key, required this.store, required this.vehicle});
  final ReceiptStore store;
  final Vehicle vehicle;
  @override
  ConsumerState<_Scan> createState() => _ScanState();
}

class _ScanState extends ConsumerState<_Scan> {
  final owned = DraftAttachmentFiles();
  final previews = DraftAttachmentFiles();
  ReceiptStore get store => widget.store;
  AppLocalizations get s => AppLocalizations.of(context)!;
  bool get canRefuel => fuelLogKindFor(widget.vehicle) == FuelLogKind.refuel;
  bool get active => mounted && store.valid(ref);
  // Photos stay in preview until we need the final bytes for duplicate checks.
  File? attachment, preview;
  bool get isPdf => attachment?.path.toLowerCase().endsWith('.pdf') ?? false;
  Document? selected;
  int page = 0, pages = 1;
  ReceiptDraft? draft;
  String? revision, error;
  bool busy = true;
  List<FuelCatalogType> catalog = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) run(restore);
    });
  }

  @override
  void dispose() {
    owned.dispose();
    previews.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        error = e is FormatException && e.message == 'size'
            ? s.receiptLimit
            : s.receiptProblem;
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> loadCatalog() async {
    if (!canRefuel) return;
    await ref.read(seedFuelTypesProvider.future);
    if (active) {
      catalog = (await ref.read(fuelCatalogProvider.future))
          .where((f) => f.kind == FuelCatalogKind.liquid)
          .toList();
    }
  }

  Future<void> restore() async {
    revision = await store.read();
    if (!active || revision == null) return;
    final m = jsonDecode(revision!) as Map<String, dynamic>;
    if (m['document'] != null) {
      await openDocument(m['document']);
    } else {
      attachment = File(m['path']);
      if (!await attachment!.exists()) throw StateError('Missing file');
    }
    if (!mounted || !active) return;
    await prepare(m['page']);
    if (!mounted || !active) return;
    await loadCatalog();
    draft = ReceiptStore.decode(m);
  }

  Future<void> openDocument(String id) async {
    final repo = ref.read(documentRepositoryProvider);
    var doc = await repo.getById(id);
    if (!active ||
        doc == null ||
        doc.vehicleId != store.vehicleId ||
        await store.locked(id)) {
      throw StateError('Missing document');
    }
    if (!active ||
        !ref
            .read(vehicleAccessProvider(widget.vehicle))
            .canEditRecord(doc.createdBy)) {
      throw StateError('Access denied');
    }
    var path = doc.localFilePath;
    if (path == null || !await File(path).exists()) {
      if (!mounted || !active) return;
      path = await ref.read(documentFileProvider(id).future);
      doc = await repo.getById(id);
    }
    if (doc == null ||
        path == null ||
        doc.localFilePath != path ||
        doc.vehicleId != store.vehicleId) {
      throw StateError('Missing document');
    }
    attachment = File(path);
    selected = doc;
  }

  Future<void> pick(String source) async {
    if (source == 'documents') {
      final docs = await ref.read(
        documentsForVehicleProvider(store.vehicleId).future,
      );
      if (!mounted || !active) return;
      final access = ref.read(vehicleAccessProvider(widget.vehicle));
      final allowed = <Document>[];
      for (final doc in docs) {
        if ((access.isOwner || store.org != null) &&
            access.canEditRecord(doc.createdBy) &&
            !await store.locked(doc.id)) {
          allowed.add(doc);
        }
      }
      if (!mounted || !active) return;
      if (allowed.isEmpty) {
        error = s.receiptEmpty;
        return;
      }
      final id = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final doc in allowed)
                ListTile(
                  leading: Icon(
                    doc.hasLocalFile
                        ? Icons.description_outlined
                        : Icons.cloud_download_outlined,
                  ),
                  title: Text(doc.name),
                  onTap: () => Navigator.pop(ctx, doc.id),
                ),
            ],
          ),
        ),
      );
      if (id == null || !active) return;
      await openDocument(id);
    } else if (source == 'pdf') {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (files.isEmpty || files.first.path == null) return;
      attachment = await importReceiptPdf(File(files.first.path!));
      await owned.add(attachment!.path);
    } else {
      preview = await ref
          .read(attachmentImagePickerProvider)
          .pickOriginal(
            source == 'camera' ? ImageSource.camera : ImageSource.gallery,
          );
      return;
    }
    if (active) await prepare(0);
  }

  Future<void> prepare(int index) async {
    final file = attachment!;
    if (!isPdf) {
      preview = file;
      return;
    }
    final rendered = await renderReceiptPage(file, index);
    await previews.add(rendered.file.path);
    await previews.discard(preview?.path);
    preview = rendered.file;
    pages = rendered.count;
    page = index;
  }

  Future<void> crop() async {
    final result = await ImageCropper().cropImage(
      sourcePath: preview!.path,
      compressFormat: ImageCompressFormat.png,
      uiSettings: [
        AndroidUiSettings(toolbarTitle: s.receiptCrop),
        IOSUiSettings(title: s.receiptCrop),
      ],
    );
    if (result == null || result.path == preview!.path) return;
    await previews.add(result.path);
    await previews.discard(preview?.path);
    preview = File(result.path);
    // An edited document image becomes a new attachment. PDFs stay intact.
    if (!isPdf) {
      attachment = null;
      selected = null;
    }
  }

  Future<void> readReceipt() async {
    await loadCatalog();
    if (!mounted || !active) return;
    draft = await ReceiptScanner().scan(preview!.path, catalog: catalog);
    if (!mounted || !active) return;
    final d = draft!;
    if (d.kind == ReceiptKind.unknown &&
        d.cost == null &&
        d.amount == null &&
        d.items.isEmpty &&
        d.date == null &&
        d.odometer == null) {
      await proceed(d, true, unreadable: true);
    }
  }

  Future<bool> duplicateWarning() async {
    final docs = await ref.read(
      documentsForVehicleProvider(store.vehicleId).future,
    );
    final match = await duplicateReceipt(attachment!, selected, docs);
    if (!mounted || !active) return false;
    if (match == null) return true;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.receiptDuplicate),
        content: Text(match.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.receiptView),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.receiptAnyway),
          ),
        ],
      ),
    );
    if (proceed == false && mounted && active) {
      await context.push(AppRoutes.documentView(match.id));
    }
    return proceed == true;
  }

  Future<void> proceed(
    ReceiptDraft reviewed,
    bool choose, {
    bool unreadable = false,
  }) async {
    draft = reviewed;
    if (attachment == null) {
      final image = await ref
          .read(attachmentImagePickerProvider)
          .compress(preview!, folder: 'documents');
      await owned.add(image.path);
      if (!active) return;
      attachment = image;
    }
    if (!await duplicateWarning() || !active) return;
    final path = selected == null ? attachment!.path : null;
    owned.beginSave();
    try {
      revision = await store.checkpoint(
        draft: reviewed,
        path: path,
        document: selected,
        previous: revision,
        page: page,
      );
      owned.retain(path);
      draft = reviewed;
    } finally {
      await owned.endSave();
    }
    if (!mounted || !active) return;
    final destination = choose
        ? await showModalBottomSheet<String>(
            context: context,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      unreadable ? s.receiptUnreadable : s.receiptManual,
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  for (final option in [
                    if (canRefuel)
                      (
                        AppRoutes.fuelLogNew,
                        s.fuelLogsTitle,
                        Icons.local_gas_station_outlined,
                      ),
                    (
                      AppRoutes.maintenanceRegister,
                      s.maintenanceRegisterService,
                      Icons.build_outlined,
                    ),
                    (
                      AppRoutes.expenseNew,
                      s.expensesAddExpense,
                      Icons.payments_outlined,
                    ),
                  ])
                    ListTile(
                      leading: Icon(option.$3),
                      title: Text(option.$2),
                      onTap: () => Navigator.pop(ctx, option.$1),
                    ),
                ],
              ),
            ),
          )
        : AppRoutes.fuelLogNew;
    if (!mounted || destination == null || !active) return;
    final handoff = ReceiptHandoff(store, revision!, reviewed, selected, path);
    await context.push(destination, extra: handoff);
    if (active &&
        await store.read() == null &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> leave() async {
    if (busy) return;
    if (preview != null || attachment != null || revision != null) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.receiptDiscard),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel),
            ),
            if (revision != null)
              TextButton(
                onPressed: () => Navigator.pop(ctx, null),
                child: Text(s.back),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.delete),
            ),
          ],
        ),
        barrierDismissible: false,
      );
      if (!mounted ||
          discard == false ||
          (discard == null && revision == null)) {
        return;
      }
      if (discard == true && revision != null) await store.discard(revision!);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final file = preview;
    final review = draft;
    return PopScope(
      canPop:
          !busy && preview == null && attachment == null && revision == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) leave();
      },
      child: Column(
        mainAxisSize: file == null ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (file != null)
            ListTile(
              title: Text(
                review == null ? s.receiptPreview : s.receiptReview,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              trailing: CloseButton(onPressed: leave),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (file == null)
            Flexible(
              child: AbsorbPointer(
                absorbing: busy,
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  children: [
                    Text(
                      widget.vehicle.displayName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(s.receiptShare),
                    const SizedBox(height: 16),
                    if (busy) const LinearProgressIndicator(),
                    if (revision != null || attachment != null) ...[
                      DcoButton(
                        label: s.retry,
                        onPressed: () =>
                            run(revision == null ? () => prepare(0) : restore),
                      ),
                      TextButton(onPressed: leave, child: Text(s.delete)),
                    ] else ...[
                      Text(
                        s.receiptSource,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      for (final item in [
                        (
                          'camera',
                          s.documentFormCameraOption,
                          Icons.photo_camera_outlined,
                        ),
                        (
                          'gallery',
                          s.receiptGallery,
                          Icons.photo_library_outlined,
                        ),
                        ('pdf', 'PDF', Icons.picture_as_pdf_outlined),
                        (
                          'documents',
                          s.documentsTitle,
                          Icons.folder_open_outlined,
                        ),
                      ])
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(item.$3),
                          title: Text(item.$2),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => run(() => pick(item.$1)),
                        ),
                    ],
                  ],
                ),
              ),
            )
          else if (busy)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    Text(s.receiptReading),
                  ],
                ),
              ),
            )
          else ...[
            Flexible(
              flex: review == null ? 4 : 1,
              child: Semantics(
                label: s.receiptPreview,
                button: true,
                child: GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => Dialog.fullscreen(
                      child: Scaffold(
                        appBar: AppBar(),
                        body: Center(
                          child: InteractiveViewer(
                            maxScale: 8,
                            child: Image.file(file),
                          ),
                        ),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Image.file(
                      file,
                      fit: BoxFit.contain,
                      cacheWidth: 900,
                    ),
                  ),
                ),
              ),
            ),
            if (review != null)
              Expanded(
                flex: 4,
                child: ReceiptReview(
                  draft: review,
                  catalog: catalog,
                  canRefuel: canRefuel,
                  onContinue: (d, choose) => run(() => proceed(d, choose)),
                ),
              )
            else
              Flexible(
                flex: 3,
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (pages > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: page > 0
                                ? () => run(() => prepare(page - 1))
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text('${s.receiptPage} ${page + 1} / $pages'),
                          IconButton(
                            onPressed: page + 1 < pages
                                ? () => run(() => prepare(page + 1))
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    TextButton.icon(
                      onPressed: () => run(crop),
                      icon: const Icon(Icons.crop_rotate),
                      label: Text(s.receiptCrop),
                    ),
                    DcoButton(
                      label: s.receiptRead,
                      onPressed: () => run(readReceipt),
                    ),
                    TextButton(
                      onPressed: () => run(
                        () => proceed(
                          const ReceiptDraft(
                            kind: ReceiptKind.unknown,
                            items: [],
                            issues: {},
                          ),
                          true,
                        ),
                      ),
                      child: Text(s.receiptManual),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
