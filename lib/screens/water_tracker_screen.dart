import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen>
    with SingleTickerProviderStateMixin {
  int glasses = 0;
  final int goal = 8;
  final StorageService storage = StorageService();
  late AnimationController _pulseCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.95,
      upperBound: 1.05,
    );
    _scaleAnim = _pulseCtrl;
    loadWater();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> loadWater() async {
    glasses = await storage.getWater();
    setState(() {});
  }

  Future<void> saveWater() async {
    await storage.saveWater(glasses);
  }

  void addGlass() {
    if (glasses < goal) {
      setState(() => glasses++);
      saveWater();
      _pulseCtrl.forward().then((_) => _pulseCtrl.reverse());
    }
  }

  void removeGlass() {
    if (glasses > 0) {
      setState(() => glasses--);
      saveWater();
    }
  }

  String _statusMessage() {
    if (glasses == 0) return "Stay hydrated! Drink your first glass 💧";
    if (glasses < 4) return "Good start! Keep drinking water 🌊";
    if (glasses < goal) return "Halfway there! Great progress 💪";
    return "Goal achieved! You're perfectly hydrated 🎉";
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        final double progress = glasses / goal;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.stormyTeal,
            elevation: 0,
            title: Text(
              "Water Tracker 💧",
              style: TextStyle(color: isDark ? AppColors.wheat : Colors.white),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // ── Circular progress ────────────────────────────────────
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Center(
                    child: SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 16,
                              backgroundColor: isDark
                                  ? AppColors.darkCard
                                  : Colors.white,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                glasses == goal
                                    ? Colors.greenAccent.shade400
                                    : AppColors.darkCyan,
                              ),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.water_drop,
                                size: 44,
                                color: glasses == goal
                                    ? Colors.greenAccent.shade400
                                    : AppColors.darkCyan,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "$glasses",
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.wheat : AppColors.lightText,
                                  height: 1,
                                ),
                              ),
                              Text(
                                "/ $goal glasses",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? AppColors.wheat.withValues(alpha: 0.60)
                                      : AppColors.lightSubtext,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ── Progress label card ───────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.darkCyan.withValues(alpha: 0.30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isDark ? Colors.black26 : const Color(0x0A562C2C),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Text(
                    "${(progress * 100).toInt()}% · ${_statusMessage()}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? AppColors.wheat : AppColors.lightText,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ── Glass indicators ─────────────────────────────────────
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: List.generate(goal, (i) {
                    final filled = i < glasses;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 44,
                      height: 52,
                      decoration: BoxDecoration(
                        color: filled
                            ? AppColors.darkCyan
                            : (isDark ? AppColors.darkCard : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: filled
                              ? AppColors.darkCyan
                              : (isDark ? AppColors.wheat.withValues(alpha: 0.2) : AppColors.stormyTeal.withValues(alpha: 0.2)),
                          width: 2,
                        ),
                        boxShadow: filled ? [
                          BoxShadow(
                            color: AppColors.darkCyan.withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ] : null,
                      ),
                      child: Icon(
                        Icons.water_drop,
                        color: filled
                            ? Colors.white
                            : (isDark ? AppColors.wheat.withValues(alpha: 0.3) : AppColors.stormyTeal.withValues(alpha: 0.3)),
                        size: 24,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 40),

                // ── Buttons ──────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.fieryTerracotta,
                          side: const BorderSide(color: AppColors.fieryTerracotta, width: 2),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: removeGlass,
                        icon: const Icon(Icons.remove),
                        label: const Text("Remove", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkCyan,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: addGlass,
                        icon: const Icon(Icons.add),
                        label: const Text("Add Glass", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Tip banner (Terracotta / Espresso blend) ──────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.fieryTerracotta, AppColors.espresso],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.fieryTerracotta.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.tips_and_updates, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Drinking water boosts metabolism and energy levels throughout the day!",
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }
}