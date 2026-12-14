import 'package:flutter/material.dart';
import 'package:gymapp/models/workout.dart';
import 'package:provider/provider.dart';
import 'package:gymapp/providers/workout_provider.dart';

class WorkoutPage extends StatefulWidget {
  final String workoutName;
  const WorkoutPage({
    super.key,
    required this.workoutName,
  });

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final TextEditingController exerciseNameController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController setsController = TextEditingController();
  final TextEditingController repsController = TextEditingController();

  void addNewExercise() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: Colors.grey[900],
        title: const Text('Add New Exercise',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: exerciseNameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Exercise name',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: weightController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Weight',
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: 'e.g., 20 kg',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: setsController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Sets',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: repsController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Reps',
                hintStyle: TextStyle(color: Colors.grey[400]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: cancelExerciseDialog,
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[400]),
            ),
          ),
          ElevatedButton(
            onPressed: saveExercise,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void saveExercise() {
    String exerciseName = exerciseNameController.text;
    String weight = weightController.text;
    String sets = setsController.text;
    String reps = repsController.text;

    if (exerciseName.isNotEmpty &&
        weight.isNotEmpty &&
        sets.isNotEmpty &&
        reps.isNotEmpty) {
      Provider.of<WorkoutProvider>(context, listen: false).addExercise(
        widget.workoutName,
        exerciseName,
        weight,
        int.parse(sets),
        int.parse(reps),
      );
    }

    Navigator.pop(context);
    clearExerciseTextFields();
  }

  void cancelExerciseDialog() {
    Navigator.pop(context);
    clearExerciseTextFields();
  }

  void clearExerciseTextFields() {
    exerciseNameController.clear();
    weightController.clear();
    setsController.clear();
    repsController.clear();
  }

  void toggleExerciseCompletion(String exerciseName) {
    Provider.of<WorkoutProvider>(context, listen: false)
        .checkOffExercise(widget.workoutName, exerciseName);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        // Bezpieczne wyszukiwanie workoutu
        final workout = workoutProvider.workoutList.firstWhere(
          (w) => w.name == widget.workoutName,
          orElse: () => Workout(name: widget.workoutName, exercises: []),
        );

        return Scaffold(
          backgroundColor: Colors.grey[900],
          appBar: AppBar(
            title: Text(
              widget.workoutName,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.grey[900],
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: addNewExercise,
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: workout.exercises.isEmpty
                ? Center(
                    child: Text(
                      "excuses don't make results\nadd some exercises",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: workout.exercises.length,
                    itemBuilder: (context, index) {
                      final exercise = workout.exercises[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey[850],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          title: Text(
                            exercise.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              decoration: exercise.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              decorationColor: Colors.red,
                              decorationThickness: 2,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Chip(
                                  backgroundColor:
                                      Colors.blue[800]!.withOpacity(0.6),
                                  label: Text(
                                    exercise.weight,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                Chip(
                                  backgroundColor: Colors.grey[700]!,
                                  label: Text(
                                    "${exercise.reps} reps",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                Chip(
                                  backgroundColor: Colors.grey[700]!,
                                  label: Text(
                                    "${exercise.sets} sets",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              exercise.isCompleted
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                              color: exercise.isCompleted
                                  ? Colors.green
                                  : Colors.grey[400],
                            ),
                            onPressed: () {
                              toggleExerciseCompletion(exercise.name);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
