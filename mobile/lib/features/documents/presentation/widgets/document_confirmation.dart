import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/dco_tokens.dart';
import '../../../../generated/app_localizations.dart';
import '../../data/document_references.dart';
import '../../domain/entities/document.dart';

Future<bool> confirmDocumentChange(
  BuildContext context,
  WidgetRef ref,
  Document document, {
  required bool replacing,
}) async {
  final db = ref.read(recordDatabaseProvider);
  final snapshot = await documentReferences(
    db,
    document,
  ).catchError((Object _) => null);
  if (!context.mounted || ref.read(recordDatabaseProvider) != db) return false;
  final s = AppLocalizations.of(context)!;
  if (snapshot == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.documentConfirmError)));
    return false;
  }
  if (replacing && snapshot.records.isEmpty) return true;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final tokens = context.tokens;
      return AlertDialog(
        scrollable: true,
        title: Text(
          replacing ? s.documentConfirmReplaceTitle : s.documentFormDeleteTitle,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(snapshot.name, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: tokens.space.s3),
            Text(
              replacing
                  ? s.documentConfirmReplaceBody
                  : s.documentFormDeleteBody,
            ),
            if (!replacing && snapshot.records.isNotEmpty) ...[
              SizedBox(height: tokens.space.s3),
              Text(s.documentConfirmDeleteLinks),
            ],
            for (final record in snapshot.records)
              Padding(
                padding: EdgeInsets.only(top: tokens.space.s3),
                child: _RecordSummary(record),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: replacing
                ? null
                : TextButton.styleFrom(foregroundColor: tokens.status.dangerFg),
            child: Text(replacing ? s.documentFormReplaceFile : s.delete),
          ),
        ],
      );
    },
  );
  return confirmed == true &&
      context.mounted &&
      ref.read(recordDatabaseProvider) == db;
}

class _RecordSummary extends StatelessWidget {
  const _RecordSummary(this.record);

  final DocumentReference record;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final (kind, label) = switch (record.kind) {
      ReferenceKind.maintenance => (s.maintenanceTitle, record.label),
      ReferenceKind.fuel => (s.documentConfirmFuel, record.label),
      ReferenceKind.expense => (
        s.documentConfirmExpense,
        switch (record.label) {
          'fuel' => s.expenseCategoryFuel,
          'maintenance' => s.expenseCategoryMaintenance,
          'insurance' => s.expenseCategoryInsurance,
          'parking' => s.expenseCategoryParking,
          'tolls' => s.expenseCategoryTolls,
          'parts' => s.expenseCategoryParts,
          _ => s.expenseCategoryOther,
        },
      ),
    };
    final date = record.date;
    final subtitle = date == null
        ? s.documentConfirmUnavailable
        : MaterialLocalizations.of(context).formatCompactDate(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label == null || label.isEmpty ? kind : '$kind · $label'),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
