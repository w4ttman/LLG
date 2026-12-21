import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_decorations.dart';

/// Тема приложения (только тёмная).
///
/// Экранам не нужно задавать цвета, шрифты и формы кнопок/полей вручную:
/// всё берётся отсюда.
abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark();
    const colorScheme = ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.onGold,
      primaryContainer: AppColors.goldContainer,
      onPrimaryContainer: AppColors.gold,
      secondary: AppColors.purple,
      onSecondary: AppColors.textPrimary,
      secondaryContainer: AppColors.purpleContainer,
      onSecondaryContainer: AppColors.purple,
      tertiary: AppColors.teal,
      tertiaryContainer: AppColors.tealContainer,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textMuted,
      surfaceContainerHighest: AppColors.surfaceAlt,
      outline: AppColors.outline,
      outlineVariant: AppColors.divider,
      error: AppColors.danger,
      onError: AppColors.textPrimary,
    );

    final textTheme = _textTheme(base.textTheme);

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      dividerColor: AppColors.divider,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.transparent,
        surfaceTintColor: AppColors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
        ),
        shape: const Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _goldButtonStyle(textTheme),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          backgroundColor: AppColors.goldContainer,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: AppColors.goldBorder),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textMuted,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.field),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: AppColors.textMuted),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.field,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.error)
                ? AppColors.danger
                : states.contains(WidgetState.focused)
                ? AppColors.gold
                : AppColors.textMuted,
          ),
        ),
        hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.danger),
        border: _fieldBorder(AppColors.outline),
        enabledBorder: _fieldBorder(AppColors.outline),
        focusedBorder: _fieldBorder(AppColors.goldBorder, width: 1.5),
        errorBorder: _fieldBorder(AppColors.danger),
        focusedErrorBorder: _fieldBorder(AppColors.danger, width: 1.5),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.gold,
        selectionColor: AppColors.goldContainer,
        selectionHandleColor: AppColors.gold,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.field,
        selectedColor: AppColors.goldContainer,
        disabledColor: AppColors.field,
        checkmarkColor: AppColors.gold,
        showCheckmark: false,
        labelStyle: textTheme.labelLarge?.copyWith(
          color: AppColors.textPrimary,
        ),
        // Подпись выбранного чипа.
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: AppColors.gold,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? AppColors.goldBorder
                : AppColors.outline,
          ),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        modalBackgroundColor: AppColors.surface,
        modalBarrierColor: AppColors.scrim,
        showDragHandle: true,
        dragHandleColor: AppColors.outline,
        dragHandleSize: Size(40, 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
          side: BorderSide(color: AppColors.outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.outline),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textMuted,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surfaceAlt,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          side: const BorderSide(color: AppColors.outline),
        ),
        textStyle: textTheme.bodyLarge,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.gold,
        linearTrackColor: AppColors.divider,
      ),
      // Нижнее меню пока оставляем как было: его приведём к макетам
      // отдельной задачей вместе с новыми вкладками.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceAlt,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? AppColors.textPrimary
                : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  /// Типографика по макетам: жирные заголовки, плотные подписи
  /// секций капсом с разрядкой (labelSmall).
  static TextTheme _textTheme(TextTheme base) {
    final themed = base.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
    return themed.copyWith(
      headlineSmall: themed.headlineSmall?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      titleLarge: themed.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      titleMedium: themed.titleMedium?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: themed.bodyLarge?.copyWith(fontSize: 16, height: 1.4),
      bodyMedium: themed.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
      bodySmall: themed.bodySmall?.copyWith(
        fontSize: 13,
        height: 1.3,
        color: AppColors.textMuted,
      ),
      labelLarge: themed.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: themed.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
        color: AppColors.textMuted,
      ),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.field),
        borderSide: BorderSide(color: color, width: width),
      );

  /// Главная кнопка: золотой градиент с мягким свечением.
  static ButtonStyle _goldButtonStyle(TextTheme textTheme) {
    final radius = BorderRadius.circular(AppRadii.button);
    return FilledButton.styleFrom(
      foregroundColor: AppColors.onGold,
      disabledForegroundColor: AppColors.onGold.withValues(alpha: 0.5),
      backgroundColor: AppColors.transparent,
      disabledBackgroundColor: AppColors.transparent,
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      iconSize: 24,
      shape: RoundedRectangleBorder(borderRadius: radius),
      textStyle: textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ).copyWith(
      backgroundBuilder: (context, states, child) => Opacity(
        opacity: states.contains(WidgetState.disabled) ? 0.6 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: AppDecorations.goldGradient,
            boxShadow: states.contains(WidgetState.disabled)
                ? null
                : const [
                    BoxShadow(
                      color: AppColors.goldGlow,
                      blurRadius: 24,
                      offset: Offset(0, 6),
                    ),
                  ],
          ),
          child: child,
        ),
      ),
    );
  }
}
