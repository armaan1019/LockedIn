import 'package:flutter/material.dart';
import '../models/meal_entry.dart';

class MealCategoryCard extends StatefulWidget {
  final String title;
  final List<MealEntry> meals;

  final VoidCallback onAdd;
  final ValueChanged<MealEntry> onEdit;
  final ValueChanged<MealEntry> onDelete;

  const MealCategoryCard({
    super.key,
    required this.title,
    required this.meals,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<MealCategoryCard> createState() =>
      _MealCategoryCardState();
}

class _MealCategoryCardState extends State<MealCategoryCard> {
  bool _isExpanded = false;

  int get _totalCalories => widget.meals.fold(
        0,
        (sum, entry) => sum + entry.meal.calories,
      );

  int get _totalProtein => widget.meals.fold(
        0,
        (sum, entry) => sum + entry.meal.protein,
      );

  int get _totalCarbs => widget.meals.fold(
        0,
        (sum, entry) => sum + entry.meal.carbs,
      );

  int get _totalFat => widget.meals.fold(
        0,
        (sum, entry) => sum + entry.meal.fat,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outline.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          // Category header
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${widget.meals.length} ${widget.meals.length == 1 ? 'food' : 'foods'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    '$_totalCalories kcal',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Add food button
                  IconButton(
                    tooltip: 'Add to ${widget.title}',
                    onPressed: widget.onAdd,
                    icon: Icon(
                      Icons.add_circle_outline,
                      color: colors.primary,
                    ),
                  ),

                  // Expand / collapse indicator
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expanded content
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isExpanded
                ? _buildExpandedContent(context)
                : const SizedBox(
                    width: double.infinity,
                    height: 0,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        Divider(
          height: 1,
          color: colors.outline.withValues(alpha: 0.25),
        ),

        if (widget.meals.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No food added yet',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          )
        else ...[
          // Individual food entries
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (int i = 0; i < widget.meals.length; i++) ...[
                  _buildMealRow(context, widget.meals[i]),

                  if (i != widget.meals.length - 1)
                    Divider(
                      height: 1,
                      color: colors.outline.withValues(alpha: 0.2),
                    ),
                ],
              ],
            ),
          ),

          // Category macro summary
          Divider(
            height: 1,
            color: colors.outline.withValues(alpha: 0.25),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            child: Row(
              children: [
                _buildMacro('Protein', _totalProtein, 'g'),
                _buildMacro('Carbs', _totalCarbs, 'g'),
                _buildMacro('Fat', _totalFat, 'g'),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMealRow(BuildContext context, MealEntry entry) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Food name and macros
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.meal.name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'P: ${entry.meal.protein}g  •  '
                  'C: ${entry.meal.carbs}g  •  '
                  'F: ${entry.meal.fat}g',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Calories
          Text(
            '${entry.meal.calories} kcal',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(width: 4),

          // Edit / delete menu
          PopupMenuButton<String>(
            tooltip: 'Meal options',
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (value) {
              if (value == 'edit') {
                widget.onEdit(entry);
              } else if (value == 'delete') {
                widget.onDelete(entry);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 20),
                    SizedBox(width: 10),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 20),
                    SizedBox(width: 10),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacro(String label, int value, String unit) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value$unit',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
