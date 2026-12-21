import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';

import '../domain/play_billing.dart';

/// Native prices/offer tokens are queried live, never reconstructed from API prices.
class GooglePlayStore implements BillingStore {
  GooglePlayStore(this._iap);
  final InAppPurchase _iap;
  final _products = <String, GooglePlayProductDetails>{};
  final _purchases = <String, PurchaseDetails>{};
  static const products = {'autox_lite': 'lite', 'autox_standard': 'standard'};

  static String? billingPeriod(
    String productId,
    String basePlanId,
    String isoPeriod,
  ) {
    final plan = products[productId];
    if (plan == null) return null;
    if (basePlanId == '$plan-monthly' && isoPeriod == 'P1M') return 'monthly';
    if (basePlanId == '$plan-yearly' && isoPeriod == 'P1Y') return 'annual';
    return null;
  }

  @override
  Stream<List<BillingEvent>> get events => _iap.purchaseStream.map(
    (purchases) => [
      for (final purchase in purchases)
        if (products.containsKey(purchase.productID)) _event(purchase),
    ],
  );
  BillingEvent _event(PurchaseDetails purchase) {
    final token = purchase.verificationData.serverVerificationData;
    _purchases[token] = purchase;
    return BillingEvent(
      token: token,
      productId: purchase.productID,
      status: switch (purchase.status) {
        PurchaseStatus.pending => BillingEventStatus.pending,
        PurchaseStatus.purchased => BillingEventStatus.purchased,
        PurchaseStatus.restored => BillingEventStatus.restored,
        PurchaseStatus.canceled => BillingEventStatus.canceled,
        PurchaseStatus.error => BillingEventStatus.error,
      },
    );
  }

  @override
  Future<bool> available() => _iap.isAvailable();
  @override
  Future<List<BillingOffer>> offers() async {
    final response = await _iap.queryProductDetails(products.keys.toSet());
    if (response.error != null) throw const BillingFailure('unavailable');
    _products.clear();
    final offers = <BillingOffer>[];
    for (final product
        in response.productDetails.whereType<GooglePlayProductDetails>()) {
      final index = product.subscriptionIndex;
      if (index == null) continue;
      final offer = product.productDetails.subscriptionOfferDetails![index];
      // First release sells regular auto-renewing base plans only, not trial/intro offers.
      if (offer.offerId != null || offer.pricingPhases.length != 1) {
        continue;
      }
      final phase = offer.pricingPhases.single;
      final period = billingPeriod(
        product.id,
        offer.basePlanId,
        phase.billingPeriod,
      );
      if (phase.recurrenceMode != RecurrenceMode.infiniteRecurring ||
          period == null) {
        continue;
      }
      final entry = BillingOffer(
        plan: products[product.id]!,
        period: period,
        price: phase.formattedPrice,
      );
      _products[entry.key] = product;
      offers.add(entry);
    }
    return offers;
  }

  @override
  Future<bool> buy(BillingOffer offer, String accountId) {
    final product = _products[offer.key];
    if (product == null) throw const BillingFailure('unavailable');
    return _iap.buyNonConsumable(
      purchaseParam: GooglePlayPurchaseParam(
        productDetails: product,
        applicationUserName: accountId,
        offerToken: product.offerToken,
      ),
    );
  }

  @override
  Future<List<BillingEvent>> restore({required bool interactive}) async {
    final response = await _iap
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (response.error != null) throw const BillingFailure('unavailable');
    return [
      for (final purchase in response.pastPurchases)
        if (products.containsKey(purchase.productID)) _event(purchase),
    ];
  }

  @override
  Future<void> complete(BillingEvent event) async {
    final purchase = _purchases.remove(event.token);
    if (purchase?.pendingCompletePurchase == true) {
      await _iap.completePurchase(purchase!);
    }
  }
}
