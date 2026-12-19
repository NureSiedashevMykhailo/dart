import 'extensions.dart';

/// Базова добова застава за виданий учаснику примірник гри у гривнях.
const double standardDailyDepositUah = 50.0;

/// Нульова добова застава, коли гра перебуває в клубі або на обслуговуванні.
const double zeroDailyDepositUah = 0.0;

/// Запечатана ієрархія статусів перебування примірника гри у клубі.
sealed class LoanStatus {
  /// Створює базовий константний статус примірника гри.
  const LoanStatus();

  /// Повертає людиночитаний опис поточного статусу примірника.
  String describeStatus();

  /// Обчислює добову заставу у гривнях для поточного статусу примірника.
  double calculateDailyDeposit();
}

/// Статус: примірник доступний у клубі на вказаній полиці.
final class AvailableInClub extends LoanStatus {
  /// Створює статус доступної гри на полиці [shelfCode].
  const AvailableInClub({required this.shelfCode});

  /// Код полиці зберігання у залі клубу (наприклад, `A-03`).
  final String shelfCode;

  @override
  String describeStatus() => 'Доступна в клубі (полиця $shelfCode)';

  @override
  double calculateDailyDeposit() => zeroDailyDepositUah;
}

/// Статус: примірник видано учаснику клубу до визначеної дати повернення.
final class CheckedOutToMember extends LoanStatus {
  /// Створює статус виданої гри учаснику [memberName] до дати [dueDate].
  const CheckedOutToMember({
    required this.memberName,
    required this.dueDate,
    this.dailyDepositMultiplier = 1.0,
  });

  /// Ім’я учасника клубу, якому видано примірник.
  final String memberName;

  /// Гранична дата повернення примірника.
  final DateTime dueDate;

  /// Коефіцієнт добової застави (наприклад, `1.5` для колекційних видань).
  final double dailyDepositMultiplier;

  @override
  String describeStatus() =>
      'Видана учаснику $memberName до ${dueDate.toIsoDateString()}';

  @override
  double calculateDailyDeposit() =>
      standardDailyDepositUah * dailyDepositMultiplier;
}

/// Статус: примірник тимчасово на обслуговуванні (перевірка компонентів, заміна протекторів).
final class UnderMaintenance extends LoanStatus {
  /// Створює статус обслуговування з причиною [reason] та строком [estimatedReturnDays].
  const UnderMaintenance({
    required this.reason,
    required this.estimatedReturnDays,
  });

  /// Причина тимчасового виведення з обігу.
  final String reason;

  /// Очікувана кількість днів до повернення на полицю.
  final int estimatedReturnDays;

  @override
  String describeStatus() =>
      'На обслуговуванні ($reason; повернення через $estimatedReturnDays дн.)';

  @override
  double calculateDailyDeposit() => zeroDailyDepositUah;
}

/// Повертає компактний текстовий бейдж статусу [status] через вичерпний `switch` без `default`.
String resolveLoanBadge(LoanStatus status) {
  return switch (status) {
    AvailableInClub(:final shelfCode) => '[ВІЛЬНО | $shelfCode]',
    CheckedOutToMember(:final memberName, :final dueDate) =>
      '[ВИДАНО | $memberName до ${dueDate.toIsoDateString()}]',
    UnderMaintenance(:final estimatedReturnDays) =>
      '[РЕМОНТ | ~$estimatedReturnDays дн.]',
  };
}
