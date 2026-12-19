const int _isoYearWidth = 4;
const int _isoTwoDigitWidth = 2;
const String _isoZeroPad = '0';

/// Методи розширення для форматування та арифметики дат у клубі настільних ігор.
extension ClubDateFormatting on DateTime {
  /// Форматує дату в рядок стандарту ISO 8601 (`YYYY-MM-DD`).
  String toIsoDateString() {
    final yearPart = year.toString().padLeft(_isoYearWidth, _isoZeroPad);
    final monthPart = month.toString().padLeft(_isoTwoDigitWidth, _isoZeroPad);
    final dayPart = day.toString().padLeft(_isoTwoDigitWidth, _isoZeroPad);
    return '$yearPart-$monthPart-$dayPart';
  }

  /// Повертає кількість повних днів від поточної дати до дати [target].
  int daysUntil(DateTime target) => target.difference(this).inDays;
}
