import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llg/features/diary/data/diary_database.dart';
import 'package:llg/features/diary/data/diary_repository.dart';

void main() {
  late AppDatabase db;
  late DiaryRepository repo;
  late DateTime now;

  // Часы, которые сдвигаются на секунду при каждом обращении, чтобы
  // createdAt у записей различался.
  DateTime tick() => now = now.add(const Duration(seconds: 1));

  final day = DateTime(2026, 12, 21, 9, 30);
  final otherDay = DateTime(2026, 12, 22);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 21, 12);
    repo = DiaryRepository(db, clock: tick);
  });

  tearDown(() => db.close());

  test('diaryDateKey отбрасывает время и дополняет нулями', () {
    expect(diaryDateKey(DateTime(2026, 3, 5, 23, 59)), '2026-03-05');
  });

  test('add + getByDate', () async {
    final id = await repo.add(
      day: day,
      title: 'Утро',
      text: 'Пробежка',
      mood: 4,
    );

    final entries = await repo.getByDate(DateTime(2026, 12, 21));
    expect(entries, hasLength(1));
    final e = entries.single;
    expect(e.id, id);
    expect(e.date, '2026-12-21');
    expect(e.title, 'Утро');
    expect(e.body, 'Пробежка');
    expect(e.mood, 4);
    expect(e.createdAt, e.updatedAt);
  });

  test('title и mood необязательны, text по умолчанию пустой', () async {
    await repo.add(day: day, text: 'Без заголовка');
    final e = (await repo.getByDate(day)).single;
    expect(e.title, isNull);
    expect(e.mood, isNull);

    await db
        .into(db.diaryEntries)
        .insert(
          DiaryEntriesCompanion.insert(
            date: '2026-12-21',
            createdAt: 0,
            updatedAt: 0,
          ),
        );
    final rows = await repo.getByDate(day);
    expect(rows.first.body, '');
  });

  test('mood вне 1..5 отклоняется', () async {
    expect(() => repo.add(day: day, text: 'x', mood: 0), throwsArgumentError);
    expect(() => repo.add(day: day, text: 'x', mood: 6), throwsArgumentError);

    // CHECK в самой таблице.
    await expectLater(
      db
          .into(db.diaryEntries)
          .insert(
            DiaryEntriesCompanion.insert(
              date: '2026-12-21',
              mood: const Value(9),
              createdAt: 0,
              updatedAt: 0,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('update меняет поля и updatedAt', () async {
    final id = await repo.add(day: day, text: 'Черновик');
    final original = (await repo.getByDate(day)).single;

    await repo.update(
      original.copyWith(
        title: const Value('Готово'),
        body: 'Итог дня',
        mood: const Value(5),
      ),
    );

    final updated = (await repo.getByDate(day)).single;
    expect(updated.id, id);
    expect(updated.title, 'Готово');
    expect(updated.body, 'Итог дня');
    expect(updated.mood, 5);
    expect(updated.createdAt, original.createdAt);
    expect(updated.updatedAt, greaterThan(original.updatedAt));
  });

  test('delete удаляет только указанную запись', () async {
    final first = await repo.add(day: day, text: 'Первая');
    final second = await repo.add(day: day, text: 'Вторая');

    await repo.delete(first);

    final entries = await repo.getByDate(day);
    expect(entries.map((e) => e.id), [second]);
  });

  test('запись за другую дату не попадает в выборку', () async {
    await repo.add(day: day, text: 'Сегодня');
    await repo.add(day: otherDay, text: 'Завтра');

    final today = await repo.getByDate(day);
    expect(today.map((e) => e.body), ['Сегодня']);

    final tomorrow = await repo.getByDate(otherDay);
    expect(tomorrow.map((e) => e.body), ['Завтра']);
  });

  test('сортировка по createdAt по возрастанию', () async {
    // Вставляем «позднюю» запись первой, чтобы порядок не совпадал с id.
    now = DateTime(2026, 12, 21, 20);
    await repo.add(day: day, text: 'Вечер');
    now = DateTime(2026, 12, 21, 7);
    await repo.add(day: day, text: 'Утро');
    now = DateTime(2026, 12, 21, 13);
    await repo.add(day: day, text: 'День');

    final entries = await repo.getByDate(day);
    expect(entries.map((e) => e.body), ['Утро', 'День', 'Вечер']);
  });

  test('watchByDate отдаёт обновления', () async {
    final stream = repo.watchByDate(day);
    final expectation = expectLater(
      stream.map((list) => list.map((e) => e.body).toList()),
      emitsInOrder([
        <String>[],
        ['Одна'],
      ]),
    );

    await pumpEventQueue();
    await repo.add(day: day, text: 'Одна');
    await repo.add(day: otherDay, text: 'Чужая');
    await expectation;
  });

  test('watchByDateProvider читает через appDatabaseProvider', () async {
    final container = ProviderContainer.test(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    final key = DateTime(2026, 12, 21);
    final sub = container.listen(watchByDateProvider(key), (_, _) {});

    await container.read(diaryRepositoryProvider).add(day: day, text: 'Тест');
    await pumpEventQueue();

    final value = await container.read(watchByDateProvider(key).future);
    expect(value.map((e) => e.body), ['Тест']);
    sub.close();
  });
}
