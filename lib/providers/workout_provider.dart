import 'package:flutter/material.dart';
import 'package:gymapp/data/hive_database.dart';
import 'package:gymapp/datetime/date_time.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/workout.dart';

class WorkoutProvider extends ChangeNotifier {
  final db = HiveDatabase();
  List<Workout> _workoutList = [];

  List<Workout> get workoutList => _workoutList;

  WorkoutProvider() {
    initializeWorkouts();
  }

  void initializeWorkouts() {
    if (db.previousDataExists()) {
      _workoutList = db.readWorkouts(); // Użyj nowej metody
    } else {
      db.saveToDatabase(_workoutList); // Zapisz pustą listę
    }
    loadHeatMapData();
  }

  void addWorkout(String name) {
    _workoutList.add(Workout(name: name, exercises: []));
    notifyListeners();
    db.saveToDatabase(_workoutList); // Zapisz całą listę
  }

  void addExercise(String workoutName, String exerciseName, String weight,
      int sets, int reps) {
    final workout = _workoutList.firstWhere(
      (w) => w.name == workoutName,
      orElse: () => Workout(name: "Default", exercises: []),
    );

    workout.exercises.add(Exercises(
      name: exerciseName,
      weight: weight,
      sets: sets,
      reps: reps,
    ));

    notifyListeners();
    db.saveToDatabase(_workoutList);
  }

  void checkOffExercise(String workoutName, String exerciseName) {
    final workout = _workoutList.firstWhere(
      (w) => w.name == workoutName,
      orElse: () => Workout(name: "Default", exercises: []),
    );

    final exercise = workout.exercises.firstWhere(
      (e) => e.name == exerciseName,
      orElse: () => Exercises(name: "", weight: "", sets: 0, reps: 0),
    );

    exercise.isCompleted = true;
    notifyListeners();
    db.saveToDatabase(_workoutList);
    loadHeatMapData(); // Odśwież dane heatmapy
  }

  int numberOfExercises(String workoutName) {
    try {
      return _workoutList
          .firstWhere((w) => w.name == workoutName)
          .exercises
          .length;
    } catch (e) {
      return 0;
    }
  }

  String getStartDate() {
    return db.getStartDate();
  }

  Map<DateTime, int> heatMapData = {};

  void loadHeatMapData() {
    final startDate = createDateTimeObject(getStartDate());
    final daysInBetween = DateTime.now().difference(startDate).inDays;

    heatMapData.clear(); // Wyczyść przed ponownym ładowaniem

    for (int i = 0; i <= daysInBetween; i++) {
      final date = startDate.add(Duration(days: i));
      final yyyymmdd = convertDateTimeToString(date);
      final completionStatus = db.getCompletionStatus(yyyymmdd);

      heatMapData[DateTime(date.year, date.month, date.day)] = completionStatus;
    }
  }

  // Dodatkowo: metoda do resetowania ćwiczenia
  void resetExercise(String workoutName, String exerciseName) {
    final workout = _workoutList.firstWhere(
      (w) => w.name == workoutName,
      orElse: () => Workout(name: "Default", exercises: []),
    );

    final exercise = workout.exercises.firstWhere(
      (e) => e.name == exerciseName,
      orElse: () => Exercises(name: "", weight: "", sets: 0, reps: 0),
    );

    exercise.isCompleted = false;
    notifyListeners();
    db.saveToDatabase(_workoutList);
    loadHeatMapData(); // Odśwież dane heatmapy
  }
}
