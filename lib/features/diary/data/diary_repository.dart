import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'diary_database.dart';

/// Ключ дня 'YYYY-MM-DD' по локальной дате; время отбрасывается.
String diaryDateKey(DateTime day) {
  final local = day.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Доступ к записям дневника.
class DiaryRepository {
  DiaryRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;

  /// Источник текущего времени; подменяется в тестах.
  final DateTime Function() _clock;

  int _nowMs() => _clock().millisecondsSinceEpoch;

  /// Записи за день, по возрастанию времени создания.
  SimpleSelectStatement<$DiaryEntriesTable, DiaryEntry> _byDate(DateTime day) {
    final key = diaryDateKey(day);
    return _db.select(_db.diaryEntries)
      ..where((t) => t.date.equals(key))
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
  }

  Stream<List<DiaryEntry>> watchByDate(DateTime day) => _byDate(day).watch();

  Future<List<DiaryEntry>> getByDate(DateTime day) => _byDate(day).get();

  /// Добавляет запись и возвращает её id.
  Future<int> add({
    required DateTime day,
    String? title,
    required String text,
    int? mood,
  }) {
    _checkMood(mood);
    final now = _nowMs();
    return _db
        .into(_db.diaryEntries)
        .insert(
          DiaryEntriesCompanion.insert(
            date: diaryDateKey(day),
            title: Value(title),
            body: Value(text),
            mood: Value(mood),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// Сохраняет изменения записи; updatedAt выставляется автоматически.
  Future<void> update(DiaryEntry entry) async {
    _checkMood(entry.mood);
    await _db
        .update(_db.diaryEntries)
        .replace(entry.copyWith(updatedAt: _nowMs()));
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.diaryEntries)..where((t) => t.id.equals(id))).go();
  }

  static void _checkMood(int? mood) {
    if (mood != null && (mood < 1 || mood > 5)) {
      throw ArgumentError.value(mood, 'mood', 'Допустимо 1..5');
    }
  }
}

final diaryRepositoryProvider = Provider<DiaryRepository>(
  (ref) => DiaryRepository(ref.watch(appDatabaseProvider)),
);

/// Записи за день. Ключ семейства — DateTime, поэтому передавайте дату
/// без времени (например, DateUtils.dateOnly(now)), иначе каждый новый
/// DateTime создаст отдельный провайдер.
final watchByDateProvider = StreamProvider.autoDispose
    .family<List<DiaryEntry>, DateTime>(
      (ref, day) => ref.watch(diaryRepositoryProvider).watchByDate(day),
    );
