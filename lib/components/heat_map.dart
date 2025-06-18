import 'package:flutter/material.dart';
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
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: HeatMap(
        startDate: createDateTimeObject(stratDate),
        endDate: DateTime.now().add(const Duration(days: 0)),
        datasets: datasets,
        colorMode: ColorMode.color,
        defaultColor: Colors.grey[800]!,
        textColor: Colors.grey[300]!,
        showColorTip: false,
        scrollable: true,
        size: 30,
        colorsets: const {
          0: Color(0xFF1E1E1E),
          1: Color(0xFF264653),
          2: Color(0xFF2A9D8F),
          3: Color(0xFFE9C46A),
          4: Color(0xFFF4A261),
          5: Color(0xFFE76F51),
          6: Color(0xFFE63946),
          7: Color(0xFFD90429),
          8: Color(0xFF9D0208),
          9: Color(0xFF6A040F),
        },
      ),
    );
  }
}
