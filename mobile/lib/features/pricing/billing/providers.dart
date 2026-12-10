import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/providers.dart';
import '../../../core/gating/providers.dart';
import '../data/app_store_billing_store.dart';
import '../data/play_billing_backend.dart';
import '../data/play_billing_store.dart';
import '../providers.dart';
import 'play_billing_controller.dart';

final playBillingProvider =
    StateNotifierProvider<PlayBillingController, PlayBillingState>((ref) {
      final userId = ref.watch(currentUserIdProvider);
      final keyring = ref.watch(licenseKeyringProvider).valueOrNull ?? [];
      final apple = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
      final supported =
          apple || (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);
      final mock = ref.watch(appConfigProvider).mockAuth;
      final enabled =
          supported &&
          userId != null &&
          ref.watch(authUserProvider.select((u) => u?.role)) != 'org_driver' &&
          !mock;
      final dio = enabled ? ref.watch(dioProvider) : null;
      return PlayBillingController(
        onPending: dio != null && apple
            ? () async {
                await dio.post<void>('/me/apple-billing/pending');
              }
            : null,
        supported: supported,
        initialMessage: supported && mock ? 'mock_auth' : null,
        store: enabled
            ? (apple
                  ? AppleAppStore(InAppPurchase.instance)
                  : GooglePlayStore(InAppPurchase.instance))
            : null,
        backend: dio != null
            ? PlayBillingBackend(
                dio,
                keyring.map((k) => k.kid).toSet(),
                apple: apple,
              )
            : null,
        isCurrentAccount: () => ref.read(currentUserIdProvider) == userId,
        refreshEntitlements: () async {
          await ref.read(pricingRepositoryProvider).refresh();
          if (ref.read(currentUserIdProvider) != userId) return false;
          await ref
              .read(licenseControllerProvider.notifier)
              .refreshIfStale(force: true);
          if (ref.read(currentUserIdProvider) != userId) return false;
          await ref.read(refreshAccountProfileProvider)();
          final plan = ref.read(licenseControllerProvider).valueOrNull?.planId;
          return plan != null && plan != 'free';
        },
      );
    });
