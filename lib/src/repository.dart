import 'board_game.dart';
import 'identifiable.dart';

/// Зведена статистика каталогу ігор у вигляді іменованого запису (`Record`).
typedef CatalogSummary = ({
  int total,
  double averageComplexity,
  BoardGame? heaviest,
  BoardGame? quickest,
});

/// Узагальнене сховище сутностей предметної області, індексованих за `id`.
///
/// Обмеження `T extends Identifiable` гарантує наявність властивості `id`
/// для будь-якого типу `T` на етапі компіляції.
class Repository<T extends Identifiable> {
  /// Створює порожнє сховище сутностей [T].
  Repository();

  final Map<String, T> _items = <String, T>{};

  /// Додає або оновлює сутність [item] у сховищі за її ідентифікатором `item.id`.
  void add(T item) {
    _items[item.id] = item;
  }

  /// Додає всі сутності з колекції [items] до сховища.
  void addAll(Iterable<T> items) {
    for (final item in items) {
      _items[item.id] = item;
    }
  }

  /// Видаляє сутність за ідентифікатором [id] та повертає її або `null`.
  T? remove(String id) => _items.remove(id);

  /// Шукає сутність за ідентифікатором [id] та повертає її або `null`.
  T? findById(String id) => _items[id];

  /// Перевіряє, чи містить сховище сутність із ідентифікатором [id].
  bool containsId(String id) => _items.containsKey(id);

  /// Повертає ліниву послідовність сутностей, які задовольняють предикат [test].
  Iterable<T> where(bool Function(T item) test) => _items.values.where(test);

  /// Незмінний список усіх сутностей у сховищі.
  List<T> get all => List<T>.unmodifiable(_items.values);

  /// Кількість сутностей, збережених у сховищі.
  int get length => _items.length;
}

/// Обчислює зведену статистику [CatalogSummary] для сховища ігор [repository].
///
/// Повертає іменований запис (`Record`), призначений для деструктуризації
/// у коді виклику.
CatalogSummary summarizeCatalog(Repository<BoardGame> repository) {
  final games = repository.all;
  if (games.isEmpty) {
    return (total: 0, averageComplexity: 0.0, heaviest: null, quickest: null);
  }

  var totalComplexity = 0.0;
  var heaviest = games.first;
  var quickest = games.first;

  for (final game in games) {
    totalComplexity += game.complexity;
    if (game.complexity > heaviest.complexity) {
      heaviest = game;
    }
    if (game.durationMinutes < quickest.durationMinutes) {
      quickest = game;
    }
  }

  return (
    total: games.length,
    averageComplexity: totalComplexity / games.length,
    heaviest: heaviest,
    quickest: quickest,
  );
}
