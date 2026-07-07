import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/workout_model.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final StorageService storage = StorageService();
  List<WorkoutModel> workouts = [];
  bool loading = true;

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

  Future<void> loadData() async {
    workouts = await storage.getWorkouts();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        int totalCalories = 0;
        int totalMinutes = 0;
        int todayWorkout = 0;
        final today = DateTime.now();

        for (var w in workouts) {
          totalCalories += w.calories;
          totalMinutes += w.duration;
          if (w.date.year == today.year &&
              w.date.month == today.month &&
              w.date.day == today.day) {
            todayWorkout++;
          }
        }

        final double avgCalories =
            workouts.isEmpty ? 0 : totalCalories / workouts.length;
        final double avgDuration =
            workouts.isEmpty ? 0 : totalMinutes / workouts.length;
        final double weeklyProgress =
            workouts.length >= 7 ? 1 : workouts.length / 7;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.stormyTeal,
            elevation: 0,
            title: Text(
              "Progress 📈",
              style: TextStyle(color: isDark ? AppColors.wheat : Colors.white),
            ),
          ),
          body: loading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.fieryTerracotta,
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.fieryTerracotta,
                  onRefresh: loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Summary grid (Colorful cards) ──────────────────────
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.50,
                          children: [
                            _statCard(
                              isDark: isDark,
                              icon: Icons.fitness_center,
                              label: "Total Workouts",
                              value: "${workouts.length}",
                              color: AppColors.darkCyan,
                            ),
                            _statCard(
                              isDark: isDark,
                              icon: Icons.local_fire_department,
                              label: "Calories Burned",
                              value: "$totalCalories",
                              unit: "kcal",
                              color: AppColors.fieryTerracotta,
                            ),
                            _statCard(
                              isDark: isDark,
                              icon: Icons.timer_outlined,
                              label: "Total Time",
                              value: "$totalMinutes",
                              unit: "mins",
                              color: AppColors.stormyTeal,
                            ),
                            _statCard(
                              isDark: isDark,
                              icon: Icons.today,
                              label: "Today",
                              value: "$todayWorkout",
                              unit: "sessions",
                              color: Colors.greenAccent.shade700,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // ── Weekly goal ───────────────────────────────────
                        _sectionLabel("Weekly Goal", isDark),
                        const SizedBox(height: 12),
                        _weeklyGoalCard(weeklyProgress, isDark),

                        const SizedBox(height: 24),

                        // ── Averages ──────────────────────────────────────
                        _sectionLabel("Averages", isDark),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _avgCard(
                                isDark: isDark,
                                label: "Avg. Calories",
                                value: "${avgCalories.toStringAsFixed(0)} kcal",
                                icon: Icons.whatshot,
                                color: AppColors.fieryTerracotta,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _avgCard(
                                isDark: isDark,
                                label: "Avg. Duration",
                                value: "${avgDuration.toStringAsFixed(0)} mins",
                                icon: Icons.schedule,
                                color: AppColors.darkCyan,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // ── Pie chart ─────────────────────────────────────
                        _sectionLabel("Workout Breakdown", isDark),
                        const SizedBox(height: 12),
                        _pieChartCard(totalCalories, totalMinutes, isDark),

                        const SizedBox(height: 24),

                        // ── Achievement banner ────────────────────────────
                        _achievementBanner(totalCalories, isDark),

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
      text,
      style: TextStyle(
        color: isDark ? AppColors.wheat : AppColors.lightText,
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _statCard({
    required bool isDark,
    required IconData icon,
    required String label,
    required String value,
    String? unit,
    required Color color,
  }) {
    final isWheat = color == AppColors.wheat;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x08562C2C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: isWheat && !isDark ? AppColors.espresso : color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  textBaseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: isDark ? AppColors.wheat : AppColors.lightText,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    if (unit != null) ...[
                      const SizedBox(width: 3),
                      Text(
                        unit,
                        style: TextStyle(
                          color: isDark ? AppColors.wheat.withValues(alpha: 0.7) : AppColors.lightSubtext,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.wheat.withValues(alpha: 0.55)
                        : AppColors.lightSubtext,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _weeklyGoalCard(double progress, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? AppColors.fieryTerracotta.withValues(alpha: 0.20)
              : AppColors.wheat.withValues(alpha: 0.50),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x08562C2C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${workouts.length} / 7 workouts",
                style: TextStyle(
                  color: isDark ? AppColors.wheat : AppColors.lightText,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                "${(progress * 100).toInt()}% Completed",
                style: const TextStyle(
                  color: AppColors.fieryTerracotta,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1 ? Colors.greenAccent.shade700 : AppColors.fieryTerracotta,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avgCard({
    required bool isDark,
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.30), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x06562C2C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: isDark ? AppColors.wheat : AppColors.lightText,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.wheat.withValues(alpha: 0.55)
                        : AppColors.lightSubtext,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pieChartCard(int totalCalories, int totalMinutes, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.fieryTerracotta.withValues(alpha: 0.18)
              : AppColors.wheat.withValues(alpha: 0.50),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x08562C2C),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 230,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 45,
                sectionsSpace: 3,
                sections: [
                  PieChartSectionData(
                    value: totalCalories == 0 ? 1 : totalCalories.toDouble(),
                    color: AppColors.fieryTerracotta,
                    title: "Kcal",
                    radius: 70,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  PieChartSectionData(
                    value: totalMinutes == 0 ? 1 : totalMinutes.toDouble(),
                    color: AppColors.darkCyan,
                    title: "Mins",
                    radius: 70,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  PieChartSectionData(
                    value: workouts.isEmpty ? 1 : workouts.length.toDouble(),
                    color: AppColors.wheat,
                    title: "Sets",
                    radius: 70,
                    titleStyle: const TextStyle(
                      color: AppColors.espresso,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend(AppColors.fieryTerracotta, "Calories", isDark),
              const SizedBox(width: 20),
              _legend(AppColors.darkCyan, "Minutes", isDark),
              const SizedBox(width: 20),
              _legend(AppColors.wheat, "Sessions", isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: isDark ? AppColors.wheat.withValues(alpha: 0.70) : AppColors.lightSubtext,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _achievementBanner(int totalCalories, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.fieryTerracotta, AppColors.espresso],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.fieryTerracotta.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text("🏆", style: TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Excellent Progress!",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  workouts.isEmpty
                      ? "Start your fitness journey by adding your first workout."
                      : "You've logged ${workouts.length} workouts · $totalCalories kcal total!",
                  style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}