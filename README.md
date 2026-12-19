# Клуб настільних ігор (`board_game_club`)

Консольний застосунок мовою Dart, що розвивається як наскрізний проєкт курсу «Програмування мовою Dart». Поточна гілка **`lab2`** реалізує **Лабораторну роботу № 2** («Об’єктно-орієнтована модель предметної області»); стан ЛР 1 зафіксовано тегом `lab1` на гілці `main`.

- **Варіант:** 14 — Клуб настільних ігор (`гра`: код каталогу `BGC-YYYY-NNNN`, назва, видавець, кількість гравців, тривалість партії, складність, рік випуску, дата надходження, категорія складності `ComplexityTier`).
- **Виконав:** Сєдашев М.В., група ПЗПІ-23-9.
- **Викладач:** асистент каф. ПІ М. Д. Баличев.
- **Опорний SDK:** Dart `^3.13.0` (перевірено на `3.14.3 stable`).
- **Репозиторій:** https://github.com/NureSiedashevMykhailo/dart

---

## 1. Опис та структура проєкту (ЛР 2)

Код розподілено за канонічною структурою пакета Dart (`bin/` — лише тонка точка входу, `lib/` — уся ООП-модель, сховище, аналітика та форматування):

```text
board_game_club/
├── bin/
│   └── board_game_club.dart      # Тонка точка входу: оркестрація parse -> validate -> Repository -> report
├── lib/
│   ├── board_game_club.dart      # Публічний barrel-фасад бібліотеки
│   └── src/
│       ├── identifiable.dart     # Контракт abstract interface class Identifiable
│       ├── complexity_tier.dart  # Enhanced enum ComplexityTier (поля, const-конструктор, formatBadge, fromScore)
│       ├── board_game.dart       # Незмінна сутність BoardGame (primary constructor, fromCsv, factory cached, == / hashCode)
│       ├── loan_status.dart      # sealed class LoanStatus (3 final-підтипи, поліморфні методи, вичерпний switch)
│       ├── mixins.dart           # CatalogItem, ClubEquipment, mixin LabelPrintable on Identifiable, ClubTable
│       ├── extensions.dart       # extension ClubDateFormatting on DateTime
│       ├── repository.dart       # Узагальнене сховище Repository<T extends Identifiable> та summarizeCatalog (Record)
│       ├── recommendations.dart  # Зіставлення зі зразком (pattern matching) із охоронцями when
│       ├── models.dart           # Доменні константи, typedef ParseResult / PublisherStats, реекспорти моделей
│       ├── dataset.dart          # Вхідний CSV-набір (18 рядків: 13 валідних, 3 пошкоджені, 2 невалідні)
│       ├── parser.dart           # Пакетний розбір CSV поверх BoardGame.fromCsv із збором помилок
│       ├── validator.dart        # Доменна валідація діапазонів і формату коду каталогу
│       ├── analytics.dart        # Конвеєри where->map->fold, групування, сортування за 2 критеріями, замикання
│       └── formatting.dart       # Маскування RegExp (replaceAllMapped), арифметика дат, StringBuffer-звіт
├── analysis_options.yaml         # lints/recommended + посилені правила (public_member_api_docs, no_dynamic_casts, no_raw_types)
├── pubspec.yaml                  # Конфігурація пакета (sdk: ^3.13.0, dev_dependencies: lints)
└── README.md
```

**Заділ під ЛР 3 та ЛР 4:**
- Контракт `Identifiable` та узагальнене сховище `Repository<T extends Identifiable>` відділені від джерела даних і консольного виводу, що дозволяє без переписування доменної моделі додати `AsyncRepository<T extends Identifiable>` у ЛР 3, а також `toJson`/`fromJson` та HTTP-обробники `shelf` у ЛР 4.

---

## 2. Порівняння реалізацій ЛР 1 і ЛР 2

| Критерій | ЛР 1 (`Record` + функції) | ЛР 2 (ООП-модель предметної області) |
|---|---|---|
| **Модель даних** | `typedef BoardGame = ({...})` — анонімний кортеж без поведінки | Незмінний `class const BoardGame extends CatalogItem with LabelPrintable` із обчислюваними гетерами (`ageInDays`, `isQuickGame`, `playersRangeLabel`), `toString()`, `==`, `hashCode` |
| **Розбір CSV** | Окрема функція `parseBoardGame`, що збирає кортеж | Іменований конструктор `BoardGame.fromCsv(String line)` (перенаправляє на первинний конструктор) + пакетний збір помилок у `parseAllGames` |
| **Інкапсуляція стану** | Колекція `List<BoardGame>` передавалася напряму між функціями | Інкапсульоване сховище `Repository<T extends Identifiable>` з індексацією за `id`, незмінною видачею `all` та типізованим API |
| **Статуси та категорії** | Не було окремої моделі статусів і категорій | `sealed class LoanStatus` (вичерпний `switch` без `default`) + enhanced `enum ComplexityTier` |
| **Повторне використання поведінки** | Тільки утилітні функції | `mixin LabelPrintable on Identifiable` для двох різних гілок ієрархії + `extension ClubDateFormatting on DateTime` |
| **Читабельність і типобезпека** | Номінальної типізації немає (будь-який кортеж із тими самими полями сумісний) | Строга номінальна типізація, контроль вичерпності `switch` компілятором і захист інваріантів |

---

## 3. Обґрунтування проєктних рішень і типів даних

### 3.1. Первинний конструктор Dart 3.13 (`BoardGame`)

Клас `BoardGame` спершу було реалізовано з класичним генеративним конструктором (коміт `feat(lab2): add Identifiable contract, enhanced enum, and immutable BoardGame model`), після чого переписано на первинний конструктор Dart 3.13 (`class const BoardGame({...})`).

| Метрика (`lib/src/board_game.dart`) | Класичний генеративний конструктор | Первинний конструктор Dart 3.13 | Різниця |
|---|---|---|---|
| Загальний обсяг файлу (до додавання `fromCsv`/`factory`/`==`) | 73 рядки | 59 рядків (62 рядки з `/// ... this;`) | **−14 рядків (−19.2%)** |
| Оголошення 10 `final`-полів + сигнатура конструктора | 44 рядки | 30 рядків | **−14 рядків (−31.8%)** |

- **Що змінилося:** зникло дублювання імен і типів між списком параметрів конструктора та оголошеннями `final`-полів — оголошувальні параметри `required final T name` одночасно створюють поля й приймають аргументи. Документація самого первинного конструктора виноситься в тіло конструктора `this;` для задоволення лінта `public_member_api_docs`.
- **Що не змінилося в поведінці:** публічний API виклику `BoardGame(...)`, константність (`const`), незмінність усіх полів, робота гетерів і сумісність із перенаправляючими іменованими конструкторами (`BoardGame.fromCsv` -> `BoardGame._fromParsed` -> `this(...)`) залишилися повністю ідентичними.

### 3.2. Іменований конструктор `fromCsv` vs фабричний `factory BoardGame.cached`

- **`BoardGame.fromCsv(String line)`** — іменований перенаправляючий генеративний конструктор. Усередині викликає приватний `_parseCsvFields(line)` на основі безпечних `int.tryParse`, `double.tryParse` і суворої перевірки ISO-дати без переповнення календаря. Якщо рядок пошкоджений, викидає `FormatException` із точною діагностикою, яку перехоплює `parseBoardGame`/`parseAllGames` без аварійного завершення програми.
- **`factory BoardGame.cached(...)`** — фабричний конструктор зі статичним кешем `Map<String, BoardGame> _cache`. На відміну від генеративного конструктора, фабричний не зобов’язаний щоразу створювати новий екземпляр: при повторному зверненні з тим самим `catalogCode` він повертає вже існуючий об’єкт (`identical(cachedFirst, cachedSecond) == true`).

### 3.3. Домішка `mixin LabelPrintable on Identifiable`

Домішка `LabelPrintable` підмішана до двох класів із **різних гілок ієрархії**:
- `CatalogItem` → `BoardGame` (позиція каталогу настільних ігор);
- `ClubEquipment` → `ClubTable` (фізичне обладнання ігрової зали).

**Чому не підходить успадкування (`extends`):** у Dart діє одиночне успадкування. `BoardGame` уже успадковує `CatalogItem`, а `ClubTable` — `ClubEquipment`. Штучне об’єднання гри та стола під спільним предком `PrintableEntity` порушило б доменну модель («стіл не є позицією каталогу ігор»), а дублювання методів `formatInventoryLabel` та `qrPayload` порушило б DRY.

**Які дві задачі одночасно вирішує обмеження `on Identifiable`:**
1. **Звужує коло класів-носіїв** — компілятор дозволяє підмішати `LabelPrintable` лише до класу, надклас якого реалізує `Identifiable` (спроба підмішати до довільного `Object` викликає помилку `mixin_application_not_implemented_interface`).
2. **Відкриває прямий доступ до членів контракту** — усередині домішки можна безпечно звертатися до гетера `id` без додаткових кастів чи абстрактних дублікатів.

### 3.4. Узагальнене сховище `Repository<T extends Identifiable>`

Обмеження параметра типу `T extends Identifiable` дає компілятору гарантію, що кожен елемент `item` типу `T` має властивість `String get id`. Завдяки цьому:
- методи `add(T item)` та `addAll(Iterable<T> items)` індексують елементи у внутрішній `Map<String, T>` за `item.id` без рефлексії та без передачі окремої функції-екстрактора ключа;
- унеможливлюється створення `Repository<int>` або `Repository<String>` ще на етапі компіляції;
- сховище залишається повністю повторно використовуваним як для `BoardGame`, так і для `ClubTable` чи майбутніх сутностей клубу.

### 3.5. Enhanced `enum`, `extension`, `Record` та pattern matching із `when`

- **Enhanced `enum ComplexityTier`** (`lib/src/complexity_tier.dart`) інкапсулює чотири рівні складності (`family`, `mediumLight`, `strategy`, `expert`) із `final`-полями (`label`, `code`, `maxThreshold`, `description`), `const`-конструктором, методом форматування `formatBadge()` і статичним підбором `fromScore(double)`.
- **`extension ClubDateFormatting on DateTime`** (`lib/src/extensions.dart`) додає методи `toIsoDateString()` та `daysUntil(DateTime target)` безпосередньо до вбудованого типу `DateTime`, усунувши дублювання приватних хелперів форматування дат у `BoardGame`, `LoanStatus` та `formatting.dart`.
- **`Record` (`CatalogSummary`) та деструктуризація**: функція `summarizeCatalog(Repository<BoardGame>)` повертає `({int total, double averageComplexity, BoardGame? heaviest, BoardGame? quickest})`, який розпаковується у `buildClubReport` через `final (:total, :averageComplexity, :heaviest, :quickest) = summarizeCatalog(repository);`.
- **Pattern matching із охоронцем `when`**: функція `recommendGameSession(BoardGame game, LoanStatus status)` (`lib/src/recommendations.dart`) поєднує розпакування об’єктних зразків (`BoardGame(:final complexity, :final durationMinutes)`) та підтипів `LoanStatus` із числовими умовами `when`, що робить бізнес-правила рекомендацій компактними та вичерпно перевіреними компілятором.

---

## 4. Результати обов’язкових експериментів

### 4.1. Експеримент із `Set<BoardGame>` (наявність vs видалення `hashCode`)

У звіті створюються два окремих екземпляри `duplicateCopyA` та `duplicateCopyB` із повністю ідентичними полями (`identical(duplicateCopyA, duplicateCopyB) == false`, `duplicateCopyA == duplicateCopyB == true`) і додаються в `Set<BoardGame>`.

| Стан коду `BoardGame` | `dart analyze` | Фактичний розмір `Set<BoardGame>` | Пояснення |
|---|---|---|---|
| Перевизначено `==` і `hashCode` (`Object.hash`) | `No issues found!` | **`1`** | Обидва екземпляри мають однаковий `hashCode`, потрапляють в один бакет хеш-таблиці, де `==` підтверджує дублікат. |
| Тимчасово закоментовано `hashCode` | `info - lib\src\board_game.dart:147:17 - Missing a corresponding override of 'hashCode'. Try overriding 'hashCode' or removing '=='. - hash_and_equals` | **`2`** | `Object.hashCode` залежить від ідентичності посилання в пам’яті; різні об’єкти потрапляють у різні бакети `Set`, тому перевизначений `operator ==` навіть не викликається. |

### 4.2. Експеримент із 4-м підтипом `sealed class LoanStatus`

До `lib/src/loan_status.dart` було тимчасово додано четвертий підтип `final class ReservedForTournament extends LoanStatus` без оновлення вичерпного `switch`-виразу в `resolveLoanBadge(LoanStatus status)`.

**Дослівний вивід `dart analyze`:**

```text
Analyzing board_game_club...

  error - lib\src\loan_status.dart:102:10 - The type 'LoanStatus' isn't exhaustively matched by the switch cases since it doesn't match the pattern 'ReservedForTournament()'. Try adding a wildcard pattern or cases that match 'ReservedForTournament()'. - non_exhaustive_switch_expression

1 issue found.
```

Після фіксації помилки тимчасовий підтип видалено; `dart analyze` повернувся до `No issues found!`.

### 4.3. Фактичний вивід `dart fix --dry-run`

```text
Computing fixes in board_game_club (dry run)...
Nothing to fix!
```

Інструмент не запропонував жодних автоматичних виправлень, що підтверджує чистоту коду та відповідність сучасним ідіомам Dart 3.13+.

---

## 5. Залежності (`pubspec.yaml`) та безпека типів

### 5.1. Склад залежностей

У розділі `dependencies` **немає жодного стороннього runtime-пакета**; у `dev_dependencies` підключено лише `lints: ^6.0.0`.

| Альтернатива з `pub.dev` | Призначення | Чому використано стандартний Dart (`dart:core`) |
|---|---|---|
| `package:equatable` | Генерація `==` і `hashCode` через `props` | Метою ЛР 2 є свідома реалізація контракту `==`/`hashCode` через `Object.hash` та проведення експерименту з `Set`. |
| `package:freezed` | Кодогенерація data-класів та union-типів | Dart 3.13+ надає нативні `sealed class`, pattern matching та первинні конструктори без build_runner і кодогенерації. |
| `package:collection` | Хелпери `firstOrNull`, `groupBy` | Стандартний `dart:core` покриває пошук (`firstWhere(..., orElse: () => null)`) і групування (`Map.putIfAbsent`) без зайвих залежностей. |
| `package:intl` | Локалізоване форматування дат | Для ISO-датування (`YYYY-MM-DD`) достатньо `extension ClubDateFormatting on DateTime`. |
| `package:lints: ^6.0.0` (`dev_dependencies`) | Статичний аналіз Effective Dart | Не потрапляє у runtime, забезпечує автоматичний контроль якості та `public_member_api_docs`. |

### 5.2. Відсутність `!`, `late` та `dynamic`

У всій кодовій базі (`bin/` та `lib/`) **повністю відсутні**:
- оператор примусового розпакування `!` (null assertion);
- ключове слово `late`;
- тип `dynamic`.

Замість них використано `tryParse`, flow-sensitive промоцію типів (`if (value == null)`), `is! RegExpMatch`, оператор `??` та правила лінтера `no_dynamic_casts` і `no_raw_types`.

---

## 6. Інструкція запуску та результати перевірки

```powershell
# 1. Встановлення dev-залежностей
dart pub get

# 2. Перевірка форматування (код завершення 0)
dart format --output=none --set-exit-if-changed .

# 3. Статичний аналіз
dart analyze

# 4. Перевірка автовиправлень
dart fix --dry-run

# 5. Запуск консольного застосунку
dart run
```

**Фактичні результати перевірки:**
- `dart format --output=none --set-exit-if-changed .` — `0 changed`, код завершення `0`.
- `dart analyze` — `No issues found!`.
- `dart fix --dry-run` — `Nothing to fix!`.
- `dart run` — успішно будує повний 11-секційний звіт, демонструючи розбір CSV із діагностикою 3 пошкоджених та 2 невалідних рядків, роботу `Repository<BoardGame>`, деструктуризацію `Record`, `factory BoardGame.cached`, `Set<BoardGame>`, `sealed class LoanStatus` + вичерпний `switch` + `when`, `mixin LabelPrintable` у двох гілках ієрархії, `extension ClubDateFormatting`, а також усі аналітичні конвеєри ЛР 1 поверх ООП-моделі.
