enum GoalType { loseFat, maintain, buildMuscle }

enum BiologicalSex { male, female }

enum ActivityLevel { sedentary, light, moderate, active, athlete }

enum DietStyle { balanced, highProtein, lowCarb, mediterranean, plantBased }

enum WeightPace { steady, balanced, ambitious }

extension GoalTypeX on GoalType {
  String get label => switch (this) {
        GoalType.loseFat => 'Lose Fat',
        GoalType.maintain => 'Maintain & Tone',
        GoalType.buildMuscle => 'Build Lean Muscle',
      };

  String get subtitle => switch (this) {
        GoalType.loseFat => 'Sustainable deficit that preserves muscle',
        GoalType.maintain => 'Recomp, energy & steady nutrition habits',
        GoalType.buildMuscle => 'Controlled surplus with high protein',
      };
}

extension ActivityLevelX on ActivityLevel {
  String get label => switch (this) {
        ActivityLevel.sedentary => 'Desk / Lightly Active',
        ActivityLevel.light => 'Light Exercise',
        ActivityLevel.moderate => 'Moderate Training',
        ActivityLevel.active => 'Very Active',
        ActivityLevel.athlete => 'High-Volume Athlete',
      };

  String get detail => switch (this) {
        ActivityLevel.sedentary => '0–1 workouts / week',
        ActivityLevel.light => '1–3 workouts / week',
        ActivityLevel.moderate => '3–5 workouts / week',
        ActivityLevel.active => '6–7 workouts / week',
        ActivityLevel.athlete => 'Physical job or 2× daily training',
      };

  double get multiplier => switch (this) {
        ActivityLevel.sedentary => 1.2,
        ActivityLevel.light => 1.375,
        ActivityLevel.moderate => 1.55,
        ActivityLevel.active => 1.725,
        ActivityLevel.athlete => 1.9,
      };
}

extension DietStyleX on DietStyle {
  String get label => switch (this) {
        DietStyle.balanced => 'Balanced',
        DietStyle.highProtein => 'High Protein',
        DietStyle.lowCarb => 'Lower Carb',
        DietStyle.mediterranean => 'Mediterranean',
        DietStyle.plantBased => 'Plant-Based',
      };

  String get description => switch (this) {
        DietStyle.balanced => 'Flexible 30P / 40C / 30F split',
        DietStyle.highProtein => 'Satiety-focused 38P / 34C / 28F split',
        DietStyle.lowCarb => 'Steady energy 35P / 20C / 45F split',
        DietStyle.mediterranean => 'Heart-smart 28P / 42C / 30F split',
        DietStyle.plantBased => 'Fiber-rich 26P / 48C / 26F split',
      };
}

extension WeightPaceX on WeightPace {
  String get label => switch (this) {
        WeightPace.steady => 'Steady & Easy',
        WeightPace.balanced => 'Recommended',
        WeightPace.ambitious => 'Ambitious',
      };

  double get kgPerWeek => switch (this) {
        WeightPace.steady => 0.35,
        WeightPace.balanced => 0.55,
        WeightPace.ambitious => 0.8,
      };

  String get subtitle => switch (this) {
        WeightPace.steady => '0.8 lb / week · effortless adherence',
        WeightPace.balanced => '1.2 lb / week · best long-term retention',
        WeightPace.ambitious => '1.8 lb / week · higher discipline required',
      };
}

class UserProfile {
  const UserProfile({
    this.name = 'Friend',
    this.goal = GoalType.loseFat,
    this.sex = BiologicalSex.male,
    this.age = 30,
    this.heightCm = 175,
    this.currentWeightKg = 82.0,
    this.targetWeightKg = 74.0,
    this.activityLevel = ActivityLevel.moderate,
    this.dietStyle = DietStyle.highProtein,
    this.pace = WeightPace.balanced,
    this.biggestBarrier = 'Consistency on busy days',
    this.useImperial = true,
  });

  final String name;
  final GoalType goal;
  final BiologicalSex sex;
  final int age;
  final double heightCm;
  final double currentWeightKg;
  final double targetWeightKg;
  final ActivityLevel activityLevel;
  final DietStyle dietStyle;
  final WeightPace pace;
  final String biggestBarrier;
  final bool useImperial;

  double get currentWeightDisplay =>
      useImperial ? currentWeightKg * 2.20462 : currentWeightKg;
  double get targetWeightDisplay =>
      useImperial ? targetWeightKg * 2.20462 : targetWeightKg;
  String get weightUnit => useImperial ? 'lb' : 'kg';

  UserProfile copyWith({
    String? name,
    GoalType? goal,
    BiologicalSex? sex,
    int? age,
    double? heightCm,
    double? currentWeightKg,
    double? targetWeightKg,
    ActivityLevel? activityLevel,
    DietStyle? dietStyle,
    WeightPace? pace,
    String? biggestBarrier,
    bool? useImperial,
  }) {
    return UserProfile(
      name: name ?? this.name,
      goal: goal ?? this.goal,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      dietStyle: dietStyle ?? this.dietStyle,
      pace: pace ?? this.pace,
      biggestBarrier: biggestBarrier ?? this.biggestBarrier,
      useImperial: useImperial ?? this.useImperial,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'goal': goal.name,
        'sex': sex.name,
        'age': age,
        'heightCm': heightCm,
        'currentWeightKg': currentWeightKg,
        'targetWeightKg': targetWeightKg,
        'activityLevel': activityLevel.name,
        'dietStyle': dietStyle.name,
        'pace': pace.name,
        'biggestBarrier': biggestBarrier,
        'useImperial': useImperial,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: (json['name'] as String?) ?? 'Friend',
      goal: GoalType.values.firstWhere(
        (e) => e.name == json['goal'],
        orElse: () => GoalType.loseFat,
      ),
      sex: BiologicalSex.values.firstWhere(
        (e) => e.name == json['sex'],
        orElse: () => BiologicalSex.male,
      ),
      age: (json['age'] as num?)?.toInt() ?? 30,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 175,
      currentWeightKg: (json['currentWeightKg'] as num?)?.toDouble() ?? 82,
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 74,
      activityLevel: ActivityLevel.values.firstWhere(
        (e) => e.name == json['activityLevel'],
        orElse: () => ActivityLevel.moderate,
      ),
      dietStyle: DietStyle.values.firstWhere(
        (e) => e.name == json['dietStyle'],
        orElse: () => DietStyle.highProtein,
      ),
      pace: WeightPace.values.firstWhere(
        (e) => e.name == json['pace'],
        orElse: () => WeightPace.balanced,
      ),
      biggestBarrier:
          (json['biggestBarrier'] as String?) ?? 'Consistency on busy days',
      useImperial: (json['useImperial'] as bool?) ?? true,
    );
  }
}
