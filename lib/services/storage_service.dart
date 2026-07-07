import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout_model.dart';

class StorageService {
  static const workoutKey = "workouts";
  static final ValueNotifier<int> refreshNotifier = ValueNotifier<int>(0);

  Future<List<WorkoutModel>> getWorkouts() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getStringList(workoutKey) ?? [];

    return data
        .map((e) => WorkoutModel.fromMap(jsonDecode(e)))
        .toList();
  }

  Future<void> saveWorkouts(List<WorkoutModel> list) async {
    final prefs = await SharedPreferences.getInstance();

    final data =
    list.map((e) => jsonEncode(e.toMap())).toList();

    await prefs.setStringList(workoutKey, data);
    refreshNotifier.value++;
  }

  //---------------- PROFILE ----------------//

  Future<void> saveProfile(
      String name,
      String age,
      String height,
      String weight,
      String goal,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("name", name);
    await prefs.setString("age", age);
    await prefs.setString("height", height);
    await prefs.setString("weight", weight);
    await prefs.setString("goal", goal);
    refreshNotifier.value++;
  }

  Future<Map<String, String>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "name": prefs.getString("name") ?? "User",
      "age": prefs.getString("age") ?? "",
      "height": prefs.getString("height") ?? "",
      "weight": prefs.getString("weight") ?? "",
      "goal": prefs.getString("goal") ?? "",
    };
  }

  //---------------- WATER ----------------//

  Future<void> saveWater(int water) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("water", water);
    refreshNotifier.value++;
  }

  Future<int> getWater() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("water") ?? 0;
  }
}