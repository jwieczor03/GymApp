class Exercises {
  final String name;
  final String weight;
  final int sets;
  final int reps;
  bool isCompleted;

  Exercises({
    required this.name,
    required this.weight,
    required this.sets,
    required this.reps,
    this.isCompleted = false,
  });
}
