import 'package:material_ui/material_ui.dart';

import '../services/app_state.dart';
import '../services/nutrition_calculator.dart';
import '../theme/app_theme.dart';
import '../widgets/trend_chart.dart';
import 'paywall_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final profile = state.profile;
    final weights = state.weights;
    final unit = profile.weightUnit;
    final factor = profile.useImperial ? 2.20462 : 1.0;

    final startDisplay =
        weights.isNotEmpty ? weights.first.weightKg * factor : profile.currentWeightDisplay;
    final currentDisplay =
        weights.isNotEmpty ? weights.last.weightKg * factor : profile.currentWeightDisplay;
    final changeDisplay = currentDisplay - startDisplay;
    final deltaCheckIn = NutritionCalculator.weeklyAdaptiveCheckInDelta(
      profile: profile,
      entries: weights,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analytics',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      'Weight & Trends',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: () => _showLogWeightSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Log'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Summary KPI Row
            Row(
              children: [
                _KpiCard(
                  label: 'Current',
                  value: '${currentDisplay.toStringAsFixed(1)} $unit',
                ),
                const SizedBox(width: 10),
                _KpiCard(
                  label: 'Change',
                  value:
                      '${changeDisplay >= 0 ? '+' : ''}${changeDisplay.toStringAsFixed(1)} $unit',
                  valueColor: changeDisplay <= 0
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                ),
                const SizedBox(width: 10),
                _KpiCard(
                  label: 'Target',
                  value: '${profile.targetWeightDisplay.toStringAsFixed(1)} $unit',
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Trendline Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Smoothed Trendline',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'EMA · 7-day noise filter',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  WeightTrendChart(
                    entries: weights,
                    targetKg: profile.targetWeightKg,
                    useImperial: profile.useImperial,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Adaptive Weekly Coaching Check-In
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: state.isPro ? AppColors.primarySoft : AppColors.ink,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: state.isPro
                      ? AppColors.primaryBorder
                      : Colors.transparent,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_graph_rounded,
                        size: 20,
                        color: state.isPro
                            ? AppColors.primaryDark
                            : const Color(0xFF6EE7B7),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Adaptive Weekly Check-In',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: state.isPro
                              ? AppColors.textPrimary
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.isPro
                        ? deltaCheckIn == 0
                            ? 'Your smoothed trend is right on pace! Keep targeting ${state.plan.dailyCalories} kcal and ${state.plan.proteinGrams}g protein.'
                            : 'Based on your recent trend, consider adjusting by ${deltaCheckIn > 0 ? '+$deltaCheckIn' : '$deltaCheckIn'} kcal/day next week.'
                        : 'Unlock automatic weekly calorie adjustments driven by your smoothed trend weight — just like a 1-on-1 nutrition coach.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: state.isPro
                          ? AppColors.textSecondary
                          : const Color(0xFFCBDAD3),
                    ),
                  ),
                  if (!state.isPro) ...[
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<bool>(
                          builder: (_) => PaywallScreen(state: state),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBright,
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      child: const Text('Unlock Pro Check-Ins'),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Habit consistency card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.carbsSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.carbs,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.currentStreakDays}-Day Logging Streak',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Users who log 4+ days/week hit goals 2.4× faster.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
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

  void _showLogWeightSheet(BuildContext context) {
    final unit = state.profile.weightUnit;
    final initial = state.profile.currentWeightDisplay;
    final controller =
        TextEditingController(text: initial.toStringAsFixed(1));

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          20,
          24,
          24 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Log Today\'s Weight ($unit)',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(suffixText: unit),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final val = double.tryParse(controller.text.trim());
                if (val != null && val > 25 && val < 450) {
                  final kg = state.profile.useImperial ? val / 2.20462 : val;
                  await state.logWeight(kg);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Weigh-In'),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: valueColor ?? AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
