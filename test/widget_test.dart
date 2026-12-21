import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llg/features/diary/presentation/diary_screen.dart';
import 'package:llg/features/today/presentation/today_screen.dart';
import 'package:llg/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('приложение запускается, 4 вкладки, переход в «Дневник»', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: LlgApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    final nav = find.byType(NavigationBar);
    for (final label in ['Сегодня', 'Дневник', 'Карта игр', 'Настройки']) {
      expect(
        find.descendant(of: nav, matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(DiaryScreen), findsNothing);

    await tester.tap(find.descendant(of: nav, matching: find.text('Дневник')));
    await tester.pumpAndSettle();

    expect(find.byType(DiaryScreen), findsOneWidget);
  });
}
