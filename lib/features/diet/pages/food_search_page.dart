import 'package:flutter/material.dart';
import '../services/food_api.dart';
import '../models/food.dart';
import 'add_ingredient_page.dart';
import '../models/ingredient.dart';

class FoodSearchPage extends StatefulWidget {
  final String query;

  const FoodSearchPage({super.key, required this.query});

  @override
  State<FoodSearchPage> createState() => _FoodSearchPageState();
}

class _FoodSearchPageState extends State<FoodSearchPage> {
  late Future<List<Food>> _results;

  @override
  void initState() {
    super.initState();
    _results = FoodApi.searchFoods(widget.query);
  }

  String _formatNumber(double value) {
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _nutritionSubtitle(Food food) {
    final hasServing = food.hasServing;

    final multiplier = hasServing ? food.defaultServingAmount / 100 : 1.0;

    final servingLabel = hasServing
        ? 'per ${food.defaultServingDescription}'
        : food.per100Label;

    return '${_formatNumber(food.caloriesPer100Unit * multiplier)} kcal · '
        'P ${_formatNumber(food.proteinPer100Unit * multiplier)}g · '
        'C ${_formatNumber(food.carbsPer100Unit * multiplier)}g · '
        'F ${_formatNumber(food.fatPer100Unit * multiplier)}g · '
        '$servingLabel';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Results for "${widget.query}"')),
      body: FutureBuilder<List<Food>>(
        future: _results,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong. Please try again.'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No results found'));
          }

          final foods = snapshot.data!;

          return ListView.builder(
            itemCount: foods.length,
            itemBuilder: (context, index) {
              final food = foods[index];

              return ListTile(
                title: Text(food.name),
                subtitle: Text(_nutritionSubtitle(food)),
                onTap: () async {
                  final ingredient = await Navigator.push<Ingredient>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddIngredientPage(food: food),
                    ),
                  );

                  if (!mounted) return;

                  if (ingredient != null) {
                    Navigator.pop(context, ingredient);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
