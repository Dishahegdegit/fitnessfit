import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/workout_model.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import 'add_workout_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onTabSwitch;
  const HomeScreen({super.key, this.onTabSwitch});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final StorageService storage = StorageService();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  List<WorkoutModel> workouts = [];
  String name = "User";
  int water = 0;
  double bmi = 0;
  int totalCalories = 0;
  int totalMinutes = 0;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    loadData();
    StorageService.refreshNotifier.addListener(loadData);
  }

  @override
  void dispose() {
    StorageService.refreshNotifier.removeListener(loadData);
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    workouts = await storage.getWorkouts();
    final profile = await storage.getProfile();
    name = profile["name"] ?? "User";
    water = await storage.getWater();
    final double height = double.tryParse(profile["height"] ?? "0") ?? 0;
    final double weight = double.tryParse(profile["weight"] ?? "0") ?? 0;
    if (height > 0) bmi = weight / ((height / 100) * (height / 100));
    totalCalories = 0;
    totalMinutes = 0;
    for (var w in workouts) {
      totalCalories += w.calories;
      totalMinutes += w.duration;
    }
    setState(() {});
    _animCtrl.forward(from: 0);
  }

  String greeting() {
    final int h = DateTime.now().hour;
    if (h < 12) return "Good Morning ☀️";
    if (h < 17) return "Good Afternoon 🌤️";
    return "Good Evening 🌙";
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
          body: RefreshIndicator(
            color: AppColors.fieryTerracotta,
            backgroundColor: isDark ? AppColors.darkCard : Colors.white,
            onRefresh: loadData,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(isDark),
                    const SizedBox(height: 20),
                    _buildQuickBanner(isDark),
                    const SizedBox(height: 20),
                    _buildSectionTitle("Today's Overview", isDark),
                    const SizedBox(height: 12),
                    _buildColorfulGrid(isDark),
                    const SizedBox(height: 24),
                    _buildSectionTitle("Recent Workouts", isDark,
                        trailing: "${workouts.length} total"),
                    const SizedBox(height: 12),
                    _buildWorkoutList(isDark),
                    const SizedBox(height: 24),
                    _buildMotivationBanner(isDark),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.fieryTerracotta,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text("Log Workout",
                style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () async {
              await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const AddWorkoutScreen()));
              loadData();
            },
          ),
        );
      },
    );
  }

  // ─── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 20, right: 20, top: 56, bottom: 24),
      decoration: BoxDecoration(
        // Light: stormyTeal header. Dark: deep espresso header
        color: isDark ? AppColors.darkSurface : AppColors.stormyTeal,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.5)
                : AppColors.stormyTeal.withValues(alpha: 0.40),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar ring — Wheat border light, Terracotta border dark
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppColors.fieryTerracotta : AppColors.wheat,
                    width: 2.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: isDark
                      ? AppColors.fieryTerracotta.withValues(alpha: 0.20)
                      : AppColors.wheat.withValues(alpha: 0.30),
                  child: Icon(
                    Icons.person,
                    color: isDark ? AppColors.fieryTerracotta : AppColors.wheat,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting(),
                      style: TextStyle(
                        color: isDark
                            ? AppColors.wheat.withValues(alpha: 0.65)
                            : Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      style: TextStyle(
                        color: isDark ? AppColors.wheat : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
              ),
              // Date chip — Terracotta in both themes
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.fieryTerracotta.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  DateFormat("EEE, dd MMM").format(DateTime.now()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── 3 quick stat pills ─────────────────────────────────────────────
          Row(
            children: [
              _headerPill(Icons.local_fire_department, "$totalCalories", "kcal",
                  AppColors.fieryTerracotta, isDark),
              const SizedBox(width: 10),
              _headerPill(Icons.fitness_center, "${workouts.length}", "sessions",
                  isDark ? AppColors.wheat : Colors.white, isDark),
              const SizedBox(width: 10),
              _headerPill(Icons.water_drop, "$water/8", "glasses",
                  AppColors.darkCyan, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerPill(IconData icon, String val, String unit, Color accentColor, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkCard.withValues(alpha: 0.80)
              : Colors.white.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: accentColor, size: 18),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(val,
                      style: TextStyle(
                        color: isDark ? AppColors.wheat : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      )),
                  Text(unit,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.wheat.withValues(alpha: 0.55)
                            : Colors.white70,
                        fontSize: 10,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── QUICK BANNER ──────────────────────────────────────────────────────────
  Widget _buildQuickBanner(bool isDark) {
    // Wheat banner with espresso text in light mode
    // Espresso surface with wheat text in dark mode
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.wheat,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? AppColors.fieryTerracotta.withValues(alpha: 0.30)
                : AppColors.espresso.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.25)
                  : AppColors.wheat.withValues(alpha: 0.60),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text("🔥", style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                workouts.isEmpty
                    ? "Start your first workout today!"
                    : "${workouts.length} workouts logged · $totalCalories kcal burned",
                style: TextStyle(
                  color: isDark ? AppColors.wheat : AppColors.espresso,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SECTION TITLE ─────────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title, bool isDark, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDark ? AppColors.wheat : AppColors.lightText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (trailing != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.darkCyan.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                trailing,
                style: const TextStyle(
                  color: AppColors.darkCyan,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── COLORFUL STAT GRID (compact 3-col) ───────────────────────────────────
  Widget _buildColorfulGrid(bool isDark) {
    // 6 stat cards, each with a DIFFERENT palette color as bg
    final palette = isDark ? AppColors.darkCardPalette : AppColors.cardPalette;

    final cards = [
      _GridCard(
        icon: Icons.local_fire_department,
        value: "$totalCalories",
        unit: "kcal",
        label: "Calories",
        bgColor: palette[0][0],
        fgColor: palette[0][1],
      ),
      _GridCard(
        icon: Icons.fitness_center,
        value: "${workouts.length}",
        unit: "sessions",
        label: "Workouts",
        bgColor: palette[1][0],
        fgColor: palette[1][1],
      ),
      _GridCard(
        icon: Icons.timer_outlined,
        value: "$totalMinutes",
        unit: "mins",
        label: "Active Time",
        bgColor: palette[2][0],
        fgColor: palette[2][1],
      ),
      _GridCard(
        icon: Icons.water_drop,
        value: "$water",
        unit: "/ 8 glasses",
        label: "Hydration",
        bgColor: palette[3][0],
        fgColor: palette[3][1],
        onTap: () => widget.onTabSwitch?.call(2),
      ),
      _GridCard(
        icon: Icons.monitor_weight_outlined,
        value: bmi == 0 ? "--" : bmi.toStringAsFixed(1),
        unit: bmi == 0 ? "" : _bmiLabel(bmi),
        label: "BMI",
        bgColor: palette[4][0],
        fgColor: palette[4][1],
        onTap: () => widget.onTabSwitch?.call(3),
      ),
      _GridCard(
        icon: workouts.isNotEmpty ? Icons.check_circle : Icons.flag_outlined,
        value: workouts.isNotEmpty ? "✅" : "⏳",
        unit: workouts.isNotEmpty ? "Achieved!" : "In progress",
        label: "Daily Goal",
        // Alternate between terracotta and cyan for the 6th
        bgColor: workouts.isNotEmpty
            ? (isDark ? const Color(0xFF1A5C1A) : Colors.green.shade600)
            : palette[0][0],
        fgColor: Colors.white,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.88,
        ),
        itemCount: cards.length,
        itemBuilder: (context, i) => _buildStatCard(cards[i]),
      ),
    );
  }

  String _bmiLabel(double b) {
    if (b < 18.5) return "Under";
    if (b < 25) return "Normal";
    if (b < 30) return "Over";
    return "Obese";
  }

  Widget _buildStatCard(_GridCard card) {
    return GestureDetector(
      onTap: card.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: card.bgColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: card.bgColor.withValues(alpha: 0.45),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon top-right
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: card.fgColor.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(card.icon, color: card.fgColor, size: 18),
              ),
            ),
            // Value + unit
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.value,
                  style: TextStyle(
                    color: card.fgColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    height: 1,
                  ),
                ),
                if (card.unit.isNotEmpty)
                  Text(
                    card.unit,
                    style: TextStyle(
                      color: card.fgColor.withValues(alpha: 0.70),
                      fontSize: 10,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 2),
                Text(
                  card.label,
                  style: TextStyle(
                    color: card.fgColor.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── WORKOUT LIST ──────────────────────────────────────────────────────────
  Widget _buildWorkoutList(bool isDark) {
    if (workouts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? AppColors.fieryTerracotta.withValues(alpha: 0.25)
                  : AppColors.espresso.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            children: [
              Icon(Icons.fitness_center,
                  size: 52,
                  color: isDark
                      ? AppColors.fieryTerracotta.withValues(alpha: 0.50)
                      : AppColors.stormyTeal.withValues(alpha: 0.35)),
              const SizedBox(height: 14),
              Text(
                "No workouts yet",
                style: TextStyle(
                  color: isDark ? AppColors.wheat : AppColors.lightText,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "Tap the button below to log your first session",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? AppColors.wheat.withValues(alpha: 0.55) : AppColors.lightSubtext,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Alternate card left-border accent colors
    final borderColors = [
      AppColors.fieryTerracotta,
      AppColors.darkCyan,
      AppColors.stormyTeal,
      AppColors.wheat,
      AppColors.espresso,
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: workouts.length > 5 ? 5 : workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        final accentColor = borderColors[index % borderColors.length];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border(
              left: BorderSide(color: accentColor, width: 4),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.20)
                    : AppColors.espresso.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.fitness_center, color: accentColor, size: 20),
            ),
            title: Text(
              workout.name,
              style: TextStyle(
                color: isDark ? AppColors.wheat : AppColors.lightText,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              "${workout.category} · ${workout.duration} mins",
              style: TextStyle(
                color: isDark ? AppColors.wheat.withValues(alpha: 0.55) : AppColors.lightSubtext,
                fontSize: 12,
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accentColor.withValues(alpha: 0.40)),
              ),
              child: Text(
                "${workout.calories} kcal",
                style: TextStyle(
                  color: accentColor == AppColors.wheat && !isDark
                      ? AppColors.espresso
                      : accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── MOTIVATION BANNER ─────────────────────────────────────────────────────
  Widget _buildMotivationBanner(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          // Gradient: Terracotta → Espresso — looks great on both themes
          gradient: const LinearGradient(
            colors: [AppColors.fieryTerracotta, AppColors.espresso],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.fieryTerracotta.withValues(alpha: 0.40),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text("🏆", style: TextStyle(fontSize: 38)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Keep Going! 💪",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    workouts.isEmpty
                        ? "Every journey starts with one step."
                        : "You've logged ${workouts.length} sessions · $totalCalories kcal total.",
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data class ─────────────────────────────────────────────────────────────
class _GridCard {
  final IconData icon;
  final String value;
  final String unit;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback? onTap;

  const _GridCard({
    required this.icon,
    required this.value,
    required this.unit,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    this.onTap,
  });
}