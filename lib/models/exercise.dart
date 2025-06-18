import 'package:hive/hive.dart';

part 'exercise.g.dart'; 

@HiveType(typeId: 1) 
class Exercises {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String weight;

  @HiveField(2)
  final int sets;

  @HiveField(3)
  final int reps;

  @HiveField(4)
  bool isCompleted;

  Exercises({
    required this.name,
    required this.weight,
    required this.sets,
    required this.reps,
    this.isCompleted = false,
  });
}