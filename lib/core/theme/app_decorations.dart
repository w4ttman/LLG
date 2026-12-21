import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Радиусы, отступы и декорации, общие для всех экранов.
abstract final class AppRadii {
  static const double card = 20;
  static const double tile = 16;
  static const double field = 14;
  static const double button = 18;
  static const double chip = 999;
  static const double icon = 12;
  static const double sheet = 28;
}

abstract final class AppSpacing {
  /// Горизонтальный отступ контента от края экрана.
  static const double screen = 20;

  /// Внутренний отступ карточки.
  static const double card = 16;

  /// Промежуток между карточками в списке.
  static const double gap = 12;
}

abstract final class AppDecorations {
  /// Обычная карточка: тёмная поверхность с тонкой обводкой.
  static BoxDecoration card({Color? borderColor}) => BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadii.card),
    border: Border.all(color: borderColor ?? AppColors.outline),
  );

  /// Акцентная карточка с градиентом (задание дня, пустое состояние).
  static BoxDecoration hero() => BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadii.card),
    border: Border.all(color: AppColors.heroBorder),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.heroStart, AppColors.heroEnd],
    ),
  );

  /// Квадратная подложка под иконку (как в «Быстром доступе»).
  static BoxDecoration iconBadge(Color background) => BoxDecoration(
    color: background,
    borderRadius: BorderRadius.circular(AppRadii.icon),
  );

  /// Градиент главной (золотой) кнопки.
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.goldLight, AppColors.goldDark],
  );

  /// Фон экрана: тёмная база с фиолетовым свечением сверху
  /// и тёплым снизу.
  static const BoxDecoration screenBackground = BoxDecoration(
    color: AppColors.bg,
    gradient: LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      stops: [0, 0.35, 0.75, 1],
      colors: [
        AppColors.glowTop,
        AppColors.bg,
        AppColors.bg,
        AppColors.glowBottom,
      ],
    ),
  );
}
