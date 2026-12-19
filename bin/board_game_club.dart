import 'package:board_game_club/board_game_club.dart';

/// Точка входу консольного застосунку клубу настільних ігор (ЛР 2).
void main() {
  final parsed = parseAllGames(rawBoardGamesCsv);
  final validated = validateAllGames(parsed.parsedGames);

  final repository = Repository<BoardGame>()..addAll(validated.validGames);

  final report = buildClubReport(
    repository: repository,
    parseErrors: parsed.parseErrors,
    validationErrors: validated.validationErrors,
  );

  print(report);
}
