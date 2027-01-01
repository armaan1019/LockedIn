import 'package:flutter/material.dart';
import '../models/workout.dart';
import 'exercise_input.dart';
import '../models/exercise.dart';
import '../data/exercise_catalog.dart';

class AddWorkoutForm extends StatefulWidget {
  final void Function(Workout) onSave;
  final Workout? existingWorkout;

  const AddWorkoutForm({super.key, required this.onSave, this.existingWorkout});

  @override
  State<AddWorkoutForm> createState() => _AddWorkoutFormState();
}

class _AddWorkoutFormState extends State<AddWorkoutForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late List<ExerciseInput> _exerciseInputs;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingWorkout?.title ?? '',
    );

    if (widget.existingWorkout != null) {
      _exerciseInputs = widget.existingWorkout!.exercises
          .map(
            (e) => ExerciseInput(
              name: e.name,
              exerciseId: e.exerciseId,
              sets: e.sets,
              reps: e.reps,
            ),
          )
          .toList();
    } else {
      _exerciseInputs = [ExerciseInput()];
    }
  }

  void _reorderExercises(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final exercise = _exerciseInputs.removeAt(oldIndex);
      _exerciseInputs.insert(newIndex, exercise);
    });
  }

  void _addExerciseField() =>
      setState(() => _exerciseInputs.add(ExerciseInput()));

  void _removeExerciseField(int index) {
    setState(() {
      final removed = _exerciseInputs.removeAt(index);
      removed.dispose();
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final exercises = _exerciseInputs.map((input) {
      final definition = ExerciseCatalog.findById(input.exerciseId!)!;

      return Exercise(
        exerciseId: definition.id,
        name: definition.name,
        sets: int.parse(input.setsController.text),
        reps: int.parse(input.repsController.text),
      );
    }).toList();

    final workout = Workout(
      id: widget.existingWorkout?.id ?? '',
      title: _titleController.text.trim(),
      exercises: exercises,
      duration: exercises.length * 10,
      calories: exercises.length * 50,
    );

    widget.onSave(workout);
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (var input in _exerciseInputs) input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existingWorkout != null
                    ? 'Edit Workout'
                    : 'Add New Workout',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Workout Title'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              const Text(
                'Exercises',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,

                itemCount: _exerciseInputs.length,

                onReorder: _reorderExercises,

                itemBuilder: (context, index) {
                  final input = _exerciseInputs[index];

                  return Column(
                    key: ObjectKey(input),
                    children: [
                      ExerciseInputField(input: input, index: index),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (_exerciseInputs.length > 1)
                            IconButton(
                              icon: const Icon(
                                Icons.remove_circle,
                                color: Colors.red,
                              ),
                              onPressed: () => _removeExerciseField(index),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _addExerciseField,
                      child: const Text('Add Exercise'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      child: const Text('Save Workout'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
