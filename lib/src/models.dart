/// Роздільник полів у CSV-рядках каталогу ігор.
const String csvSeparator = ';';

/// Очікувана кількість полів у кожному рядку CSV.
const int expectedCsvFieldCount = 9;

/// Мінімально допустима кількість гравців.
const int minAllowedPlayers = 1;

/// Максимально допустима кількість гравців.
const int maxAllowedPlayers = 20;

/// Мінімальна тривалість партії у хвилинах.
const int minDurationMinutes = 5;

/// Максимальна тривалість партії у хвилинах.
const int maxDurationMinutes = 600;

/// Мінімальна складність гри за шкалою BGG.
const double minComplexityScore = 1.0;

/// Максимальна складність гри за шкалою BGG.
const double maxComplexityScore = 5.0;

/// Мінімально допустимий рік випуску сучасної настільної гри.
const int minReleaseYear = 1950;

/// Максимально допустимий рік випуску гри.
const int maxReleaseYear = 2026;

/// Опорна дата для перевірки дат надходження та розрахунку віку записів.
final DateTime clubReferenceDate = DateTime(2026, 12, 15);

/// Запис настільної гри в каталозі клубу.
typedef BoardGame = ({
  String catalogCode,
  String title,
  String publisher,
  int minPlayers,
  int maxPlayers,
  int durationMinutes,
  double complexity,
  int releaseYear,
  DateTime addedDate,
});

/// Результат розбору одного CSV-рядка: або `game`, або текст помилки `error`.
typedef ParseResult = ({BoardGame? game, String? error});

/// Агрегована статистика ігор для одного видавця.
typedef PublisherStats = ({
  String publisher,
  int gameCount,
  double averageComplexity,
  double averageDurationMinutes,
});
