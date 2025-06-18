import 'package:flutter/material.dart';
import 'package:gymapp/data/workout_data.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/scheduled_workout.dart';
import 'package:gymapp/pages/schedule_page.dart';
import 'package:gymapp/providers/schedule_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

class AddScheduledWorkoutPage extends StatefulWidget {
  const AddScheduledWorkoutPage({super.key});

  @override
  State<AddScheduledWorkoutPage> createState() =>
      _AddScheduledWorkoutPageState();
}

class _AddScheduledWorkoutPageState extends State<AddScheduledWorkoutPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedWorkout;
  final List<Exercises> _selectedExercises = [];

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await notificationsPlugin.initialize(initializationSettings);
  }

  Future<void> _scheduleNotification(
      String title, String body, DateTime scheduledTime) async {
    await notificationsPlugin.zonedSchedule(
      0,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'workout_reminder',
          'Workout Reminders',
          channelDescription: 'Reminders for scheduled workouts',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Widget build(BuildContext context) {
    final workoutData = Provider.of<WorkoutData>(context);
    final workouts = workoutData.getWorkouts();

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Schedule Workout',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Wybór daty
            ListTile(
              title: Text(
                _selectedDate == null
                    ? 'Select Date'
                    : 'Date: ${DateFormat.yMMMMd().format(_selectedDate!)}',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.calendar_today, color: Colors.white),
              tileColor: Colors.grey[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(DateTime.now().year + 2),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                          primary: Colors.blue,
                          onPrimary: Colors.white,
                          surface: Colors.grey,
                          onSurface: Colors.white,
                        ),
                        dialogBackgroundColor: Colors.grey[900],
                      ),
                      child: child!,
                    );
                  },
                );
                if (pickedDate != null) {
                  setState(() {
                    _selectedDate = pickedDate;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // Wybór czasu
            ListTile(
              title: Text(
                _selectedTime == null
                    ? 'Select Time'
                    : 'Time: ${_selectedTime!.format(context)}',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.access_time, color: Colors.white),
              tileColor: Colors.grey[800],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () async {
                final pickedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                          primary: Colors.blue,
                          onPrimary: Colors.white,
                          surface: Colors.grey,
                          onSurface: Colors.white,
                        ),
                        dialogBackgroundColor: Colors.grey[900],
                      ),
                      child: child!,
                    );
                  },
                );
                if (pickedTime != null) {
                  setState(() {
                    _selectedTime = pickedTime;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // Wybór treningu
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: _selectedWorkout,
                hint: const Text('Select Workout',
                    style: TextStyle(color: Colors.white)),
                isExpanded: true,
                dropdownColor: Colors.grey[850],
                style: const TextStyle(color: Colors.white),
                underline: const SizedBox(),
                items: workouts.map((workout) {
                  return DropdownMenuItem<String>(
                    value: workout.name,
                    child: Text(workout.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedWorkout = value;
                    _selectedExercises.clear();

                    // Automatycznie dodaj ćwiczenia z wybranego treningu
                    if (_selectedWorkout != null) {
                      final selected = workouts.firstWhere(
                        (w) => w.name == _selectedWorkout,
                      );
                      _selectedExercises.addAll(selected.exercises);
                    }
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            // Lista ćwiczeń
            if (_selectedExercises.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Exercises:',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._selectedExercises.map((exercise) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          Text(
                            '${exercise.sets}x${exercise.reps}',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            exercise.weight,
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),

            const SizedBox(height: 30),

            // Przycisk zapisu
            ElevatedButton(
              onPressed: () async {
                if (_selectedDate == null ||
                    _selectedTime == null ||
                    _selectedWorkout == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final scheduledDateTime = DateTime(
                  _selectedDate!.year,
                  _selectedDate!.month,
                  _selectedDate!.day,
                  _selectedTime!.hour,
                  _selectedTime!.minute,
                );

                // Ustaw przypomnienie 1 godzinę przed
                final reminderTime =
                    scheduledDateTime.subtract(const Duration(hours: 1));

                // Utwórz nowy zaplanowany trening
                final newScheduledWorkout = ScheduledWorkout(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  workoutName: _selectedWorkout!,
                  scheduledDate: scheduledDateTime,
                  exercises: _selectedExercises,
                );

                // Zapisz w bazie
                final scheduleProvider =
                    Provider.of<ScheduleProvider>(context, listen: false);
                scheduleProvider.addScheduledWorkout(newScheduledWorkout);

                // Ustaw przypomnienie
                await _scheduleNotification(
                  'Workout Reminder',
                  'Your "${_selectedWorkout!}" workout is scheduled in 1 hour!',
                  reminderTime,
                );

                // Wróć do poprzedniego ekranu
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SchedulePage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Schedule Workout',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
