import 'dart:math';

import 'package:gymapp/datetime/date_time.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/workout.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveDatabase {
  final _myBox = Hive.box('workout_database1');

  bool previousDataExists() {
    if (_myBox.isEmpty) {
      _myBox.put("START_DATE", todaysDateYYYYMMDD());
      return false;
    } else {
      return true;
    }
  }

  String getStartDate() {
    return _myBox.get("START_DATE");
  }

  void saveToDatabase(List<Workout> workoutList) {
    final workoutLisst = convertObjectToWorkoutList(workoutList);
    final exerciseList = convertObjectToExerciseList(workoutList);

    if (exerciseCompleted(workoutList)) {
      _myBox.put("COMPLETION_STATUS${todaysDateYYYYMMDD()}", 1);
    } else {
      _myBox.put("COMPLETION_STATUS${todaysDateYYYYMMDD()}", 0);
    }

    _myBox.put("WORKOUT_LIST", workoutLisst);
    _myBox.put("EXERCISE_LIST", exerciseList);
  }

  bool exerciseCompleted(List<Workout> workoutList) {
    for (var workout in workoutList) {
      for (var exercise in workout.exercises) {
        if (exercise.isCompleted) {
          return true;
        }
      }
    }
    return false;
  }

  List<Workout> readFromDatabase() {
    List<Workout> workoutList = [];

    List<String> workoutNames =
        (_myBox.get("WORKOUT_LIST", defaultValue: []) as List).cast<String>();

    List<List<List<String>>> exerciseList = (_myBox
            .get("EXERCISE_LIST", defaultValue: []) as List)
        .map((e) =>
            (e as List).map((inner) => (inner as List).cast<String>()).toList())
        .toList();

    for (int i = 0; i < workoutNames.length; i++) {
      String name = workoutNames[i];
      List<Exercises> exercises = [];

      for (var exerciseData in exerciseList[i]) {
        Exercises exercise = Exercises(
          name: exerciseData[0],
          weight: exerciseData[1],
          sets: int.parse(exerciseData[2]),
          reps: int.parse(exerciseData[3]),
          isCompleted: exerciseData[4].toLowerCase() == 'true',
        );
        exercises.add(exercise);
      }

      Workout workout = Workout(name: name, exercises: exercises);
      workoutList.add(workout);
    }

    return workoutList;
  }

  int getCompletionStatus(String date) {
    int status = _myBox.get("COMPLETION_STATUS$date") ?? 0;
    return status;
  }

  void clearDatabase() {
    _myBox.clear();
  }
}

List<String> convertObjectToWorkoutList(List<Workout> workoutList) {
  List<String> list = [];
  for (var workout in workoutList) {
    list.add(workout.name);
  }
  return list;
}

List<List<List<String>>> convertObjectToExerciseList(List<Workout> workouts) {
  List<List<List<String>>> exerciseList = [];

  for (int i = 0; i < workouts.length; i++) {
    List<Exercises> exerciseeInWorkout = workouts[i].exercises;
    List<List<String>> individualWoorkout = [];

    for (int j = 0; j < exerciseeInWorkout.length; j++) {
      List<String> individualExercise = [
        exerciseeInWorkout[j].name,
        exerciseeInWorkout[j].weight,
        exerciseeInWorkout[j].sets.toString(),
        exerciseeInWorkout[j].reps.toString(),
        exerciseeInWorkout[j].isCompleted.toString(),
      ];
      individualWoorkout.add(individualExercise);
    }

    exerciseList.add(individualWoorkout);
  }

  return exerciseList;
}
