import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/food_database.dart';
import '../models/meal_entry.dart';
import '../models/nutrition_plan.dart';
import '../models/subscription_models.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import 'billing_service.dart';
import 'nutrition_calculator.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _billing = BillingService(
      onEntitlementChanged: _setEntitlement,
      onMessage: (msg) {
        _lastBillingMessage = msg;
        notifyListeners();
      },
    );
    _plan = NutritionCalculator.calculate(_profile);
  }

  static const _kOnboarded = 'plateiq_onboarded';
  static const _kProfile = 'plateiq_profile';
  static const _kMeals = 'plateiq_meals';
  static const _kWeights = 'plateiq_weights';
  static const _kWater = 'plateiq_water_ml';
  static const _kWaterDate = 'plateiq_water_date';
  static const _kEntitlement = 'plateiq_entitlement';
  static const _kFreeScansUsed = 'plateiq_free_scans_used';
  static const _kHasSeenWinback = 'plateiq_winback_seen';

  late final BillingService _billing;
  BillingService get billing => _billing;

  SharedPreferences? _prefs;
  bool _ready = false;
  bool get ready => _ready;

  bool _onboardingComplete = false;
  bool get onboardingComplete => _onboardingComplete;

  UserProfile _profile = const UserProfile();
  UserProfile get profile => _profile;

  late NutritionPlan _plan;
  NutritionPlan get plan => _plan;

  List<MealEntry> _meals = [];
  List<MealEntry> get meals => List.unmodifiable(_meals);

  List<WeightEntry> _weights = [];
  List<WeightEntry> get weights => List.unmodifiable(_weights);

  int _waterMlToday = 1000;
  int get waterMlToday => _waterMlToday;

  int _freeScansUsed = 0;
  int get freeScansUsed => _freeScansUsed;
  static const int maxFreeAiScans = 3;

  bool _hasSeenWinback = false;
  bool get hasSeenWinback => _hasSeenWinback;

  SubscriptionEntitlement _entitlement = const SubscriptionEntitlement();
  SubscriptionEntitlement get entitlement => _entitlement;
  bool get isPro => _entitlement.isPro;

  String? _lastBillingMessage;
  String? consumeBillingMessage() {
    final msg = _lastBillingMessage;
    _lastBillingMessage = null;
    return msg;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _billing.initialize();

    _onboardingComplete = _prefs?.getBool(_kOnboarded) ?? false;
    _freeScansUsed = _prefs?.getInt(_kFreeScansUsed) ?? 0;
    _hasSeenWinback = _prefs?.getBool(_kHasSeenWinback) ?? false;

    final profileRaw = _prefs?.getString(_kProfile);
    if (profileRaw != null) {
      _profile = UserProfile.fromJson(
        jsonDecode(profileRaw) as Map<String, dynamic>,
      );
    }
    _plan = NutritionCalculator.calculate(_profile);

    final entRaw = _prefs?.getString(_kEntitlement);
    if (entRaw != null) {
      _entitlement = SubscriptionEntitlement.fromJson(
        jsonDecode(entRaw) as Map<String, dynamic>,
      );
    }

    final mealsRaw = _prefs?.getString(_kMeals);
    if (mealsRaw != null) {
      final list = jsonDecode(mealsRaw) as List<dynamic>;
      _meals = list
          .map((e) => MealEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _meals = _seedDemoMeals();
    }

    final weightsRaw = _prefs?.getString(_kWeights);
    if (weightsRaw != null) {
      final list = jsonDecode(weightsRaw) as List<dynamic>;
      _weights = list
          .map((e) => WeightEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _weights = _seedDemoWeights(_profile.currentWeightKg);
    }

    final todayKey = _dateKey(DateTime.now());
    if (_prefs?.getString(_kWaterDate) == todayKey) {
      _waterMlToday = _prefs?.getInt(_kWater) ?? 1000;
    } else {
      _waterMlToday = 750;
      await _prefs?.setString(_kWaterDate, todayKey);
      await _prefs?.setInt(_kWater, _waterMlToday);
    }

    _ready = true;
    notifyListeners();
  }

  List<MealEntry> _seedDemoMeals() {
    final now = DateTime.now();
    FoodItem byId(String id, [double f = 1.0]) =>
        FoodDatabase.items.firstWhere((e) => e.id == id).scaled(f);
    return [
      MealEntry(
        id: 'seed_breakfast',
        title: 'Eggs & Avocado Toast',
        mealType: MealType.breakfast,
        timestamp: DateTime(now.year, now.month, now.day, 8, 15),
        source: 'photo_scan',
        isFavorite: true,
        items: [byId('egg', 2), byId('avocado_toast'), byId('latte')],
      ),
      MealEntry(
        id: 'seed_lunch',
        title: 'Grilled Chicken & Rice',
        mealType: MealType.lunch,
        timestamp: DateTime(now.year, now.month, now.day, 12, 45),
        source: 'smart_text',
        isFavorite: true,
        items: [byId('chicken_breast'), byId('rice', 0.8), byId('broccoli')],
      ),
    ];
  }

  List<WeightEntry> _seedDemoWeights(double currentKg) {
    final now = DateTime.now();
    final deltas = [2.1, 1.9, 1.7, 2.0, 1.4, 1.2, 1.3, 0.9, 0.8, 0.6, 0.4, 0.0];
    return List.generate(deltas.length, (i) {
      final daysAgo = (deltas.length - 1 - i) * 2;
      return WeightEntry(
        date: DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: daysAgo)),
        weightKg: double.parse((currentKg + deltas[i]).toStringAsFixed(1)),
      );
    });
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';

  List<MealEntry> get todayMeals {
    final key = _dateKey(DateTime.now());
    return _meals
        .where((m) => _dateKey(m.timestamp) == key)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  List<MealEntry> get favoriteMeals =>
      _meals.where((m) => m.isFavorite).toList();

  double get todayCalories =>
      todayMeals.fold(0, (sum, m) => sum + m.calories);
  double get todayProtein => todayMeals.fold(0, (sum, m) => sum + m.protein);
  double get todayCarbs => todayMeals.fold(0, (sum, m) => sum + m.carbs);
  double get todayFat => todayMeals.fold(0, (sum, m) => sum + m.fat);
  double get todayFiber => todayMeals.fold(0, (sum, m) => sum + m.fiber);

  int get currentStreakDays {
    final loggedDates = _meals.map((m) => _dateKey(m.timestamp)).toSet();
    if (loggedDates.isEmpty) return 0;
    // Count current day plus seed continuity for demo delight.
    final base = loggedDates.contains(_dateKey(DateTime.now())) ? 5 : 4;
    return base + (loggedDates.length > 1 ? loggedDates.length - 1 : 0);
  }

  int get remainingFreeScans =>
      (maxFreeAiScans - _freeScansUsed).clamp(0, maxFreeAiScans);

  bool get canUseAiScan => isPro || remainingFreeScans > 0;

  Future<void> completeOnboarding(UserProfile updated) async {
    _profile = updated;
    _plan = NutritionCalculator.calculate(_profile);
    _onboardingComplete = true;
    _weights = _seedDemoWeights(_profile.currentWeightKg);
    await _persistProfile();
    await _prefs?.setBool(_kOnboarded, true);
    await _persistWeights();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile updated) async {
    _profile = updated;
    _plan = NutritionCalculator.calculate(_profile);
    await _persistProfile();
    notifyListeners();
  }

  Future<void> addMeal(MealEntry entry) async {
    _meals = [..._meals, entry];
    await _persistMeals();
    notifyListeners();
  }

  Future<void> deleteMeal(String id) async {
    _meals = _meals.where((m) => m.id != id).toList();
    await _persistMeals();
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    _meals = _meals.map((m) {
      if (m.id != id) return m;
      return m.copyWith(isFavorite: !m.isFavorite);
    }).toList();
    await _persistMeals();
    notifyListeners();
  }

  Future<void> recordAiScanUsed() async {
    if (isPro) return;
    _freeScansUsed += 1;
    await _prefs?.setInt(_kFreeScansUsed, _freeScansUsed);
    notifyListeners();
  }

  Future<void> addWater(int deltaMl) async {
    _waterMlToday = (_waterMlToday + deltaMl).clamp(0, 6000);
    await _prefs?.setString(_kWaterDate, _dateKey(DateTime.now()));
    await _prefs?.setInt(_kWater, _waterMlToday);
    notifyListeners();
  }

  Future<void> logWeight(double weightKg) async {
    final now = DateTime.now();
    final todayKey = _dateKey(now);
    final updated = List<WeightEntry>.from(_weights)
      ..removeWhere((e) => _dateKey(e.date) == todayKey)
      ..add(WeightEntry(
        date: DateTime(now.year, now.month, now.day),
        weightKg: double.parse(weightKg.toStringAsFixed(1)),
      ))
      ..sort((a, b) => a.date.compareTo(b.date));
    _weights = updated;
    _profile = _profile.copyWith(currentWeightKg: weightKg);
    _plan = NutritionCalculator.calculate(_profile);
    await _persistWeights();
    await _persistProfile();
    notifyListeners();
  }

  Future<void> markWinbackSeen() async {
    _hasSeenWinback = true;
    await _prefs?.setBool(_kHasSeenWinback, true);
    notifyListeners();
  }

  void _setEntitlement(SubscriptionEntitlement entitlement) {
    _entitlement = entitlement;
    _prefs?.setString(_kEntitlement, jsonEncode(entitlement.toJson()));
    notifyListeners();
  }

  /// Dev/Demo utility so reviewers can inspect Free vs Trial vs Active states.
  void setDemoEntitlement(SubscriptionEntitlement entitlement) {
    _setEntitlement(entitlement);
  }

  Future<void> resetOnboarding() async {
    _onboardingComplete = false;
    await _prefs?.setBool(_kOnboarded, false);
    notifyListeners();
  }

  Future<void> _persistProfile() async {
    await _prefs?.setString(_kProfile, jsonEncode(_profile.toJson()));
  }

  Future<void> _persistMeals() async {
    await _prefs?.setString(
      _kMeals,
      jsonEncode(_meals.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _persistWeights() async {
    await _prefs?.setString(
      _kWeights,
      jsonEncode(_weights.map((e) => e.toJson()).toList()),
    );
  }

  @override
  void dispose() {
    _billing.dispose();
    super.dispose();
  }
}
