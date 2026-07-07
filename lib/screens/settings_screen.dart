import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_theme.dart';
import '../utils/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool darkMode = false;

  @override
  void initState() {
    super.initState();
    darkMode = AppTheme.darkModeNotifier.value;
  }

  Future<void> saveTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("darkMode", value);

    // Update the notifier FIRST so the whole app rebuilds instantly
    AppTheme.darkModeNotifier.value = value;

    setState(() {
      darkMode = value;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value ? "🌙 Espresso dark theme active" : "☀️ Light teal theme active",
          ),
          backgroundColor: value ? AppColors.espresso : AppColors.stormyTeal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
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
              "Settings",
              style: TextStyle(
                color: isDark ? AppColors.wheat : Colors.white,
              ),
            ),
            leading: Icon(
              Icons.settings,
              color: isDark ? AppColors.fieryTerracotta : AppColors.wheat,
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _sectionLabel("Appearance", isDark),
                const SizedBox(height: 12),

                // ── Theme Toggle Card ─────────────────────────────────────
                _settingsCard(
                  isDark: isDark,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.fieryTerracotta.withValues(alpha: 0.18)
                              : AppColors.wheat.withValues(alpha: 0.50),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                          color: isDark ? AppColors.fieryTerracotta : AppColors.espresso,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Dark Mode",
                              style: TextStyle(
                                color: isDark ? AppColors.wheat : AppColors.lightText,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isDark
                                  ? "Espresso theme active 🍂"
                                  : "Light teal theme active 🌊",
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
                      Switch(
                        value: darkMode,
                        onChanged: saveTheme,
                        activeColor: AppColors.fieryTerracotta,
                        activeTrackColor: AppColors.fieryTerracotta.withValues(alpha: 0.35),
                        inactiveThumbColor: Colors.grey.shade400,
                        inactiveTrackColor: Colors.grey.shade300,
                      ),
                    ],
                  ),
                ),

                // ── Palette preview ───────────────────────────────────────
                const SizedBox(height: 12),
                _settingsCard(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Theme Color Palette",
                        style: TextStyle(
                          color: isDark ? AppColors.wheat : AppColors.lightText,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _paletteChip(AppColors.wheat, "Wheat", isDark),
                          _paletteChip(AppColors.darkCyan, "Cyan", isDark),
                          _paletteChip(AppColors.stormyTeal, "Teal", isDark),
                          _paletteChip(AppColors.fieryTerracotta, "Terra", isDark),
                          _paletteChip(AppColors.espresso, "Espresso", isDark),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _sectionLabel("About", isDark),
                const SizedBox(height: 12),

                _settingsCard(
                  isDark: isDark,
                  child: _infoRow(
                    icon: Icons.info_outline,
                    title: "App Version",
                    subtitle: "FitTrack v1.0.0",
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 10),

                _settingsCard(
                  isDark: isDark,
                  child: _infoRow(
                    icon: Icons.favorite_outline,
                    title: "About FitTrack",
                    subtitle:
                        "Monitor workouts, BMI, water intake and fitness progress all in one place.",
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 10),

                _settingsCard(
                  isDark: isDark,
                  child: _infoRow(
                    icon: Icons.privacy_tip_outlined,
                    title: "Privacy",
                    subtitle: "Your data stays on your device. No cloud sync.",
                    isDark: isDark,
                  ),
                ),

                const SizedBox(height: 32),

                // Info banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.fieryTerracotta, AppColors.espresso],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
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
                      Icon(Icons.bolt, color: Colors.white, size: 36),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          "Tip: Enable Dark Espresso mode at night to prevent eye strain!",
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

  Widget _settingsCard({required bool isDark, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.fieryTerracotta.withValues(alpha: 0.18)
              : AppColors.wheat.withValues(alpha: 0.50),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x06562C2C),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.fieryTerracotta.withValues(alpha: 0.15)
                : AppColors.wheat.withValues(alpha: 0.40),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isDark ? AppColors.fieryTerracotta : AppColors.espresso,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isDark ? AppColors.wheat : AppColors.lightText,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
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
    );
  }

  Widget _paletteChip(Color color, String name, bool isDark) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark ? Colors.white24 : Colors.black12,
                width: 1,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: TextStyle(
              color: isDark
                  ? AppColors.wheat.withValues(alpha: 0.60)
                  : AppColors.lightSubtext,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}