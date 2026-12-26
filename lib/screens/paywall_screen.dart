import 'package:material_ui/material_ui.dart';

import '../models/subscription_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/plan_card.dart';

/// High-converting, Play-Store-compliant subscription paywall.
///
/// Conversion architecture based on 2026 RevenueCat & Adapty Health & Fitness data:
/// 1. Personalized Day-0 hook anchored to the user's calculated calorie target.
/// 2. Pre-selected Annual Pro with 7-day free trial (61-67% category revenue share).
/// 3. Transparent trial reminder timeline (builds trust, reduces Day-0 cancellations).
/// 4. Hybrid monetization fallback (Lifetime Founding one-time option).
/// 5. Single Play-compliant Day-0 winback offer sheet on first dismiss.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({
    super.key,
    required this.state,
    this.isFromOnboarding = false,
    this.onClose,
  });

  final AppState state;
  final bool isFromOnboarding;
  final VoidCallback? onClose;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  late PlanOption _selectedPlan;
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _selectedPlan = widget.state.billing.plans.first;
  }

  Future<void> _subscribe({PlanOption? overridePlan, bool isWinback = false}) async {
    final target = overridePlan ?? _selectedPlan;
    setState(() => _processing = true);
    final ok = await widget.state.billing.purchasePlan(
      target,
      isWinback: isWinback,
    );
    if (!mounted) return;
    setState(() => _processing = false);
    if (ok && widget.state.isPro) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.ink,
          content: Text(
            target.freeTrialDays > 0 && !isWinback
                ? '7-day Pro trial unlocked! Enjoy PlateIQ Pro.'
                : 'Welcome to PlateIQ Pro!',
          ),
        ),
      );
      widget.onClose?.call();
      if (widget.onClose == null && Navigator.canPop(context)) {
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _handleDismiss() async {
    if (widget.isFromOnboarding &&
        !widget.state.hasSeenWinback &&
        !widget.state.isPro) {
      await widget.state.markWinbackSeen();
      if (!mounted) return;
      final accepted = await _showWinbackOfferSheet();
      if (!mounted || accepted == true) return;
    }
    widget.onClose?.call();
    if (widget.onClose == null && Navigator.canPop(context)) {
      Navigator.pop(context, false);
    }
  }

  Future<bool?> _showWinbackOfferSheet() {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderStrong,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Text(
                'WELCOME OFFER · 50% OFF FIRST YEAR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Start strong for \$0.38/week',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Get a full year of PlateIQ Pro — AI meal photo scans, smart voice/text parsing, and adaptive weekly check-ins — for \$19.99 your first year (then \$39.99/yr, cancel anytime).',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx, true);
                await _subscribe(
                  overridePlan: PlanOption.winbackAnnual,
                  isWinback: true,
                );
              },
              child: const Text('Claim \$19.99 First-Year Offer'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'No thanks, continue with free limit',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plans = widget.state.billing.plans;
    final plan = widget.state.plan;
    final ctaLabel = _selectedPlan.freeTrialDays > 0
        ? 'Start ${_selectedPlan.freeTrialDays}-Day Free Trial'
        : _selectedPlan.isOneTime
            ? 'Unlock Lifetime for ${_selectedPlan.priceLabel}'
            : 'Continue for ${_selectedPlan.priceLabel}/mo';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header close + restore
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => widget.state.billing.restorePurchases(),
                    child: const Text(
                      'Restore',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (!widget.state.billing.hasLiveProducts)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'SANDBOX BILLING',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  IconButton(
                    onPressed: _handleDismiss,
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero pill + headline
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'YOUR ${plan.dailyCalories} KCAL PLAN IS READY',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Make hitting your goal feel effortless.',
                      style: TextStyle(
                        fontSize: 27,
                        height: 1.12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.7,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Feature list
                    const _FeatureRow(
                      icon: Icons.camera_alt_rounded,
                      title: 'Unlimited AI Meal Photo Scans',
                      subtitle: 'Snap any plate for instant calories & macros',
                    ),
                    const _FeatureRow(
                      icon: Icons.bolt_rounded,
                      title: 'Smart Text Meal Parser',
                      subtitle: 'Type "2 eggs, avo toast, latte" — logged in 2 sec',
                    ),
                    const _FeatureRow(
                      icon: Icons.show_chart_rounded,
                      title: 'Adaptive Weekly Check-Ins',
                      subtitle: 'Smoothed trendline adjusts targets automatically',
                    ),
                    const _FeatureRow(
                      icon: Icons.water_drop_rounded,
                      title: 'Protein, Fiber & Hydration Coaching',
                      subtitle: 'Daily habits designed to eliminate churn & guesswork',
                    ),

                    const SizedBox(height: 14),

                    // Trial transparency timeline (proven trust builder)
                    if (_selectedPlan.freeTrialDays > 0) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How your 7-day free trial works',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 10),
                            _TimelineStep(
                              icon: Icons.lock_open_rounded,
                              label: 'Today',
                              detail: 'Full PlateIQ Pro access unlocked — \$0.00 due',
                              active: true,
                            ),
                            _TimelineStep(
                              icon: Icons.notifications_active_outlined,
                              label: 'Day 5',
                              detail: 'Friendly reminder before your trial wraps up',
                            ),
                            _TimelineStep(
                              icon: Icons.verified_rounded,
                              label: 'Day 7',
                              detail: 'Renews yearly at \$39.99 unless canceled in Play',
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Plan cards
                    ...plans.map(
                      (option) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: PlanCard(
                          plan: option,
                          selected: _selectedPlan.productId == option.productId,
                          onTap: () => setState(() => _selectedPlan = option),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky bottom CTA + Google Play billing disclosure
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: _processing ? null : () => _subscribe(),
                    child: _processing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(ctaLabel),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedPlan.isOneTime
                        ? 'One-time purchase via Google Play. No recurring charge.'
                        : 'Payment charged to Google Play account. Subscriptions auto-renew unless canceled at least 24h before renewal in Play Store → Subscriptions.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.icon,
    required this.label,
    required this.detail,
    this.active = false,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String detail;
  final bool active;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: active ? AppColors.primary : AppColors.textMuted,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 46,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: active ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              detail,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
