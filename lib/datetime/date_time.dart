String todaysDateYYYYMMDD() {
  final DateTime now = DateTime.now();

  String year = now.year.toString();
  String month = now.month.toString().padLeft(2, '0');
  String day = now.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime createDateTimeObject(String date) {
  List<String> parts = date.split('-');
  if (parts.length != 3) {
    throw FormatException('Invalid date format. Expected YYYY-MM-DD.');
  }

  int year = int.parse(parts[0]);
  int month = int.parse(parts[1]);
  int day = int.parse(parts[2]);

  return DateTime(year, month, day);
}

String convertDateTimeToString(DateTime date) {
  String year = date.year.toString();
  String month = date.month.toString().padLeft(2, '0');
  String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
