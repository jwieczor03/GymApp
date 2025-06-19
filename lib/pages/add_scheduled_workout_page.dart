import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:cached_network_image/cached_network_image.dart';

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
  Map<String, dynamic>? _weatherData;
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
    await notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {},
    );
  }

  Future<bool> _requestExactAlarmPermission() async {
    debugPrint('requestExactAlarmsPermission is not implemented.');
    return false;
  }

  Future<void> _scheduleNotification(
    String title,
    String body,
    DateTime scheduledTime,
  ) async {
    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'workout_channel_id',
      'Przypomnienia o treningach',
      channelDescription: 'Kanał dla przypomnień o zaplanowanych treningach',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'ticker',
    );

    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    try {
      // First try with exact alarm
      await notificationsPlugin.zonedSchedule(
        0,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        platformChannelSpecifics,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } on PlatformException catch (e) {
      if (e.code == 'exact_alarms_not_permitted') {
        // If exact alarms are not permitted, request permission
        final hasPermission = await _requestExactAlarmPermission();

        if (hasPermission) {
          // Try again with permission
          await notificationsPlugin.zonedSchedule(
            0,
            title,
            body,
            tz.TZDateTime.from(scheduledTime, tz.local),
            platformChannelSpecifics,
            androidAllowWhileIdle: true,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        } else {
          // Fallback to non-exact alarm if permission is denied
          await notificationsPlugin.zonedSchedule(
            0,
            title,
            body,
            tz.TZDateTime.from(scheduledTime, tz.local),
            platformChannelSpecifics,
            androidAllowWhileIdle: false,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      } else {
        rethrow;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Błąd podczas planowania powiadomienia: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _fetchWeather() async {
    if (_selectedDate == null ||
        _selectedTime == null ||
        _cityController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Proszę wybrać datę, godzinę i wprowadzić miasto'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoadingWeather = true;
      _weatherData = null;
    });

    try {
      final scheduledDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      const apiKey = '04542d485b6b4dc188c141010251906';
      final city = _cityController.text.trim();
      final response = await http.get(
        Uri.parse(
            'http://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$city&days=10&aqi=no&alerts=no'),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final forecastDays = data['forecast']?['forecastday'] as List?;

        if (forecastDays != null) {
          final formattedSelectedDate =
              DateFormat('yyyy-MM-dd').format(scheduledDateTime);
          final forecastDay = forecastDays.firstWhere(
            (day) => day['date'] == formattedSelectedDate,
            orElse: () => null,
          );

          if (forecastDay != null) {
            final hour = scheduledDateTime.hour;
            final hoursList = forecastDay['hour'] as List;
            final weatherData = hoursList.firstWhere(
              (h) => DateTime.parse(h['time']).hour == hour,
              orElse: () => null,
            );

            if (weatherData != null && weatherData['condition'] != null) {
              String iconUrl = weatherData['condition']['icon'];
              if (iconUrl.startsWith('//')) {
                iconUrl = 'https:$iconUrl';
              }

              if (mounted) {
                setState(() {
                  _weatherData = {
                    'city': data['location']?['name'] ?? 'Nieznane miasto',
                    'date':
                        DateFormat('EEEE, d MMMM').format(scheduledDateTime),
                    'time': _selectedTime!.format(context),
                    'condition':
                        weatherData['condition']['text'] ?? 'Nieznane warunki',
                    'icon': iconUrl,
                    'temp': (weatherData['temp_c'] as num?)?.round() ?? 0,
                    'feels_like':
                        (weatherData['feelslike_c'] as num?)?.round() ?? 0,
                    'humidity': weatherData['humidity'] ?? 0,
                    'wind': (weatherData['wind_kph'] as num?)?.round() ?? 0,
                    'precip': weatherData['precip_mm'] ?? 0,
                  };
                });
              }
            }
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Błąd API pogodowego: ${response.statusCode}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Błąd pobierania pogody: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingWeather = false;
        });
      }
    }
  }

  Widget _buildWeatherCard() {
    if (_weatherData == null || _weatherData!['icon'] == null)
      return const SizedBox();

    return Card(
      color: Colors.grey[800],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pogoda dla ${_weatherData!['city']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                CachedNetworkImage(
                  imageUrl: _weatherData!['icon'],
                  width: 48,
                  height: 48,
                  placeholder: (context, url) => Container(
                    width: 48,
                    height: 48,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.error, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_weatherData!['date']} • ${_weatherData!['time']}',
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  '${_weatherData!['temp']}°C',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Odczuwalna: ${_weatherData!['feels_like']}°C',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    Text(
                      _weatherData!['condition'],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeatherStat('Wilgotność', '${_weatherData!['humidity']}%',
                    Icons.opacity),
                _buildWeatherStat(
                    'Wiatr', '${_weatherData!['wind']} km/h', Icons.air),
                _buildWeatherStat(
                    'Opady', '${_weatherData!['precip']} mm', Icons.water_drop),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue[300], size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white)),
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
      ],
    );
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
        title: const Text('Zaplanuj trening',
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
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: Text(
                      _selectedDate == null
                          ? 'Wybierz datę'
                          : DateFormat('d MMM').format(_selectedDate!),
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing:
                        const Icon(Icons.calendar_today, color: Colors.white),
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
                      if (pickedDate != null && mounted) {
                        setState(() {
                          _selectedDate = pickedDate;
                          _weatherData = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ListTile(
                    title: Text(
                      _selectedTime == null
                          ? 'Wybierz godzinę'
                          : _selectedTime!.format(context),
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing:
                        const Icon(Icons.access_time, color: Colors.white),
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
                      if (pickedTime != null && mounted) {
                        setState(() {
                          _selectedTime = pickedTime;
                          _weatherData = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _cityController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Miasto (bez polskich znaków)',
                labelStyle: TextStyle(color: Colors.grey[400]),
                hintText: 'np. Warsaw, Berlin, London',
                hintStyle: TextStyle(color: Colors.grey[500]),
                filled: true,
                fillColor: Colors.grey[800],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: _isLoadingWeather
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search, color: Colors.white),
                  onPressed: _fetchWeather,
                ),
              ),
              onSubmitted: (_) => _fetchWeather(),
            ),
            const SizedBox(height: 16),
            if (_weatherData != null) _buildWeatherCard(),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: _selectedWorkout,
                hint: const Text('Wybierz trening',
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
                  if (mounted) {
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
                  }
                },
              ),
            ),
            const SizedBox(height: 24),
            if (_selectedExercises.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ćwiczenia:',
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
            ElevatedButton(
              onPressed: () async {
                if (_selectedDate == null ||
                    _selectedTime == null ||
                    _selectedWorkout == null) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Wypełnij wszystkie wymagane pola'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                  return;
                }

                try {
                  final scheduledDateTime = DateTime(
                    _selectedDate!.year,
                    _selectedDate!.month,
                    _selectedDate!.day,
                    _selectedTime!.hour,
                    _selectedTime!.minute,
                  );

                  final reminderTime =
                      scheduledDateTime.subtract(const Duration(hours: 1));

                  final newScheduledWorkout = ScheduledWorkout(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    workoutName: _selectedWorkout!,
                    scheduledDate: scheduledDateTime,
                    exercises: _selectedExercises,
                  );

                  final scheduleProvider =
                      Provider.of<ScheduleProvider>(context, listen: false);
                  scheduleProvider.addScheduledWorkout(newScheduledWorkout);

                  await _scheduleNotification(
                    'Przypomnienie o treningu',
                    'Twój trening "${_selectedWorkout!}" zaplanowano za 1 godzinę!',
                    reminderTime,
                  );

                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (context) => const SchedulePage()),
                    (Route<dynamic> route) => false,
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Błąd podczas zapisywania: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Zaplanuj trening',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
