import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../utils/app_colors.dart';

class WorkoutCard extends StatelessWidget {
  final WorkoutModel workout;
  final VoidCallback onDelete;

  const WorkoutCard({
    super.key,
    required this.workout,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.wheat,
          child: const Icon(
            Icons.fitness_center,
            color: AppColors.darkCyan,
          ),
        ),
        title: Text(workout.name),
        subtitle: Text(
          "${workout.category}\n${workout.duration} mins • ${workout.calories} kcal",
        ),
        isThreeLine: true,
        trailing: IconButton(
          onPressed: onDelete,
          icon: const Icon(
            Icons.delete,
            color: Colors.red,
          ),
        ),
      ),
    );
  }
}