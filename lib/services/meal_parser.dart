import '../data/food_database.dart';
import '../models/meal_entry.dart';

/// Fast, offline natural-language meal parser.
/// Handles strings like: "2 eggs, avocado toast, and an iced latte"
/// or "1.5 cups brown rice with grilled chicken".
class MealParser {
  MealParser._();

  static final RegExp _splitPattern = RegExp(r',|\+|\band\b|\bwith\b|\n|;');
  static final RegExp _qtyPattern = RegExp(r'^\s*(\d+(?:\.\d+)?)\s*(?:x|×)?\b');
  static final RegExp _halfPattern = RegExp(r'\bhalf\b|\b1/2\b');
  static final RegExp _largePattern = RegExp(r'\blarge\b|\bdouble\b|\bbig\b');
  static final RegExp _smallPattern = RegExp(r'\bsmall\b|\bmini\b|\blight\b');

  static List<FoodItem> parse(String input) {
    final cleaned = input.trim().toLowerCase();
    if (cleaned.isEmpty) return const [];

    final segments = cleaned
        .split(_splitPattern)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final results = <FoodItem>[];
    final usedIds = <String>{};

    for (final segment in segments) {
      final qty = _extractQuantity(segment);
      final match = _findBestFood(segment);
      if (match != null && !usedIds.contains('${match.id}_$qty')) {
        usedIds.add('${match.id}_$qty');
        results.add(match.scaled(qty));
      }
    }

    // Fallback: if no segment matched cleanly, return a smart estimated custom entry.
    if (results.isEmpty && cleaned.length >= 2) {
      final title = input.trim();
      final capitalized =
          title[0].toUpperCase() + (title.length > 1 ? title.substring(1) : '');
      results.add(
        FoodItem(
          id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
          name: capitalized,
          servingLabel: '1 estimated serving',
          calories: 320,
          protein: 18,
          carbs: 34,
          fat: 12,
          fiber: 3,
          category: 'Estimated',
        ),
      );
    }

    return results;
  }

  static double _extractQuantity(String segment) {
    if (_halfPattern.hasMatch(segment)) return 0.5;
    final match = _qtyPattern.firstMatch(segment);
    if (match != null) {
      final parsed = double.tryParse(match.group(1)!);
      if (parsed != null && parsed > 0 && parsed <= 12) {
        return parsed;
      }
    }
    if (segment.contains('two ')) return 2;
    if (segment.contains('three ')) return 3;
    if (segment.contains('four ')) return 4;
    if (_largePattern.hasMatch(segment)) return 1.35;
    if (_smallPattern.hasMatch(segment)) return 0.75;
    return 1.0;
  }

  static FoodItem? _findBestFood(String segment) {
    FoodItem? best;
    var bestScore = 0;

    for (final item in FoodDatabase.items) {
      var score = 0;
      for (final keyword in item.keywords) {
        if (segment.contains(keyword)) {
          // Prefer longer, more specific keyword matches ("avocado toast" > "toast").
          score = keyword.length > score ? keyword.length : score;
        }
      }
      final nameLower = item.name.toLowerCase();
      if (segment.contains(nameLower) && nameLower.length > score) {
        score = nameLower.length + 2;
      }
      if (score > bestScore) {
        bestScore = score;
        best = item;
      }
    }

    return bestScore >= 3 ? best : null;
  }
}
