import 'models.dart';

/// Верхня межа складності для сімейних ігор.
const double familyComplexityMax = 2.0;

/// Верхня межа складності для середньо-легких ігор.
const double mediumLightComplexityMax = 2.75;

/// Верхня межа складності для стратегічних ігор середньої важкості.
const double strategyComplexityMax = 3.5;

/// Категорія складності настільної гри за шкалою BGG (`1.0..5.0`).
enum ComplexityTier {
  /// Легкі сімейні та паті-ігри (до 2.0 включно).
  family(
    label: 'Сімейна',
    code: 'FAM',
    maxThreshold: familyComplexityMax,
    description: 'Швидке пояснення правил, підходить для новачків',
  ),

  /// Доступні ігри з помірною тактичною глибиною (2.01..2.75).
  mediumLight(
    label: 'Помірна',
    code: 'MED',
    maxThreshold: mediumLightComplexityMax,
    description: 'Збалансована взаємодія та середній поріг входу',
  ),

  /// Глибокі стратегічні ігри (2.76..3.50).
  strategy(
    label: 'Стратегія',
    code: 'STR',
    maxThreshold: strategyComplexityMax,
    description: 'Розвинене планування та багатоваріантні механіки',
  ),

  /// Важкі експертні ігри (понад 3.50).
  expert(
    label: 'Експертна',
    code: 'EXP',
    maxThreshold: maxComplexityScore,
    description: 'Комплексні правила для досвідчених учасників клубу',
  );

  /// Створює константне значення категорії складності.
  const ComplexityTier({
    required this.label,
    required this.code,
    required this.maxThreshold,
    required this.description,
  });

  /// Локалізована назва категорії українською мовою.
  final String label;

  /// Короткий трилітерний код для бейджів і таблиць.
  final String code;

  /// Верхня межа числового показника складності для цієї категорії.
  final double maxThreshold;

  /// Короткий опис рівня складності для рекомендацій гравцям.
  final String description;

  /// Форматує компактний текстовий бейдж категорії складності.
  String formatBadge() => '[$code] $label';

  /// Визначає категорію складності за числовим рейтингом [score].
  static ComplexityTier fromScore(double score) {
    if (score <= familyComplexityMax) {
      return ComplexityTier.family;
    }
    if (score <= mediumLightComplexityMax) {
      return ComplexityTier.mediumLight;
    }
    if (score <= strategyComplexityMax) {
      return ComplexityTier.strategy;
    }
    return ComplexityTier.expert;
  }
}
