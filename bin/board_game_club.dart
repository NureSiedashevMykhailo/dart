import 'package:board_game_club/board_game_club.dart';

/// Точка входу консольного застосунку клубу настільних ігор.
void main() {
  final parsed = parseAllGames(rawBoardGamesCsv);
  final validated = validateAllGames(parsed.parsedGames);

  final report = buildClubReport(
    validGames: validated.validGames,
    parseErrors: parsed.parseErrors,
    validationErrors: validated.validationErrors,
  );

  print(report);
}
