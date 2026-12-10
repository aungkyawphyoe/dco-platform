import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/play_billing.dart';

class PlayBillingState {
  const PlayBillingState({
    this.supported = false,
    this.loading = false,
    this.busy = false,
    this.canPurchase = false,
    this.offers = const [],
    this.message,
  });
  final bool supported, loading, busy, canPurchase;
  final List<BillingOffer> offers;
  final String? message;
  BillingOffer? offer(String plan, bool annual) => offers
      .where(
        (o) => o.plan == plan && o.period == (annual ? 'annual' : 'monthly'),
      )
      .firstOrNull;
}

/// App-scoped listener: checkout survives route changes and restores on launch/resume.
/// Only a verified, signed server license changes the local gate.
class PlayBillingController extends StateNotifier<PlayBillingState> {
  PlayBillingController({
    required BillingStore? store,
    bool? supported,
    String? initialMessage,
    required this.backend,
    required this.refreshEntitlements,
    required this.isCurrentAccount,
    this.onPending,
  }) : _store = store,
       super(
         PlayBillingState(
           supported: supported ?? store != null,
           loading: store != null,
           message: initialMessage,
         ),
       ) {
    if (store != null) {
      _listener = store.events.listen((events) {
        _queue = _queue
            .then((_) async {
              await _handle(events);
            })
            .catchError((Object _) {
              _update(message: 'verification_pending', busy: false);
            });
      }, onError: (Object _) => _update(message: 'unavailable', busy: false));
      unawaited(reload());
    }
  }
  final BillingStore? _store;
  final BillingBackend? backend;
  final Future<bool> Function() refreshEntitlements;
  final bool Function() isCurrentAccount;
  final Future<void> Function()? onPending;
  StreamSubscription<List<BillingEvent>>? _listener;
  Future<void> _queue = Future.value();
  bool _reloading = false;
  bool _restoring = false;
  bool get _active => mounted && isCurrentAccount();
  void _update({
    bool? loading,
    bool? busy,
    bool? canPurchase,
    List<BillingOffer>? offers,
    String? message,
  }) {
    if (!_active) return;
    state = PlayBillingState(
      supported: state.supported,
      loading: loading ?? state.loading,
      busy: _restoring || (busy ?? state.busy),
      canPurchase: canPurchase ?? state.canPurchase,
      offers: offers ?? state.offers,
      message: message,
    );
  }

  Future<void> reload() async {
    if (_store == null || !_active || _reloading) return;
    _reloading = true;
    _update(loading: true);
    try {
      final eligibility = await backend!.eligibility();
      if (!_active) return;
      if (!await _store.available()) {
        _update(
          loading: false,
          canPurchase: false,
          offers: [],
          message: 'unavailable',
        );
        return;
      }
      if (!eligibility.enabled) {
        _update(
          loading: false,
          canPurchase: false,
          offers: [],
          message: 'unavailable',
        );
        // A sales kill switch must not stop restoring already-paid purchases.
        await _restoreBatch(interactive: false);
        return;
      }
      final offers = await _store.offers();
      if (!_active) return;
      await _restoreBatch(interactive: false);
      if (!_active) return;
      final latest = await backend!.eligibility();
      final recentMessage = state.message;
      _update(
        loading: false,
        offers: offers,
        canPurchase:
            latest.canPurchase && !latest.pending && recentMessage != 'pending',
        message: latest.pending ? 'pending' : recentMessage,
      );
    } catch (_) {
      _update(loading: false, canPurchase: false, message: 'unavailable');
    } finally {
      _reloading = false;
    }
  }

  Future<void> buy(BillingOffer offer) async {
    if (!_active || _store == null || state.busy || !state.canPurchase) return;
    _update(busy: true);
    try {
      // Check account eligibility again immediately before opening checkout.
      final eligibility = await backend!.eligibility();
      if (!_active) return;
      if (!eligibility.enabled ||
          !eligibility.canPurchase ||
          eligibility.pending) {
        _update(
          busy: false,
          canPurchase: false,
          message: eligibility.pending ? 'pending' : 'ineligible',
        );
        return;
      }
      if (!await _store.buy(offer, eligibility.accountId)) {
        _update(busy: false, message: 'canceled');
      }
    } catch (_) {
      _update(busy: false, message: 'unavailable');
    }
  }

  Future<void> restore() async {
    if (!_active || _store == null || state.busy) return;
    _restoring = true;
    _update(message: 'restoring');
    String? outcome;
    try {
      outcome = await _restoreBatch(interactive: true);
      if (outcome == null &&
          _active &&
          (await backend!.eligibility()).pending) {
        outcome = 'pending';
      }
    } catch (_) {
      outcome = 'verification_pending';
    } finally {
      _restoring = false;
      _update(busy: false, message: outcome ?? 'restore_empty');
    }
  }

  Future<String?> _restoreBatch({required bool interactive}) async {
    final events = await _store!.restore(interactive: interactive);
    String? outcome;
    _queue = _queue
        .then((_) async {
          outcome = await _handle(events);
        })
        .catchError((Object _) {
          outcome = 'verification_pending';
        });
    await _queue;
    return outcome;
  }

  Future<String?> _handle(List<BillingEvent> events) async {
    const outcomes = [
      'success',
      'license_pending',
      'pending',
      'verification_pending',
      'purchase_account_mismatch',
      'unavailable',
      'inactive',
      'canceled',
    ];
    String? outcome;
    for (final event in events) {
      if (!_active) return null;
      final result = await _handleEvent(event);
      if (result != null &&
          (outcome == null ||
              !outcomes.contains(outcome) ||
              (outcomes.contains(result) &&
                  outcomes.indexOf(result) < outcomes.indexOf(outcome)))) {
        outcome = result;
      }
    }
    return outcome;
  }

  Future<String?> _handleEvent(BillingEvent event) async {
    if (!_active) return null;
    switch (event.status) {
      case BillingEventStatus.pending:
        _update(busy: false, canPurchase: false, message: 'pending');
        await onPending?.call();
        return 'pending';
      case BillingEventStatus.canceled:
        _update(busy: false, message: 'canceled');
        return 'canceled';
      case BillingEventStatus.error:
        _update(busy: false, message: 'unavailable');
        return 'unavailable';
      case BillingEventStatus.purchased:
      case BillingEventStatus.restored:
        _update(busy: true, canPurchase: false, message: 'verifying');
        try {
          final result = await backend!.verify(event.token);
          if (!_active) return null;
          // Backend acknowledges after persisting entitlement; never complete a rejected purchase.
          if (result.acknowledged) await _store!.complete(event);
          if (!_active) return null;
          final unlocked = await refreshEntitlements();
          if (!_active) return null;
          final eligibility = await backend!.eligibility();
          final message = result.entitled
              ? (unlocked ? 'success' : 'license_pending')
              : 'inactive';
          _update(
            busy: false,
            canPurchase: eligibility.canPurchase,
            message: message,
          );
          return message;
        } on BillingFailure catch (error) {
          _update(busy: false, message: error.code);
          return error.code;
        } catch (_) {
          _update(busy: false, message: 'verification_pending');
          return 'verification_pending';
        }
    }
  }

  @override
  void dispose() {
    unawaited(_listener?.cancel());
    super.dispose();
  }
}
