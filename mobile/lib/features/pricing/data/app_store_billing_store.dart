import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import '../domain/play_billing.dart';

class AppleAppStore implements BillingStore {
  AppleAppStore(this._iap);
  final InAppPurchase _iap;
  final _products = <String, ProductDetails>{};
  final _unfinished = <String, int>{};

  static const _channel = MethodChannel('com.dco.dcoMobile/storekit');
  static const _productsById = {
    'autox_lite_monthly': ('lite', 'monthly'),
    'autox_lite_annual': ('lite', 'annual'),
    'autox_standard_monthly': ('standard', 'monthly'),
    'autox_standard_annual': ('standard', 'annual'),
  };

  @override
  Stream<List<BillingEvent>> get events => _iap.purchaseStream.map(
    (purchases) => [
      for (final purchase in purchases)
        if (_productsById.containsKey(purchase.productID)) _event(purchase),
    ],
  );

  BillingEvent _event(PurchaseDetails purchase) {
    final token = purchase.verificationData.serverVerificationData;
    final id = int.tryParse(purchase.purchaseID ?? '');
    if (purchase.pendingCompletePurchase && id != null) _unfinished[token] = id;
    return BillingEvent(
      productId: purchase.productID,
      token: token,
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
    final result = await _iap.queryProductDetails(_productsById.keys.toSet());
    if (result.error != null) throw const BillingFailure('unavailable');
    _products.clear();
    final offers = <BillingOffer>[];
    for (final product in result.productDetails) {
      final mapping = _productsById[product.id];
      if (mapping == null) continue;
      final (plan, period) = mapping;
      final offer = BillingOffer(
        plan: plan,
        period: period,
        price: product.price,
      );
      _products[offer.key] = product;
      offers.add(offer);
    }
    return offers;
  }

  @override
  Future<bool> buy(BillingOffer offer, String accountId) {
    final product = _products[offer.key];
    if (product == null) throw const BillingFailure('unavailable');
    return _iap.buyNonConsumable(
      purchaseParam: Sk2PurchaseParam(
        productDetails: product,
        applicationUserName: accountId,
      ),
    );
  }

  @override
  Future<List<BillingEvent>> restore({required bool interactive}) async {
    final result = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'entitlements',
      interactive,
    );
    final events = <BillingEvent>[];
    for (final row in result ?? const <Map<Object?, Object?>>[]) {
      final productId = row['productId'];
      final jws = row['jws'];
      if (productId is! String ||
          !_productsById.containsKey(productId) ||
          jws is! String ||
          jws.isEmpty) {
        continue;
      }
      final unfinished = row['unfinishedId'];
      final id = unfinished is String ? int.tryParse(unfinished) : null;
      if (id != null) _unfinished[jws] = id;
      events.add(
        BillingEvent(
          productId: productId,
          token: jws,
          status: BillingEventStatus.restored,
        ),
      );
    }
    return events;
  }

  @override
  Future<void> complete(BillingEvent event) async {
    final id = _unfinished[event.token];
    if (id == null) return;
    await SK2Transaction.finish(id);
    _unfinished.remove(event.token);
  }
}
