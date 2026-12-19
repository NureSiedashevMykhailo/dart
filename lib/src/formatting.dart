import 'analytics.dart';
import 'extensions.dart';
import 'loan_status.dart';
import 'mixins.dart';
import 'models.dart';
import 'recommendations.dart';
import 'repository.dart';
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

/// Код каталогу для демонстрації `Repository.findById` та кешування.
const String demoLookupCode = 'BGC-2024-0205';

/// Код каталогу для демонстрації виданої учаснику гри.
const String demoCheckedOutCode = 'BGC-2023-0102';

/// Код каталогу для демонстрації гри на обслуговуванні.
const String demoMaintenanceCode = 'BGC-2024-0230';

/// Код каталогу для демонстрації експертної гри на полиці.
const String demoExpertCode = 'BGC-2025-0319';

/// Код каталогу для демонстрації швидкої сімейної гри на полиці.
const String demoQuickCode = 'BGC-2024-0218';

/// Демонстраційний ігровий стіл клубу для перевірки домішки [LabelPrintable].
const ClubTable demoClubTable = ClubTable(
  tableCode: 'TBL-04',
  seats: 6,
  zone: 'Стратегічна зала',
);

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

/// Формує текстовий звіт ЛР 2 на базі сховища [repository], помилок розбору та валідації.
String buildClubReport({
  required Repository<BoardGame> repository,
  required List<String> parseErrors,
  required List<String> validationErrors,
  int topCount = defaultTopCount,
  bool ascending = false,
  String separator = defaultSectionSeparator,
  DateTime? referenceDate,
}) {
  final anchorDate = referenceDate ?? clubReferenceDate;
  final validGames = repository.all;
  final buffer = StringBuffer();

  buffer
    ..writeln(separator)
    ..writeln(
      'ЗВІТ КАТАЛОГУ КЛУБУ НАСТІЛЬНИХ ІГОР (ЛР 2 — ООП-модель, Варіант 14)',
    )
    ..writeln(
      'Опорна дата аналізу: ${anchorDate.toIsoDateString()} | '
      'У сховищі Repository<BoardGame>: ${repository.length}',
    )
    ..writeln(separator)
    ..writeln();

  buffer
    ..writeln('1. ДІАГНОСТИКА РОЗБОРУ (BoardGame.fromCsv) ТА ВАЛІДАЦІЇ')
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

  // Деструктуризація іменованого запису (Record) з summarizeCatalog.
  final (:total, :averageComplexity, :heaviest, :quickest) = summarizeCatalog(
    repository,
  );
  final foundById = repository.findById(demoLookupCode);
  final quickGamesCount = repository.where((g) => g.isQuickGame).length;

  buffer
    ..writeln('2. СХОВИЩЕ Repository<BoardGame> ТА ДЕСТРУКТУРИЗАЦІЯ RECORD')
    ..writeln(
      '  - Усього в каталозі: $total | Швидких ігор (<=45 хв): $quickGamesCount',
    )
    ..writeln(
      '  - Середня складність каталогу: ${averageComplexity.toStringAsFixed(2)}',
    )
    ..writeln(
      '  - Найскладніша гра: '
      '${heaviest != null ? '${heaviest.title} (${heaviest.complexity.toStringAsFixed(2)} ${heaviest.complexityTier.formatBadge()})' : 'немає'}',
    )
    ..writeln(
      '  - Найшвидша гра: '
      '${quickest != null ? '${quickest.title} (${quickest.durationMinutes} хв)' : 'немає'}',
    )
    ..writeln(
      '  - Пошук findById("$demoLookupCode"): '
      '${foundById != null ? foundById.toString() : 'не знайдено'}',
    )
    ..writeln();

  // Демонстрація factory BoardGame.cached та рівності == / hashCode у Set.
  if (foundById != null) {
    BoardGame.clearCache();
    final cachedFirst = BoardGame.cached(
      catalogCode: foundById.catalogCode,
      title: foundById.title,
      publisher: foundById.publisher,
      minPlayers: foundById.minPlayers,
      maxPlayers: foundById.maxPlayers,
      durationMinutes: foundById.durationMinutes,
      complexity: foundById.complexity,
      releaseYear: foundById.releaseYear,
      addedDate: foundById.addedDate,
    );
    final cachedSecond = BoardGame.cached(
      catalogCode: foundById.catalogCode,
      title: foundById.title,
      publisher: foundById.publisher,
      minPlayers: foundById.minPlayers,
      maxPlayers: foundById.maxPlayers,
      durationMinutes: foundById.durationMinutes,
      complexity: foundById.complexity,
      releaseYear: foundById.releaseYear,
      addedDate: foundById.addedDate,
    );

    final duplicateCopyA = BoardGame(
      catalogCode: foundById.catalogCode,
      title: foundById.title,
      publisher: foundById.publisher,
      minPlayers: foundById.minPlayers,
      maxPlayers: foundById.maxPlayers,
      durationMinutes: foundById.durationMinutes,
      complexity: foundById.complexity,
      releaseYear: foundById.releaseYear,
      addedDate: foundById.addedDate,
      complexityTier: foundById.complexityTier,
    );
    final duplicateCopyB = BoardGame(
      catalogCode: foundById.catalogCode,
      title: foundById.title,
      publisher: foundById.publisher,
      minPlayers: foundById.minPlayers,
      maxPlayers: foundById.maxPlayers,
      durationMinutes: foundById.durationMinutes,
      complexity: foundById.complexity,
      releaseYear: foundById.releaseYear,
      addedDate: foundById.addedDate,
      complexityTier: foundById.complexityTier,
    );
    final uniqueSet = <BoardGame>{duplicateCopyA, duplicateCopyB};

    buffer
      ..writeln(
        '3. ФАБРИЧНИЙ КЕШ (factory) ТА РІВНІСТЬ ОБ’ЄКТІВ (== / hashCode)',
      )
      ..writeln(
        '  - identical(cachedFirst, cachedSecond): '
        '${identical(cachedFirst, cachedSecond)} '
        '(розмір кешу: ${BoardGame.cacheSize})',
      )
      ..writeln(
        '  - identical(duplicateCopyA, duplicateCopyB): '
        '${identical(duplicateCopyA, duplicateCopyB)} | '
        'duplicateCopyA == duplicateCopyB: ${duplicateCopyA == duplicateCopyB}',
      )
      ..writeln(
        '  - Розмір Set<BoardGame> після додавання двох однакових екземплярів: '
        '${uniqueSet.length}',
      )
      ..writeln();
  }

  // Демонстрація sealed class LoanStatus, вичерпного switch та pattern matching з when.
  final demoStatuses = <String, LoanStatus>{
    demoExpertCode: const AvailableInClub(shelfCode: 'A-01'),
    demoQuickCode: const AvailableInClub(shelfCode: 'B-04'),
    demoCheckedOutCode: CheckedOutToMember(
      memberName: 'Олександр К.',
      dueDate: DateTime(2026, 12, 22),
      dailyDepositMultiplier: 1.5,
    ),
    demoMaintenanceCode: const UnderMaintenance(
      reason: 'заміна протекторів карт',
      estimatedReturnDays: 3,
    ),
  };

  buffer.writeln(
    '4. SEALED-ІЄРАРХІЯ LoanStatus, ВИЧЕРПНИЙ SWITCH ТА PATTERN MATCHING (when)',
  );
  for (final entry in demoStatuses.entries) {
    final game = repository.findById(entry.key);
    if (game == null) {
      continue;
    }
    final status = entry.value;
    final badge = resolveLoanBadge(status);
    final deposit = status.calculateDailyDeposit().toStringAsFixed(0);
    final recommendation = recommendGameSession(game, status);
    buffer
      ..writeln('  - ${game.title} $badge')
      ..writeln(
        '    Статус: ${status.describeStatus()} | Застава: $deposit грн/доба',
      )
      ..writeln('    Рекомендація: $recommendation');
  }
  buffer.writeln();

  // Демонстрація домішки LabelPrintable on Identifiable у двох гілках ієрархії.
  buffer.writeln(
    '5. ДОМІШКА LabelPrintable on Identifiable (ДВІ РІЗНІ ГІЛКИ ІЄРАРХІЇ)',
  );
  if (foundById != null) {
    buffer
      ..writeln(
        '  - Гілка CatalogItem -> BoardGame: '
        '${foundById.formatInventoryLabel(foundById.title)} '
        '| QR: ${foundById.qrPayload}',
      )
      ..writeln(
        '  - Гілка ClubEquipment -> ClubTable: '
        '${demoClubTable.formatInventoryLabel(demoClubTable.summary)} '
        '| QR: ${demoClubTable.qrPayload}',
      );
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
    ..writeln('6. РЕЗУЛЬТАТИ КОНВЕЄРІВ ОБРОБКИ (where -> map -> fold)')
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
    ..writeln('7. БЕЗПЕЧНИЙ ПОШУК (firstWhere з orElse)')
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

  buffer.writeln('8. ГРУПУВАННЯ ТА АГРЕГАЦІЯ ЗА ВИДАВЦЯМИ');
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
    '9. ТОП-$complexityLimit ІГОР ЗА СКЛАДНІСТЮ ($directionLabel; код замасковано, вік у днях)',
  );
  for (var i = 0; i < complexityLimit; i++) {
    final game = byComplexity[i];
    final maskedCode = maskCatalogCode(game.catalogCode);
    final ageDays = game.addedDate.daysUntil(anchorDate);
    buffer.writeln(
      '  ${i + 1}. [$maskedCode] ${game.title} ${game.complexityTier.formatBadge()} — '
      'складність ${game.complexity.toStringAsFixed(2)}, '
      '${game.playersRangeLabel}, '
      '${game.durationMinutes} хв, у клубі $ageDays дн.',
    );
  }
  buffer.writeln();

  final byDuration = sortGamesByDuration(validGames, ascending: true);
  final durationLimit = topCount < byDuration.length
      ? topCount
      : byDuration.length;

  buffer.writeln(
    '10. ТОП-$durationLimit НАЙШВИДШИХ ІГОР (за тривалістю партії)',
  );
  for (var i = 0; i < durationLimit; i++) {
    final game = byDuration[i];
    final quickTag = game.isQuickGame ? ' [швидка]' : '';
    buffer.writeln(
      '  ${i + 1}. ${game.title} (${game.publisher}) — '
      '${game.durationMinutes} хв$quickTag, ${game.releaseYear} р.',
    );
  }
  buffer.writeln();

  final complexityFilter = createComplexityFilterCounter(
    minComplexity: demoClosureThreshold,
  );
  final hardGames = validGames.where(complexityFilter.matches).toList();

  buffer
    ..writeln(
      '11. ЗАМИКАННЯ-ФІЛЬТР СКЛАДНОСТІ (>= ${demoClosureThreshold.toStringAsFixed(1)})',
    )
    ..writeln(
      '  - Перевірено записів: ${complexityFilter.checkedCount()} | '
      'Відібрано: ${complexityFilter.matchedCount()}',
    )
    ..writeln('  - Відібрані ігри: ${hardGames.map((g) => g.title).join(', ')}')
    ..writeln(separator);

  return buffer.toString();
}
