import 'package:flutter/material.dart';
import 'package:gymapp/components/heat_map.dart';
import 'package:gymapp/data/workout_data.dart';
import 'package:gymapp/pages/workout_page.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Initialize the workout data when the HomePage is created
    Provider.of<WorkoutData>(context, listen: false).initializeWorkouts();
  }

  final TextEditingController newworkoutNameController =
      TextEditingController();

  void createNewWorkout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
          title: const Text('Create New Workout'),
          content: TextField(
            controller: newworkoutNameController,
            decoration: const InputDecoration(
              hintText: 'Enter workout name',
            ),
          ),
          actions: [
            MaterialButton(
              onPressed: save,
              child: Text("Save"),
            ),
            MaterialButton(
              onPressed: cancel,
              child: Text("Cancel"),
            ),
          ]),
    );
  }

  void save() {
    Provider.of<WorkoutData>(context, listen: false)
        .addWorkout(newworkoutNameController.text);

    Navigator.pop(context);
    clearTextField();
  }

  void cancel() {
    Navigator.pop(context);
    clearTextField();
  }

  void clearTextField() {
    newworkoutNameController.clear();
  }

  void goToWorkoutPage(String workoutName) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WorkoutPage(
            workoutName: workoutName,
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutData>(
      builder: (context, workoutData, child) => Scaffold(
          appBar: AppBar(
            title: const Text('Gym App'),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: createNewWorkout,
            child: const Icon(Icons.add),
          ),
          body: ListView(
            children: [
              MyHeatMap(
                datasets: workoutData.heatMapData,
                stratDate: workoutData.getstartDate(),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: workoutData.getWorkouts().length,
                itemBuilder: (context, index) {
                  final workout = workoutData.getWorkouts()[index];
                  return ListTile(
                    title: Text(workout.name),
                    trailing: IconButton(
                      icon: const Icon(Icons.arrow_forward_ios),
                      onPressed: () => goToWorkoutPage(workout.name),
                    ),
                  );
                },
              ),
            ],
          )),
    );
  }
}
