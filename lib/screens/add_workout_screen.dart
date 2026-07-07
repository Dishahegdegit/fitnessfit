import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({super.key});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController caloriesController = TextEditingController();
  final StorageService storage = StorageService();

  String category = "Cardio";

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'Cardio',     'icon': Icons.directions_run, 'color': AppColors.fieryTerracotta},
    {'name': 'Chest',      'icon': Icons.accessibility_new, 'color': AppColors.darkCyan},
    {'name': 'Back',       'icon': Icons.flip, 'color': AppColors.stormyTeal},
    {'name': 'Shoulders',  'icon': Icons.sports_martial_arts, 'color': AppColors.espresso},
    {'name': 'Legs',       'icon': Icons.directions_walk, 'color': AppColors.fieryTerracotta},
    {'name': 'Biceps',     'icon': Icons.fitness_center, 'color': AppColors.darkCyan},
    {'name': 'Triceps',    'icon': Icons.fitness_center, 'color': AppColors.stormyTeal},
    {'name': 'Yoga',       'icon': Icons.self_improvement, 'color': AppColors.wheat},
    {'name': 'Running',    'icon': Icons.run_circle, 'color': AppColors.fieryTerracotta},
    {'name': 'Cycling',    'icon': Icons.pedal_bike, 'color': AppColors.darkCyan},
    {'name': 'HIIT',       'icon': Icons.flash_on, 'color': AppColors.espresso},
    {'name': 'Swimming',   'icon': Icons.pool, 'color': AppColors.stormyTeal},
  ];

  Future<void> saveWorkout() async {
    if (!_formKey.currentState!.validate()) return;

    List<WorkoutModel> workouts = await storage.getWorkouts();
    workouts.add(WorkoutModel(
      name: nameController.text.trim(),
      category: category,
      duration: int.parse(durationController.text),
      calories: int.parse(caloriesController.text),
      date: DateTime.now(),
    ));
    await storage.saveWorkouts(workouts);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Workout added successfully 💪"),
          backgroundColor: AppColors.darkCyan,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    durationController.dispose();
    caloriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.stormyTeal,
            elevation: 0,
            title: Text(
              "New Workout",
              style: TextStyle(color: isDark ? AppColors.wheat : Colors.white),
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: isDark ? AppColors.wheat : Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Workout name ──────────────────────────────────────
                  _sectionLabel("Workout Details", isDark),
                  const SizedBox(height: 12),

                  _formField(
                    controller: nameController,
                    label: "Workout Name",
                    hint: "e.g. Morning Run",
                    icon: Icons.fitness_center,
                    isDark: isDark,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? "Please enter a name" : null,
                  ),

                  const SizedBox(height: 20),

                  // ── Category ──────────────────────────────────────────
                  _sectionLabel("Category", isDark),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 46,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, i) {
                        final cat = _categories[i]['name'] as String;
                        final selected = category == cat;
                        final catColor = _categories[i]['color'] as Color;
                        final isWheat = catColor == AppColors.wheat;
                        return GestureDetector(
                          onTap: () => setState(() => category = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? catColor
                                  : (isDark ? AppColors.darkCard : Colors.white),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? catColor
                                    : catColor.withValues(alpha: 0.40),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _categories[i]['icon'] as IconData,
                                  size: 14,
                                  color: selected
                                      ? (isWheat ? AppColors.espresso : Colors.white)
                                      : catColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  cat,
                                  style: TextStyle(
                                    color: selected
                                        ? (isWheat ? AppColors.espresso : Colors.white)
                                        : (isDark ? AppColors.wheat : AppColors.lightText),
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),
                  _sectionLabel("Stats", isDark),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _formField(
                          controller: durationController,
                          label: "Duration",
                          hint: "30",
                          icon: Icons.timer_outlined,
                          suffix: "min",
                          isDark: isDark,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return "Required";
                            }
                            if (int.tryParse(v) == null) return "Invalid";
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _formField(
                          controller: caloriesController,
                          label: "Calories",
                          hint: "250",
                          icon: Icons.local_fire_department,
                          suffix: "kcal",
                          isDark: isDark,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return "Required";
                            }
                            if (int.tryParse(v) == null) return "Invalid";
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 36),

                  // ── Save button ───────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: saveWorkout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.fieryTerracotta,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.save_outlined),
                      label: const Text(
                        "Save Workout",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text, bool isDark) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        color: isDark
            ? AppColors.fieryTerracotta
            : AppColors.stormyTeal,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.4,
      ),
    );
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    String? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType ?? TextInputType.text,
      style: TextStyle(
        color: isDark ? AppColors.wheat : AppColors.lightText,
        fontWeight: FontWeight.w500,
      ),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: isDark ? AppColors.wheat : AppColors.darkCyan),
        suffixText: suffix,
        suffixStyle: TextStyle(
          color: isDark
              ? AppColors.wheat.withValues(alpha: 0.55)
              : AppColors.lightSubtext,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}