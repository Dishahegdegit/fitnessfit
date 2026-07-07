import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  final Function(int)? onTabSwitch;
  const ProfileScreen({super.key, this.onTabSwitch});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final goalController = TextEditingController();

  double bmi = 0;
  String bmiStatus = "Unknown";
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
    StorageService.refreshNotifier.addListener(loadProfile);
  }

  @override
  void dispose() {
    StorageService.refreshNotifier.removeListener(loadProfile);
    nameController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    goalController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    nameController.text = prefs.getString("name") ?? "";
    ageController.text = prefs.getString("age") ?? "";
    heightController.text = prefs.getString("height") ?? "";
    weightController.text = prefs.getString("weight") ?? "";
    goalController.text = prefs.getString("goal") ?? "";
    calculateBMI();
    setState(() {});
  }

  void calculateBMI() {
    final double height = double.tryParse(heightController.text) ?? 0;
    final double weight = double.tryParse(weightController.text) ?? 0;
    if (height == 0 || weight == 0) {
      bmi = 0;
      bmiStatus = "Unknown";
      return;
    }
    bmi = weight / ((height / 100) * (height / 100));
    if (bmi < 18.5) {
      bmiStatus = "Underweight";
    } else if (bmi < 25) {
      bmiStatus = "Normal";
    } else if (bmi < 30) {
      bmiStatus = "Overweight";
    } else {
      bmiStatus = "Obese";
    }
  }

  Color get _bmiColor {
    if (bmi == 0) return AppColors.wheat;
    if (bmi < 18.5) return Colors.orangeAccent;
    if (bmi < 25) return Colors.greenAccent.shade700;
    if (bmi < 30) return AppColors.fieryTerracotta;
    return Colors.redAccent;
  }

  Future<void> saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("name", nameController.text);
    await prefs.setString("age", ageController.text);
    await prefs.setString("height", heightController.text);
    await prefs.setString("weight", weightController.text);
    await prefs.setString("goal", goalController.text);
    calculateBMI();
    setState(() => _editing = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Profile saved successfully ✓"),
          backgroundColor: AppColors.darkCyan,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
              "My Profile",
              style: TextStyle(color: isDark ? AppColors.wheat : Colors.white),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _editing ? Icons.close : Icons.edit_outlined,
                  color: isDark ? AppColors.fieryTerracotta : AppColors.wheat,
                ),
                onPressed: () => setState(() => _editing = !_editing),
              ),
              IconButton(
                icon: Icon(
                  Icons.settings_outlined,
                  color: isDark ? AppColors.wheat.withValues(alpha: 0.70) : Colors.white70,
                ),
                onPressed: () => widget.onTabSwitch?.call(6),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // ── Avatar ────────────────────────────────────────────────
                _buildAvatar(isDark),

                const SizedBox(height: 20),

                // ── BMI summary chip ──────────────────────────────────────
                if (bmi > 0) _bmiChip(isDark),

                const SizedBox(height: 20),

                // ── Stats row ─────────────────────────────────────────────
                _buildStatsRow(isDark),

                const SizedBox(height: 28),

                // ── Form / read-only details ────────────────────────────────
                if (_editing) ...[
                  _sectionLabel("Edit Profile", isDark),
                  const SizedBox(height: 12),
                  buildField(nameController, "Name", Icons.person, isDark),
                  buildField(ageController, "Age", Icons.cake, isDark),
                  buildField(heightController, "Height (cm)", Icons.height, isDark),
                  buildField(weightController, "Weight (kg)", Icons.monitor_weight_outlined, isDark),
                  buildField(goalController, "Fitness Goal", Icons.flag_outlined, isDark),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.fieryTerracotta,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.save),
                      label: const Text(
                        "Save Profile",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ] else ...[
                  _sectionLabel("Profile Details", isDark),
                  const SizedBox(height: 12),
                  _infoCard(isDark, Icons.person, "Name",
                      nameController.text.isEmpty ? "—" : nameController.text),
                  _infoCard(isDark, Icons.cake, "Age",
                      ageController.text.isEmpty ? "—" : ageController.text),
                  _infoCard(isDark, Icons.height, "Height",
                      heightController.text.isEmpty ? "—" : "${heightController.text} cm"),
                  _infoCard(isDark, Icons.monitor_weight_outlined, "Weight",
                      weightController.text.isEmpty ? "—" : "${weightController.text} kg"),
                  _infoCard(isDark, Icons.flag_outlined, "Goal",
                      goalController.text.isEmpty ? "Stay healthy 💪" : goalController.text),
                ],

                const SizedBox(height: 28),

                // ── Motivational banner ───────────────────────────────────
                _motivationBanner(isDark),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(bool isDark) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? AppColors.fieryTerracotta : AppColors.stormyTeal,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? AppColors.fieryTerracotta : AppColors.stormyTeal)
                    .withValues(alpha: 0.25),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 52,
            backgroundColor: isDark
                ? AppColors.fieryTerracotta.withValues(alpha: 0.15)
                : AppColors.stormyTeal.withValues(alpha: 0.15),
            child: Icon(
              Icons.person,
              size: 58,
              color: isDark ? AppColors.wheat : AppColors.stormyTeal,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isDark ? AppColors.fieryTerracotta : AppColors.stormyTeal,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(
            _editing ? Icons.close : Icons.edit,
            color: Colors.white,
            size: 14,
          ),
        ),
      ],
    );
  }

  Widget _bmiChip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _bmiColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _bmiColor.withValues(alpha: 0.50), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.monitor_weight, color: _bmiColor, size: 16),
          const SizedBox(width: 6),
          Text(
            "BMI ${bmi.toStringAsFixed(1)} · $bmiStatus",
            style: TextStyle(
              color: _bmiColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark) {
    final stats = [
      {"label": "Height", "value": heightController.text.isEmpty ? "--" : "${heightController.text}cm"},
      {"label": "Weight", "value": weightController.text.isEmpty ? "--" : "${weightController.text}kg"},
      {"label": "Age", "value": ageController.text.isEmpty ? "--" : "${ageController.text}y"},
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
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
      child: Row(
        children: List.generate(stats.length, (i) {
          return Expanded(
            child: Container(
              decoration: i < stats.length - 1
                  ? BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: isDark ? AppColors.darkBg : AppColors.lightBg,
                          width: 2,
                        ),
                      ),
                    )
                  : null,
              child: Column(
                children: [
                  Text(
                    stats[i]["value"]!,
                    style: TextStyle(
                      color: isDark ? AppColors.wheat : AppColors.lightText,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stats[i]["label"]!,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.wheat.withValues(alpha: 0.55)
                          : AppColors.lightSubtext,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _sectionLabel(String text, bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: isDark
              ? AppColors.fieryTerracotta
              : AppColors.stormyTeal,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _infoCard(bool isDark, IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.wheat.withValues(alpha: 0.10)
              : AppColors.wheat.withValues(alpha: 0.40),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x04562C2C),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDark ? AppColors.wheat.withValues(alpha: 0.70) : AppColors.stormyTeal,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: isDark ? AppColors.wheat.withValues(alpha: 0.55) : AppColors.lightSubtext,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: isDark ? AppColors.wheat : AppColors.lightText,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildField(
    TextEditingController controller,
    String label,
    IconData icon,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: (label == "Name" || label == "Fitness Goal")
            ? TextInputType.text
            : TextInputType.number,
        style: TextStyle(color: isDark ? AppColors.wheat : AppColors.lightText),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: isDark ? AppColors.wheat : AppColors.darkCyan),
        ),
      ),
    );
  }

  Widget _motivationBanner(bool isDark) {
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
        children: const [
          Text("🏆", style: TextStyle(fontSize: 32)),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Stay Consistent!",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  "Set your goal and achieve it one workout at a time.",
                  style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}