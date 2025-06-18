import 'package:flutter/material.dart';
import 'package:gymapp/data/workout_data.dart';
import 'package:provider/provider.dart';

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
  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutData>(
      builder: (context, workoutData, child) => Scaffold(
        appBar: AppBar(
          title: Text(widget.workoutName),
        ),
        body: ListView.builder(
          itemCount: workoutData.numberOfExercises(widget.workoutName),
          itemBuilder: (context, index) => ListTile(
            title: Text(workoutData
                .getWorkouts()
                .firstWhere((workout) => workout.name == widget.workoutName)
                .exercises[index]
                .name),
            subtitle: Row(
              children: [
                Chip(
                    label: Text(
                  workoutData
                      .getWorkouts()
                      .firstWhere(
                          (workout) => workout.name == widget.workoutName)
                      .exercises[index]
                      .weight,
                )),
                Chip(
                    label: Text(
                  workoutData
                          .getWorkouts()
                          .firstWhere(
                              (workout) => workout.name == widget.workoutName)
                          .exercises[index]
                          .reps
                          .toString() +
                      " reps",
                )),
                Chip(
                    label: Text(
                  workoutData
                          .getWorkouts()
                          .firstWhere(
                              (workout) => workout.name == widget.workoutName)
                          .exercises[index]
                          .sets
                          .toString() +
                      " sets",
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
