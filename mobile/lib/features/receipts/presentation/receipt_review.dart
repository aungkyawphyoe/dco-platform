import 'package:flutter/material.dart';

import '../../../core/widgets/dco_button.dart';
import '../../../core/widgets/dco_text_field.dart';
import '../../../generated/app_localizations.dart';
import '../../fuel/domain/entities/fuel_catalog_type.dart';
import '../domain/receipt_parser.dart';

/// Only reviewed values leave this editor. The destination form still owns
/// validation, currency, mileage conversion and the user's final save.
class ReceiptReview extends StatefulWidget {
  const ReceiptReview({
    super.key,
    required this.draft,
    required this.catalog,
    required this.onContinue,
    required this.canRefuel,
  });
  final ReceiptDraft draft;
  final List<FuelCatalogType> catalog;
  final bool canRefuel;
  final void Function(ReceiptDraft draft, bool choose) onContinue;
  @override
  State<ReceiptReview> createState() => _ReceiptReviewState();
}

class _ReceiptReviewState extends State<ReceiptReview> {
  final fields = <String, TextEditingController>{};
  final rows = <List<TextEditingController>>[];
  String? fuel, unit, distance;
  bool confirmed = false, invalid = false;
  ReceiptDraft get original => widget.draft;
  bool get hasFuel =>
      original.fuelTypeId != null ||
      original.amount != null ||
      original.unitPrice != null ||
      original.issues.containsKey('fuelTypeId');

  @override
  void initState() {
    super.initState();
    final d = original;
    fuel = d.fuelTypeId;
    unit = d.unit;
    distance = d.odometerUnit;
    for (final entry in {
      'amount': d.amount,
      'cost': d.cost,
      'date': d.date?.toIso8601String().split('T').first,
      'merchant': d.merchant,
      'odometer': d.odometer,
      'tax': d.tax,
      'unitPrice': d.unitPrice,
    }.entries) {
      fields[entry.key] = TextEditingController(text: entry.value);
    }
    for (final item in d.items) {
      rows.add([
        for (final value in [
          item.description,
          item.total,
          item.quantity,
          item.unitPrice,
        ])
          TextEditingController(text: value),
      ]);
    }
  }

  @override
  void dispose() {
    for (final c in [...fields.values, ...rows.expand((r) => r)]) {
      c.dispose();
    }
    super.dispose();
  }

  void submit(bool choose) {
    String? value(String key) =>
        fields[key]!.text.trim().isEmpty ? null : fields[key]!.text.trim();
    final date = DateTime.tryParse(value('date') ?? '');
    bool numeric(String s) =>
        s.trim().isEmpty || RegExp(r'^\d+(?:\.\d+)?$').hasMatch(s.trim());
    if ((value('date') != null &&
            date?.toIso8601String().split('T').first != value('date')) ||
        [
          'amount',
          'cost',
          'odometer',
          'tax',
          'unitPrice',
        ].any((k) => !numeric(fields[k]!.text)) ||
        rows.any(
          (r) =>
              r.first.text.trim().isEmpty ||
              r[1].text.trim().isEmpty ||
              !r.skip(1).every((c) => numeric(c.text)),
        )) {
      setState(() => invalid = true);
      return;
    }
    final selected = widget.catalog.where((f) => f.id == fuel).firstOrNull;
    final compatible = selected != null && unit == selected.unit;
    if (value('amount') != null && selected != null && !compatible) {
      setState(() => invalid = true);
      return;
    }
    final draft = ReceiptDraft(
      kind: original.kind,
      issues: const {},
      fuelTypeId: selected?.id,
      amount: compatible ? value('amount') : null,
      unit: unit,
      cost: value('cost'),
      date: date,
      merchant: value('merchant'),
      odometer: value('odometer'),
      odometerUnit: distance,
      tax: value('tax'),
      unitPrice: value('unitPrice'),
      expenseCategory: original.expenseCategory,
      items: [
        for (final r in rows)
          (
            description: r[0].text.trim(),
            total: r[1].text.trim(),
            quantity: r[2].text.trim().isEmpty ? null : r[2].text.trim(),
            unitPrice: r[3].text.trim().isEmpty ? null : r[3].text.trim(),
          ),
      ],
    );
    widget.onContinue(draft, choose || !compatible || draft.amount == null);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final issues = original.issues;
    final needsCheck = issues.isNotEmpty;
    final suggest = widget.canRefuel && original.kind == ReceiptKind.refuel;
    final canSubmit = confirmed || !needsCheck;
    Widget field(String key, String label, {bool number = true}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DcoTextField(
        label: label,
        controller: fields[key]!,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        helperText: issues.containsKey(key) ? s.receiptCheckField : null,
        suffix: issues.containsKey(key)
            ? const Icon(Icons.warning_amber_rounded)
            : null,
      ),
    );
    Widget units(
      List<String> values,
      String? current,
      ValueChanged<String?> change,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: current,
        decoration: InputDecoration(labelText: s.receiptUnit),
        items: [
          for (final v in values) DropdownMenuItem(value: v, child: Text(v)),
        ],
        onChanged: change,
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (needsCheck)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(s.receiptCheck),
          ),
        if (hasFuel && widget.canRefuel) ...[
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: widget.catalog.any((f) => f.id == fuel) ? fuel : null,
            decoration: InputDecoration(
              labelText: s.fuelLogFormTypeSheetTitle,
              helperText: issues.containsKey('fuelTypeId')
                  ? s.receiptCheckField
                  : null,
            ),
            items: [
              for (final f in widget.catalog)
                DropdownMenuItem(
                  value: f.id,
                  child: Text(f.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) => setState(() {
              fuel = id;
            }),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: field('amount', s.fuelLogDetailAmount)),
              const SizedBox(width: 10),
              SizedBox(
                width: 105,
                child: units(['L', 'gal'], unit, (v) => unit = v),
              ),
            ],
          ),
        ],
        field('cost', s.fuelLogDetailCost),
        field(
          'date',
          '${s.expenseFormDate.replaceAll('*', '').trim()} (YYYY-MM-DD)',
          number: false,
        ),
        field('merchant', s.receiptMerchant, number: false),
        if (original.odometer != null ||
            original.kind == ReceiptKind.refuel ||
            original.kind == ReceiptKind.service)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: field('odometer', s.serviceDetailMileage)),
              const SizedBox(width: 10),
              SizedBox(
                width: 105,
                child: units(['km', 'mi'], distance, (v) => distance = v),
              ),
            ],
          ),
        if (original.tax != null || original.unitPrice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(s.receiptNote),
          ),
        if (original.tax != null) field('tax', s.receiptTax),
        if (original.unitPrice != null) field('unitPrice', s.receiptPrice),
        if (rows.isNotEmpty)
          Text(s.receiptRows, style: Theme.of(context).textTheme.titleMedium),
        for (final row in rows)
          Padding(
            key: ObjectKey(row),
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DcoTextField(
                        controller: row[0],
                        label: s.receiptDescription,
                      ),
                    ),
                    IconButton(
                      tooltip: s.remove,
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () {
                        setState(() => rows.remove(row));
                        for (final c in row) {
                          c.dispose();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final i in [
                      if (row[2].text.isNotEmpty) 2,
                      if (row[3].text.isNotEmpty) 3,
                      1,
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: DcoTextField(
                            controller: row[i],
                            label: i == 1
                                ? s.fuelLogDetailCost
                                : i == 2
                                ? s.expenseDetailAmount
                                : s.receiptPrice,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        if (needsCheck)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: confirmed,
            onChanged: (v) => setState(() => confirmed = v == true),
            title: Text(s.receiptConfirm),
          ),
        if (invalid)
          Text(
            s.receiptInvalid,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 12),
        DcoButton(
          label: suggest ? s.receiptContinue : s.receiptManual,
          onPressed: canSubmit ? () => submit(!suggest) : null,
        ),
        if (suggest)
          TextButton(
            onPressed: canSubmit ? () => submit(true) : null,
            child: Text(s.receiptManual),
          ),
      ],
    );
  }
}
