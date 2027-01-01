import 'package:dco_mobile/core/units/mileage_format.dart';
import 'package:dco_mobile/core/units/mileage_unit.dart';

import 'receipt_parser.dart';

extension ReceiptFormValues on ReceiptDraft {
  String mileageInput(MileageUnit unit) {
    final reading = double.tryParse(odometer ?? '');
    if (reading == null || !reading.isFinite || reading < 0) return '';
    return switch (odometerUnit) {
      'km' => reading.round().toString(),
      'mi' => MileageFormat.input(reading, unit),
      _ => '',
    };
  }
}
