import 'package:gymapp/models/exercise.dart';
import 'package:hive/hive.dart';

part 'scheduled_workout.g.dart';

@HiveType(typeId: 3)
class ScheduledWorkout {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String workoutName;

  @HiveField(2)
  final DateTime scheduledDate;

  @HiveField(3)
  final List<Exercises> exercises;

  ScheduledWorkout({
    required this.id,
    required this.workoutName,
    required this.scheduledDate,
    required this.exercises,
  });
}
