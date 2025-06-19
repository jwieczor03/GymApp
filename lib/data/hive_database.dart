import 'package:gymapp/datetime/date_time.dart';
import 'package:gymapp/models/workout.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:gymapp/models/scheduled_workout.dart';

class HiveDatabase {
  Box get _myBox => Hive.box('workout_database1');

  bool previousDataExists() {
    if (!_myBox.isOpen) return false;
    if (_myBox.isEmpty) {
      _myBox.put("START_DATE", todaysDateYYYYMMDD());
      return false;
    }
    return true;
  }

  String getStartDate() =>
      _myBox.get("START_DATE", defaultValue: todaysDateYYYYMMDD());

  void saveToDatabase(List<Workout> workoutList) {
    _myBox.put("workouts", workoutList);

    if (exerciseCompleted(workoutList)) {
      _myBox.put("COMPLETION_STATUS_${todaysDateYYYYMMDD()}", 1);
    } else {
      _myBox.put("COMPLETION_STATUS_${todaysDateYYYYMMDD()}", 0);
    }
  }

  bool exerciseCompleted(List<Workout> workoutList) {
    for (final workout in workoutList) {
      for (final exercise in workout.exercises) {
        if (exercise.isCompleted) return true;
      }
    }
    return false;
  }

  List<Workout> readWorkouts() {
    if (!_myBox.isOpen) return [];
    final workouts = _myBox.get("workouts");
    if (workouts == null) return [];
    return List<Workout>.from(workouts);
  }

  int getCompletionStatus(String date) {
    if (!_myBox.isOpen) return 0;
    return _myBox.get("COMPLETION_STATUS_$date", defaultValue: 0);
  }

  void clearDatabase() {
    if (_myBox.isOpen) _myBox.clear();
  }

  void saveScheduledWorkouts(List<ScheduledWorkout> workouts) {
    if (_myBox.isOpen) _myBox.put("scheduled_workouts", workouts);
  }

  List<ScheduledWorkout> getScheduledWorkouts() {
    if (!_myBox.isOpen) return [];
    final workouts = _myBox.get("scheduled_workouts");
    if (workouts == null) return [];
    return List<ScheduledWorkout>.from(workouts);
  }
}
