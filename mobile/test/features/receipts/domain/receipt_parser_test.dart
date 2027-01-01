import 'package:dco_mobile/features/expenses/domain/entities/expense.dart';
import 'package:dco_mobile/features/fuel/domain/entities/fuel_catalog_type.dart';
import 'package:dco_mobile/features/receipts/domain/receipt_parser.dart';
import 'package:flutter_test/flutter_test.dart';

FuelCatalogType _fuel(String id, String name, {String unit = 'L'}) =>
    FuelCatalogType(
      id: id,
      name: name,
      userId: 'owner',
      kind: FuelCatalogKind.liquid,
      unit: unit,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  final catalog = [
    _fuel('d', 'Diesel'),
    _fuel('pd', 'Premium Diesel'),
    _fuel('p', '95 Octane gasoline (petrol)'),
  ];
  ReceiptDraft parse(String text) =>
      ReceiptParser().parse(text, catalog: catalog);

  test('English POS separates grade, volume, rate, paid total and change', () {
    final receipt = parse('''
RIVER FUEL
Date: 28/12/2026 10:20
Pump 03
Product: Diesel
Volume: 20.00 L
Unit Price: 2,850/L
Odometer: 45,672 km
Subtotal 55,000
Tax 2,000
TOTAL MMK 57,000
CASH 60,000
CHANGE 3,000''');
    expect(receipt.kind, ReceiptKind.refuel);
    expect(receipt.fuelTypeId, 'd');
    expect(receipt.amount, '20.00');
    expect(receipt.unit, 'L');
    expect(receipt.unitPrice, '2850');
    expect(receipt.cost, '57000');
    expect(receipt.merchant, 'RIVER FUEL');
    expect(receipt.date, DateTime(2026, 12, 28));
    expect(receipt.odometer, '45672');
    expect(receipt.odometerUnit, 'km');
    expect(receipt.tax, '2000');
    expect(receipt.items, isEmpty);
    expect(receipt.issues, isEmpty);
  });

  test('distinguishes POS amount due from the labeled volume', () {
    final draft = parse(
      '28-DEC-2026\nDiesel\nVolume (L): 12.50\nAmount: Ks 35,625',
    );
    expect(draft.date, DateTime(2026, 12, 28));
    expect(draft.amount, '12.50');
    expect(draft.cost, '35625');
    expect(draft.kind, ReceiptKind.refuel);
    expect(parse('Total -250').cost, isNull);
    expect(parse('Amount 20').cost, isNull);
  });

  test('maps RON alias and preserves six-place price', () {
    final receipt = parse('RON 95 11.321 L @ 2.123456\nAmount paid 24.04');
    expect(receipt.fuelTypeId, 'p');
    expect(receipt.amount, '11.321');
    expect(receipt.unitPrice, '2.123456');
    expect(receipt.cost, '24.04');
    expect(receipt.tax, isNull);
  });

  test('distinguishes premium diesel and avoids a conflicting unit', () {
    final receipt = parse('PREMIUM DIESEL\n3.00 gal\nTOTAL 17.00');
    expect(receipt.fuelTypeId, 'pd');
    expect(receipt.kind, ReceiptKind.unknown);
    expect(receipt.issues, contains('amount'));
  });

  test('requires choice for colliding grade aliases', () {
    final receipt = ReceiptParser().parse(
      'RON95\n4 L',
      catalog: [...catalog, _fuel('second', 'Octane 95')],
    );
    expect(receipt.kind, ReceiptKind.unknown);
    expect(receipt.issues, contains('fuelTypeId'));
    expect(receipt.fuelTypeId, isNull);
  });

  test('custom label must resolve to an existing liquid catalog entry', () {
    final receipt = ReceiptParser().parse(
      'Fuel type: Super Plus\n12.5 L',
      catalog: [_fuel('super', 'Super Plus')],
    );
    expect(receipt.fuelTypeId, 'super');
    expect(receipt.kind, ReceiptKind.refuel);
  });

  test('flags a mixed basket and preserves individual item price', () {
    final receipt = parse('Diesel\n2 L\nWater 2 @ 1.50 3.00\nTotal 9.00');
    expect(receipt.items.single.unitPrice, '1.50');
    expect(receipt.unitPrice, isNull);
    expect(receipt.issues, contains('cost'));
  });

  test('rejects competing values and ambiguous date', () {
    final receipt = parse(
      'Diesel\n3 L\n7 L\nTotal 28\nTotal 29\nDate 03/04/2026',
    );
    expect(receipt.amount, isNull);
    expect(receipt.cost, isNull);
    expect(receipt.date, isNull);
    expect(receipt.issues.keys, containsAll(['date', 'amount', 'cost']));
    expect(receipt.kind, ReceiptKind.unknown);
  });

  test('service invoice preserves job details and mileage', () {
    final receipt = parse('''
West Garage
Service invoice
2026-11-17
Mileage 30120 miles
Oil change 45.00
Brake pads 2 x 17.50 35.00
VAT 5% 4.00
Grand total 84.00''');
    expect(receipt.kind, ReceiptKind.service);
    expect(receipt.merchant, 'West Garage');
    expect(receipt.date, DateTime(2026, 11, 17));
    expect(receipt.odometerUnit, 'mi');
    expect(receipt.items, [
      (
        description: 'Oil change',
        quantity: null,
        unitPrice: null,
        total: '45.00',
      ),
      (
        description: 'Brake pads',
        quantity: '2',
        unitPrice: '17.50',
        total: '35.00',
      ),
    ]);
    expect(receipt.tax, '4.00');
    expect(receipt.cost, '84.00');
  });

  test('parking expense can suggest category without fuel data', () {
    final receipt = parse('Downtown Parking\nParking fee 4,50\nTotal 4,50');
    expect(receipt.kind, ReceiptKind.expense);
    expect(receipt.expenseCategory, ExpenseCategory.parking);
    expect(receipt.cost, '4.50');
    expect(receipt.items.single.description, 'Parking fee');
    expect(receipt.amount, isNull);
  });

  test('unreadable and non-fuel receipts never imply refueling', () {
    for (final text in [
      '',
      'Total 12000',
      'Diesel\nCash 500',
      'Shop\nWater 5 L\nTotal 8',
      'Diesel oil 5 L\nTotal 100',
      'Diesel\nO5 L',
      'Diesel\n2O.OO L\nTotal 6O.OO',
    ]) {
      expect(parse(text).kind, ReceiptKind.unknown, reason: text);
    }
  });
}
