import 'package:flutter/material.dart';
import 'package:gymapp/data/workout_data.dart';
import 'package:gymapp/models/scheduled_workout.dart';
import 'package:gymapp/pages/add_scheduled_workout_page.dart';
import 'package:gymapp/pages/welcome_page.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gymapp/providers/schedule_provider.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, scheduleProvider, child) {
        final scheduledWorkouts = scheduleProvider.scheduledWorkouts;

        return Scaffold(
          backgroundColor: Colors.grey[900],
          appBar: AppBar(
            title: const Text('Schedule Workouts',
                style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.grey[900],
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const WelcomePage()),
                );
              },
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddScheduledWorkoutPage(),
                ),
              );
            },
            backgroundColor: Colors.blue[800],
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: scheduledWorkouts.isEmpty
              ? Center(
                  child: Text(
                    'No scheduled workouts',
                    style: TextStyle(color: Colors.grey[400], fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: scheduledWorkouts.length,
                  itemBuilder: (context, index) {
                    final workout = scheduledWorkouts[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          workout.workoutName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              DateFormat('EEEE, MMMM d, y - h:mm a')
                                  .format(workout.scheduledDate),
                              style: TextStyle(
                                color: Colors.grey[300],
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: workout.exercises
                                  .take(3)
                                  .map(
                                    (exercise) => Chip(
                                      backgroundColor:
                                          Colors.blue[800]!.withOpacity(0.6),
                                      label: Text(
                                        exercise.name,
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            if (workout.exercises.length > 3)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '+ ${workout.exercises.length - 3} more exercises',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            scheduleProvider.removeScheduledWorkout(workout.id);
                          },
                        ),
                        onTap: () {
                          // Możesz dodać edycję tutaj
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
