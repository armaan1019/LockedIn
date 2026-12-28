import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/food.dart';

class _ServingAmount {
  final double amount;
  final FoodNutritionUnit unit;

  const _ServingAmount({required this.amount, required this.unit});
}

class FoodApi {
  static const Duration _timeout = Duration(seconds: 15);

  static const String _userAgent = 'LockedIn/1.0 (https://lockedinfitness.app)';

  // Safely retrieve the USDA API key.
  static String? get _apiKey {
    try {
      return dotenv.env['USDA_API_KEY'];
    } catch (_) {
      return null;
    }
  }

  static String _formatServingAmount(_ServingAmount serving) {
    final amount = serving.amount % 1 == 0
        ? serving.amount.toStringAsFixed(0)
        : serving.amount.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

    return '$amount ${serving.unit.abbreviation}';
  }

  // Convert API values into doubles.
  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  // Convert supported weight units into grams.
  // Volume units (ml) are intentionally not converted to grams.
  static _ServingAmount? _toServingAmount(dynamic amount, dynamic unit) {
    final value = _toDouble(amount);

    if (value == null || value <= 0) return null;

    final normalizedUnit = unit?.toString().trim().toLowerCase();

    switch (normalizedUnit) {
      case 'g':
      case 'gram':
      case 'grams':
      case 'grm':
        return _ServingAmount(amount: value, unit: FoodNutritionUnit.grams);

      case 'oz':
      case 'ounce':
      case 'ounces':
        return _ServingAmount(
          amount: value * 28.349523125,
          unit: FoodNutritionUnit.grams,
        );

      case 'lb':
      case 'lbs':
      case 'pound':
      case 'pounds':
        return _ServingAmount(
          amount: value * 453.59237,
          unit: FoodNutritionUnit.grams,
        );

      case 'kg':
      case 'kilogram':
      case 'kilograms':
        return _ServingAmount(
          amount: value * 1000,
          unit: FoodNutritionUnit.grams,
        );

      case 'ml':
      case 'milliliter':
      case 'milliliters':
      case 'millilitre':
      case 'millilitres':
        return _ServingAmount(
          amount: value,
          unit: FoodNutritionUnit.milliliters,
        );

      case 'l':
      case 'liter':
      case 'liters':
      case 'litre':
      case 'litres':
        return _ServingAmount(
          amount: value * 1000,
          unit: FoodNutritionUnit.milliliters,
        );

      case 'fl oz':
      case 'floz':
      case 'fluid ounce':
      case 'fluid ounces':
        return _ServingAmount(
          amount: value * 29.5735295625,
          unit: FoodNutritionUnit.milliliters,
        );

      default:
        return null;
    }
  }

  // Fallback for Open Food Facts products that only
  // provide a readable serving size.
  static _ServingAmount? _parseServingSize(String? servingSize) {
    if (servingSize == null || servingSize.isEmpty) return null;

    final match = RegExp(
      r'(\d+(?:\.\d+)?)\s*(fl\s?oz|milliliters?|millilitres?|ml|grams?|grm|g|ounces?|oz)\b',
      caseSensitive: false,
    ).firstMatch(servingSize);

    if (match == null) return null;

    return _toServingAmount(match.group(1), match.group(2));
  }

  // --- Open Food Facts: Barcode Lookup ---
  static Future<Food?> fetchByBarcode(String barcode) async {
    final cleanedBarcode = barcode.trim();

    if (cleanedBarcode.isEmpty) return null;

    try {
      final uri = Uri.https(
        'world.openfoodfacts.org',
        '/api/v3/product/$cleanedBarcode',
        {
          'fields':
              'product_name,nutriments,serving_size,'
              'serving_quantity,serving_quantity_unit,'
              'product_quantity_unit',
        },
      );

      final response = await http
          .get(
            uri,
            headers: {'User-Agent': _userAgent, 'Accept': 'application/json'},
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        print('Open Food Facts HTTP error: ${response.statusCode}');
        return null;
      }

      final data = jsonDecode(response.body);

      if (data is! Map || data['status'] == 'failure') {
        return null;
      }

      final rawProduct = data['product'];

      if (rawProduct is! Map) return null;

      final product = Map<String, dynamic>.from(rawProduct);

      final rawNutriments = product['nutriments'];

      final nutriments = rawNutriments is Map
          ? rawNutriments
          : <String, dynamic>{};

      // Prefer kcal. Convert kJ to kcal if necessary.
      final caloriesKcal = _toDouble(nutriments['energy-kcal_100g']);

      final caloriesKj = _toDouble(nutriments['energy-kj_100g']);

      final calories =
          caloriesKcal ?? (caloriesKj != null ? caloriesKj / 4.184 : 0.0);

      // Get the actual serving weight when available.
      final serving =
          _toServingAmount(
            product['serving_quantity'],
            product['serving_quantity_unit'],
          ) ??
          _parseServingSize(product['serving_size']?.toString());

      final servingDescription = product['serving_size']?.toString().trim();

      return Food(
        name: product['product_name']?.toString().trim().isNotEmpty == true
            ? product['product_name'].toString()
            : 'Unknown food',
        caloriesPer100Unit: calories,
        proteinPer100Unit: _toDouble(nutriments['proteins_100g']) ?? 0.0,
        carbsPer100Unit: _toDouble(nutriments['carbohydrates_100g']) ?? 0.0,
        fatPer100Unit: _toDouble(nutriments['fat_100g']) ?? 0.0,
        defaultServingAmount: serving?.amount ?? 100.0,
        nutritionUnit: serving?.unit ?? FoodNutritionUnit.grams,
        defaultServingDescription:
            serving != null && servingDescription?.isNotEmpty == true
            ? servingDescription
            : null,
      );
    } catch (e) {
      print('Error fetching barcode $cleanedBarcode: $e');
      return null;
    }
  }

  // --- USDA: Find a nutrient by name ---
  static Map<String, dynamic>? _findNutrient(
    List<dynamic> nutrients,
    List<String> names,
  ) {
    for (final name in names) {
      for (final rawNutrient in nutrients) {
        if (rawNutrient is! Map) continue;

        final nutrient = Map<String, dynamic>.from(rawNutrient);

        final nutrientName = (nutrient['nutrientName'] ?? '')
            .toString()
            .toLowerCase();

        if (nutrientName == name.toLowerCase()) {
          return nutrient;
        }
      }
    }

    return null;
  }

  static double _nutrientValue(List<dynamic> nutrients, List<String> names) {
    final nutrient = _findNutrient(nutrients, names);

    return _toDouble(nutrient?['value']) ?? 0.0;
  }

  // Handle USDA energy values expressed in kcal or kJ.
  static double _caloriesFromUSDA(List<dynamic> nutrients) {
    final nutrient = _findNutrient(nutrients, [
      'Energy',
      'Energy (Atwater General Factors)',
      'Energy (Atwater Specific Factors)',
    ]);

    if (nutrient == null) return 0.0;

    final value = _toDouble(nutrient['value']) ?? 0.0;

    final unit = nutrient['unitName']?.toString().toLowerCase();

    return unit == 'kj' ? value / 4.184 : value;
  }

  // --- USDA FoodData Central: Search by Name ---
  static Future<List<Food>> searchFoods(String query) async {
    final cleanedQuery = query.trim();

    if (cleanedQuery.isEmpty) return [];

    try {
      final key = _apiKey;

      if (key == null || key.isEmpty) {
        print('Missing USDA API key');
        return [];
      }

      final uri = Uri.https('api.nal.usda.gov', '/fdc/v1/foods/search', {
        'api_key': key,
        'query': cleanedQuery,
        'pageSize': '25',
      });

      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        print('USDA HTTP error: ${response.statusCode}');
        return [];
      }

      final data = jsonDecode(response.body);

      if (data is! Map || data['foods'] is! List) {
        return [];
      }

      final List<dynamic> foods = data['foods'];

      return foods.whereType<Map>().map<Food>((rawFood) {
        final food = Map<String, dynamic>.from(rawFood);

        final rawNutrients = food['foodNutrients'];

        final nutrients = rawNutrients is List ? rawNutrients : <dynamic>[];

        // Preserve decimal nutritional values.
        final calories = _caloriesFromUSDA(nutrients);

        final protein = _nutrientValue(nutrients, ['Protein']);

        final carbs = _nutrientValue(nutrients, [
          'Carbohydrate, by difference',
        ]);

        final fat = _nutrientValue(nutrients, ['Total lipid (fat)']);

        // Extract USDA serving information.
        final serving = _toServingAmount(
          food['servingSize'],
          food['servingSizeUnit'],
        );

        final isBranded = food['dataType']?.toString() == 'Branded';

        // USDA branded products can use either a 100g or 100ml
        // nutritional basis. Non-branded foods use a 100g basis.
        final nutritionUnit =
            isBranded && serving?.unit == FoodNutritionUnit.milliliters
            ? FoodNutritionUnit.milliliters
            : FoodNutritionUnit.grams;

        // Only use servings compatible with the nutritional basis.
        final compatibleServing =
            serving != null && serving.unit == nutritionUnit ? serving : null;

        final householdServing = food['householdServingFullText']
            ?.toString()
            .trim();

        final servingDescription = compatibleServing == null
            ? null
            : householdServing?.isNotEmpty == true
            ? householdServing
            : _formatServingAmount(compatibleServing);

        return Food(
          name: food['description']?.toString() ?? 'Unknown food',
          caloriesPer100Unit: calories,
          proteinPer100Unit: protein,
          carbsPer100Unit: carbs,
          fatPer100Unit: fat,
          defaultServingAmount: serving?.amount ?? 100.0,
          nutritionUnit: nutritionUnit,
          defaultServingDescription: servingDescription,
        );
      }).toList();
    } catch (e, st) {
      print('Error searching USDA foods for "$cleanedQuery": $e');
      print(st);
      return [];
    }
  }

  // --- Fetch first Food result by Name ---
  static Future<Food?> fetchByName(String query) async {
    final results = await searchFoods(query);

    if (results.isEmpty) return null;

    return results.first;
  }
}
