class WorkoutModel {
  String name;
  String category;
  int duration;
  int calories;
  DateTime date;

  WorkoutModel({
    required this.name,
    required this.category,
    required this.duration,
    required this.calories,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "category": category,
      "duration": duration,
      "calories": calories,
      "date": date.toIso8601String(),
    };
  }

  factory WorkoutModel.fromMap(Map<String, dynamic> map) {
    return WorkoutModel(
      name: map["name"],
      category: map["category"],
      duration: map["duration"],
      calories: map["calories"],
      date: DateTime.parse(map["date"]),
    );
  }
}