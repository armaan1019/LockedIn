
import 'package:flutter/material.dart';
import '../models/food.dart';
import '../models/ingredient.dart';

class AddIngredientForm extends StatefulWidget {
  const AddIngredientForm({super.key});

  @override
  State<AddIngredientForm> createState() => _AddIngredientFormState();
}

class _AddIngredientFormState extends State<AddIngredientForm> {
  final _formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final calories = TextEditingController();
  final protein = TextEditingController();
  final carbs = TextEditingController();
  final fat = TextEditingController();

  FoodNutritionUnit _nutritionUnit = FoodNutritionUnit.grams;

  @override
  void dispose() {
    name.dispose();
    calories.dispose();
    protein.dispose();
    carbs.dispose();
    fat.dispose();
    super.dispose();
  }

  Widget _buildNutritionField({
    required TextEditingController controller,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
        ),
        validator: (value) {
          final number = double.tryParse(value?.trim() ?? '');

          if (number == null || number < 0) {
            return 'Enter a valid number';
          }

          return null;
        },
      ),
    );
  }

  void _addIngredient() {
    if (!_formKey.currentState!.validate()) return;

    final food = Food(
      name: name.text.trim(),
      caloriesPer100Unit: double.parse(calories.text.trim()),
      proteinPer100Unit: double.parse(protein.text.trim()),
      carbsPer100Unit: double.parse(carbs.text.trim()),
      fatPer100Unit: double.parse(fat.text.trim()),
      nutritionUnit: _nutritionUnit,
      defaultServingAmount: 100.0,
      defaultServingDescription: null,
    );

    Navigator.pop(
      context,
      Ingredient(
        id: '',
        food: food,
        servings: 1.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = _nutritionUnit.abbreviation;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add Ingredient',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Name',
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an ingredient name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<FoodNutritionUnit>(
                value: _nutritionUnit,
                decoration: const InputDecoration(
                  labelText: 'Nutrition values are per',
                ),
                items: const [
                  DropdownMenuItem(
                    value: FoodNutritionUnit.grams,
                    child: Text('100 g'),
                  ),
                  DropdownMenuItem(
                    value: FoodNutritionUnit.milliliters,
                    child: Text('100 ml'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _nutritionUnit = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              _buildNutritionField(
                controller: calories,
                label: 'Calories per 100 $unit',
              ),

              _buildNutritionField(
                controller: protein,
                label: 'Protein per 100 $unit (g)',
              ),

              _buildNutritionField(
                controller: carbs,
                label: 'Carbs per 100 $unit (g)',
              ),

              _buildNutritionField(
                controller: fat,
                label: 'Fat per 100 $unit (g)',
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _addIngredient,
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
