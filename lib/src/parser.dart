import 'models.dart';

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

/// Розбирає CSV-рядок [rawLine] у запис [BoardGame] без використання `try/catch`.
///
/// Повертає кортеж [ParseResult]: у разі успіху заповнене поле `game`,
/// у разі помилки розбору — текстова діагностика у полі `error`.
ParseResult parseBoardGame(String rawLine) {
  final parts = rawLine.split(csvSeparator).map((part) => part.trim()).toList();
  if (parts.length != expectedCsvFieldCount) {
    return (
      game: null,
      error:
          'Очікувалося $expectedCsvFieldCount полів, отримано ${parts.length}',
    );
  }

  final catalogCode = parts[_catalogCodeIndex];
  final title = parts[_titleIndex];
  final publisher = parts[_publisherIndex];

  final minPlayers = int.tryParse(parts[_minPlayersIndex]);
  if (minPlayers == null) {
    return (
      game: null,
      error:
          'Некоректне ціле число у полі minPlayers: '
          '"${parts[_minPlayersIndex]}"',
    );
  }

  final maxPlayers = int.tryParse(parts[_maxPlayersIndex]);
  if (maxPlayers == null) {
    return (
      game: null,
      error:
          'Некоректне ціле число у полі maxPlayers: '
          '"${parts[_maxPlayersIndex]}"',
    );
  }

  final durationMinutes = int.tryParse(parts[_durationMinutesIndex]);
  if (durationMinutes == null) {
    return (
      game: null,
      error:
          'Некоректне ціле число у полі durationMinutes: '
          '"${parts[_durationMinutesIndex]}"',
    );
  }

  final complexity = double.tryParse(parts[_complexityIndex]);
  if (complexity == null) {
    return (
      game: null,
      error:
          'Некоректне дійсне число у полі complexity: '
          '"${parts[_complexityIndex]}"',
    );
  }

  final releaseYear = int.tryParse(parts[_releaseYearIndex]);
  if (releaseYear == null) {
    return (
      game: null,
      error:
          'Некоректне ціле число у полі releaseYear: '
          '"${parts[_releaseYearIndex]}"',
    );
  }

  final addedDate = _parseStrictIsoDate(parts[_addedDateIndex]);
  if (addedDate == null) {
    return (
      game: null,
      error: 'Некоректна дата у полі addedDate: "${parts[_addedDateIndex]}"',
    );
  }

  final game = BoardGame(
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

  return (game: game, error: null);
}

/// Строго розбирає дату у форматі `YYYY-MM-DD`, відхиляючи переповнення календаря.
DateTime? _parseStrictIsoDate(String rawDate) {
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

/// Розбирає список CSV-рядків [lines] і розділяє успішні записи та помилки.
({List<BoardGame> parsedGames, List<String> parseErrors}) parseAllGames(
  List<String> lines,
) {
  final parsedGames = <BoardGame>[];
  final parseErrors = <String>[];

  for (var index = 0; index < lines.length; index++) {
    final result = parseBoardGame(lines[index]);
    final game = result.game;
    final error = result.error;

    if (game != null) {
      parsedGames.add(game);
    } else if (error != null) {
      parseErrors.add('Рядок ${index + 1}: $error');
    }
  }

  return (parsedGames: parsedGames, parseErrors: parseErrors);
}
