class Food {
  final String name;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double defaultServingGrams;

  Food({
    required this.name,
    required num caloriesPer100g,
    required num proteinPer100g,
    required num carbsPer100g,
    required num fatPer100g,
    num defaultServingGrams = 100.0,
  }) : caloriesPer100g = caloriesPer100g.toDouble(),
       proteinPer100g = proteinPer100g.toDouble(),
       carbsPer100g = carbsPer100g.toDouble(),
       fatPer100g = fatPer100g.toDouble(),
       defaultServingGrams = defaultServingGrams.toDouble();

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'calories': caloriesPer100g,
      'protein': proteinPer100g,
      'carbs': carbsPer100g,
      'fat': fatPer100g,
      'defaultServingGrams': defaultServingGrams,
    };
  }

  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      name: map['name'] as String,
      caloriesPer100g: map['calories'] as num,
      proteinPer100g: map['protein'] as num,
      carbsPer100g: map['carbs'] as num,
      fatPer100g: map['fat'] as num,
      defaultServingGrams:
          (map['defaultServingGrams'] as num?) ?? 100.0,
    );
  }

  // Calculate nutrition for a given serving count
  int caloriesForServings(double servings) =>
      ((caloriesPer100g / 100) * defaultServingGrams * servings).round();

  double proteinForServings(double servings) =>
      (proteinPer100g / 100) * defaultServingGrams * servings;

  double carbsForServings(double servings) =>
      (carbsPer100g / 100) * defaultServingGrams * servings;

  double fatForServings(double servings) =>
      (fatPer100g / 100) * defaultServingGrams * servings;
}