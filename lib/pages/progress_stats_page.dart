import 'package:flutter/material.dart';
import 'package:gymapp/pages/welcome_page.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gymapp/providers/workout_provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class ProgressStatsPage extends StatelessWidget {
  const ProgressStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final heatMapData = workoutProvider.heatMapData;

    // Przygotuj dane do wykresu
    final weeklyData = _calculateWeeklyProgress(heatMapData);
    final monthlyData = _calculateMonthlyProgress(heatMapData);

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Statystyki Postępów',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          // Dodany przycisk wstecz
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const WelcomePage()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Podsumowanie Miesięczne'),
            _buildMonthlySummary(monthlyData),
            const SizedBox(height: 30),
            _buildSectionTitle('Aktywność Tygodniowa'),
            SizedBox(
              height: 200,
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(
                  labelStyle: const TextStyle(color: Colors.white),
                ),
                primaryYAxis: NumericAxis(
                  labelStyle: const TextStyle(color: Colors.white),
                ),
                series: <ColumnSeries<MapEntry<String, int>, String>>[
                  ColumnSeries<MapEntry<String, int>, String>(
                    dataSource: weeklyData.entries.toList(),
                    xValueMapper: (entry, _) => entry.key,
                    yValueMapper: (entry, _) => entry.value,
                    color: Colors.blue[800],
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildSectionTitle('Trendy Długoterminowe'),
            _buildHeatMapInsights(heatMapData),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey[300],
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMonthlySummary(Map<String, int> monthlyData) {
    final currentMonth = DateFormat('MMMM y').format(DateTime.now());
    final sessions = monthlyData[currentMonth] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard('$sessions', 'Sesje w tym miesiącu'),
          _buildStatCard('${_calculateStreak(monthlyData)}', 'Aktualna seria'),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[400],
          ),
        ),
      ],
    );
  }

  Widget _buildHeatMapInsights(Map<DateTime, int> heatMapData) {
    final busiestDay = _findBusiestDay(heatMapData);
    final consistency = _calculateConsistency(heatMapData);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Najaktywniejszy dzień: ${DateFormat('EEEE').format(busiestDay)}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            'Konsystencja: $consistency% wykonanych sesji',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 10),
          Text(
            'Łącznie sesji: ${heatMapData.values.where((v) => v > 0).length}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  // Metody pomocnicze do obliczeń statystyk
  static Map<String, int> _calculateMonthlyProgress(Map<DateTime, int> data) {
    final Map<String, int> monthlyData = {};
    for (final entry in data.entries) {
      final month = DateFormat('MMMM y').format(entry.key);
      monthlyData.update(month, (value) => value + entry.value,
          ifAbsent: () => entry.value);
    }
    return monthlyData;
  }

  static Map<String, int> _calculateWeeklyProgress(Map<DateTime, int> data) {
    final Map<String, int> weeklyData = {};
    for (final entry in data.entries) {
      final week = 'Tydz. ${entry.key.weekday}';
      weeklyData.update(week, (value) => value + entry.value,
          ifAbsent: () => entry.value);
    }
    return weeklyData;
  }

  static int _calculateStreak(Map<String, int> monthlyData) {
    final months = monthlyData.keys.toList()..sort();
    int streak = 0;

    for (final month in months.reversed) {
      if (monthlyData[month]! > 0)
        streak++;
      else
        break;
    }

    return streak;
  }

  static double _calculateConsistency(Map<DateTime, int> data) {
    final totalDays = data.length;
    final activeDays = data.values.where((v) => v > 0).length;
    return double.parse((activeDays / totalDays * 100).toStringAsFixed(1));
  }

  static DateTime _findBusiestDay(Map<DateTime, int> data) {
    return data.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
}
