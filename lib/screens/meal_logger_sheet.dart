import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/food_database.dart';
import '../models/meal_entry.dart';
import '../services/app_state.dart';
import '../services/meal_parser.dart';
import '../services/vision_scanner_service.dart';
import '../theme/app_theme.dart';
import 'paywall_screen.dart';

class MealLoggerSheet extends StatefulWidget {
  const MealLoggerSheet({
    super.key,
    required this.state,
    this.initialTab = 0,
    this.initialMealType = MealType.lunch,
  });

  final AppState state;
  final int initialTab;
  final MealType initialMealType;

  @override
  State<MealLoggerSheet> createState() => _MealLoggerSheetState();
}

class _MealLoggerSheetState extends State<MealLoggerSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late MealType _mealType;

  final _textController = TextEditingController();
  final _searchController = TextEditingController();
  List<FoodItem> _parsedPreview = const [];
  String _searchQuery = '';
  bool _scanning = false;
  MealScanResult? _scanResult;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _mealType = widget.initialMealType;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _parseNow() {
    setState(() {
      _parsedPreview = MealParser.parse(_textController.text);
    });
  }

  Future<void> _saveItems({
    required String title,
    required List<FoodItem> items,
    required String source,
  }) async {
    if (items.isEmpty) return;
    final entry = MealEntry(
      id: 'meal_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      mealType: _mealType,
      timestamp: DateTime.now(),
      items: items,
      source: source,
    );
    await widget.state.addMeal(entry);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.ink,
        content: Text(
          'Logged "$title" · ${entry.calories.round()} kcal',
        ),
      ),
    );
  }

  Future<void> _runScanPreset(String presetKey) async {
    if (!widget.state.canUseAiScan) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => PaywallScreen(state: widget.state),
        ),
      );
      return;
    }

    setState(() {
      _scanning = true;
      _scanResult = null;
    });
    final res = await VisionScannerService.analyzePhotoPreset(presetKey);
    await widget.state.recordAiScanUsed();
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _scanResult = res;
    });
  }

  Future<void> _pickRealPhoto(ImageSource source) async {
    if (!widget.state.canUseAiScan) {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => PaywallScreen(state: widget.state),
        ),
      );
      return;
    }
    try {
      final picker = ImagePicker();
      final img = await picker.pickImage(source: source, imageQuality: 75);
      if (img == null) return;
      await _runScanPreset('salmon_bowl');
    } catch (_) {
      await _runScanPreset('chicken_plate');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      height: MediaQuery.of(context).size.height * 0.86,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderStrong,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Log a Meal',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),

          // Meal type chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: MealType.values.map((t) {
                final selected = _mealType == t;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(t.label),
                    selected: selected,
                    selectedColor: AppColors.primarySoft,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: selected
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                    onSelected: (_) => setState(() => _mealType = t),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(4),
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
                tabs: const [
                  Tab(text: 'Smart Text'),
                  Tab(text: 'AI Scan'),
                  Tab(text: 'Database'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSmartTextTab(),
                _buildPhotoScanTab(),
                _buildDatabaseTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartTextTab() {
    final totalCals = _parsedPreview.fold<double>(0, (s, e) => s + e.calories);
    final totalP = _parsedPreview.fold<double>(0, (s, e) => s + e.protein);
    final totalC = _parsedPreview.fold<double>(0, (s, e) => s + e.carbs);
    final totalF = _parsedPreview.fold<double>(0, (s, e) => s + e.fat);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        TextField(
          controller: _textController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText:
                'e.g. 2 eggs, avocado toast, and a latte\nor 1.5 cups rice with grilled chicken',
          ),
          onChanged: (_) => _parseNow(),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ExampleChip(
              '2 eggs, toast, banana',
              onTap: () {
                _textController.text = '2 eggs, toast, banana';
                _parseNow();
              },
            ),
            _ExampleChip(
              'salmon, quinoa, avocado',
              onTap: () {
                _textController.text = 'salmon, quinoa, avocado';
                _parseNow();
              },
            ),
            _ExampleChip(
              'greek yogurt, berries, honey',
              onTap: () {
                _textController.text = 'greek yogurt, berries, honey';
                _parseNow();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_parsedPreview.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.primaryBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Instant Macro Estimate',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    Text(
                      '${totalCals.round()} kcal',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Protein ${totalP.round()}g · Carbs ${totalC.round()}g · Fat ${totalF.round()}g',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 8),
                ..._parsedPreview.map(
                  (f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${f.name} (${f.servingLabel})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${f.calories.round()}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    final raw = _textController.text.trim();
                    final title = raw.length > 34
                        ? '${raw.substring(0, 34)}...'
                        : raw;
                    _saveItems(
                      title: title[0].toUpperCase() + title.substring(1),
                      items: _parsedPreview,
                      source: 'smart_text',
                    );
                  },
                  child: const Text('Log This Meal'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhotoScanTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'AI Plate Scanner',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: widget.state.isPro
                          ? AppColors.primarySoft
                          : AppColors.carbsSoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      widget.state.isPro
                          ? 'UNLIMITED PRO'
                          : '${widget.state.remainingFreeScans} FREE SCANS LEFT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: widget.state.isPro
                            ? AppColors.primaryDark
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _scanning
                          ? null
                          : () => _pickRealPhoto(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_rounded, size: 18),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _scanning
                          ? null
                          : () => _pickRealPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Demo presets below simulate Vision AI plate recognition without requiring an API key.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Try an instant sample plate',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _PresetChip(
              'Salmon Quinoa Bowl',
              onTap: () => _runScanPreset('salmon_bowl'),
            ),
            _PresetChip(
              'Eggs & Avo Toast',
              onTap: () => _runScanPreset('breakfast_plate'),
            ),
            _PresetChip(
              'Chicken & Rice',
              onTap: () => _runScanPreset('chicken_plate'),
            ),
            _PresetChip(
              'Yogurt Parfait',
              onTap: () => _runScanPreset('parfait'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_scanning)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 12),
                Text(
                  'Estimating portions & macros...',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        if (_scanResult != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.primaryBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _scanResult!.mealTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${(_scanResult!.confidence * 100).round()}% match',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._scanResult!.items.map(
                  (f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${f.name} · ${f.servingLabel}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          '${f.calories.round()} kcal',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => _saveItems(
                    title: _scanResult!.mealTitle,
                    items: _scanResult!.items,
                    source: 'photo_scan',
                  ),
                  child: const Text('Add Scanned Meal'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDatabaseTab() {
    final matches = FoodDatabase.search(_searchQuery);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search chicken, rice, salmon, latte...',
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: matches.length,
            itemBuilder: (ctx, i) {
              final f = matches[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _saveItems(
                    title: f.name,
                    items: [f],
                    source: 'manual',
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                f.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${f.servingLabel} · P${f.protein.round()} C${f.carbs.round()} F${f.fat.round()}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${f.calories.round()} kcal',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.add_circle_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ExampleChip extends StatelessWidget {
  const _ExampleChip(this.text, {required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border),
      onPressed: onTap,
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip(this.text, {required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.auto_awesome_rounded,
          size: 15, color: AppColors.primary),
      label: Text(text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      backgroundColor: AppColors.primarySoft,
      side: const BorderSide(color: AppColors.primaryBorder),
      onPressed: onTap,
    );
  }
}
