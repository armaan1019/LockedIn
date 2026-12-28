enum FoodNutritionUnit {
  grams,
  milliliters;

  String get abbreviation {
    switch (this) {
      case FoodNutritionUnit.grams:
        return 'g';
      case FoodNutritionUnit.milliliters:
        return 'ml';
    }
  }
}

class Food {
  final String name;

  // Nutritional values per 100 grams or 100 milliliters.
  final double caloriesPer100Unit;
  final double proteinPer100Unit;
  final double carbsPer100Unit;
  final double fatPer100Unit;

  // Unit used by the nutritional baseline.
  final FoodNutritionUnit nutritionUnit;

  // Default serving, measured in nutritionUnit.
  final double defaultServingAmount;
  final String? defaultServingDescription;

  Food({
    required this.name,
    required num caloriesPer100Unit,
    required num proteinPer100Unit,
    required num carbsPer100Unit,
    required num fatPer100Unit,
    this.nutritionUnit = FoodNutritionUnit.grams,
    num defaultServingAmount = 100.0,
    this.defaultServingDescription,
  }) : caloriesPer100Unit = caloriesPer100Unit.toDouble(),
       proteinPer100Unit = proteinPer100Unit.toDouble(),
       carbsPer100Unit = carbsPer100Unit.toDouble(),
       fatPer100Unit = fatPer100Unit.toDouble(),
       defaultServingAmount = defaultServingAmount.toDouble();

  bool get hasServing =>
      defaultServingDescription != null &&
      defaultServingDescription!.trim().isNotEmpty &&
      defaultServingAmount > 0;

  String get per100Label => 'per 100 ${nutritionUnit.abbreviation}';

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'calories': caloriesPer100Unit,
      'protein': proteinPer100Unit,
      'carbs': carbsPer100Unit,
      'fat': fatPer100Unit,
      'nutritionUnit': nutritionUnit.name,
      'defaultServingAmount': defaultServingAmount,
      'defaultServingDescription': defaultServingDescription,
    };
  }

  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      name: map['name'] as String,
      caloriesPer100Unit: map['calories'] as num,
      proteinPer100Unit: map['protein'] as num,
      carbsPer100Unit: map['carbs'] as num,
      fatPer100Unit: map['fat'] as num,

      nutritionUnit: FoodNutritionUnit.values.firstWhere(
        (unit) => unit.name == map['nutritionUnit'],
        orElse: () => FoodNutritionUnit.grams,
      ),

      defaultServingAmount:
          (map['defaultServingAmount'] as num?) ??
          (map['defaultServingGrams'] as num?) ??
          100.0,

      defaultServingDescription: map['defaultServingDescription'] as String?,
    );
  }

  // Calculate nutrition for a given serving count.
  int caloriesForServings(double servings) =>
      ((caloriesPer100Unit / 100) * defaultServingAmount * servings).round();

  double proteinForServings(double servings) =>
      (proteinPer100Unit / 100) * defaultServingAmount * servings;

  double carbsForServings(double servings) =>
      (carbsPer100Unit / 100) * defaultServingAmount * servings;

  double fatForServings(double servings) =>
      (fatPer100Unit / 100) * defaultServingAmount * servings;
}
