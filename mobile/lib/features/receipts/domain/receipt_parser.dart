import '../../expenses/domain/entities/expense.dart';
import '../../fuel/domain/entities/fuel_catalog_type.dart';

enum ReceiptKind { refuel, service, expense, unknown }

typedef ReceiptItem = ({
  String description,
  String total,
  String? quantity,
  String? unitPrice,
});

/// Suggestions only. Decimal strings retain printed precision until form validation.
class ReceiptDraft {
  const ReceiptDraft({
    required this.kind,
    required this.items,
    required this.issues,
    this.fuelTypeId,
    this.amount,
    this.unit,
    this.cost,
    this.merchant,
    this.date,
    this.odometer,
    this.odometerUnit,
    this.tax,
    this.unitPrice,
    this.expenseCategory,
  });

  final ReceiptKind kind;
  final String? fuelTypeId, amount, unit, cost, merchant;
  final String? odometer, odometerUnit, tax, unitPrice;
  final DateTime? date;
  final List<ReceiptItem> items;
  final ExpenseCategory? expenseCategory;
  final Map<String, String> issues;
}

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);
const _number = r'\d+(?:[,.]\d+)*';
const _units = r'l(?:tr|itre|iter)?s?|gal(?:lon)?s?';
const _separator = r'\s*[:=]?\s*(?:MMK|Ks\.?|USD|\$)?\s*';

class ReceiptParser {
  static final _total = _pattern(
    r'^(?:grand total|total(?: amount| cost| due| paid| sale)?|amount due|amount paid|amount(?=\s*[:=]?\s*(?:MMK|Ks|USD|\$))|net total|cost|sale total)'
    '$_separator($_number)'
    r'(?:\s*(?:MMK|Ks|USD))?$',
  );
  static final _tax = _pattern(
    r'^(?:sales tax|tax|vat|gst)(?:\s*\d+(?:\.\d+)?%)?'
    '$_separator($_number)'
    r'$',
  );
  static final _volume = _pattern(
    r'(?<![\w.,/+-])'
    '($_number)\\s*($_units)'
    r'\b',
  );
  static final _volumeLabel = _pattern(
    r'^(?:(?:volume|quantity|qty)\s*\()?'
    '($_units)'
    r'\)?\s*[:=]?\s*'
    '($_number)'
    r'$',
  );
  static final _rate = _pattern(
    '(?:unit price|price(?: per |/)(?:$_units)|@)$_separator($_number)'
    '|($_number)\\s*/\\s*(?:$_units)'
    r'\b',
  );
  static final _mileage = _pattern(
    r'\b(?:odo(?:meter)?|mileage)\s*[:=-]?\s*'
    '($_number)'
    r'\s*(km|mi(?:les)?)?\b',
  );
  static final _date = RegExp(
    r'\b(\d{4}|\d{1,2})[-/.](\d{1,2})[-/.](\d{4}|\d{1,2})\b',
  );
  static final _monthDate = _pattern(
    r'\b(\d{1,2})[ /-](Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[ /-](\d{4})\b',
  );
  static final _item = _pattern(
    r'^([a-z][a-z .&/\-]*?)\s+'
    '(?:($_number)\\s*[x@]\\s*($_number)\\s+)?($_number)'
    r'$',
  );
  static final _skip = _pattern(
    r'^(?:sub ?total|total|paid|payment|balance|cash|change|card|tender|discount|receipt|invoice|date|time|pump|transaction|tel|phone|address|order|qty|quantity|amount|price|volume|fuel|tax|vat|gst|litres?|liters?)\b',
  );
  static final _service = _pattern(
    r'\b(?:work ?order|service invoice|auto repair|labou?r|oil change|brake service|wheel alignment)\b',
  );
  static final _categories = {
    ExpenseCategory.parking: _pattern(r'\bparking\b'),
    ExpenseCategory.tolls: _pattern(r'\btolls?\b'),
    ExpenseCategory.insurance: _pattern(r'\binsurance\b'),
    ExpenseCategory.parts: _pattern(r'\b(?:spare|auto) parts\b'),
  };

  ReceiptDraft parse(String text, {required List<FuelCatalogType> catalog}) {
    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((s) => s.trim().replaceAll(RegExp(r'\s+'), ' '))
        .where((s) => s.isNotEmpty)
        .toList();
    final issues = <String, String>{};
    final items = <ReceiptItem>[];
    final fields = <String, Set<String>>{};
    final fuels = <String, FuelCatalogType>{};
    final dates = <DateTime>{};
    String? merchant;

    void add(String key, String? value) {
      if (value != null) (fields[key] ??= {}).add(value);
    }

    String? decimal(String key, String token) {
      if (RegExp(r'^\d+(?:\.\d+)?$').hasMatch(token)) return token;
      if (RegExp(r'^\d{1,3}(?:,\d{3})+(?:\.\d+)?$').hasMatch(token)) {
        if (key == 'amount' && !token.contains('.')) {
          issues[key] = 'Check decimal separator';
        }
        return token.replaceAll(',', '');
      }
      if (RegExp(r'^\d+,\d{1,2}$').hasMatch(token)) {
        return token.replaceAll(',', '.');
      }
      issues[key] = 'Check decimal separator';
      return null;
    }

    for (final line in lines) {
      final total = _total.firstMatch(line);
      final tax = _tax.firstMatch(line);
      final mileage = _mileage.firstMatch(line);
      final date = _date.firstMatch(line);
      final monthDate = _monthDate.firstMatch(line);
      final labelledVolume = _volumeLabel.firstMatch(line);
      final volumes = _volume.allMatches(line);
      final item = _item.firstMatch(line);
      final rates = _rate
          .allMatches(line)
          .where((match) => !match[0]!.startsWith('@') || item?[2] == null);
      final product =
          _fuelName(line) ??
          _pattern(r'^(?:fuel type|grade|product)\s*[:=]\s*(.+)$')
              .firstMatch(line)?[1]
              ?.toLowerCase();
      if (product != null) {
        for (final fuel in catalog.where(
          (f) => f.kind == FuelCatalogKind.liquid,
        )) {
          if (_fuelName(fuel.name) == product ||
              fuel.name.toLowerCase() == product) {
            fuels[fuel.id] = fuel;
          }
        }
        add('product', product);
      }
      if (total != null) add('cost', decimal('cost', total[1]!));
      if (tax != null) add('tax', decimal('tax', tax[1]!));
      if (mileage != null) {
        add('odometer', decimal('odometer', mileage[1]!));
        if (mileage[2] != null) {
          add(
            'odometerUnit',
            mileage[2]!.toLowerCase().startsWith('mi') ? 'mi' : 'km',
          );
        }
      }
      if (date != null) {
        final parsed = _parseDate(date);
        if (parsed == null) {
          issues['date'] = 'Check date order or invalid date';
        } else {
          dates.add(parsed);
        }
      }
      if (monthDate != null) {
        const months = 'janfebmaraprmayjunjulaugsepoctnovdec';
        final month = months.indexOf(monthDate[2]!.toLowerCase()) ~/ 3 + 1;
        final day = int.parse(monthDate[1]!);
        final value = DateTime(int.parse(monthDate[3]!), month, day);
        if (value.day == day) {
          dates.add(value);
        } else {
          issues['date'] = 'Invalid date';
        }
      }
      if (labelledVolume != null) {
        add('amount', decimal('amount', labelledVolume[2]!));
        add(
          'unit',
          labelledVolume[1]!.toLowerCase().startsWith('g') ? 'gal' : 'L',
        );
      }
      for (final volume in volumes) {
        add('amount', decimal('amount', volume[1]!));
        add('unit', volume[2]!.toLowerCase().startsWith('g') ? 'gal' : 'L');
      }
      for (final rate in rates) {
        add('unitPrice', decimal('unitPrice', rate[1] ?? rate[2]!));
      }
      if (total != null ||
          tax != null ||
          mileage != null ||
          date != null ||
          monthDate != null ||
          labelledVolume != null ||
          volumes.isNotEmpty ||
          rates.isNotEmpty ||
          product != null ||
          _skip.hasMatch(line)) {
        continue;
      }

      if (item != null) {
        final price = decimal('items', item[4]!);
        if (price != null) {
          items.add((
            description: item[1]!.trim(),
            quantity: item[2] == null ? null : decimal('items', item[2]!),
            unitPrice: item[3] == null ? null : decimal('items', item[3]!),
            total: price,
          ));
        }
      } else if (line == lines.first &&
          RegExp(r'[A-Za-z]{3}').hasMatch(line) &&
          !_pattern(r'^(?:service invoice|work order|tax invoice|thank you)\b')
              .hasMatch(line)) {
        merchant = line.replaceFirst(
          _pattern(r'^(?:merchant|workshop|station)\s*:\s*'),
          '',
        );
      }
    }

    for (final entry in fields.entries) {
      if (entry.value.length > 1) issues[entry.key] = 'Conflicting values';
    }
    if (dates.length > 1) issues['date'] = 'Multiple dates';
    if (fields.containsKey('odometer') && !fields.containsKey('odometerUnit')) {
      issues['odometerUnit'] = 'Missing mileage unit';
    }
    String? read(String key) => fields[key]?.singleOrNull;
    final fuel = read('product') == null ? null : fuels.values.singleOrNull;
    if (fields.containsKey('product') && fuel == null) {
      issues['fuelTypeId'] = 'Choose fuel grade';
    }
    if (fuel != null && read('unit') != null && fuel.unit != read('unit')) {
      issues['amount'] = 'Volume unit differs from fuel catalog';
    }
    if (fuel != null && items.isNotEmpty && fields.containsKey('cost')) {
      issues['cost'] = 'Check whether the total includes other purchases';
    }
    final categories = _categories.entries
        .where((entry) => entry.value.hasMatch(text))
        .map((entry) => entry.key);
    final service = _service.hasMatch(text);
    final refuel =
        fuel != null &&
        read('amount') != null &&
        read('unit') == fuel.unit &&
        !issues.containsKey('amount') &&
        !RegExp(r'^0+(?:\.0+)?$').hasMatch(read('amount')!);
    final kind = switch ((
      service,
      categories.isNotEmpty,
      fields.containsKey('product'),
    )) {
      (false, false, true) when refuel => ReceiptKind.refuel,
      (true, false, false) => ReceiptKind.service,
      (false, true, false) => ReceiptKind.expense,
      _ => ReceiptKind.unknown,
    };
    return ReceiptDraft(
      kind: kind,
      fuelTypeId: fuel?.id,
      amount: read('amount'),
      unit: read('unit'),
      cost: read('cost'),
      merchant: merchant,
      date: dates.singleOrNull,
      odometer: read('odometer'),
      odometerUnit: read('odometerUnit'),
      tax: read('tax'),
      unitPrice: read('unitPrice'),
      expenseCategory: kind == ReceiptKind.expense
          ? categories.singleOrNull
          : null,
      items: List.unmodifiable(items),
      issues: Map.unmodifiable(issues),
    );
  }

  static String? _fuelName(String line) {
    final value = line.toLowerCase().replaceFirst(
      RegExp(r'^(?:fuel(?: type)?|grade|product|item)\s*[:=-]?\s*'),
      '',
    );
    final match = RegExp(
      r'^(premium diesel|diesel|lpg|cng|(?:ron\s*|octane\s*|petrol\s*)?(?:92|95)(?:\s*(?:octane|ron))?)(?=\s|$)',
    ).firstMatch(value);
    if (match == null) return null;
    final label = match[1]!;
    final rest = value.substring(label.length).trimLeft();
    if (rest.isNotEmpty &&
        RegExp(r'^[a-z]').hasMatch(rest) &&
        !rest.startsWith('gasoline') &&
        !rest.startsWith('petrol')) {
      return null;
    }
    if (RegExp(r'^\d+$').hasMatch(label) &&
        value != label &&
        !_volume.hasMatch(value)) {
      return null;
    }
    return RegExp(r'92|95').firstMatch(label)?[0] ?? label;
  }

  static DateTime? _parseDate(RegExpMatch date) {
    final a = int.parse(date[1]!);
    final b = int.parse(date[2]!);
    final c = int.parse(date[3]!);
    if (date[1]!.length != 4 && date[3]!.length != 4) return null;
    if (a < 100 && a <= 12 && b <= 12 && a != b) return null;
    final (year, month, day) = a >= 100
        ? (a, b, c)
        : b > 12
        ? (c, a, b)
        : (c, b, a);
    final result = DateTime(year, month, day);
    return result.year == year && result.month == month && result.day == day
        ? result
        : null;
  }
}
