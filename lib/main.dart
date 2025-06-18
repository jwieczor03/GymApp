import 'package:flutter/material.dart';
import 'package:gymapp/data/workout_data.dart';
import 'package:provider/provider.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (context) => WorkoutData(),
        child: const MaterialApp(
          title: 'Gym App',
          debugShowCheckedModeBanner: false,
          home: HomePage(),
        ));
  }
}
