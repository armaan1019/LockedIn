import 'package:flutter/material.dart';
import '../data/exercise_catalog.dart';

class ExerciseInput {
  final TextEditingController nameController;
  final TextEditingController setsController;
  final TextEditingController repsController;

  final FocusNode nameFocusNode;

  String? exerciseId;

  ExerciseInput({String? name, this.exerciseId, int? sets, int? reps})
    : nameController = TextEditingController(text: name ?? ''),
      setsController = TextEditingController(text: sets?.toString() ?? ''),
      repsController = TextEditingController(text: reps?.toString() ?? ''),
      nameFocusNode = FocusNode();

  void dispose() {
    nameController.dispose();
    setsController.dispose();
    repsController.dispose();
    nameFocusNode.dispose();
  }
}

class ExerciseInputField extends StatelessWidget {
  final ExerciseInput input;
  final int index;

  const ExerciseInputField({
    super.key,
    required this.input,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.drag_handle, color: Colors.grey),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            flex: 3,
            child: RawAutocomplete<ExerciseDefinition>(
              textEditingController: input.nameController,
              focusNode: input.nameFocusNode,
              displayStringForOption: (option) => option.name,

              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.trim().isEmpty) {
                  return const [];
                }

                return ExerciseCatalog.search(textEditingValue.text);
              },

              onSelected: (exercise) {
                input.exerciseId = exercise.id;
              },

              fieldViewBuilder:
                  (context, controller, focusNode, onFieldSubmitted) {
                    return TextFormField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: const InputDecoration(labelText: 'Exercise'),

                      onChanged: (_) {
                        // Any manual change invalidates the previous selection.
                        input.exerciseId = null;
                      },

                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Required';
                        }

                        if (input.exerciseId == null) {
                          return 'Select an exercise';
                        }

                        final selectedExercise = ExerciseCatalog.findById(
                          input.exerciseId!,
                        );

                        if (selectedExercise == null ||
                            selectedExercise.name != value.trim()) {
                          return 'Select an exercise';
                        }

                        return null;
                      },
                    );
                  },

              optionsViewBuilder: (context, onSelected, options) {
                final exerciseOptions = options.toList();

                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width * 0.58,
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: exerciseOptions.length,
                          itemBuilder: (context, index) {
                            final exercise = exerciseOptions[index];

                            return ListTile(
                              dense: true,
                              title: Text(exercise.name),
                              onTap: () => onSelected(exercise),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: TextFormField(
              controller: input.setsController,
              decoration: const InputDecoration(labelText: 'Sets'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || int.tryParse(v) == null ? 'Num' : null,
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: TextFormField(
              controller: input.repsController,
              decoration: const InputDecoration(labelText: 'Reps'),
              keyboardType: TextInputType.number,
              validator: (v) =>
                  v == null || int.tryParse(v) == null ? 'Num' : null,
            ),
          ),
        ],
      ),
    );
  }
}
