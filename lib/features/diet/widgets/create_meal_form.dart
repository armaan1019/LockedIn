import 'package:flutter/material.dart';
import '../pages/food_search_page.dart';
import 'add_ingredient_form.dart';
import '../models/saved_meal.dart';
import '../models/ingredient.dart';
import '../models/meal_entry.dart';
import '../models/meal.dart';
import '../services/food_api.dart';
import '../pages/add_ingredient_page.dart';
import '../pages/barcode_scanner_page.dart';

class CreateMealForm extends StatefulWidget {
  final bool isEditing;
  final Future<void> Function(MealEntry) onSave;
  final void Function(SavedMeal)? onSaveTemplate;
  final Ingredient? initialIngredient;
  final Meal? initialMeal;

  const CreateMealForm({
    this.isEditing = false,
    super.key,
    required this.onSave,
    this.onSaveTemplate,
    this.initialIngredient,
    this.initialMeal,
  });

  @override
  State<CreateMealForm> createState() => _CreateMealFormState();
}

class _CreateMealFormState extends State<CreateMealForm> {
  final _mealNameController = TextEditingController();
  final List<Ingredient> _ingredients = [];
  bool _isSaving = false;
  bool _isScanning = false;

  @override
  void dispose() {
    _mealNameController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    if (widget.initialMeal != null) {
      _mealNameController.text = widget.initialMeal!.name;
      _ingredients.addAll(widget.initialMeal!.ingredients);
    } else if (widget.initialIngredient != null) {
      _ingredients.add(widget.initialIngredient!);
    }
  }

  Future<void> _scanBarcodeAndAddIngredient() async {
    setState(() => _isScanning = true);

    try {
      final barcode = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (_) => const BarcodeScannerPage()),
      );

      if (!mounted || barcode == null) return;

      final food = await FoodApi.fetchByBarcode(barcode);

      if (!mounted) return;

      if (food == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Food not found')));
        return;
      }

      // Open the serving selection page with the scanned food.
      final ingredient = await Navigator.push<Ingredient>(
        context,
        MaterialPageRoute(builder: (_) => AddIngredientPage(food: food)),
      );

      // Only add the ingredient if the user confirms.
      if (!mounted || ingredient == null) return;

      setState(() {
        _ingredients.add(ingredient);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${food.name} added to ingredients')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to scan food: $e')));
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _saveMeal() async {
    final name = _mealNameController.text.trim();

    if (name.isEmpty || _ingredients.isEmpty || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final meal = Meal(name: name, ingredients: List.from(_ingredients));

      await widget.onSave(
        MealEntry(entryId: '', meal: meal, date: DateTime.now()),
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save meal: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: bottomInset + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create Meal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _mealNameController,
              decoration: const InputDecoration(labelText: 'Meal Name'),
            ),

            const SizedBox(height: 12),

            const Text(
              'Ingredients',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            ..._ingredients.asMap().entries.map((entry) {
              final index = entry.key;
              final ingredient = entry.value;

              return ListTile(
                title: Text(ingredient.name),
                subtitle: Text(
                  '${ingredient.servings.toStringAsFixed(1)} servings',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${ingredient.calories} cal'),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Remove ingredient?'),
                            content: Text('Remove ${ingredient.name}?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Remove'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          setState(() {
                            _ingredients.removeAt(index);
                          });
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Ingredient'),
              onPressed: () async {
                // Open the manual ingredient entry screen
                final ingredient = await showModalBottomSheet<Ingredient>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => AddIngredientForm(),
                );

                if (ingredient != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _ingredients.add(ingredient);
                    });
                  });
                }
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Look up ingredient'),
              onPressed: () async {
                final queryController = TextEditingController();

                // Ask the user for a search query
                final query = await showDialog<String>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Search food'),
                    content: TextField(
                      controller: queryController,
                      decoration: const InputDecoration(labelText: 'Food name'),
                    ),
                    actions: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () =>
                            Navigator.pop(context, queryController.text),
                        child: const Text('Search'),
                      ),
                    ],
                  ),
                );

                if (query == null || query.isEmpty) return;

                // Open FoodSearchPage and wait for an Ingredient
                final ingredient = await Navigator.push<Ingredient>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FoodSearchPage(query: query.trim()),
                  ),
                );

                if (ingredient != null) {
                  setState(() {
                    _ingredients.add(ingredient);
                  });
                }
              },
            ),
            TextButton.icon(
              icon: _isScanning
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.qr_code_scanner),
              label: Text(_isScanning ? 'Scanning...' : 'Scan Barcode'),
              onPressed: _isScanning ? null : _scanBarcodeAndAddIngredient,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveMeal,
                    child: Text(
                      widget.isEditing ? 'Save Changes' : 'Add to Today',
                    ),
                  ),
                ),

                const SizedBox(width: 8),
                if (!widget.isEditing)
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (widget.onSaveTemplate == null) return;
                        if (_mealNameController.text.isEmpty ||
                            _ingredients.isEmpty) {
                          return;
                        }

                        final meal = Meal(
                          name: _mealNameController.text,
                          ingredients: List.from(_ingredients),
                        );

                        final savedMeal = SavedMeal(mealId: '', meal: meal);

                        widget.onSaveTemplate!(savedMeal);
                        Navigator.pop(context);
                      },
                      child: const Text('Save Template'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
