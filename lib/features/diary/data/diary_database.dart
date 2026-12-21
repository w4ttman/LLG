import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'diary_database.g.dart';

/// Записи дневника.
///
/// Дата хранится строкой 'YYYY-MM-DD' (локальная дата без времени), чтобы
/// не зависеть от таймзон в SQLite. Время создания и изменения — unix ms.
@DataClassName('DiaryEntry')
@TableIndex(name: 'diary_entries_date_idx', columns: {#date})
class DiaryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Локальная дата записи в формате 'YYYY-MM-DD'.
  TextColumn get date => text().withLength(min: 10, max: 10)();

  TextColumn get title => text().nullable()();

  /// Текст записи. В SQL колонка называется `text`, а в Dart — `body`:
  /// геттер `text` перекрыл бы метод Table.text(), а drift_dev не понимает
  /// вызов через super.
  TextColumn get body => text().named('text').withDefault(const Constant(''))();

  /// Настроение 1..5, может отсутствовать.
  // Ссылка на собственную колонку в check() — штатный приём drift.
  IntColumn get mood =>
      // ignore: recursive_getters
      integer().nullable().check(mood.isBetweenValues(1, 5))();

  /// Время создания, unix ms.
  IntColumn get createdAt => integer()();

  /// Время последнего изменения, unix ms.
  IntColumn get updatedAt => integer()();
}

@DriftDatabase(tables: [DiaryEntries])
class AppDatabase extends _$AppDatabase {
  /// [executor] передаётся в тестах (например, NativeDatabase.memory()).
  /// Без него открывается файл diary.sqlite в documents-каталоге.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static AppDatabase? _instance;

  /// Единственный экземпляр БД приложения.
  static AppDatabase get instance => _instance ??= AppDatabase();

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'diary.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

/// БД приложения. В тестах переопределяется через overrides.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => AppDatabase.instance,
);
