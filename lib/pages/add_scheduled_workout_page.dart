import 'package:flutter/material.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/scheduled_workout.dart';
import 'package:gymapp/models/workout.dart';
import 'package:gymapp/pages/schedule_page.dart';
import 'package:gymapp/providers/schedule_provider.dart';
import 'package:gymapp/providers/workout_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:http/http.dart' as http;
import 'dart:convert';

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
  String? _weatherInfo;
  bool _isLoadingWeather = false;
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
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

  Future<void> _fetchWeather() async {
    if (_selectedDate == null ||
        _selectedTime == null ||
        _cityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select date, time and enter city name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoadingWeather = true;
      _weatherInfo = null;
    });

    try {
      final scheduledDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      // Replace with your actual WeatherAPI key
      const apiKey = '04542d485b6b4dc188c141010251906';
      final city = _cityController.text.trim();
      final response = await http.get(
        Uri.parse(
            'http://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$city&days=10&aqi=no&alerts=no'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final forecastDays = data['forecast']['forecastday'];

        // Find the matching forecast day
        final formattedSelectedDate =
            DateFormat('yyyy-MM-dd').format(scheduledDateTime);
        final forecastDay = forecastDays.firstWhere(
          (day) => day['date'] == formattedSelectedDate,
          orElse: () => null,
        );

        if (forecastDay != null) {
          // Find the matching hour
          final hour = scheduledDateTime.hour;
          final weatherData = forecastDay['hour'].firstWhere(
            (h) => DateTime.parse(h['time']).hour == hour,
            orElse: () => null,
          );

          if (weatherData != null) {
            setState(() {
              _weatherInfo = '''
Weather forecast for ${_cityController.text}:
- Date: ${DateFormat('EEEE, MMMM d').format(scheduledDateTime)}
- Time: ${_selectedTime!.format(context)}
- Condition: ${weatherData['condition']['text']}
- Temperature: ${weatherData['temp_c']}°C
- Feels like: ${weatherData['feelslike_c']}°C
- Humidity: ${weatherData['humidity']}%
- Wind: ${weatherData['wind_kph']} km/h
- Precipitation: ${weatherData['precip_mm']} mm
''';
            });
          } else {
            setState(() {
              _weatherInfo = 'No weather data available for selected time';
            });
          }
        } else {
          setState(() {
            _weatherInfo = 'No forecast available for selected date';
          });
        }
      } else {
        setState(() {
          _weatherInfo = 'Failed to fetch weather data: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _weatherInfo = 'Error fetching weather: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoadingWeather = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final workouts = workoutProvider.workoutList;

    final uniqueWorkouts = workouts
        .fold<Map<String, Workout>>({}, (map, workout) {
          if (!map.containsKey(workout.name)) {
            map[workout.name] = workout;
          }
          return map;
        })
        .values
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Schedule Workout',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Date selection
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
                  lastDate: DateTime.now().add(const Duration(days: 365)),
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
                    _weatherInfo = null;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // Time selection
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
                    _weatherInfo = null;
                  });
                }
              },
            ),

            const SizedBox(height: 16),

            // City input for weather
            TextField(
              controller: _cityController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'City (without Polish characters)',
                labelStyle: TextStyle(color: Colors.grey[400]),
                hintText: 'e.g., Warsaw, Berlin, London',
                hintStyle: TextStyle(color: Colors.grey[500]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: _fetchWeather,
                ),
              ),
              onSubmitted: (_) => _fetchWeather(),
            ),

            const SizedBox(height: 16),

            // Weather information display
            if (_isLoadingWeather)
              const Center(child: CircularProgressIndicator())
            else if (_weatherInfo != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[800]!),
                ),
                child: Text(
                  _weatherInfo!,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),

            const SizedBox(height: 24),

            // Workout selection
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
                items: uniqueWorkouts.map((workout) {
                  return DropdownMenuItem<String>(
                    value: workout.name,
                    child: Text(workout.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedWorkout = value;
                    _selectedExercises.clear();

                    if (_selectedWorkout != null) {
                      final selected = uniqueWorkouts.firstWhere(
                        (w) => w.name == _selectedWorkout,
                      );
                      _selectedExercises.addAll(selected.exercises);
                    }
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            // Exercises list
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

            // Save button
            ElevatedButton(
              onPressed: () async {
                if (_selectedDate == null ||
                    _selectedTime == null ||
                    _selectedWorkout == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill all required fields'),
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

                // Set reminder 1 hour before
                final reminderTime =
                    scheduledDateTime.subtract(const Duration(hours: 1));

                // Create new scheduled workout
                final newScheduledWorkout = ScheduledWorkout(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  workoutName: _selectedWorkout!,
                  scheduledDate: scheduledDateTime,
                  exercises: _selectedExercises,
                );

                // Save to database
                final scheduleProvider =
                    Provider.of<ScheduleProvider>(context, listen: false);
                scheduleProvider.addScheduledWorkout(newScheduledWorkout);

                // Set notification
                await _scheduleNotification(
                  'Workout Reminder',
                  'Your "${_selectedWorkout!}" workout is scheduled in 1 hour!',
                  reminderTime,
                );

                // Return to schedule page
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
