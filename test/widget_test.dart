import 'package:flutter_test/flutter_test.dart';
import 'package:plateiq_nutrition/models/user_profile.dart';
import 'package:plateiq_nutrition/models/weight_entry.dart';
import 'package:plateiq_nutrition/services/meal_parser.dart';
import 'package:plateiq_nutrition/services/nutrition_calculator.dart';

void main() {
  group('NutritionCalculator', () {
    test('calculates sensible fat-loss deficit and macro split', () {
      const profile = UserProfile(
        goal: GoalType.loseFat,
        sex: BiologicalSex.male,
        age: 30,
        heightCm: 178,
        currentWeightKg: 85,
        targetWeightKg: 77,
        activityLevel: ActivityLevel.moderate,
        dietStyle: DietStyle.highProtein,
        pace: WeightPace.balanced,
      );
      final plan = NutritionCalculator.calculate(profile);

      expect(plan.bmr, greaterThan(1650));
      expect(plan.tdee, greaterThan(plan.bmr));
      expect(plan.dailyCalories, lessThan(plan.tdee));
      expect(plan.dailyCalories, greaterThanOrEqualTo(1450));
      expect(plan.proteinGrams, greaterThan(130));
      expect(plan.weeksToGoal, greaterThan(0));
    });

    test('enforces safe calorie floor for female profiles', () {
      const profile = UserProfile(
        goal: GoalType.loseFat,
        sex: BiologicalSex.female,
        age: 38,
        heightCm: 155,
        currentWeightKg: 48,
        targetWeightKg: 44,
        activityLevel: ActivityLevel.sedentary,
        pace: WeightPace.ambitious,
      );
      final plan = NutritionCalculator.calculate(profile);
      expect(plan.dailyCalories, greaterThanOrEqualTo(1200));
    });

    test('smooths fluctuating weight entries', () {
      final base = DateTime(2026, 12, 1);
      final entries = [
        WeightEntry(date: base, weightKg: 82.0),
        WeightEntry(date: base.add(const Duration(days: 1)), weightKg: 83.2),
        WeightEntry(date: base.add(const Duration(days: 2)), weightKg: 81.8),
        WeightEntry(date: base.add(const Duration(days: 3)), weightKg: 81.4),
      ];
      final smoothed = NutritionCalculator.smoothWeights(entries);
      expect(smoothed.length, entries.length);
      expect(smoothed[1], lessThan(83.2));
      expect(smoothed.last, lessThan(smoothed.first));
    });
  });

  group('MealParser', () {
    test('parses multiple foods and scales quantities', () {
      final items = MealParser.parse('2 eggs, avocado toast, and a latte');
      expect(items.length, 3);
      final eggs = items.firstWhere((e) => e.id == 'egg');
      expect(eggs.calories, closeTo(144, 0.5));
      expect(eggs.protein, closeTo(12.6, 0.5));
    });

    test('handles unknown meal with estimated fallback', () {
      final items = MealParser.parse('grandmas special casserole');
      expect(items.length, 1);
      expect(items.first.category, 'Estimated');
      expect(items.first.calories, greaterThan(0));
    });
  });
}
