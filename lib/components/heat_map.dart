import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import 'package:gymapp/datetime/date_time.dart';

class MyHeatMap extends StatelessWidget {
  final Map<DateTime, int>? datasets;
  final String stratDate;

  const MyHeatMap({
    super.key,
    this.datasets,
    required this.stratDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      child: HeatMap(
        startDate: createDateTimeObject(stratDate),
        endDate: DateTime.now().add(const Duration(days: 0)),
        datasets: datasets,
        colorMode: ColorMode.color,
        defaultColor: const Color(0xFFEEEEEE),
        textColor: Colors.black,
        showColorTip: false,
        scrollable: true,
        size: 30,
        colorsets: const {
          0: Color(0xFFEEEEEE),
          1: Color(0xFFB2DFDB),
          2: Color(0xFF80CBC4),
          3: Color(0xFF4DB6AC),
          4: Color(0xFF26A69A),
          5: Color(0xFF009688),
          6: Color(0xFF00897B),
          7: Color(0xFF00796B),
          8: Color(0xFF00695C),
          9: Color(0xFF004D40),
        },
      ),
    );
  }
}
