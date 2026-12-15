import 'models.dart';

/// Регулярний вираз для перевірки формату коду каталогу `BGC-YYYY-NNNN`.
///
/// Містить іменовані групи `prefix`, `year` та `serial`.
final RegExp catalogCodePattern = RegExp(
  r'^(?<prefix>BGC)-(?<year>\d{4})-(?<serial>\d{4})$',
);

/// Перевіряє доменні обмеження запису [game] та повертає список порушень.
///
/// Порожній список означає, що запис повністю валідний.
List<String> validateBoardGame(BoardGame game) {
  final violations = <String>[];

  if (!catalogCodePattern.hasMatch(game.catalogCode)) {
    violations.add(
      'Код каталогу "${game.catalogCode}" не відповідає формату BGC-YYYY-NNNN',
    );
  }

  if (game.title.isEmpty) {
    violations.add('Назва гри не може бути порожньою');
  }

  if (game.publisher.isEmpty) {
    violations.add('Назва видавця не може бути порожньою');
  }

  if (game.minPlayers < minAllowedPlayers ||
      game.minPlayers > maxAllowedPlayers) {
    violations.add(
      'minPlayers (${game.minPlayers}) поза діапазоном '
      '$minAllowedPlayers..$maxAllowedPlayers',
    );
  }

  if (game.maxPlayers < minAllowedPlayers ||
      game.maxPlayers > maxAllowedPlayers) {
    violations.add(
      'maxPlayers (${game.maxPlayers}) поза діапазоном '
      '$minAllowedPlayers..$maxAllowedPlayers',
    );
  }

  if (game.minPlayers > game.maxPlayers) {
    violations.add(
      'minPlayers (${game.minPlayers}) перевищує maxPlayers (${game.maxPlayers})',
    );
  }

  if (game.durationMinutes < minDurationMinutes ||
      game.durationMinutes > maxDurationMinutes) {
    violations.add(
      'Тривалість (${game.durationMinutes} хв) поза діапазоном '
      '$minDurationMinutes..$maxDurationMinutes хв',
    );
  }

  if (game.complexity < minComplexityScore ||
      game.complexity > maxComplexityScore) {
    violations.add(
      'Складність (${game.complexity}) поза діапазоном '
      '$minComplexityScore..$maxComplexityScore',
    );
  }

  if (game.releaseYear < minReleaseYear || game.releaseYear > maxReleaseYear) {
    violations.add(
      'Рік випуску (${game.releaseYear}) поза діапазоном '
      '$minReleaseYear..$maxReleaseYear',
    );
  }

  if (game.addedDate.isAfter(clubReferenceDate)) {
    violations.add('Дата надходження не може перевищувати опорну дату клубу');
  }

  return violations;
}

/// Валідує список розібраних ігор [games] і розділяє валідні записи та помилки.
({List<BoardGame> validGames, List<String> validationErrors}) validateAllGames(
  List<BoardGame> games,
) {
  final validGames = <BoardGame>[];
  final validationErrors = <String>[];

  for (final game in games) {
    final violations = validateBoardGame(game);
    if (violations.isEmpty) {
      validGames.add(game);
    } else {
      validationErrors.add('"${game.title}": ${violations.join('; ')}');
    }
  }

  return (validGames: validGames, validationErrors: validationErrors);
}
