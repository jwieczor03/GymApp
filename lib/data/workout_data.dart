import 'package:flutter/material.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/workout.dart';

class WorkoutData extends ChangeNotifier {
  List<Workout> workoutLisst = [
    Workout(name: "Upper body", exercises: [
      Exercises(name: "Bench Press", weight: "60kg", sets: 4, reps: 8),
      Exercises(name: "Pull Ups", weight: "Bodyweight", sets: 3, reps: 10),
      Exercises(name: "Shoulder Press", weight: "40kg", sets: 4, reps: 8),
      Exercises(name: "Bicep Curls", weight: "15kg", sets: 3, reps: 12),
      Exercises(name: "Tricep Dips", weight: "Bodyweight", sets: 3, reps: 10)
    ])
  ];

  List<Workout> getWorkouts() {
    return workoutLisst;
  }

  void addWorkout(String name) {
    workoutLisst.add(Workout(name: name, exercises: []));

    notifyListeners();  
  }

  int numberOfExercises(String workoutName) {
    Workout relevantWorkout = workoutLisst.firstWhere(
      (workout) => workout.name == workoutName);

    return relevantWorkout.exercises.length;
  }

  void addExercise(String workoutName, String exerciseName, String weight, int sets, int reps) {
    Workout relevantWorkout = workoutLisst.firstWhere(
      (workout) => workout.name == workoutName);

    relevantWorkout.exercises.add(Exercises(
      name: exerciseName,
      weight: weight,
      sets: sets,
      reps: reps,
    ));

    notifyListeners();
  }

  void checkOffExercise(String workoutName, String exerciseName) {
    Workout relevantWorkout = workoutLisst.firstWhere(
      (workout) => workout.name == workoutName);

    Exercises relevantExercise = relevantWorkout.exercises.firstWhere(
      (exercise) => exercise.name == exerciseName);

    relevantExercise.isCompleted = true;

    notifyListeners();
  }


}
