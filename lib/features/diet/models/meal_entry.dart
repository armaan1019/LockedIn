import 'meal.dart';
import 'ingredient.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snacks,
}

class MealEntry {
  final String entryId;
  final Meal meal;
  final DateTime date;
  final MealType? mealType;

  MealEntry({
    required this.entryId,
    required this.meal,
    required this.date,
    this.mealType,
  });

  Map<String, dynamic> toMap() {
    return {
      'meal': meal.toMap(),
      'date': date,
      'mealType': mealType?.name,
    };
  }

  static MealType? _parseMealType(dynamic value) {
    if (value is! String) return null;

    for (final type in MealType.values) {
      if (type.name == value) return type;
    }

    return null;
  }

  factory MealEntry.fromMap(
    String entryId,
    Map<String, dynamic> map,
    List<Ingredient> ingredients,
  ) {
    return MealEntry(
      entryId: entryId,
      meal: Meal.fromMap(
        map['meal'] as Map<String, dynamic>,
        ingredients,
      ),
      date: (map['date'] as dynamic).toDate(),
      mealType: _parseMealType(map['mealType']),
    );
  }
}