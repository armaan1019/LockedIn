import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/food.dart';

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

  // Convert API values into doubles.
  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  // Convert supported weight units into grams.
  // Volume units (ml) are intentionally not converted to grams.
  static double? _toGrams(dynamic amount, dynamic unit) {
    final value = _toDouble(amount);

    if (value == null || value <= 0) return null;

    final normalizedUnit = unit?.toString().trim().toLowerCase();

    switch (normalizedUnit) {
      case 'g':
      case 'gram':
      case 'grams':
      case 'grm':
        return value;

      case 'oz':
      case 'onz':
      case 'ounce':
      case 'ounces':
        return value * 28.349523125;

      case 'lb':
      case 'lbs':
      case 'pound':
      case 'pounds':
        return value * 453.59237;

      case 'kg':
      case 'kilogram':
      case 'kilograms':
        return value * 1000;

      default:
        return null;
    }
  }

  // Fallback for Open Food Facts products that only
  // provide a readable serving size.
  static double? _parseServingSize(String? servingSize) {
    if (servingSize == null || servingSize.isEmpty) return null;

    // Prefer grams if both grams and ounces are present.
    final gramMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*(?:g|grams?)\b',
      caseSensitive: false,
    ).firstMatch(servingSize);

    if (gramMatch != null) {
      return _toGrams(gramMatch.group(1), 'g');
    }

    final ounceMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*(?:oz|ounces?)\b',
      caseSensitive: false,
    ).firstMatch(servingSize);

    if (ounceMatch != null) {
      return _toGrams(ounceMatch.group(1), 'oz');
    }

    return null;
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
              'serving_quantity,serving_quantity_unit',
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
      final servingGrams =
          _toGrams(
            product['serving_quantity'],
            product['serving_quantity_unit'],
          ) ??
          _parseServingSize(product['serving_size']?.toString());

      return Food(
        name: product['product_name']?.toString().trim().isNotEmpty == true
            ? product['product_name'].toString()
            : 'Unknown food',
        caloriesPer100g: calories,
        proteinPer100g: _toDouble(nutriments['proteins_100g']) ?? 0.0,
        carbsPer100g: _toDouble(nutriments['carbohydrates_100g']) ?? 0.0,
        fatPer100g: _toDouble(nutriments['fat_100g']) ?? 0.0,
        defaultServingGrams: servingGrams ?? 100.0,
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

        // USDA branded products can provide their serving
        // weight in grams or ounces.
        final servingGrams = _toGrams(
          food['servingSize'],
          food['servingSizeUnit'],
        );

        return Food(
          name: food['description']?.toString() ?? 'Unknown food',
          caloriesPer100g: calories,
          proteinPer100g: protein,
          carbsPer100g: carbs,
          fatPer100g: fat,
          defaultServingGrams: servingGrams ?? 100.0,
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