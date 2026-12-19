import 'models.dart';

/// Тип замикання-фільтра складності з лічильниками перевірених та відібраних ігор.
typedef ComplexityFilterCounter = ({
  bool Function(BoardGame game) matches,
  int Function() checkedCount,
  int Function() matchedCount,
});

/// Конвеєр 1 (`where -> map -> fold`): сумарна тривалість партій із [games] для [playerCount] гравців.
int totalDurationForPlayerCount(Iterable<BoardGame> games, int playerCount) {
  return games
      .where(
        (game) =>
            game.minPlayers <= playerCount && game.maxPlayers >= playerCount,
      )
      .map((game) => game.durationMinutes)
      .fold(0, (sum, minutes) => sum + minutes);
}

/// Конвеєр 2 (`where -> map -> fold`): середня складність ігор із [games], випущених не раніше [fromYear].
double averageComplexitySinceYear(Iterable<BoardGame> games, int fromYear) {
  final summary = games
      .where((game) => game.releaseYear >= fromYear)
      .map((game) => game.complexity)
      .fold((count: 0, total: 0.0), (acc, score) {
        return (count: acc.count + 1, total: acc.total + score);
      });

  if (summary.count == 0) {
    return 0.0;
  }

  return summary.total / summary.count;
}

/// Конвеєр 3 (`where -> map -> fold`): максимальна тривалість партії серед ігор із [games] зі складністю >= [minComplexity].
int maxDurationForComplexGames(
  Iterable<BoardGame> games,
  double minComplexity,
) {
  return games
      .where((game) => game.complexity >= minComplexity)
      .map((game) => game.durationMinutes)
      .fold(0, (maxVal, duration) => duration > maxVal ? duration : maxVal);
}

/// Безпечно шукає у [games] першу гру, назва якої містить підрядок [query], без ризику `StateError`.
BoardGame? findGameByTitle(Iterable<BoardGame> games, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) {
    return null;
  }

  return games
      .map<BoardGame?>((game) => game)
      .firstWhere(
        (game) =>
            game != null && game.title.toLowerCase().contains(normalizedQuery),
        orElse: () => null,
      );
}

/// Групує валідні об’єкти [games] у словник за назвою видавця.
Map<String, List<BoardGame>> groupGamesByPublisher(Iterable<BoardGame> games) {
  final grouped = <String, List<BoardGame>>{};

  for (final game in games) {
    grouped.putIfAbsent(game.publisher, () => <BoardGame>[]).add(game);
  }

  return grouped;
}

/// Обчислює агреговану статистику по кожному видавцю на основі [groupedGames].
List<PublisherStats> aggregateByPublisher(
  Map<String, List<BoardGame>> groupedGames,
) {
  final stats = groupedGames.entries.map((entry) {
    final games = entry.value;
    final totals = games.fold((complexity: 0.0, duration: 0), (acc, game) {
      return (
        complexity: acc.complexity + game.complexity,
        duration: acc.duration + game.durationMinutes,
      );
    });

    final count = games.length;
    return (
      publisher: entry.key,
      gameCount: count,
      averageComplexity: count == 0 ? 0.0 : totals.complexity / count,
      averageDurationMinutes: count == 0 ? 0.0 : totals.duration / count,
    );
  }).toList();

  stats.sort((a, b) => b.gameCount.compareTo(a.gameCount));
  return stats;
}

/// Повертає нову відсортовану копію [games] за складністю без мутації вхідної колекції.
List<BoardGame> sortGamesByComplexity(
  Iterable<BoardGame> games, {
  bool ascending = false,
}) {
  final sorted = List<BoardGame>.of(games);
  sorted.sort((a, b) {
    final primary = ascending
        ? a.complexity.compareTo(b.complexity)
        : b.complexity.compareTo(a.complexity);
    if (primary != 0) {
      return primary;
    }
    return a.title.compareTo(b.title);
  });
  return sorted;
}

/// Повертає нову відсортовану копію [games] за тривалістю партії без мутації вхідної колекції.
List<BoardGame> sortGamesByDuration(
  Iterable<BoardGame> games, {
  bool ascending = true,
}) {
  final sorted = List<BoardGame>.of(games);
  sorted.sort((a, b) {
    final primary = ascending
        ? a.durationMinutes.compareTo(b.durationMinutes)
        : b.durationMinutes.compareTo(a.durationMinutes);
    if (primary != 0) {
      return primary;
    }
    return a.title.compareTo(b.title);
  });
  return sorted;
}

/// Створює замикання-предикат для відбору ігор зі складністю >= [minComplexity] та підрахунку статистики.
///
/// Захоплює локальні змінні `checked` і `matched`, які зберігають стан між викликами.
ComplexityFilterCounter createComplexityFilterCounter({
  required double minComplexity,
}) {
  var checked = 0;
  var matched = 0;

  bool matches(BoardGame game) {
    checked++;
    final isMatch = game.complexity >= minComplexity;
    if (isMatch) {
      matched++;
    }
    return isMatch;
  }

  return (
    matches: matches,
    checkedCount: () => checked,
    matchedCount: () => matched,
  );
}
