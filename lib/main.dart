import 'package:flutter/material.dart';
import 'package:gymapp/models/exercise.dart';
import 'package:gymapp/models/scheduled_workout.dart';
import 'package:gymapp/models/workout.dart';
import 'package:gymapp/pages/home_page.dart';
import 'package:gymapp/providers/schedule_provider.dart';
import 'package:gymapp/providers/workout_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicjalizacja Hive
  await Hive.initFlutter();

  // Rejestracja adapterów
  Hive.registerAdapter(ExercisesAdapter());
  Hive.registerAdapter(WorkoutAdapter());
  Hive.registerAdapter(ScheduledWorkoutAdapter());

  // OTWÓRZ PUDEŁKO Hive
  await Hive.openBox('workout_database1');

  // Inicjalizacja powiadomień
  tz.initializeTimeZones();
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await notificationsPlugin.initialize(initializationSettings);

  // UPEWNIJ SIĘ ŻE PUDEŁKO JEST OTWARTE PRZED UTWORZENIEM PROVIDERÓW
  final isBoxOpen = Hive.isBoxOpen('workout_database1');
  if (!isBoxOpen) {
    await Hive.openBox('workout_database1');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => WorkoutProvider()),
        ChangeNotifierProvider(create: (context) => ScheduleProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.grey[900],
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}
