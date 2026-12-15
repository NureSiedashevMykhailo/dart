import 'models.dart';

/// Розбирає один CSV-рядок у запис [BoardGame] без використання `try/catch`.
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

  final catalogCode = parts[0];
  final title = parts[1];
  final publisher = parts[2];

  final minPlayers = int.tryParse(parts[3]);
  if (minPlayers == null) {
    return (
      game: null,
      error: 'Некоректне ціле число у полі minPlayers: "${parts[3]}"',
    );
  }

  final maxPlayers = int.tryParse(parts[4]);
  if (maxPlayers == null) {
    return (
      game: null,
      error: 'Некоректне ціле число у полі maxPlayers: "${parts[4]}"',
    );
  }

  final durationMinutes = int.tryParse(parts[5]);
  if (durationMinutes == null) {
    return (
      game: null,
      error: 'Некоректне ціле число у полі durationMinutes: "${parts[5]}"',
    );
  }

  final complexity = double.tryParse(parts[6]);
  if (complexity == null) {
    return (
      game: null,
      error: 'Некоректне дійсне число у полі complexity: "${parts[6]}"',
    );
  }

  final releaseYear = int.tryParse(parts[7]);
  if (releaseYear == null) {
    return (
      game: null,
      error: 'Некоректне ціле число у полі releaseYear: "${parts[7]}"',
    );
  }

  final addedDate = _parseStrictIsoDate(parts[8]);
  if (addedDate == null) {
    return (
      game: null,
      error: 'Некоректна дата у полі addedDate: "${parts[8]}"',
    );
  }

  final game = (
    catalogCode: catalogCode,
    title: title,
    publisher: publisher,
    minPlayers: minPlayers,
    maxPlayers: maxPlayers,
    durationMinutes: durationMinutes,
    complexity: complexity,
    releaseYear: releaseYear,
    addedDate: addedDate,
  );

  return (game: game, error: null);
}

/// Строго розбирає дату у форматі `YYYY-MM-DD`, відхиляючи переповнення календаря.
DateTime? _parseStrictIsoDate(String rawDate) {
  final parsed = DateTime.tryParse(rawDate);
  if (parsed == null) {
    return null;
  }

  final parts = rawDate.split('-');
  if (parts.length != 3) {
    return null;
  }

  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);

  if (year == null || month == null || day == null) {
    return null;
  }

  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    return null;
  }

  return parsed;
}

/// Розбирає список CSV-рядків і розділяє успішні записи та діагностику помилок.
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
