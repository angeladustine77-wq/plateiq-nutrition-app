import 'dart:math' as math;

import '../models/nutrition_plan.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';

/// Science-backed Mifflin-St Jeor TDEE & macro target engine.
class NutritionCalculator {
  NutritionCalculator._();

  static const double _kcalPerKg = 7700.0;

  static NutritionPlan calculate(UserProfile profile) {
    final sexOffset = profile.sex == BiologicalSex.male ? 5.0 : -161.0;
    final bmr = (10.0 * profile.currentWeightKg) +
        (6.25 * profile.heightCm) -
        (5.0 * profile.age) +
        sexOffset;
    final tdee = bmr * profile.activityLevel.multiplier;

    double weeklyDeltaKg = 0;
    int dailyAdjustment = 0;
    if (profile.goal == GoalType.loseFat) {
      weeklyDeltaKg = -profile.pace.kgPerWeek;
      dailyAdjustment = ((weeklyDeltaKg * _kcalPerKg) / 7.0).round();
    } else if (profile.goal == GoalType.buildMuscle) {
      weeklyDeltaKg = math.min(0.45, profile.pace.kgPerWeek * 0.65);
      dailyAdjustment = ((weeklyDeltaKg * _kcalPerKg) / 7.0).round();
    }

    // Enforce safe minimum floors (1200 female / 1450 male).
    final floor = profile.sex == BiologicalSex.female ? 1200 : 1450;
    final rawCalories = (tdee + dailyAdjustment).round();
    final dailyCalories = math.max(floor, math.min(4800, rawCalories));

    // Macro split percentages based on chosen eating style.
    final (pPct, cPct, fPct) = switch (profile.dietStyle) {
      DietStyle.balanced => (0.30, 0.40, 0.30),
      DietStyle.highProtein => (0.38, 0.34, 0.28),
      DietStyle.lowCarb => (0.35, 0.20, 0.45),
      DietStyle.mediterranean => (0.28, 0.42, 0.30),
      DietStyle.plantBased => (0.26, 0.48, 0.26),
    };

    final proteinGrams = ((dailyCalories * pPct) / 4.0).round();
    final fatGrams = ((dailyCalories * fPct) / 9.0).round();
    final remainingCals =
        math.max(0, dailyCalories - (proteinGrams * 4) - (fatGrams * 9));
    final carbsGrams = (remainingCals / 4.0).round();
    final fiberGrams = math.max(24, ((dailyCalories / 1000.0) * 14).round());

    // Hydration: ~33 ml per kg body weight, rounded to 100 ml.
    final waterMl =
        (((profile.currentWeightKg * 33.0) / 100.0).round() * 100)
            .clamp(1800, 4200);

    // Projected goal timeline.
    final weightDiffKg =
        (profile.targetWeightKg - profile.currentWeightKg).abs();
    int weeksToGoal = 0;
    if (profile.goal != GoalType.maintain &&
        weightDiffKg > 0.2 &&
        weeklyDeltaKg.abs() > 0.05) {
      weeksToGoal = (weightDiffKg / weeklyDeltaKg.abs()).ceil().clamp(2, 104);
    }
    final projectedDate = DateTime.now().add(Duration(days: weeksToGoal * 7));

    final coachNote = switch (profile.goal) {
      GoalType.loseFat =>
        'Aim for ${proteinGrams}g protein daily to stay full and protect lean muscle while hitting your target pace.',
      GoalType.buildMuscle =>
        'A controlled ${dailyCalories - tdee.round() > 0 ? '+${dailyCalories - tdee.round()}' : ''} kcal surplus paired with ${proteinGrams}g protein maximizes lean gains.',
      GoalType.maintain =>
        'Steady energy around $dailyCalories kcal keeps performance high while building effortless tracking habits.',
    };

    return NutritionPlan(
      bmr: bmr.round(),
      tdee: tdee.round(),
      dailyCalories: dailyCalories,
      proteinGrams: proteinGrams,
      carbsGrams: carbsGrams,
      fatGrams: fatGrams,
      fiberGrams: fiberGrams,
      waterMl: waterMl,
      weeklyDeltaKg: weeklyDeltaKg,
      projectedDate: projectedDate,
      weeksToGoal: weeksToGoal,
      coachNote: coachNote,
    );
  }

  /// Computes exponentially smoothed trend weights (EMA alpha=0.22) so users
  /// aren't discouraged by normal daily water fluctuations.
  static List<double> smoothWeights(List<WeightEntry> entries) {
    if (entries.isEmpty) return const [];
    final out = <double>[entries.first.weightKg];
    const alpha = 0.28;
    for (var i = 1; i < entries.length; i++) {
      out.add(alpha * entries[i].weightKg + (1 - alpha) * out[i - 1]);
    }
    return out;
  }

  /// Suggests a gentle weekly kcal adjustment based on recent trend vs target.
  static int weeklyAdaptiveCheckInDelta({
    required UserProfile profile,
    required List<WeightEntry> entries,
  }) {
    if (entries.length < 4 || profile.goal == GoalType.maintain) return 0;
    final smoothed = smoothWeights(entries);
    final days = entries.last.date.difference(entries.first.date).inDays;
    if (days < 7) return 0;
    final observedPerWeek =
        ((smoothed.last - smoothed.first) / days) * 7.0;
    final targetPerWeek = profile.goal == GoalType.loseFat
        ? -profile.pace.kgPerWeek
        : math.min(0.45, profile.pace.kgPerWeek * 0.65);
    final errorKgPerWeek = targetPerWeek - observedPerWeek;
    if (errorKgPerWeek.abs() < 0.12) return 0;
    final suggested = ((errorKgPerWeek * _kcalPerKg) / 7.0).round();
    return suggested.clamp(-200, 200);
  }
}
