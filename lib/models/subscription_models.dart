enum SubscriptionTier { none, weekly, monthly, annual, lifetime }

enum EntitlementStatus { free, trial, active, gracePeriod, expired }

/// Canonical Google Play Console SKU IDs.
/// Create matching products under Play Console -> Monetize -> Products.
class PlayProductIds {
  PlayProductIds._();

  static const String annualSub = 'plateiq_pro_annual';
  static const String monthlySub = 'plateiq_pro_monthly';
  static const String weeklySub = 'plateiq_pro_weekly';
  static const String lifetimeOtp = 'plateiq_pro_lifetime';

  /// Promotional offer base plan / offer ID configured in Play Console.
  static const String annualWinbackOffer = 'winback-first-year-50';

  static const Set<String> allSubscriptionIds = {
    annualSub,
    monthlySub,
    weeklySub,
  };

  static const Set<String> allProductIds = {
    annualSub,
    monthlySub,
    weeklySub,
    lifetimeOtp,
  };
}

class PlanOption {
  const PlanOption({
    required this.productId,
    required this.tier,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.billingPeriodLabel,
    required this.equivalentPerWeek,
    this.badge,
    this.savingsLabel,
    this.freeTrialDays = 0,
    this.isBestValue = false,
    this.isOneTime = false,
  });

  final String productId;
  final SubscriptionTier tier;
  final String title;
  final String subtitle;
  final String priceLabel;
  final String billingPeriodLabel;
  final String equivalentPerWeek;
  final String? badge;
  final String? savingsLabel;
  final int freeTrialDays;
  final bool isBestValue;
  final bool isOneTime;

  static const List<PlanOption> defaultCatalog = [
    PlanOption(
      productId: PlayProductIds.annualSub,
      tier: SubscriptionTier.annual,
      title: 'Annual Pro',
      subtitle: '7-day free trial, then billed yearly',
      priceLabel: '\$39.99',
      billingPeriodLabel: '/ year',
      equivalentPerWeek: '\$0.77 / wk',
      badge: 'BEST VALUE',
      savingsLabel: 'Save 67%',
      freeTrialDays: 7,
      isBestValue: true,
    ),
    PlanOption(
      productId: PlayProductIds.monthlySub,
      tier: SubscriptionTier.monthly,
      title: 'Monthly Pro',
      subtitle: 'Flexible month-to-month access',
      priceLabel: '\$9.99',
      billingPeriodLabel: '/ month',
      equivalentPerWeek: '\$2.31 / wk',
      freeTrialDays: 0,
    ),
    PlanOption(
      productId: PlayProductIds.lifetimeOtp,
      tier: SubscriptionTier.lifetime,
      title: 'Lifetime Founding',
      subtitle: 'One-time payment · all future updates',
      priceLabel: '\$89.99',
      billingPeriodLabel: 'once',
      equivalentPerWeek: 'Pay once',
      badge: 'HYBRID',
      isOneTime: true,
    ),
  ];

  static const PlanOption winbackAnnual = PlanOption(
    productId: PlayProductIds.annualSub,
    tier: SubscriptionTier.annual,
    title: 'First-Year Special',
    subtitle: 'First year 50% off, renews at \$39.99/yr',
    priceLabel: '\$19.99',
    billingPeriodLabel: '/ first year',
    equivalentPerWeek: '\$0.38 / wk',
    badge: 'ONE-TIME OFFER',
    savingsLabel: '50% OFF Y1',
    freeTrialDays: 0,
    isBestValue: true,
  );
}

class SubscriptionEntitlement {
  const SubscriptionEntitlement({
    this.status = EntitlementStatus.free,
    this.tier = SubscriptionTier.none,
    this.expiresAt,
    this.isSandboxDemo = false,
  });

  final EntitlementStatus status;
  final SubscriptionTier tier;
  final DateTime? expiresAt;
  final bool isSandboxDemo;

  bool get isPro =>
      status == EntitlementStatus.trial ||
      status == EntitlementStatus.active ||
      status == EntitlementStatus.gracePeriod;

  String get displayLabel => switch (status) {
        EntitlementStatus.trial => 'Pro Trial Active',
        EntitlementStatus.active =>
          tier == SubscriptionTier.lifetime ? 'Lifetime Pro' : 'PlateIQ Pro',
        EntitlementStatus.gracePeriod => 'Payment Retry Needed',
        EntitlementStatus.expired => 'Subscription Expired',
        EntitlementStatus.free => 'Free Plan',
      };

  Map<String, dynamic> toJson() => {
        'status': status.name,
        'tier': tier.name,
        'expiresAt': expiresAt?.toIso8601String(),
        'isSandboxDemo': isSandboxDemo,
      };

  factory SubscriptionEntitlement.fromJson(Map<String, dynamic> json) {
    return SubscriptionEntitlement(
      status: EntitlementStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => EntitlementStatus.free,
      ),
      tier: SubscriptionTier.values.firstWhere(
        (e) => e.name == json['tier'],
        orElse: () => SubscriptionTier.none,
      ),
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'] as String)
          : null,
      isSandboxDemo: (json['isSandboxDemo'] as bool?) ?? false,
    );
  }
}
