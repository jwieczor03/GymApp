import 'package:gymapp/models/exercise.dart';

class Workout {
  final String name;
  final List<Exercises> exercises;

  Workout({
    required this.name,
    required this.exercises,
  });
}
