import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import 'home_screen.dart';
import 'workout_screen.dart';
import 'water_tracker_screen.dart';
import 'bmi_screen.dart';
import 'progress_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      HomeScreen(onTabSwitch: changeTab),
      const WorkoutScreen(),
      const WaterTrackerScreen(),
      const BMIScreen(),
      const ProgressScreen(),
      ProfileScreen(onTabSwitch: changeTab),
      const SettingsScreen(),
    ];
  }

  void changeTab(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppTheme.darkModeNotifier,
      builder: (context, isDark, _) {
        return Scaffold(
          backgroundColor: isDark ? AppColors.espresso : AppColors.stormyTeal,
          body: pages[currentIndex],
          bottomNavigationBar: _buildNavBar(isDark),
        );
      },
    );
  }

  Widget _buildNavBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2E1515) : const Color(0xFF0B4E50),
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.fieryTerracotta.withOpacity(0.25)
                : AppColors.wheat.withOpacity(0.20),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        backgroundColor: Colors.transparent,
        indicatorColor: isDark
            ? AppColors.fieryTerracotta.withOpacity(0.25)
            : AppColors.wheat.withOpacity(0.20),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        destinations: [
          _navDest(Icons.home_outlined, Icons.home, 'Home', isDark),
          _navDest(Icons.fitness_center_outlined, Icons.fitness_center, 'Workout', isDark),
          _navDest(Icons.water_drop_outlined, Icons.water_drop, 'Water', isDark),
          _navDest(Icons.monitor_weight_outlined, Icons.monitor_weight, 'BMI', isDark),
          _navDest(Icons.bar_chart_outlined, Icons.bar_chart, 'Progress', isDark),
          _navDest(Icons.person_outline, Icons.person, 'Profile', isDark),
          _navDest(Icons.settings_outlined, Icons.settings, 'Settings', isDark),
        ],
      ),
    );
  }

  NavigationDestination _navDest(
    IconData outlinedIcon,
    IconData filledIcon,
    String label,
    bool isDark,
  ) {
    final unselectedColor = isDark
        ? AppColors.wheat.withOpacity(0.55)
        : AppColors.wheat.withOpacity(0.70);
    final selectedColor = isDark ? AppColors.fieryTerracotta : AppColors.wheat;

    return NavigationDestination(
      icon: Icon(outlinedIcon, color: unselectedColor, size: 22),
      selectedIcon: Icon(filledIcon, color: selectedColor, size: 22),
      label: label,
    );
  }
}