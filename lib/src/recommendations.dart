import 'board_game.dart';
import 'extensions.dart';
import 'loan_status.dart';

/// Поріг складності для рекомендації вечірнього експертного марафону.
const double expertSessionComplexity = 3.5;

/// Поріг тривалості партії (у хвилинах) для тривалого ігрового вечора.
const int longSessionMinutes = 110;

/// Верхня межа складності для швидкого знайомства новачків.
const double newcomerSessionComplexity = 2.0;

/// Мінімальна верхня межа гравців для рекомендації великій компанії.
const int largePartyPlayers = 5;

/// Формує рекомендацію щодо ігрової сесії для [game] з урахуванням її статусу [status].
///
/// Використовує зіставлення зі зразком (pattern matching) для об’єктів і записів
/// із охоронцями `when`.
String recommendGameSession(BoardGame game, LoanStatus status) {
  return switch ((game, status)) {
    (BoardGame(:final title), UnderMaintenance(:final reason)) =>
      'Недоступно: "$title" на обслуговуванні ($reason).',
    (
      BoardGame(:final title),
      CheckedOutToMember(:final memberName, :final dueDate),
    ) =>
      'Очікування: "$title" у учасника $memberName до ${dueDate.toIsoDateString()}.',
    (
      BoardGame(:final complexity, :final durationMinutes),
      AvailableInClub(:final shelfCode),
    )
        when complexity >= expertSessionComplexity &&
            durationMinutes >= longSessionMinutes =>
      'Експертний вечірній марафон (полиця $shelfCode, від $longSessionMinutes хв).',
    (
      BoardGame(:final complexity, :final isQuickGame),
      AvailableInClub(:final shelfCode),
    )
        when complexity <= newcomerSessionComplexity && isQuickGame =>
      'Ідеально для швидкого старту й новачків (полиця $shelfCode).',
    (BoardGame(:final maxPlayers), AvailableInClub(:final shelfCode))
        when maxPlayers >= largePartyPlayers =>
      'Чудовий вибір для великої компанії до $maxPlayers гравців (полиця $shelfCode).',
    (BoardGame(), AvailableInClub(:final shelfCode)) =>
      'Стандартна клубна партія — готова до видачі з полиці $shelfCode.',
  };
}
