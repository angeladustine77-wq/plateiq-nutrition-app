import '../data/food_database.dart';
import '../models/meal_entry.dart';

/// Result returned from an AI meal photo scan.
class MealScanResult {
  const MealScanResult({
    required this.mealTitle,
    required this.confidence,
    required this.items,
    required this.isLiveAi,
  });

  final String mealTitle;
  final double confidence;
  final List<FoodItem> items;
  final bool isLiveAi;
}

/// Pluggable AI Vision Meal Scanner.
///
/// Production security best practice:
/// Never bundle raw OpenAI/Gemini API keys inside your Play Store APK.
/// Instead, set [apiEndpoint] via `--dart-define=VISION_API_URL=https://...`
/// to call your own lightweight HTTPS proxy (Cloudflare Worker / Firebase Function).
/// When no proxy endpoint is configured, smart on-device presets let reviewers
/// and demo users experience the full scan flow instantaneously.
class VisionScannerService {
  VisionScannerService._();

  static const String apiEndpoint =
      String.fromEnvironment('VISION_API_URL', defaultValue: '');

  static bool get isLiveProxyConfigured => apiEndpoint.isNotEmpty;

  static Future<MealScanResult> analyzePhotoPreset(String presetKey) async {
    await Future<void>.delayed(const Duration(milliseconds: 950));
    FoodItem byId(String id, [double factor = 1.0]) =>
        FoodDatabase.items.firstWhere((e) => e.id == id).scaled(factor);

    return switch (presetKey) {
      'salmon_bowl' => MealScanResult(
          mealTitle: 'Salmon & Quinoa Power Bowl',
          confidence: 0.94,
          items: [byId('salmon'), byId('quinoa', 0.8), byId('avocado')],
          isLiveAi: false,
        ),
      'breakfast_plate' => MealScanResult(
          mealTitle: 'Eggs & Avocado Toast',
          confidence: 0.96,
          items: [byId('egg', 2), byId('avocado_toast'), byId('berries', 0.5)],
          isLiveAi: false,
        ),
      'chicken_plate' => MealScanResult(
          mealTitle: 'Grilled Chicken & Rice',
          confidence: 0.93,
          items: [byId('chicken_breast'), byId('rice', 0.9), byId('broccoli')],
          isLiveAi: false,
        ),
      _ => MealScanResult(
          mealTitle: 'High-Protein Yogurt Parfait',
          confidence: 0.95,
          items: [byId('greek_yogurt'), byId('berries'), byId('almonds', 0.5)],
          isLiveAi: false,
        ),
    };
  }
}
