class NutritionPlan {
  const NutritionPlan({
    required this.bmr,
    required this.tdee,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.fiberGrams,
    required this.waterMl,
    required this.weeklyDeltaKg,
    required this.projectedDate,
    required this.weeksToGoal,
    required this.coachNote,
  });

  final int bmr;
  final int tdee;
  final int dailyCalories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final int fiberGrams;
  final int waterMl;
  final double weeklyDeltaKg;
  final DateTime projectedDate;
  final int weeksToGoal;
  final String coachNote;

  int get proteinCalories => proteinGrams * 4;
  int get carbsCalories => carbsGrams * 4;
  int get fatCalories => fatGrams * 9;

  double get proteinPct => proteinCalories / dailyCalories;
  double get carbsPct => carbsCalories / dailyCalories;
  double get fatPct => fatCalories / dailyCalories;
}
