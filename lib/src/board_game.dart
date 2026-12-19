import 'models.dart';

/// Максимальна тривалість швидкої партії у хвилинах.
const int quickGameMaxMinutes = 45;

/// Незмінна доменна модель настільної гри в каталозі клубу.
class BoardGame implements Identifiable {
  /// Створює незмінний екземпляр настільної гри з усіма атрибутами каталогу.
  const BoardGame({
    required this.catalogCode,
    required this.title,
    required this.publisher,
    required this.minPlayers,
    required this.maxPlayers,
    required this.durationMinutes,
    required this.complexity,
    required this.releaseYear,
    required this.addedDate,
    required this.complexityTier,
  });

  /// Унікальний код каталогу формату `BGC-YYYY-NNNN`.
  final String catalogCode;

  /// Назва настільної гри.
  final String title;

  /// Назва видавця.
  final String publisher;

  /// Мінімальна кількість гравців.
  final int minPlayers;

  /// Максимальна кількість гравців.
  final int maxPlayers;

  /// Середня тривалість партії у хвилинах.
  final int durationMinutes;

  /// Індекс складності гри за шкалою BGG (`1.0..5.0`).
  final double complexity;

  /// Рік першого видання гри.
  final int releaseYear;

  /// Дата додавання примірника до каталогу клубу.
  final DateTime addedDate;

  /// Категорія складності гри.
  final ComplexityTier complexityTier;

  @override
  String get id => catalogCode;

  /// Кількість повних днів перебування гри в каталозі відносно опорної дати.
  int get ageInDays => clubReferenceDate.difference(addedDate).inDays;

  /// Чи належить гра до швидких партій (до 45 хвилин включно).
  bool get isQuickGame => durationMinutes <= quickGameMaxMinutes;

  /// Форматований діапазон кількості гравців (наприклад, `2-5 грав.`).
  String get playersRangeLabel => minPlayers == maxPlayers
      ? '$minPlayers грав.'
      : '$minPlayers-$maxPlayers грав.';

  @override
  String toString() {
    return 'BoardGame($catalogCode, "$title", $publisher, '
        '$playersRangeLabel, $durationMinutes хв, '
        'складність ${complexity.toStringAsFixed(2)} '
        '${complexityTier.formatBadge()}, $releaseYear р.)';
  }
}
