import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llg/core/theme/app_theme.dart';
import 'package:llg/features/diary/data/diary_database.dart';
import 'package:llg/features/diary/data/diary_repository.dart';
import 'package:llg/features/today/presentation/today_screen.dart';
import 'package:llg/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> pumpToday(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const TodayScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Снимаем дерево, чтобы drift закрыл stream-запросы до конца теста.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  Future<void> addViaRepo(String text, {String? title}) =>
      DiaryRepository(db).add(day: DateTime.now(), title: title, text: text);

  testWidgets('пустое состояние: заголовок с датой, текст и кнопка', (
    tester,
  ) async {
    await pumpToday(tester);

    expect(
      find.textContaining(RegExp(r'^Сегодня, \d{1,2} [а-я]+$')),
      findsOneWidget,
    );
    expect(find.text('Сегодня пока нет записей'), findsOneWidget);
    expect(find.text('Добавить запись'), findsOneWidget);
    expect(find.text('Добавить'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('создание записи через форму появляется в списке', (
    tester,
  ) async {
    await pumpToday(tester);

    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();
    expect(find.text('Новая запись'), findsOneWidget);

    // Пустой текст не сохраняется.
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Напишите хотя бы пару слов'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('entryTitleField')), 'Утро');
    await tester.enterText(
      find.byKey(const Key('entryBodyField')),
      'Пробежка в парке',
    );
    await tester.tap(find.byKey(const Key('moodChip4')));
    await tester.pump();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Новая запись'), findsNothing);
    expect(find.text('Сегодня пока нет записей'), findsNothing);
    expect(find.text('Утро'), findsOneWidget);
    expect(find.text('Пробежка в парке'), findsOneWidget);
    expect(find.textContaining('Настроение: 4'), findsOneWidget);

    final saved = await DiaryRepository(db).getByDate(DateTime.now());
    expect(saved.single.body, 'Пробежка в парке');
    expect(saved.single.mood, 4);

    await unmount(tester);
  });

  testWidgets('кнопка в пустом состоянии тоже открывает форму', (tester) async {
    await pumpToday(tester);
    await tester.tap(find.text('Добавить запись'));
    await tester.pumpAndSettle();
    expect(find.text('Новая запись'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('тап по записи открывает редактирование и сохраняет', (
    tester,
  ) async {
    await addViaRepo('Черновик');
    await pumpToday(tester);

    await tester.tap(find.text('Черновик'));
    await tester.pumpAndSettle();
    expect(find.text('Редактирование записи'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('entryBodyField')), 'Готово');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Черновик'), findsNothing);
    expect(find.text('Готово'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('удаление через меню с подтверждением убирает запись', (
    tester,
  ) async {
    await addViaRepo('Удалить меня', title: 'Лишнее');
    await pumpToday(tester);
    expect(find.text('Лишнее'), findsOneWidget);

    await tester.tap(find.byTooltip('Действия'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(find.text('Удалить запись?'), findsOneWidget);

    // Отмена оставляет запись.
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Лишнее'), findsOneWidget);

    await tester.tap(find.byTooltip('Действия'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Удалить'));
    await tester.pumpAndSettle();

    expect(find.text('Лишнее'), findsNothing);
    expect(find.text('Сегодня пока нет записей'), findsOneWidget);
    expect(await DiaryRepository(db).getByDate(DateTime.now()), isEmpty);

    await unmount(tester);
  });

  testWidgets('удаление свайпом с подтверждением убирает запись', (
    tester,
  ) async {
    await addViaRepo('Свайпни');
    await pumpToday(tester);

    await tester.drag(find.text('Свайпни'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Удалить запись?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Удалить'));
    await tester.pumpAndSettle();

    expect(find.text('Свайпни'), findsNothing);
    expect(find.text('Сегодня пока нет записей'), findsOneWidget);

    await unmount(tester);
  });
}
