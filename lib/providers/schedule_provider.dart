import 'package:flutter/material.dart';
import 'package:gymapp/data/hive_database.dart';
import 'package:gymapp/models/scheduled_workout.dart';

class ScheduleProvider extends ChangeNotifier {
  final HiveDatabase db = HiveDatabase();
  List<ScheduledWorkout> _scheduledWorkouts = [];

  List<ScheduledWorkout> get scheduledWorkouts => _scheduledWorkouts;

  ScheduleProvider() {
    loadScheduledWorkouts();
  }

  void loadScheduledWorkouts() {
    _scheduledWorkouts = db.getScheduledWorkouts();
    notifyListeners();
  }

  void addScheduledWorkout(ScheduledWorkout workout) {
    _scheduledWorkouts.add(workout);
    db.saveScheduledWorkouts(_scheduledWorkouts);
    notifyListeners();
  }

  void removeScheduledWorkout(String id) {
    _scheduledWorkouts.removeWhere((workout) => workout.id == id);
    db.saveScheduledWorkouts(_scheduledWorkouts);
    notifyListeners();
  }
}