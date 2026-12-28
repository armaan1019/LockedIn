import 'package:flutter/material.dart';
import '../models/food.dart';
import '../models/ingredient.dart';

class AddIngredientPage extends StatefulWidget {
  final Food food;

  const AddIngredientPage({super.key, required this.food});

  @override
  State<AddIngredientPage> createState() => _AddIngredientPageState();
}

class _AddIngredientPageState extends State<AddIngredientPage> {
  final _servingsController = TextEditingController(text: '1');

  double? get servings {
    final value = double.tryParse(_servingsController.text);
    return value != null && value > 0 ? value : null;
  }

  @override
  void dispose() {
    _servingsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;

    final enteredServings = servings;
    final currentServings = enteredServings ?? 0.0;

    final servingDescription =
        food.defaultServingDescription ??
        '${food.defaultServingAmount.toStringAsFixed(0)} '
            '${food.nutritionUnit.abbreviation}';

    final totalQuantity = food.defaultServingAmount * currentServings;

    return Scaffold(
      appBar: AppBar(title: Text(food.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Number of servings',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 8),

            TextField(
              controller: _servingsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                hintText: 'e.g. 2',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 8),

            Text(
              '1 serving = $servingDescription',
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 8),

            Text(
              'Total quantity: ${totalQuantity.toStringAsFixed(1)} '
              '${food.nutritionUnit.abbreviation}',
              style: Theme.of(context).textTheme.bodySmall,
            ),

            const SizedBox(height: 16),

            Text('Calories: ${food.caloriesForServings(currentServings)}'),
            Text(
              'Protein: ${food.proteinForServings(currentServings).toStringAsFixed(1)} g',
            ),
            Text(
              'Carbs: ${food.carbsForServings(currentServings).toStringAsFixed(1)} g',
            ),
            Text(
              'Fat: ${food.fatForServings(currentServings).toStringAsFixed(1)} g',
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: enteredServings == null
                    ? null
                    : () {
                        Navigator.pop(
                          context,
                          Ingredient(
                            id: '',
                            food: food,
                            servings: enteredServings,
                          ),
                        );
                      },
                child: const Text('Add Ingredient'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
