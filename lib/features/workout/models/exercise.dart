class Exercise {
  final String? exerciseId;
  final String name;
  final int sets;
  final int reps;

  Exercise({
    this.exerciseId,
    required this.name,
    required this.sets,
    required this.reps,
  });

  Map<String, dynamic> toMap() {
    return {
      if (exerciseId != null) 'exerciseId': exerciseId,
      'name': name,
      'sets': sets,
      'reps': reps,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      exerciseId: map['exerciseId'] as String?,
      name: map['name'] as String,
      sets: map['sets'] as int,
      reps: map['reps'] as int,
    );
  }
}