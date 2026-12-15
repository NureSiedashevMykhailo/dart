import 'analytics.dart';
import 'models.dart';
import 'validator.dart';

/// Кількість позицій у рейтингу за замовчуванням.
const int defaultTopCount = 5;

/// Роздільник секцій текстового звіту за замовчуванням.
const String defaultSectionSeparator =
    '------------------------------------------------------------------------';

/// Префікс для маскування перших двох цифр серійного номера коду каталогу.
const String maskedSerialPrefix = '**';

/// Кількість видимих останніх цифр серійного номера після маскування.
const int visibleSerialDigits = 2;

/// Цільова кількість гравців для демонстраційного конвеєра тривалості.
const int demoPlayerCount = 4;

/// Початковий рік випуску для демонстраційного конвеєра середньої складності.
const int demoFromYear = 2018;

/// Поріг складності для демонстраційного конвеєра максимальної тривалості.
const double demoHighComplexity = 3.0;

/// Поріг складності для демонстраційного замикання-фільтра.
const double demoClosureThreshold = 2.8;

/// Запит пошуку існуючої гри у демонстраційному звіті.
const String demoExistingTitleQuery = 'Дюна';

/// Запит пошуку відсутньої гри для перевірки безпечного `firstWhere`.
const String demoMissingTitleQuery = 'Монополія';

const String _prefixGroup = 'prefix';
const String _yearGroup = 'year';
const String _serialGroup = 'serial';

/// Маскує серійний номер у коді каталогу [catalogCode] формату `BGC-YYYY-NNNN` через `replaceAllMapped`.
///
/// Приклад: `BGC-2025-0319` -> `BGC-2025-**19`.
String maskCatalogCode(String catalogCode) {
  return catalogCode.replaceAllMapped(catalogCodePattern, (match) {
    if (match is! RegExpMatch) {
      return catalogCode;
    }

    final prefix = match.namedGroup(_prefixGroup) ?? '';
    final year = match.namedGroup(_yearGroup) ?? '';
    final serial = match.namedGroup(_serialGroup) ?? '';
    final tail = serial.length >= visibleSerialDigits
        ? serial.substring(serial.length - visibleSerialDigits)
        : serial;

    return '$prefix-$year-$maskedSerialPrefix$tail';
  });
}

/// Обчислює тривалість перебування гри [game] в каталозі клубу відносно [referenceDate] як [Duration].
Duration calculateGameAge(BoardGame game, {DateTime? referenceDate}) {
  final anchor = referenceDate ?? clubReferenceDate;
  return anchor.difference(game.addedDate);
}

/// Формує текстовий звіт із [validGames], [parseErrors] і [validationErrors] через [StringBuffer].
String buildClubReport({
  required List<BoardGame> validGames,
  required List<String> parseErrors,
  required List<String> validationErrors,
  int topCount = defaultTopCount,
  bool ascending = false,
  String separator = defaultSectionSeparator,
  DateTime? referenceDate,
}) {
  final anchorDate = referenceDate ?? clubReferenceDate;
  final buffer = StringBuffer();

  buffer
    ..writeln(separator)
    ..writeln('ЗВІТ КАТАЛОГУ КЛУБУ НАСТІЛЬНИХ ІГОР (Варіант 14)')
    ..writeln(
      'Опорна дата аналізу: ${_formatIsoDate(anchorDate)} | '
      'Валідних ігор: ${validGames.length}',
    )
    ..writeln(separator)
    ..writeln();

  buffer
    ..writeln('1. ДІАГНОСТИКА РОЗБОРУ ТА ВАЛІДАЦІЇ')
    ..writeln('  Помилки розбору CSV (${parseErrors.length}):');
  for (final error in parseErrors) {
    buffer.writeln('    - $error');
  }
  buffer.writeln(
    '  Порушення доменної валідації (${validationErrors.length}):',
  );
  for (final error in validationErrors) {
    buffer.writeln('    - $error');
  }
  buffer.writeln();

  final totalDuration4p = totalDurationForPlayerCount(
    validGames,
    demoPlayerCount,
  );
  final avgComplexityModern = averageComplexitySinceYear(
    validGames,
    demoFromYear,
  );
  final maxComplexDuration = maxDurationForComplexGames(
    validGames,
    demoHighComplexity,
  );

  buffer
    ..writeln('2. РЕЗУЛЬТАТИ КОНВЕЄРІВ ОБРОБКИ (where -> map -> fold)')
    ..writeln(
      '  - Сумарна тривалість ігор для $demoPlayerCount гравців: '
      '$totalDuration4p хв',
    )
    ..writeln(
      '  - Середня складність ігор від $demoFromYear року: '
      '${avgComplexityModern.toStringAsFixed(2)} / '
      '${maxComplexityScore.toStringAsFixed(2)}',
    )
    ..writeln(
      '  - Максимальна тривалість партії (складність >= '
      '${demoHighComplexity.toStringAsFixed(1)}): $maxComplexDuration хв',
    )
    ..writeln();

  final foundGame = findGameByTitle(validGames, demoExistingTitleQuery);
  final missingGame = findGameByTitle(validGames, demoMissingTitleQuery);

  buffer
    ..writeln('3. БЕЗПЕЧНИЙ ПОШУК (firstWhere з orElse)')
    ..writeln(
      '  - Запит "$demoExistingTitleQuery": '
      '${foundGame != null ? '${foundGame.title} (${foundGame.publisher}, ${foundGame.releaseYear})' : 'не знайдено'}',
    )
    ..writeln(
      '  - Запит "$demoMissingTitleQuery": '
      '${missingGame != null ? missingGame.title : 'не знайдено (без StateError)'}',
    )
    ..writeln();

  final groupedByPublisher = groupGamesByPublisher(validGames);
  final publisherStats = aggregateByPublisher(groupedByPublisher);

  buffer.writeln('4. ГРУПУВАННЯ ТА АГРЕГАЦІЯ ЗА ВИДАВЦЯМИ');
  for (final stat in publisherStats) {
    buffer.writeln(
      '  - ${stat.publisher}: ігор: ${stat.gameCount} | '
      'сер. складність ${stat.averageComplexity.toStringAsFixed(2)} | '
      'сер. тривалість ${stat.averageDurationMinutes.toStringAsFixed(1)} хв',
    );
  }
  buffer.writeln();

  final byComplexity = sortGamesByComplexity(validGames, ascending: ascending);
  final complexityLimit = topCount < byComplexity.length
      ? topCount
      : byComplexity.length;
  final directionLabel = ascending ? 'за зростанням' : 'за спаданням';

  buffer.writeln(
    '5. ТОП-$complexityLimit ІГОР ЗА СКЛАДНІСТЮ ($directionLabel; код замасковано, вік у днях)',
  );
  for (var i = 0; i < complexityLimit; i++) {
    final game = byComplexity[i];
    final maskedCode = maskCatalogCode(game.catalogCode);
    final ageDays = calculateGameAge(game, referenceDate: anchorDate).inDays;
    buffer.writeln(
      '  ${i + 1}. [$maskedCode] ${game.title} — '
      'складність ${game.complexity.toStringAsFixed(2)}, '
      '${game.minPlayers}-${game.maxPlayers} грав., '
      '${game.durationMinutes} хв, у клубі $ageDays дн.',
    );
  }
  buffer.writeln();

  final byDuration = sortGamesByDuration(validGames, ascending: true);
  final durationLimit = topCount < byDuration.length
      ? topCount
      : byDuration.length;

  buffer.writeln(
    '6. ТОП-$durationLimit НАЙШВИДШИХ ІГОР (за тривалістю партії)',
  );
  for (var i = 0; i < durationLimit; i++) {
    final game = byDuration[i];
    buffer.writeln(
      '  ${i + 1}. ${game.title} (${game.publisher}) — '
      '${game.durationMinutes} хв, ${game.releaseYear} р.',
    );
  }
  buffer.writeln();

  final complexityFilter = createComplexityFilterCounter(
    minComplexity: demoClosureThreshold,
  );
  final hardGames = validGames.where(complexityFilter.matches).toList();

  buffer
    ..writeln(
      '7. ЗАМИКАННЯ-ФІЛЬТР СКЛАДНОСТІ (>= ${demoClosureThreshold.toStringAsFixed(1)})',
    )
    ..writeln(
      '  - Перевірено записів: ${complexityFilter.checkedCount()} | '
      'Відібрано: ${complexityFilter.matchedCount()}',
    )
    ..writeln('  - Відібрані ігри: ${hardGames.map((g) => g.title).join(', ')}')
    ..writeln(separator);

  return buffer.toString();
}

/// Форматує дату [date] у рядок стандарту `YYYY-MM-DD`.
String _formatIsoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
