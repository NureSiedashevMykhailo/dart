import 'package:board_game_club/board_game_club.dart';

/// Точка входу консольного застосунку клубу настільних ігор.
void main() {
  final parsed = parseAllGames(rawBoardGamesCsv);
  final validGames = <BoardGame>[];
  final validationErrors = <String>[];

  for (final game in parsed.parsedGames) {
    final violations = validateBoardGame(game);
    if (violations.isEmpty) {
      validGames.add(game);
    } else {
      validationErrors.add('"${game.title}": ${violations.join('; ')}');
    }
  }

  final report = buildClubReport(
    validGames: validGames,
    parseErrors: parsed.parseErrors,
    validationErrors: validationErrors,
  );

  print(report);
}
