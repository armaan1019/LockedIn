import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import '../services/food_api.dart';
//import '../models/food.dart';
//import 'barcode_scanner_page.dart';
import 'saved_meals_page.dart';
import '../widgets/meal_card.dart';
import '../widgets/macro_info.dart';
import '../widgets/create_meal_form.dart';
import '../widgets/meal_category_card.dart';
import '../models/saved_meal.dart';
//import '../models/ingredient.dart';
import '../models/meal_entry.dart';
import '../repositories/diet_repository.dart';

class DietPage extends StatefulWidget {
  const DietPage({super.key});

  @override
  State<DietPage> createState() => _DietPageState();
}

class _DietPageState extends State<DietPage> {
  final List<MealEntry> _meals = [];
  final List<SavedMeal> _savedMeals = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initPage();
  }

  List<MealEntry> _getMealsByType(MealType type) {
    return _meals.where((entry) => entry.mealType == type).toList();
  }

  Future<void> _initPage() async {
    try {
      await Future.wait([_loadMealsForSelectedDate(), _loadSavedMeals()]);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String get formattedDate {
    return "${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}";
  }

  int get totalProtein =>
      _meals.fold(0, (sum, mealEntry) => sum + mealEntry.meal.protein);

  int get totalCarbs =>
      _meals.fold(0, (sum, mealEntry) => sum + mealEntry.meal.carbs);

  int get totalFat =>
      _meals.fold(0, (sum, mealEntry) => sum + mealEntry.meal.fat);

  int get totalCalories => _meals.fold(
    0,
    (previousValue, mealEntry) => previousValue + mealEntry.meal.calories,
  );

  /*Ingredient _ingredientFromFood(Food food) {
    return Ingredient(id: '', food: food, servings: 1.0);
  }*/

  Future<void> _changeDate(int days) async {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });

    await _loadMealsForSelectedDate();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
    });

    await _loadMealsForSelectedDate();
  }

  Future<void> _logExistingMeal(SavedMeal template, MealType mealType) async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    final mealEntry = MealEntry(
      entryId: '',
      meal: template.meal,
      date: _selectedDate,
      mealType: mealType,
    );

    await dietRepo.addMealEntry(mealEntry);
    await _loadMealsForSelectedDate();
  }

  Future<void> _loadSavedMeals() async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    final loaded = await dietRepo.getSavedMeals();

    if (!mounted) return;
    setState(() {
      _savedMeals
        ..clear()
        ..addAll(loaded);
    });
  }

  Future<void> _loadMealsForSelectedDate() async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    final loadedMeals = await dietRepo.getMealsForDay(_selectedDate);

    if (!mounted) return;
    setState(() {
      _meals
        ..clear()
        ..addAll(loadedMeals);
    });
  }

  Future<void> _saveMealTemplate(SavedMeal savedMeal) async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    await dietRepo.saveMealTemplate(savedMeal);
    await _loadSavedMeals();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${savedMeal.meal.name} saved for future use')),
    );
  }

  Future<void> _deleteMeal(int index) async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    final mealEntry = _meals[index];
    await dietRepo.deleteMealEntry(mealEntry.entryId);

    await _loadMealsForSelectedDate();
  }

  Future<void> _editMeal(int index, MealEntry updatedMealEntry) async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    final oldMealEntry = _meals[index];

    final updated = MealEntry(
      entryId: oldMealEntry.entryId,
      meal: updatedMealEntry.meal,
      date: oldMealEntry.date,
      mealType: oldMealEntry.mealType,
    );

    await dietRepo.updateMealEntry(updated);

    await _loadMealsForSelectedDate();
  }

  void _openEditSheet(int index, MealEntry mealEntry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CreateMealForm(
          onSave: (updatedMealEntry) async {
            await _editMeal(index, updatedMealEntry);
          },
          initialMeal: mealEntry.meal,
          isEditing: true,
        ),
      ),
    );
  }

  /*Future<void> _scanBarcodeAndAddMeal() async {
    // Navigate to barcode scanner and wait for result
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
    );

    if (barcode == null) return;

    // Fetch food from API
    final food = await FoodApi.fetchByBarcode(barcode);

    if (food == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Food not found')));
      return;
    }

    // Open AddMealForm with auto-filled food
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CreateMealForm(
          onSave: _addMeal,
          onSaveTemplate: _saveMealTemplate,
          initialIngredient: _ingredientFromFood(food),
        ),
      ),
    );
  }*/

  Future<void> _addMeal(MealEntry mealEntry, MealType mealType) async {
    final dietRepo = context.read<DietRepository?>();

    if (dietRepo == null) return;

    await dietRepo.addMealEntry(
      MealEntry(
        entryId: '',
        meal: mealEntry.meal,
        date: _selectedDate,
        mealType: mealType,
      ),
    );

    await _loadMealsForSelectedDate();
  }

  Future<void> _deleteSavedMeal(SavedMeal savedMeal) async {
    final dietRepo = context.read<DietRepository>();

    await dietRepo.deleteSavedMeal(savedMeal.mealId);
    await _loadSavedMeals();
  }

  Future<void> _editSavedMeal(SavedMeal savedMeal) async {
    final dietRepo = context.read<DietRepository>();

    await dietRepo.updateSavedMeal(savedMeal);
  }

  void _showCreateMealSheet(MealType mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CreateMealForm(
          onSave: (mealEntry) => _addMeal(mealEntry, mealType),
          onSaveTemplate: _saveMealTemplate,
        ),
      ),
    );
  }

  void _showAddOptionsSheet(MealType mealType) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Create meal'),
                onTap: () {
                  Navigator.pop(context);
                  _showCreateMealSheet(mealType);
                },
              ),
              ListTile(
                leading: const Icon(Icons.qr_code_scanner),
                title: const Text('Scan barcode'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Barcode Scanning coming soon'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.bookmark),
                title: const Text('Use saved meal'),
                onTap: () async {
                  Navigator.pop(context);
                  final selectedMeal = await Navigator.push<SavedMeal>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SavedMealsPage(
                        savedMeals: _savedMeals,
                        onDelete: _deleteSavedMeal,
                        onEdit: _editSavedMeal,
                      ),
                    ),
                  );

                  if (selectedMeal != null) {
                    _logExistingMeal(selectedMeal, mealType);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMealCategoryCard({
    required String title,
    required MealType type,
  }) {
    final categoryMeals = _getMealsByType(type);

    int findMealIndex(MealEntry entry) {
      return _meals.indexWhere((meal) => meal.entryId == entry.entryId);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MealCategoryCard(
        title: title,
        meals: categoryMeals,
        onAdd: () => _showAddOptionsSheet(type),
        onEdit: (entry) {
          final index = findMealIndex(entry);
          if (index != -1) {
            _openEditSheet(index, entry);
          }
        },
        onDelete: (entry) {
          final index = findMealIndex(entry);
          if (index != -1) {
            _deleteMeal(index);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Diet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left),
                              onPressed: () => _changeDate(-1),
                              visualDensity: VisualDensity.compact,
                            ),

                            InkWell(
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_month,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      formattedDate,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            IconButton(
                              icon: const Icon(Icons.chevron_right),
                              onPressed: () => _changeDate(1),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Macros',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          MacroInfo(
                            label: 'Calories',
                            value: totalCalories.toString(),
                            icon: Icons.local_fire_department,
                            color: Colors.orange,
                          ),
                          MacroInfo(
                            label: 'Protein',
                            value: '${totalProtein}g',
                            icon: Icons.fitness_center,
                            color: Colors.blue,
                          ),
                          MacroInfo(
                            label: 'Carbs',
                            value: '${totalCarbs}g',
                            icon: Icons.grain,
                            color: Colors.green,
                          ),
                          MacroInfo(
                            label: 'Fat',
                            value: '${totalFat}g',
                            icon: Icons.opacity,
                            color: Colors.purple,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Meals',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView(
                        children: [
                          _buildMealCategoryCard(
                            title: 'Breakfast',
                            type: MealType.breakfast,
                          ),
                          _buildMealCategoryCard(
                            title: 'Lunch',
                            type: MealType.lunch,
                          ),
                          _buildMealCategoryCard(
                            title: 'Dinner',
                            type: MealType.dinner,
                          ),
                          _buildMealCategoryCard(
                            title: 'Snacks',
                            type: MealType.snacks,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
