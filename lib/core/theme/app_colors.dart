import 'package:flutter/widgets.dart';

/// Палитра приложения. Все цвета в UI берутся только отсюда.
///
/// Значения сняты с макетов из docs/design/references/.
abstract final class AppColors {
  // Фон и поверхности.
  static const Color bg = Color(0xFF0E0E12);
  static const Color surface = Color(0xFF17171D);
  static const Color surfaceAlt = Color(0xFF21212A);

  /// Поля ввода и невыбранные чипы.
  static const Color field = Color(0xFF1C1D24);

  /// Тонкая обводка карточек, чипов и полей.
  static const Color outline = Color(0xFF35363B);

  /// Разделители и пустая часть прогресс-бара.
  static const Color divider = Color(0xFF2A2C31);

  // Свечение фона: фиолетовое сверху, тёплое снизу.
  static const Color glowTop = Color(0xFF1E1C33);
  static const Color glowBottom = Color(0xFF26211A);

  // Акцентная карточка (задание дня, пустое состояние).
  static const Color heroStart = Color(0xFF2B2838);
  static const Color heroEnd = Color(0xFF1C1B20);
  static const Color heroBorder = Color(0xFF4A4152);

  // Золото — главный акцент: кнопки, выбранные элементы, прогресс.
  static const Color gold = Color(0xFFF2C26B);
  static const Color goldLight = Color(0xFFF0C775);
  static const Color goldDark = Color(0xFFC79441);
  static const Color goldContainer = Color(0xFF3A3227);
  static const Color goldBorder = Color(0xFF6B5636);
  static const Color goldGlow = Color(0x40E0AE56);

  /// Текст и иконки на золотой кнопке.
  static const Color onGold = Color(0xFF16130E);

  // Вторичные акценты для тегов и иконок.
  static const Color accent = Color(0xFF7C5CFF);
  static const Color purple = Color(0xFF9B91E6);
  static const Color purpleContainer = Color(0xFF2E2C4D);
  static const Color purpleBorder = Color(0xFF4A4590);
  static const Color teal = Color(0xFF5FD9C6);
  static const Color tealContainer = Color(0xFF203739);

  // Текст.
  static const Color textPrimary = Color(0xFFF2F2F7);
  static const Color textMuted = Color(0xFF8A8A96);

  // Статусы.
  static const Color success = Color(0xFF4CD964);
  static const Color danger = Color(0xFFFF453A);
  static const Color dangerContainer = Color(0xFF3A1D1F);

  // Служебные.
  static const Color transparent = Color(0x00000000);
  static const Color scrim = Color(0xB3000000);
}
