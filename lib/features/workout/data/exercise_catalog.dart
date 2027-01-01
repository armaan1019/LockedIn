class ExerciseDefinition {
  final String id;
  final String name;
  final List<String> aliases;

  const ExerciseDefinition({
    required this.id,
    required this.name,
    this.aliases = const [],
  });
}

class ExerciseCatalog {
  static const List<ExerciseDefinition> exercises = [
    // CHEST
    ExerciseDefinition(
      id: 'barbell_bench_press',
      name: 'Barbell Bench Press',
      aliases: ['flat bench press', 'flat barbell bench press'],
    ),
    ExerciseDefinition(
      id: 'incline_barbell_bench_press',
      name: 'Incline Barbell Bench Press',
    ),
    ExerciseDefinition(
      id: 'decline_barbell_bench_press',
      name: 'Decline Barbell Bench Press',
    ),
    ExerciseDefinition(
      id: 'dumbbell_bench_press',
      name: 'Dumbbell Bench Press',
      aliases: ['flat dumbbell bench press'],
    ),
    ExerciseDefinition(
      id: 'incline_dumbbell_bench_press',
      name: 'Incline Dumbbell Bench Press',
    ),
    ExerciseDefinition(
      id: 'decline_dumbbell_bench_press',
      name: 'Decline Dumbbell Bench Press',
    ),
    ExerciseDefinition(
      id: 'machine_chest_press',
      name: 'Machine Chest Press',
    ),
    ExerciseDefinition(
      id: 'cable_chest_fly',
      name: 'Cable Chest Fly',
    ),
    ExerciseDefinition(
      id: 'push_up',
      name: 'Push-Up',
      aliases: ['push up'],
    ),

    // BACK
    ExerciseDefinition(
      id: 'pull_up',
      name: 'Pull-Up',
      aliases: ['pull up'],
    ),
    ExerciseDefinition(
      id: 'weighted_pull_up',
      name: 'Weighted Pull-Up',
      aliases: ['weighted pull up'],
    ),
    ExerciseDefinition(
      id: 'chin_up',
      name: 'Chin-Up',
      aliases: ['chin up'],
    ),
    ExerciseDefinition(
      id: 'lat_pulldown',
      name: 'Lat Pulldown',
    ),
    ExerciseDefinition(
      id: 'single_arm_pulldown',
      name: 'Single Arm Pulldown',
    ),
    ExerciseDefinition(
      id: 'lat_pullover',
      name: 'Lat Pullover',
    ),
    ExerciseDefinition(
      id: 'barbell_row',
      name: 'Barbell Row',
    ),
    ExerciseDefinition(
      id: 'dumbbell_row',
      name: 'Dumbbell Row',
    ),
    ExerciseDefinition(
      id: 'seated_cable_row',
      name: 'Seated Cable Row',
    ),

    // SHOULDERS
    ExerciseDefinition(
      id: 'barbell_overhead_press',
      name: 'Barbell Overhead Press',
    ),
    ExerciseDefinition(
      id: 'dumbbell_shoulder_press',
      name: 'Dumbbell Shoulder Press',
    ),
    ExerciseDefinition(
      id: 'lateral_raise',
      name: 'Lateral Raise',
    ),
    ExerciseDefinition(
      id: 'front_raise',
      name: 'Front Raise',
    ),
    ExerciseDefinition(
      id: 'rear_delt_fly',
      name: 'Rear Delt Fly',
    ),
    ExerciseDefinition(
      id: 'face_pull',
      name: 'Face Pull',
    ),

    // LEGS
    ExerciseDefinition(
      id: 'barbell_back_squat',
      name: 'Barbell Back Squat',
    ),
    ExerciseDefinition(
      id: 'front_squat',
      name: 'Front Squat',
    ),
    ExerciseDefinition(
      id: 'goblet_squat',
      name: 'Goblet Squat',
    ),
    ExerciseDefinition(
      id: 'leg_press',
      name: 'Leg Press',
    ),
    ExerciseDefinition(
      id: 'bulgarian_split_squat',
      name: 'Bulgarian Split Squat',
    ),
    ExerciseDefinition(
      id: 'romanian_deadlift',
      name: 'Romanian Deadlift',
    ),
    ExerciseDefinition(
      id: 'deadlift',
      name: 'Conventional Deadlift',
      aliases: ['deadlift'],
    ),
    ExerciseDefinition(
      id: 'leg_extension',
      name: 'Leg Extension',
    ),
    ExerciseDefinition(
      id: 'seated_leg_curl',
      name: 'Seated Leg Curl',
    ),
    ExerciseDefinition(
      id: 'hip_thrust',
      name: 'Barbell Hip Thrust',
    ),
    ExerciseDefinition(
      id: 'standing_calf_raise',
      name: 'Standing Calf Raise',
    ),
    ExerciseDefinition(
      id: 'pendulum_squat',
      name: 'Pendulum Squat',
    ),
    ExerciseDefinition(
      id: 'hack_squat',
      name: 'Hack Squat',
    ),

    // BICEPS
    ExerciseDefinition(
      id: 'barbell_bicep_curl',
      name: 'Barbell Bicep Curl',
    ),
    ExerciseDefinition(
      id: 'ez_bar_bicep_curl',
      name: 'EZ Bar Bicep Curl',
    ),
    ExerciseDefinition(
      id: 'dumbbell_bicep_curl',
      name: 'Dumbbell Bicep Curl',
    ),
    ExerciseDefinition(
      id: 'hammer_curl',
      name: 'Hammer Curl',
    ),
    ExerciseDefinition(
      id: 'preacher_curl',
      name: 'Preacher Curl',
    ),
    ExerciseDefinition(
      id: 'reverse_dumbbell_bicep_curl',
      name: 'Reverse Dumbbell Bicep Curl',
    ),
    ExerciseDefinition(
      id: 'reverse_ez_bar_bicep_curl',
      name: 'Reverse EZ Bar Bicep Curl',
    ),
    ExerciseDefinition(
      id: 'reverse_barbell_bicep_curl',
      name: 'Reverse Barbell Bicep Curl',
    ),

    // TRICEPS
    ExerciseDefinition(
      id: 'tricep_pushdown',
      name: 'Tricep Pushdown',
    ),
    ExerciseDefinition(
      id: 'skull_crusher',
      name: 'Skull Crusher',
    ),
    ExerciseDefinition(
      id: 'overhead_tricep_extension',
      name: 'Overhead Tricep Extension',
    ),

    // CORE
    ExerciseDefinition(
      id: 'plank',
      name: 'Plank',
    ),
    ExerciseDefinition(
      id: 'crunch',
      name: 'Crunch',
    ),
    ExerciseDefinition(
      id: 'hanging_leg_raise',
      name: 'Hanging Leg Raise',
    ),
    ExerciseDefinition(
      id: 'cable_core_crunch',
      name: 'Cable Core Crunch',
    ),
    ExerciseDefinition(
      id: 'russian_twist',
      name: 'Russian Twist',
    ),
    ExerciseDefinition(
      id: 'lying_leg_raises',
      name: 'Lying Leg Raises',
    ),
    ExerciseDefinition(
      id: 'ab_wheel_rollout',
      name: 'Ab Wheel Rollout',
    ),
    ExerciseDefinition(
      id: 'alternating_cross_v_up',
      name: 'Alternating Cross V-Up',
    ),

    // FOREARMS
    ExerciseDefinition(
      id: 'behind_the_back_barbell_wrist_curl',
      name: 'Behind-the-Back Barbell Wrist Curl',
    ),
    ExerciseDefinition(
      id: 'seated_dumbbell_reverse_curl',
      name: 'Seated Dumbbell Reverse Curl',
    ),
    ExerciseDefinition(
      id: 'seated_dumbbell_wrist_curl',
      name: 'Seated Dumbbell Wrist Curl',
    ),
  ];

  // Normalize text so searches are case-insensitive
  // and punctuation differences don't matter.
  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
  }

  // Search exercises by their canonical name or aliases.
  static List<ExerciseDefinition> search(String query) {
    final normalizedQuery = _normalize(query);

    if (normalizedQuery.isEmpty) return [];

    return exercises.where((exercise) {
      final searchableTerms = [
        exercise.name,
        ...exercise.aliases,
      ];

      return searchableTerms.any(
        (term) => _normalize(term).contains(normalizedQuery),
      );
    }).toList();
  }

  // Retrieve a specific exercise using its permanent ID.
  static ExerciseDefinition? findById(String id) {
    for (final exercise in exercises) {
      if (exercise.id == id) {
        return exercise;
      }
    }

    return null;
  }
}