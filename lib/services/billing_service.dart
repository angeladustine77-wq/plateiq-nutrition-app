import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../models/subscription_models.dart';

/// Production Google Play Billing service built on `in_app_purchase` (Play Billing 9.1.0).
///
/// Automatically falls back to sandbox demo mode when Play Store products
/// are not yet published in Play Console (or on non-Android simulators / web),
/// so every subscription state (Free, 7-day Trial, Active Annual/Monthly, Lifetime)
/// can be verified end-to-end before release.
class BillingService {
  BillingService({
    required this.onEntitlementChanged,
    this.onMessage,
  });

  final ValueChanged<SubscriptionEntitlement> onEntitlementChanged;
  final ValueChanged<String>? onMessage;

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  bool _isStoreAvailable = false;
  bool get isStoreAvailable => _isStoreAvailable;

  final Map<String, ProductDetails> _storeProducts = {};
  List<PlanOption> _plans = PlanOption.defaultCatalog;
  List<PlanOption> get plans => _plans;

  bool get hasLiveProducts => _storeProducts.isNotEmpty;

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _isStoreAvailable = false;
      return;
    }

    try {
      _isStoreAvailable = await _iap.isAvailable();
      if (!_isStoreAvailable) return;

      _purchaseSub = _iap.purchaseStream.listen(
        _handlePurchaseUpdates,
        onError: (Object error) {
          onMessage?.call('Billing error: $error');
        },
      );

      final response =
          await _iap.queryProductDetails(PlayProductIds.allProductIds);
      if (response.productDetails.isNotEmpty) {
        for (final pd in response.productDetails) {
          _storeProducts[pd.id] = pd;
        }
        _plans = _mergeLivePrices(PlanOption.defaultCatalog);
      }
    } catch (_) {
      _isStoreAvailable = false;
    }
  }

  List<PlanOption> _mergeLivePrices(List<PlanOption> base) {
    return base.map((option) {
      final live = _storeProducts[option.productId];
      if (live == null) return option;
      return PlanOption(
        productId: option.productId,
        tier: option.tier,
        title: option.title,
        subtitle: option.subtitle,
        priceLabel: live.price,
        billingPeriodLabel: option.billingPeriodLabel,
        equivalentPerWeek: option.equivalentPerWeek,
        badge: option.badge,
        savingsLabel: option.savingsLabel,
        freeTrialDays: option.freeTrialDays,
        isBestValue: option.isBestValue,
        isOneTime: option.isOneTime,
      );
    }).toList();
  }

  /// Launches Google Play purchase flow if live SKUs exist; otherwise completes
  /// a simulated sandbox purchase so you can test the full post-purchase UX.
  Future<bool> purchasePlan(PlanOption plan, {bool isWinback = false}) async {
    final live = _storeProducts[plan.productId];
    if (_isStoreAvailable && live != null) {
      final param = PurchaseParam(productDetails: live);
      final launched = plan.isOneTime
          ? await _iap.buyNonConsumable(purchaseParam: param)
          : await _iap.buyNonConsumable(purchaseParam: param);
      return launched;
    }

    // Sandbox Demo Mode — mirrors real Google Play entitlement transitions.
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final now = DateTime.now();
    final entitlement = switch (plan.tier) {
      SubscriptionTier.annual => SubscriptionEntitlement(
          status: plan.freeTrialDays > 0 && !isWinback
              ? EntitlementStatus.trial
              : EntitlementStatus.active,
          tier: SubscriptionTier.annual,
          expiresAt: now.add(
            Duration(days: plan.freeTrialDays > 0 && !isWinback ? 7 : 365),
          ),
          isSandboxDemo: true,
        ),
      SubscriptionTier.monthly => SubscriptionEntitlement(
          status: EntitlementStatus.active,
          tier: SubscriptionTier.monthly,
          expiresAt: now.add(const Duration(days: 30)),
          isSandboxDemo: true,
        ),
      SubscriptionTier.weekly => SubscriptionEntitlement(
          status: EntitlementStatus.active,
          tier: SubscriptionTier.weekly,
          expiresAt: now.add(const Duration(days: 7)),
          isSandboxDemo: true,
        ),
      SubscriptionTier.lifetime => const SubscriptionEntitlement(
          status: EntitlementStatus.active,
          tier: SubscriptionTier.lifetime,
          isSandboxDemo: true,
        ),
      SubscriptionTier.none => const SubscriptionEntitlement(),
    };
    onEntitlementChanged(entitlement);
    return true;
  }

  Future<void> restorePurchases() async {
    if (_isStoreAvailable && hasLiveProducts) {
      await _iap.restorePurchases();
      onMessage?.call('Checking Google Play purchase history...');
      return;
    }
    onMessage?.call(
      'Demo mode active: connect Play Console SKUs to restore real purchases.',
    );
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          onMessage?.call('Purchase pending confirmation...');
        case PurchaseStatus.error:
          onMessage?.call(purchase.error?.message ?? 'Purchase failed.');
        case PurchaseStatus.canceled:
          onMessage?.call('Purchase canceled.');
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // NOTE: For production security, verify purchase.verificationData
          // on your backend (Google Play Developer API / RevenueCat) before
          // permanently unlocking server-gated features.
          final tier = switch (purchase.productID) {
            PlayProductIds.annualSub => SubscriptionTier.annual,
            PlayProductIds.monthlySub => SubscriptionTier.monthly,
            PlayProductIds.weeklySub => SubscriptionTier.weekly,
            PlayProductIds.lifetimeOtp => SubscriptionTier.lifetime,
            _ => SubscriptionTier.annual,
          };
          onEntitlementChanged(
            SubscriptionEntitlement(
              status: EntitlementStatus.active,
              tier: tier,
              expiresAt: tier == SubscriptionTier.lifetime
                  ? null
                  : DateTime.now().add(
                      Duration(
                        days: tier == SubscriptionTier.annual
                            ? 365
                            : tier == SubscriptionTier.monthly
                                ? 30
                                : 7,
                      ),
                    ),
            ),
          );
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  void dispose() {
    _purchaseSub?.cancel();
  }
}
