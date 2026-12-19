import 'models.dart';

/// Розбирає CSV-рядок [rawLine] у модель [BoardGame] через [BoardGame.fromCsv].
///
/// Повертає кортеж [ParseResult]: у разі успіху заповнене поле `game`,
/// у разі помилки формату — текстова діагностика у полі `error`.
ParseResult parseBoardGame(String rawLine) {
  try {
    return (game: BoardGame.fromCsv(rawLine), error: null);
  } on FormatException catch (error) {
    return (game: null, error: error.message);
  }
}

/// Розбирає список CSV-рядків [lines] і розділяє успішні об’єкти та помилки.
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
