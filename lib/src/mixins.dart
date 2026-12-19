import 'identifiable.dart';

/// Префікс корисного навантаження QR-мітки для сутностей клубу.
const String inventoryQrPrefix = 'BGC-ENTITY://';

/// Базовий абстрактний клас для позицій ігрового каталогу клубу.
abstract class CatalogItem implements Identifiable {
  /// Створює базову константну позицію каталогу.
  const CatalogItem();
}

/// Базовий абстрактний клас для фізичного обладнання ігрової зали клубу.
abstract class ClubEquipment implements Identifiable {
  /// Створює базову константну одиницю обладнання клубу.
  const ClubEquipment();
}

/// Домішка для друку інвентарних етикеток та QR-кодів сутностей з ідентифікатором.
///
/// Обмеження `on Identifiable` звужує коло класів-носіїв до підтипів [Identifiable]
/// і відкриває прямий доступ до гетера `id` усередині домішки.
mixin LabelPrintable on Identifiable {
  /// Форматує інвентарну етикетку з ідентифікатором сутності та назвою [displayName].
  String formatInventoryLabel(String displayName) => '[$id] $displayName';

  /// Повертає стандартизований рядок для генерації інвентарної QR-мітки.
  String get qrPayload => '$inventoryQrPrefix$id';
}

/// Ігровий стіл у залі клубу — представник гілки [ClubEquipment] із домішкою [LabelPrintable].
class const ClubTable({
  /// Унікальний код стола (наприклад, `TBL-01`).
  required final String tableCode,

  /// Кількість посадкових місць за столом.
  required final int seats,

  /// Назва ігрової зони клубу.
  required final String zone,
}) extends ClubEquipment with LabelPrintable {
  /// Створює незмінний опис ігрового стола клубу.
  this;

  @override
  String get id => tableCode;

  /// Короткий опис стола для розкладу та інвентаризації.
  String get summary => 'Стіл $tableCode ($zone, місць: $seats)';
}
