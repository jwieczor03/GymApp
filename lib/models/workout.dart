import 'package:hive/hive.dart';
import 'package:gymapp/models/exercise.dart';

part 'workout.g.dart'; 

@HiveType(typeId: 2)
class Workout {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final List<Exercises> exercises;

  Workout({
    required this.name,
    required this.exercises,
  });
}