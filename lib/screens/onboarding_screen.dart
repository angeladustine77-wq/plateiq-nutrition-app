import 'package:material_ui/material_ui.dart';

import '../models/nutrition_plan.dart';
import '../models/user_profile.dart';
import '../services/nutrition_calculator.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.initialProfile,
    required this.onFinished,
  });

  final UserProfile initialProfile;
  final void Function(UserProfile profile) onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 7;

  int _step = 0;
  late UserProfile _draft;
  bool _buildingPlan = false;
  NutritionPlan? _computedPlan;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialProfile;
  }

  void _next() async {
    if (_step == 5) {
      setState(() {
        _step = 6;
        _buildingPlan = true;
        _computedPlan = NutritionCalculator.calculate(_draft);
      });
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      setState(() => _buildingPlan = false);
      return;
    }
    if (_step < _totalSteps - 1) {
      setState(() => _step += 1);
    } else {
      widget.onFinished(_draft);
    }
  }

  void _back() {
    if (_step > 0 && !_buildingPlan) {
      setState(() => _step -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_step + 1) / _totalSteps;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with Back + Progress
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 4),
              child: Row(
                children: [
                  if (_step > 0 && !_buildingPlan)
                    IconButton(
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.textPrimary,
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_step + 1}/$_totalSteps',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: SingleChildScrollView(
                  key: ValueKey('step_${_step}_$_buildingPlan'),
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: _buildStepBody(),
                ),
              ),
            ),

            if (!_buildingPlan)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    _step == 6 ? 'Unlock My Custom Plan' : 'Continue',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepBody() {
    if (_step == 6 && _buildingPlan) {
      return _buildCalculatingView();
    }
    return switch (_step) {
      0 => _buildWelcomeGoalStep(),
      1 => _buildBodyBasicsStep(),
      2 => _buildTargetWeightStep(),
      3 => _buildActivityStep(),
      4 => _buildDietStyleStep(),
      5 => _buildBarrierStep(),
      _ => _buildPlanRevealStep(),
    };
  }

  Widget _buildHeader(String eyebrow, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            eyebrow.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 15,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildWelcomeGoalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'PlateIQ · Personalized Setup',
          'What is your main goal right now?',
          'We calibrate your daily calories, protein floor, and meal insights to match your body and schedule.',
        ),
        ...GoalType.values.map((goal) {
          final selected = _draft.goal == goal;
          final icon = switch (goal) {
            GoalType.loseFat => Icons.local_fire_department_rounded,
            GoalType.maintain => Icons.balance_rounded,
            GoalType.buildMuscle => Icons.fitness_center_rounded,
          };
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SelectTile(
              title: goal.label,
              subtitle: goal.subtitle,
              icon: icon,
              selected: selected,
              onTap: () => setState(() => _draft = _draft.copyWith(goal: goal)),
            ),
          );
        }),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            children: [
              Icon(Icons.verified_user_rounded,
                  color: AppColors.primary, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Grounded in the Mifflin-St Jeor metabolic equation. Private by design.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBodyBasicsStep() {
    final imperial = _draft.useImperial;
    final heightDisplay = imperial
        ? '${(_draft.heightCm / 30.48).floor()}\'${((_draft.heightCm / 2.54) % 12).round()}"'
        : '${_draft.heightCm.round()} cm';
    final weightDisplay =
        '${_draft.currentWeightDisplay.round()} ${_draft.weightUnit}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'Your Baseline',
          'Tell us about yourself',
          'Used strictly to calculate your basal metabolic rate and hydration baseline.',
        ),
        Row(
          children: [
            Expanded(
              child: _PillChoice(
                label: 'Male',
                selected: _draft.sex == BiologicalSex.male,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(sex: BiologicalSex.male),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PillChoice(
                label: 'Female',
                selected: _draft.sex == BiologicalSex.female,
                onTap: () => setState(
                  () => _draft = _draft.copyWith(sex: BiologicalSex.female),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ChoiceChip(
              label: const Text('lb / ft'),
              selected: imperial,
              onSelected: (_) =>
                  setState(() => _draft = _draft.copyWith(useImperial: true)),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('kg / cm'),
              selected: !imperial,
              onSelected: (_) =>
                  setState(() => _draft = _draft.copyWith(useImperial: false)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SliderCard(
          label: 'Age',
          valueLabel: '${_draft.age} yrs',
          value: _draft.age.toDouble(),
          min: 18,
          max: 80,
          onChanged: (v) =>
              setState(() => _draft = _draft.copyWith(age: v.round())),
        ),
        const SizedBox(height: 12),
        _SliderCard(
          label: 'Height',
          valueLabel: heightDisplay,
          value: _draft.heightCm,
          min: 140,
          max: 210,
          onChanged: (v) =>
              setState(() => _draft = _draft.copyWith(heightCm: v)),
        ),
        const SizedBox(height: 12),
        _SliderCard(
          label: 'Current Weight',
          valueLabel: weightDisplay,
          value: _draft.currentWeightKg,
          min: 42,
          max: 160,
          onChanged: (v) {
            final newTarget = _draft.goal == GoalType.loseFat
                ? (v - 6).clamp(40.0, 150.0)
                : _draft.goal == GoalType.buildMuscle
                    ? (v + 5).clamp(45.0, 165.0)
                    : v;
            setState(
              () => _draft = _draft.copyWith(
                currentWeightKg: v,
                targetWeightKg: newTarget,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTargetWeightStep() {
    final unit = _draft.weightUnit;
    final diffDisplay =
        (_draft.targetWeightDisplay - _draft.currentWeightDisplay).abs().round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'Your Target',
          'Set a realistic finish line',
          'Smooth, steady targets keep your metabolism happy and prevent rebound.',
        ),
        _SliderCard(
          label: 'Target Weight',
          valueLabel: '${_draft.targetWeightDisplay.round()} $unit',
          value: _draft.targetWeightKg.clamp(40, 160),
          min: 40,
          max: 160,
          onChanged: (v) =>
              setState(() => _draft = _draft.copyWith(targetWeightKg: v)),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            _draft.goal == GoalType.maintain
                ? 'Maintenance goal · stay steady around ${_draft.currentWeightDisplay.round()} $unit'
                : 'Change from current: $diffDisplay $unit',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(height: 22),
        if (_draft.goal != GoalType.maintain) ...[
          const Text(
            'Weekly pace',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...WeightPace.values.map((pace) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SelectTile(
                title: pace.label,
                subtitle: pace.subtitle,
                icon: pace == WeightPace.balanced
                    ? Icons.star_rounded
                    : Icons.speed_rounded,
                selected: _draft.pace == pace,
                onTap: () =>
                    setState(() => _draft = _draft.copyWith(pace: pace)),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildActivityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'Daily Energy',
          'How active is your typical week?',
          'Honest activity calibration prevents under-eating or stalled progress.',
        ),
        ...ActivityLevel.values.map((level) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SelectTile(
              title: level.label,
              subtitle: level.detail,
              icon: Icons.directions_run_rounded,
              selected: _draft.activityLevel == level,
              onTap: () =>
                  setState(() => _draft = _draft.copyWith(activityLevel: level)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDietStyleStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'Food Preference',
          'Pick your macro style',
          'You can switch styles anytime — PlateIQ adapts your daily targets instantly.',
        ),
        ...DietStyle.values.map((style) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SelectTile(
              title: style.label,
              subtitle: style.description,
              icon: Icons.restaurant_rounded,
              selected: _draft.dietStyle == style,
              onTap: () =>
                  setState(() => _draft = _draft.copyWith(dietStyle: style)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBarrierStep() {
    const barriers = [
      ('Consistency on busy days', Icons.schedule_rounded),
      ('Hitting enough protein', Icons.bolt_rounded),
      ('Late-night cravings', Icons.nightlight_round),
      ('Guessing restaurant portions', Icons.photo_camera_rounded),
      ('Slow manual food logging', Icons.edit_note_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'Coaching Focus',
          'What usually gets in the way?',
          'We tune your daily reminders and AI meal scanner nudges around this.',
        ),
        ...barriers.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _SelectTile(
              title: item.$1,
              subtitle: 'Tailored daily tips enabled',
              icon: item.$2,
              selected: _draft.biggestBarrier == item.$1,
              onTap: () => setState(
                () => _draft = _draft.copyWith(biggestBarrier: item.$1),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCalculatingView() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Column(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: CircularProgressIndicator(
              strokeWidth: 5,
              color: AppColors.primary,
              backgroundColor: AppColors.primarySoft,
            ),
          ),
          SizedBox(height: 28),
          Text(
            'Building your PlateIQ plan...',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Calculating BMR, protein floor, fiber target,\nand adaptive weekly pacing',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanRevealStep() {
    final plan = _computedPlan ?? NutritionCalculator.calculate(_draft);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final dateStr =
        '${months[plan.projectedDate.month - 1]} ${plan.projectedDate.day}, ${plan.projectedDate.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(
          'Plan Ready',
          'Your personalized nutrition blueprint',
          _draft.goal == GoalType.maintain
              ? 'Built for high daily energy and effortless consistency.'
              : 'At your selected pace, you can reach ${_draft.targetWeightDisplay.round()} ${_draft.weightUnit} around $dateStr.',
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DAILY CALORIE TARGET',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF6EE7B7),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${plan.dailyCalories}',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -1.5,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'kcal / day',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFA7F3D0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _MiniTarget('Protein', '${plan.proteinGrams}g',
                      const Color(0xFF818CF8)),
                  _MiniTarget(
                      'Carbs', '${plan.carbsGrams}g', const Color(0xFFFBBF24)),
                  _MiniTarget(
                      'Fat', '${plan.fatGrams}g', const Color(0xFFFB7185)),
                  _MiniTarget(
                    'Water',
                    '${(plan.waterMl / 1000).toStringAsFixed(1)}L',
                    const Color(0xFF38BDF8),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      size: 18, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'How PlateIQ beats your barrier',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Focus: ${_draft.biggestBarrier}. ${plan.coachNote}',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectTile extends StatelessWidget {
  const _SelectTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : AppColors.textSecondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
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
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}

class _PillChoice extends StatelessWidget {
  const _PillChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  const _SliderCard({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                valueLabel,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _MiniTarget extends StatelessWidget {
  const _MiniTarget(this.label, this.value, this.dotColor);

  final String label;
  final String value;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9FB5AA),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
