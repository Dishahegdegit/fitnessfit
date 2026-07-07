import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import 'add_workout_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final StorageService storage = StorageService();
  List<WorkoutModel> workouts = [];

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'All', 'icon': Icons.apps, 'color': AppColors.stormyTeal},
    {'name': 'Cardio', 'icon': Icons.directions_run, 'color': AppColors.fieryTerracotta},
    {'name': 'Strength', 'icon': Icons.fitness_center, 'color': AppColors.darkCyan},
    {'name': 'Yoga', 'icon': Icons.self_improvement, 'color': AppColors.wheat},
    {'name': 'HIIT', 'icon': Icons.flash_on, 'color': AppColors.espresso},
  ];
  int _selectedCat = 0;

  @override
  void initState() {
    super.initState();
    loadData();
    StorageService.refreshNotifier.addListener(loadData);
  }

  @override
  void dispose() {
    StorageService.refreshNotifier.removeListener(loadData);
    super.dispose();
  }

  void loadData() async {
    workouts = await storage.getWorkouts();
    setState(() {});
  }

  void deleteWorkout(int index) async {
    workouts.removeAt(index);
    await storage.saveWorkouts(workouts);
    setState(() {});
  }

  List<WorkoutModel> get _filtered {
    if (_selectedCat == 0) return workouts;
    final cat = _categories[_selectedCat]['name'] as String;
    return workouts.where((w) => w.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        final filtered = _filtered;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.stormyTeal,
            elevation: 0,
            title: Text(
              "My Workouts 💪",
              style: TextStyle(color: isDark ? AppColors.wheat : Colors.white),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.fieryTerracotta,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.fieryTerracotta.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Text(
                      "${workouts.length} total",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              const SizedBox(height: 12),
              // Category filter chips using various colors
              SizedBox(
                height: 52,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  itemCount: _categories.length,
                  itemBuilder: (context, i) {
                    final selected = _selectedCat == i;
                    final catColor = _categories[i]['color'] as Color;
                    final isWheat = catColor == AppColors.wheat;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCat = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? catColor
                              : (isDark ? AppColors.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? catColor
                                : catColor.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                          boxShadow: selected ? [
                            BoxShadow(
                              color: catColor.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ] : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _categories[i]['icon'] as IconData,
                              size: 16,
                              color: selected
                                  ? (isWheat ? AppColors.espresso : Colors.white)
                                  : catColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _categories[i]['name'] as String,
                              style: TextStyle(
                                color: selected
                                    ? (isWheat ? AppColors.espresso : Colors.white)
                                    : (isDark ? AppColors.wheat : AppColors.lightText),
                                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? _emptyState(isDark)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 100),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final workout = filtered[index];
                          final realIndex = workouts.indexOf(workout);
                          return _workoutTile(workout, realIndex, isDark);
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.fieryTerracotta,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text("Log Workout", style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddWorkoutScreen()),
              );
              loadData();
            },
          ),
        );
      },
    );
  }

  Widget _workoutTile(WorkoutModel workout, int realIndex, bool isDark) {
    // Determine card accent colors dynamically based on category
    Color accentColor;
    switch (workout.category) {
      case 'Cardio':
      case 'Running':
      case 'Cycling':
        accentColor = AppColors.fieryTerracotta;
        break;
      case 'Strength':
      case 'Chest':
      case 'Back':
        accentColor = AppColors.darkCyan;
        break;
      case 'Yoga':
        accentColor = AppColors.wheat;
        break;
      case 'HIIT':
        accentColor = AppColors.espresso;
        break;
      default:
        accentColor = AppColors.stormyTeal;
    }

    final isWheat = accentColor == AppColors.wheat;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: accentColor, width: 5),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0C562C2C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.fitness_center, color: isWheat && !isDark ? AppColors.stormyTeal : accentColor, size: 24),
        ),
        title: Text(
          workout.name,
          style: TextStyle(
            color: isDark ? AppColors.wheat : AppColors.lightText,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            "${workout.category} · ${workout.duration} mins",
            style: TextStyle(
              color: isDark ? AppColors.wheat.withValues(alpha: 0.6) : AppColors.lightSubtext,
              fontSize: 13,
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accentColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                "${workout.calories} kcal",
                style: TextStyle(
                  color: isWheat && !isDark ? AppColors.espresso : accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.fieryTerracotta),
              onPressed: () => _confirmDelete(realIndex, isDark),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(int index, bool isDark) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          "Delete Workout?",
          style: TextStyle(color: isDark ? AppColors.wheat : AppColors.lightText),
        ),
        content: Text(
          "This action cannot be undone.",
          style: TextStyle(
            color: isDark ? AppColors.wheat.withValues(alpha: 0.65) : AppColors.lightSubtext,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: isDark ? AppColors.wheat.withValues(alpha: 0.7) : AppColors.lightSubtext),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteWorkout(index);
            },
            child: const Text("Delete",
                style: TextStyle(color: AppColors.fieryTerracotta, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.fieryTerracotta.withValues(alpha: 0.1),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 64,
              color: AppColors.fieryTerracotta,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            "No workouts here yet!",
            style: TextStyle(
              color: isDark ? AppColors.wheat : AppColors.lightText,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tap the Log Workout button to add one.",
            style: TextStyle(
              color: isDark ? AppColors.wheat.withValues(alpha: 0.55) : AppColors.lightSubtext,
            ),
          ),
        ],
      ),
    );
  }
}