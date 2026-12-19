import 'extensions.dart';
import 'mixins.dart';
import 'models.dart';

/// Максимальна тривалість швидкої партії у хвилинах.
const int quickGameMaxMinutes = 45;

const int _catalogCodeIndex = 0;
const int _titleIndex = 1;
const int _publisherIndex = 2;
const int _minPlayersIndex = 3;
const int _maxPlayersIndex = 4;
const int _durationMinutesIndex = 5;
const int _complexityIndex = 6;
const int _releaseYearIndex = 7;
const int _addedDateIndex = 8;

const String _isoDateSeparator = '-';
const int _isoDatePartCount = 3;
const int _isoYearIndex = 0;
const int _isoMonthIndex = 1;
const int _isoDayIndex = 2;

typedef _ParsedBoardGameFields = ({
  String catalogCode,
  String title,
  String publisher,
  int minPlayers,
  int maxPlayers,
  int durationMinutes,
  double complexity,
  int releaseYear,
  DateTime addedDate,
  ComplexityTier complexityTier,
});

/// Незмінна доменна модель настільної гри в каталозі клубу.
class const BoardGame({
  /// Унікальний код каталогу формату `BGC-YYYY-NNNN`.
  required final String catalogCode,

  /// Назва настільної гри.
  required final String title,

  /// Назва видавця.
  required final String publisher,

  /// Мінімальна кількість гравців.
  required final int minPlayers,

  /// Максимальна кількість гравців.
  required final int maxPlayers,

  /// Середня тривалість партії у хвилинах.
  required final int durationMinutes,

  /// Індекс складності гри за шкалою BGG (`1.0..5.0`).
  required final double complexity,

  /// Рік першого видання гри.
  required final int releaseYear,

  /// Дата додавання примірника до каталогу клубу.
  required final DateTime addedDate,

  /// Категорія складності гри.
  required final ComplexityTier complexityTier,
}) extends CatalogItem with LabelPrintable {
  /// Створює незмінний екземпляр настільної гри з атрибутами каталогу.
  this;

  /// Іменований конструктор, що розбирає CSV-рядок [line] у модель [BoardGame].
  ///
  /// Використовує безпечні методи `tryParse` усередині та викидає
  /// [FormatException] із детальною діагностикою для пошкоджених рядків.
  BoardGame.fromCsv(String line) : this._fromParsed(_parseCsvFields(line));

  BoardGame._fromParsed(_ParsedBoardGameFields fields)
    : this(
        catalogCode: fields.catalogCode,
        title: fields.title,
        publisher: fields.publisher,
        minPlayers: fields.minPlayers,
        maxPlayers: fields.maxPlayers,
        durationMinutes: fields.durationMinutes,
        complexity: fields.complexity,
        releaseYear: fields.releaseYear,
        addedDate: fields.addedDate,
        complexityTier: fields.complexityTier,
      );

  static final Map<String, BoardGame> _cache = <String, BoardGame>{};

  /// Повертає кешований екземпляр [BoardGame] за ключем [catalogCode] або створює новий.
  ///
  /// За збігу ключа повертає той самий об’єкт у пам’яті (`identical(a, b) == true`).
  factory BoardGame.cached({
    required String catalogCode,
    required String title,
    required String publisher,
    required int minPlayers,
    required int maxPlayers,
    required int durationMinutes,
    required double complexity,
    required int releaseYear,
    required DateTime addedDate,
    ComplexityTier? complexityTier,
  }) {
    return _cache.putIfAbsent(
      catalogCode,
      () => BoardGame(
        catalogCode: catalogCode,
        title: title,
        publisher: publisher,
        minPlayers: minPlayers,
        maxPlayers: maxPlayers,
        durationMinutes: durationMinutes,
        complexity: complexity,
        releaseYear: releaseYear,
        addedDate: addedDate,
        complexityTier: complexityTier ?? ComplexityTier.fromScore(complexity),
      ),
    );
  }

  /// Кількість записів, що наразі зберігаються у статичному кеші фабрики.
  static int get cacheSize => _cache.length;

  /// Очищує статичний кеш фабричного конструктора [BoardGame.cached].
  static void clearCache() => _cache.clear();

  @override
  String get id => catalogCode;

  /// Кількість повних днів перебування гри в каталозі відносно опорної дати.
  int get ageInDays => addedDate.daysUntil(clubReferenceDate);

  /// Чи належить гра до швидких партій (до 45 хвилин включно).
  bool get isQuickGame => durationMinutes <= quickGameMaxMinutes;

  /// Форматований діапазон кількості гравців (наприклад, `2-5 грав.`).
  String get playersRangeLabel => minPlayers == maxPlayers
      ? '$minPlayers грав.'
      : '$minPlayers-$maxPlayers грав.';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is BoardGame &&
        other.catalogCode == catalogCode &&
        other.title == title &&
        other.publisher == publisher &&
        other.minPlayers == minPlayers &&
        other.maxPlayers == maxPlayers &&
        other.durationMinutes == durationMinutes &&
        other.complexity == complexity &&
        other.releaseYear == releaseYear &&
        other.addedDate == addedDate &&
        other.complexityTier == complexityTier;
  }

  @override
  int get hashCode => Object.hash(
    catalogCode,
    title,
    publisher,
    minPlayers,
    maxPlayers,
    durationMinutes,
    complexity,
    releaseYear,
    addedDate,
    complexityTier,
  );

  @override
  String toString() {
    return 'BoardGame($catalogCode, "$title", $publisher, '
        '$playersRangeLabel, $durationMinutes хв, '
        'складність ${complexity.toStringAsFixed(2)} '
        '${complexityTier.formatBadge()}, $releaseYear р.)';
  }

  static _ParsedBoardGameFields _parseCsvFields(String rawLine) {
    final parts = rawLine
        .split(csvSeparator)
        .map((part) => part.trim())
        .toList();
    if (parts.length != expectedCsvFieldCount) {
      throw FormatException(
        'Очікувалося $expectedCsvFieldCount полів, отримано ${parts.length}',
        rawLine,
      );
    }

    final catalogCode = parts[_catalogCodeIndex];
    final title = parts[_titleIndex];
    final publisher = parts[_publisherIndex];

    final minPlayers = int.tryParse(parts[_minPlayersIndex]);
    if (minPlayers == null) {
      throw FormatException(
        'Некоректне ціле число у полі minPlayers: '
        '"${parts[_minPlayersIndex]}"',
        rawLine,
      );
    }

    final maxPlayers = int.tryParse(parts[_maxPlayersIndex]);
    if (maxPlayers == null) {
      throw FormatException(
        'Некоректне ціле число у полі maxPlayers: '
        '"${parts[_maxPlayersIndex]}"',
        rawLine,
      );
    }

    final durationMinutes = int.tryParse(parts[_durationMinutesIndex]);
    if (durationMinutes == null) {
      throw FormatException(
        'Некоректне ціле число у полі durationMinutes: '
        '"${parts[_durationMinutesIndex]}"',
        rawLine,
      );
    }

    final complexity = double.tryParse(parts[_complexityIndex]);
    if (complexity == null) {
      throw FormatException(
        'Некоректне дійсне число у полі complexity: '
        '"${parts[_complexityIndex]}"',
        rawLine,
      );
    }

    final releaseYear = int.tryParse(parts[_releaseYearIndex]);
    if (releaseYear == null) {
      throw FormatException(
        'Некоректне ціле число у полі releaseYear: '
        '"${parts[_releaseYearIndex]}"',
        rawLine,
      );
    }

    final addedDate = _parseStrictIsoDate(parts[_addedDateIndex]);
    if (addedDate == null) {
      throw FormatException(
        'Некоректна дата у полі addedDate: "${parts[_addedDateIndex]}"',
        rawLine,
      );
    }

    return (
      catalogCode: catalogCode,
      title: title,
      publisher: publisher,
      minPlayers: minPlayers,
      maxPlayers: maxPlayers,
      durationMinutes: durationMinutes,
      complexity: complexity,
      releaseYear: releaseYear,
      addedDate: addedDate,
      complexityTier: ComplexityTier.fromScore(complexity),
    );
  }

  static DateTime? _parseStrictIsoDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) {
      return null;
    }

    final parts = rawDate.split(_isoDateSeparator);
    if (parts.length != _isoDatePartCount) {
      return null;
    }

    final year = int.tryParse(parts[_isoYearIndex]);
    final month = int.tryParse(parts[_isoMonthIndex]);
    final day = int.tryParse(parts[_isoDayIndex]);

    if (year == null || month == null || day == null) {
      return null;
    }

    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }

    return parsed;
  }
}
