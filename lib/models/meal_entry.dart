enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeX on MealType {
  String get label => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
        MealType.snack => 'Snack',
      };

  String get timeHint => switch (this) {
        MealType.breakfast => 'Morning',
        MealType.lunch => 'Midday',
        MealType.dinner => 'Evening',
        MealType.snack => 'Anytime',
      };
}

class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.servingLabel,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
    this.keywords = const [],
    this.category = 'General',
  });

  final String id;
  final String name;
  final String servingLabel;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final List<String> keywords;
  final String category;

  FoodItem scaled(double factor, {String? customServing}) {
    return FoodItem(
      id: id,
      name: name,
      servingLabel: customServing ?? _formatFactor(factor, servingLabel),
      calories: calories * factor,
      protein: protein * factor,
      carbs: carbs * factor,
      fat: fat * factor,
      fiber: fiber * factor,
      keywords: keywords,
      category: category,
    );
  }

  static String _formatFactor(double factor, String base) {
    if ((factor - 1.0).abs() < 0.05) return base;
    final numStr = factor == factor.roundToDouble()
        ? factor.toInt().toString()
        : factor.toStringAsFixed(1);
    return '$numStr× $base';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'servingLabel': servingLabel,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'category': category,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'] as String,
        name: json['name'] as String,
        servingLabel: json['servingLabel'] as String,
        calories: (json['calories'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        category: (json['category'] as String?) ?? 'General',
      );
}

class MealEntry {
  const MealEntry({
    required this.id,
    required this.title,
    required this.mealType,
    required this.timestamp,
    required this.items,
    this.source = 'manual',
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final MealType mealType;
  final DateTime timestamp;
  final List<FoodItem> items;
  final String source; // 'manual' | 'smart_text' | 'photo_scan' | 'quick'
  final bool isFavorite;

  double get calories => items.fold(0, (s, e) => s + e.calories);
  double get protein => items.fold(0, (s, e) => s + e.protein);
  double get carbs => items.fold(0, (s, e) => s + e.carbs);
  double get fat => items.fold(0, (s, e) => s + e.fat);
  double get fiber => items.fold(0, (s, e) => s + e.fiber);

  MealEntry copyWith({
    String? title,
    MealType? mealType,
    bool? isFavorite,
    List<FoodItem>? items,
  }) =>
      MealEntry(
        id: id,
        title: title ?? this.title,
        mealType: mealType ?? this.mealType,
        timestamp: timestamp,
        items: items ?? this.items,
        source: source,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'mealType': mealType.name,
        'timestamp': timestamp.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'source': source,
        'isFavorite': isFavorite,
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        mealType: MealType.values.firstWhere(
          (e) => e.name == json['mealType'],
          orElse: () => MealType.lunch,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
        items: (json['items'] as List<dynamic>)
            .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        source: (json['source'] as String?) ?? 'manual',
        isFavorite: (json['isFavorite'] as bool?) ?? false,
      );
}
