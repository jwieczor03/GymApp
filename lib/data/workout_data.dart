import 'package:flutter/material.dart';
import 'package:gymapp/data/hive_database.dart';
import 'package:gymapp/datetime/date_time.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/workout.dart';

class WorkoutData extends ChangeNotifier {
  final db = HiveDatabase();

  // Poprawiona nazwa zmiennej (workoutList zamiast workoutLisst)
  List<Workout> workoutList = [
    Workout(name: "Upper body", exercises: [
      Exercises(name: "Bench Press", weight: "60kg", sets: 4, reps: 8),
      Exercises(name: "Pull Ups", weight: "Bodyweight", sets: 3, reps: 10),
      Exercises(name: "Shoulder Press", weight: "40kg", sets: 4, reps: 8),
      Exercises(name: "Bicep Curls", weight: "15kg", sets: 3, reps: 12),
      Exercises(name: "Tricep Dips", weight: "Bodyweight", sets: 3, reps: 10)
    ])
  ];

  void initializeWorkouts() {
    if (db.previousDataExists()) {
      workoutList = db.readWorkouts(); // Użyj nowej metody
    } else {
      db.saveToDatabase(workoutList);
    }

    loadHeatMapData();
  }

  List<Workout> getWorkouts() {
    return workoutList;
  }

  void addWorkout(String name) {
    workoutList.add(Workout(name: name, exercises: []));
    notifyListeners();
    db.saveToDatabase(workoutList); // Zapisz całą listę
  }

  int numberOfExercises(String workoutName) {
    final relevantWorkout = workoutList.firstWhere(
      (workout) => workout.name == workoutName,
      orElse: () => Workout(name: "Default", exercises: []),
    );
    return relevantWorkout.exercises.length;
  }

  void addExercise(String workoutName, String exerciseName, String weight,
      int sets, int reps) {
    final relevantWorkout = workoutList.firstWhere(
      (workout) => workout.name == workoutName,
      orElse: () => Workout(name: "Default", exercises: []),
    );

    relevantWorkout.exercises.add(Exercises(
      name: exerciseName,
      weight: weight,
      sets: sets,
      reps: reps,
    ));

    notifyListeners();
    db.saveToDatabase(workoutList); // Zapisz całą listę
  }

  void checkOffExercise(String workoutName, String exerciseName) {
    final relevantWorkout = workoutList.firstWhere(
      (workout) => workout.name == workoutName,
    );

    final relevantExercise = relevantWorkout.exercises.firstWhere(
      (exercise) => exercise.name == exerciseName,
    );

    relevantExercise.isCompleted = true;

    notifyListeners();
    db.saveToDatabase(workoutList);
    loadHeatMapData();
  }

  void resetExercise(String workoutName, String exerciseName) {
    final relevantWorkout = workoutList.firstWhere(
      (workout) => workout.name == workoutName,
    );

    final relevantExercise = relevantWorkout.exercises.firstWhere(
      (exercise) => exercise.name == exerciseName,
    );

    relevantExercise.isCompleted = false;

    notifyListeners();
    db.saveToDatabase(workoutList);
    loadHeatMapData();
  }

  String getstartDate() {
    return db.getStartDate();
  }

  Map<DateTime, int> heatMapData = {};

  void loadHeatMapData() {
    final startDate = createDateTimeObject(getstartDate());
    final daysInBetween = DateTime.now().difference(startDate).inDays;

    heatMapData.clear(); // Wyczyść przed ponownym ładowaniem

    for (int i = 0; i <= daysInBetween; i++) {
      final date = startDate.add(Duration(days: i));
      final yyyymmdd = convertDateTimeToString(date);
      final completionStatus = db.getCompletionStatus(yyyymmdd);

      heatMapData[DateTime(date.year, date.month, date.day)] = completionStatus;
    }
  }
}
