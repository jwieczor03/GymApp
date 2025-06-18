import 'package:flutter/material.dart';
import 'package:gymapp/data/hive_database.dart';
import 'package:gymapp/datetime/date_time.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/workout.dart';

class WorkoutData extends ChangeNotifier {
  final db = HiveDatabase();

  List<Workout> workoutLisst = [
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
      workoutLisst = db.readFromDatabase();
    } else {
      db.saveToDatabase(workoutLisst);
    }

    loadHeatMapData();
  }

  List<Workout> getWorkouts() {
    return workoutLisst;
  }

  void addWorkout(String name) {
    workoutLisst.add(Workout(name: name, exercises: []));

    notifyListeners();
    db.saveToDatabase(workoutLisst);
  }

  int numberOfExercises(String workoutName) {
    Workout relevantWorkout =
        workoutLisst.firstWhere((workout) => workout.name == workoutName);

    return relevantWorkout.exercises.length;
  }

  void addExercise(String workoutName, String exerciseName, String weight,
      int sets, int reps) {
    Workout relevantWorkout =
        workoutLisst.firstWhere((workout) => workout.name == workoutName);

    relevantWorkout.exercises.add(Exercises(
      name: exerciseName,
      weight: weight,
      sets: sets,
      reps: reps,
    ));

    notifyListeners();
    db.saveToDatabase(workoutLisst);
  }

  void checkOffExercise(String workoutName, String exerciseName) {
    Workout relevantWorkout =
        workoutLisst.firstWhere((workout) => workout.name == workoutName);

    Exercises relevantExercise = relevantWorkout.exercises
        .firstWhere((exercise) => exercise.name == exerciseName);

    relevantExercise.isCompleted = true;

    notifyListeners();
    db.saveToDatabase(workoutLisst);
    loadHeatMapData();
  }

  String getstartDate() {
    return db.getStartDate();
  }

  Map<DateTime, int> heatMapData = {};

  void loadHeatMapData() {
    DateTime startDate = createDateTimeObject(getstartDate());

    int daysInBetween = DateTime.now().difference(startDate).inDays;

    for (int i = 0; i <= daysInBetween; i++) {
      String yyyymmdd =
          convertDateTimeToString(startDate.add(Duration(days: i)));

      int completionStatus = db.getCompletionStatus(yyyymmdd);

      int year = startDate.add(Duration(days: i)).year;
      int month = startDate.add(Duration(days: i)).month;
      int day = startDate.add(Duration(days: i)).day;

      final percentForEachDay = <DateTime, int>{
        DateTime(year, month, day): completionStatus
      };

      heatMapData.addEntries(percentForEachDay.entries);
    }
  }
}
