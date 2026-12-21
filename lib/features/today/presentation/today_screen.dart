import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../diary/data/diary_database.dart';
import '../../diary/data/diary_repository.dart';
import 'widgets/entry_card.dart';
import 'widgets/entry_form_sheet.dart';

/// Экран «Сегодня»: записи дневника за текущий день.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Дата без времени: ключ семейства watchByDateProvider.
    final today = DateUtils.dateOnly(DateTime.now());
    final entries = ref.watch(watchByDateProvider(today));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(l10n.todayHeader(today)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showEntryFormSheet(context, day: today),
        icon: const Icon(Icons.add),
        label: Text(l10n.todayFabAdd),
      ),
      body: entries.when(
        data: (items) => items.isEmpty
            ? _EmptyState(onAdd: () => showEntryFormSheet(context, day: today))
            : _EntryList(entries: items),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Text(
            l10n.todayLoadError,
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
      ),
    );
  }
}

class _EntryList extends ConsumerWidget {
  const _EntryList({required this.entries});

  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      // Нижний отступ, чтобы FAB не перекрывал последнюю карточку.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return EntryCard(
          key: ValueKey(entry.id),
          entry: entry,
          onTap: () =>
              showEntryFormSheet(context, day: DateTime.now(), entry: entry),
          confirmDelete: () => confirmEntryDelete(context),
          onDelete: () => ref.read(diaryRepositoryProvider).delete(entry.id),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.edit_note_rounded,
              size: 64,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.todayEmpty,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.todayEmptyHint,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: Text(l10n.todayAddEntry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Диалог подтверждения удаления записи. Возвращает true, если подтвердили.
Future<bool> confirmEntryDelete(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(l10n.entryDeleteConfirmTitle),
      content: Text(l10n.entryDeleteConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.entryCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: Text(l10n.entryDelete),
        ),
      ],
    ),
  );
  return result ?? false;
}
