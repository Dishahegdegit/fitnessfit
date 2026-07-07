import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> with SingleTickerProviderStateMixin {
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final StorageService storage = StorageService();

  double bmi = 0;
  String result = "";
  String suggestion = "";
  Color resultColor = AppColors.darkCyan;

  late AnimationController _animCtrl;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _expandAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack);
    loadProfileData();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> loadProfileData() async {
    final profile = await storage.getProfile();
    heightController.text = profile["height"] ?? "";
    weightController.text = profile["weight"] ?? "";
    if (heightController.text.isNotEmpty && weightController.text.isNotEmpty) {
      calculateBMI();
    }
  }

  void calculateBMI() async {
    if (heightController.text.isEmpty || weightController.text.isEmpty) return;

    final double height = double.parse(heightController.text) / 100;
    final double weight = double.parse(weightController.text);
    bmi = weight / (height * height);

    if (bmi < 18.5) {
      result = "Underweight";
      suggestion = "Eat nutritious food and increase your calorie intake.";
      resultColor = Colors.orangeAccent;
    } else if (bmi < 25) {
      result = "Normal";
      suggestion = "Excellent! Maintain your healthy lifestyle.";
      resultColor = Colors.greenAccent.shade400;
    } else if (bmi < 30) {
      result = "Overweight";
      suggestion = "Exercise regularly and maintain a balanced diet.";
      resultColor = AppColors.fieryTerracotta;
    } else {
      result = "Obese";
      suggestion = "Consult a fitness trainer and follow a healthy routine.";
      resultColor = Colors.redAccent;
    }

    setState(() {});
    _animCtrl.forward(from: 0);

    final profile = await storage.getProfile();
    await storage.saveProfile(
      profile["name"] ?? "User",
      profile["age"] ?? "",
      heightController.text,
      weightController.text,
      profile["goal"] ?? "",
    );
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
              "BMI Calculator ⚖",
              style: TextStyle(color: isDark ? AppColors.wheat : Colors.white),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 10),

                // ── Hero icon ────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCyan.withValues(alpha: 0.12)
                        : AppColors.darkCyan.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.darkCyan.withValues(alpha: 0.35),
                      width: 2.5,
                    ),
                  ),
                  child: Icon(
                    Icons.monitor_weight_outlined,
                    size: 64,
                    color: isDark ? AppColors.wheat : AppColors.stormyTeal,
                  ),
                ),

                const SizedBox(height: 28),

                // ── BMI Scale visual ─────────────────────────────────────
                _bmiScale(isDark),

                const SizedBox(height: 24),

                // ── Input fields ─────────────────────────────────────────
                _buildField(
                  controller: heightController,
                  label: "Height (cm)",
                  icon: Icons.height,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: weightController,
                  label: "Weight (kg)",
                  icon: Icons.monitor_weight_outlined,
                  isDark: isDark,
                ),
                const SizedBox(height: 24),

                // ── Calculate button ─────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: calculateBMI,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.fieryTerracotta,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.calculate),
                    label: const Text(
                      "Calculate BMI",
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Result card ──────────────────────────────────────────
                if (bmi > 0)
                  ScaleTransition(
                    scale: _expandAnim,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: resultColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: resultColor.withValues(alpha: 0.60), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: resultColor.withValues(alpha: 0.20),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            bmi.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                              color: resultColor,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: resultColor.withValues(alpha: 0.20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              result,
                              style: TextStyle(
                                color: resultColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            suggestion,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: isDark ? AppColors.wheat : AppColors.lightText,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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

  // ── BMI Reference Scale ──────────────────────────────────────────────────────
  Widget _bmiScale(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.fieryTerracotta.withValues(alpha: 0.18)
              : AppColors.wheat.withValues(alpha: 0.40),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "BMI Reference",
            style: TextStyle(
              color: isDark ? AppColors.wheat : AppColors.lightText,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _scaleBadge("< 18.5", "Under", Colors.orangeAccent, isDark),
              _scaleBadge("18.5–25", "Normal", Colors.greenAccent.shade400, isDark),
              _scaleBadge("25–30", "Over", AppColors.fieryTerracotta, isDark),
              _scaleBadge("> 30", "Obese", Colors.redAccent, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scaleBadge(String range, String label, Color color, bool isDark) {
    final isActive = bmi > 0 && _labelForBmi(bmi) == label;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.25) : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? color : color.withValues(alpha: 0.30),
            width: isActive ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
            Text(
              range,
              style: TextStyle(
                color: color.withValues(alpha: 0.70),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _labelForBmi(double b) {
    if (b < 18.5) return "Under";
    if (b < 25) return "Normal";
    if (b < 30) return "Over";
    return "Obese";
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(color: isDark ? AppColors.wheat : AppColors.lightText),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: isDark ? AppColors.wheat : AppColors.darkCyan),
      ),
    );
  }
}