import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/subscription_models.dart';
import '../models/user_profile.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'paywall_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  Future<void> _openPlaySubscriptions() async {
    final uri = Uri.parse(
      'https://play.google.com/store/account/subscriptions?package=com.plateiq.nutrition',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final profile = state.profile;
    final plan = state.plan;
    final ent = state.entitlement;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
          children: [
            const Text(
              'Account & Billing',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const Text(
              'Profile & Plan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Subscription Status Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: ent.isPro ? AppColors.ink : AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: ent.isPro ? Colors.transparent : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        ent.isPro
                            ? Icons.workspace_premium_rounded
                            : Icons.lock_open_rounded,
                        color: ent.isPro
                            ? const Color(0xFF6EE7B7)
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        ent.displayLabel,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: ent.isPro
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ent.isPro
                        ? ent.isSandboxDemo
                            ? 'Sandbox Demo entitlement active. Ready to bind to Play Console SKUs.'
                            : 'Active Google Play subscription. Manage or cancel anytime in Play Store.'
                        : 'Unlock unlimited AI photo scans, smart text parsing & adaptive weekly coaching.',
                    style: TextStyle(
                      fontSize: 13,
                      color: ent.isPro
                          ? const Color(0xFFB5C7BE)
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!ent.isPro)
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<bool>(
                          builder: (_) => PaywallScreen(state: state),
                        ),
                      ),
                      child: const Text('Upgrade to PlateIQ Pro'),
                    )
                  else
                    OutlinedButton(
                      onPressed: _openPlaySubscriptions,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF3A5247)),
                      ),
                      child: const Text('Manage in Google Play'),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Plan Summary
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Blueprint',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow('Goal', profile.goal.label),
                  _InfoRow('Diet Style', profile.dietStyle.label),
                  _InfoRow('Daily Target', '${plan.dailyCalories} kcal'),
                  _InfoRow('Macros',
                      '${plan.proteinGrams}P · ${plan.carbsGrams}C · ${plan.fatGrams}F'),
                  _InfoRow('Hydration',
                      '${(plan.waterMl / 1000).toStringAsFixed(1)} L / day'),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => state.resetOnboarding(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retake Personalization Quiz'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Sandbox QA Tester (super helpful for Play review & developer QA)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.science_outlined,
                          size: 18, color: AppColors.textSecondary),
                      SizedBox(width: 8),
                      Text(
                        'QA Billing State Switcher',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Preview how PlateIQ behaves across Google Play subscription states.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('Free'),
                        onPressed: () => state.setDemoEntitlement(
                          const SubscriptionEntitlement(
                            status: EntitlementStatus.free,
                          ),
                        ),
                      ),
                      ActionChip(
                        label: const Text('7d Trial'),
                        onPressed: () => state.setDemoEntitlement(
                          SubscriptionEntitlement(
                            status: EntitlementStatus.trial,
                            tier: SubscriptionTier.annual,
                            expiresAt:
                                DateTime.now().add(const Duration(days: 7)),
                            isSandboxDemo: true,
                          ),
                        ),
                      ),
                      ActionChip(
                        label: const Text('Annual Pro'),
                        onPressed: () => state.setDemoEntitlement(
                          SubscriptionEntitlement(
                            status: EntitlementStatus.active,
                            tier: SubscriptionTier.annual,
                            expiresAt:
                                DateTime.now().add(const Duration(days: 365)),
                            isSandboxDemo: true,
                          ),
                        ),
                      ),
                      ActionChip(
                        label: const Text('Lifetime'),
                        onPressed: () => state.setDemoEntitlement(
                          const SubscriptionEntitlement(
                            status: EntitlementStatus.active,
                            tier: SubscriptionTier.lifetime,
                            isSandboxDemo: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.border),
              ),
              tileColor: AppColors.surface,
              leading: const Icon(Icons.restore_rounded,
                  color: AppColors.primaryDark),
              title: const Text(
                'Restore Google Play Purchases',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              onTap: () => state.billing.restorePurchases(),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
