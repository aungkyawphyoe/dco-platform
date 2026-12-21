import 'package:dco_mobile/features/pricing/data/play_billing_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final tier in ['lite', 'standard']) {
    test('maps only matching $tier base plans and Play durations', () {
      final product = 'autox_$tier';
      final other = tier == 'lite' ? 'standard' : 'lite';
      final period = GooglePlayStore.billingPeriod;
      expect(period(product, '$tier-monthly', 'P1M'), 'monthly');
      expect(period(product, '$tier-yearly', 'P1Y'), 'annual');
      expect(period(product, '$tier-monthly', 'P1Y'), isNull);
      expect(period(product, '$tier-yearly', 'P1M'), isNull);
      expect(period(product, '$other-yearly', 'P1Y'), isNull);
      expect(period(product, 'autox-lite', 'P1M'), isNull);
      expect(period('unknown', '$tier-monthly', 'P1M'), isNull);
    });
  }
}
