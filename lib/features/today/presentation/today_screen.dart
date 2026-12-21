import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_decorations.dart';
import '../../../core/widgets/screen_background.dart';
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

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: AppColors.transparent,
        appBar: AppBar(title: Text(l10n.todayHeader(today))),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        // Широкая золотая кнопка внизу, как «Добавить задачу» в макете.
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => showEntryFormSheet(context, day: today),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.todayFabAdd),
            ),
          ),
        ),
        body: entries.when(
          data: (items) => items.isEmpty
              ? _EmptyState(
                  onAdd: () => showEntryFormSheet(context, day: today),
                )
              : _EntryList(entries: items),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Text(
              l10n.todayLoadError,
              style: const TextStyle(color: AppColors.danger),
            ),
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
      // Нижний отступ, чтобы кнопка «Добавить» не перекрывала последнюю
      // карточку.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.screen,
        AppSpacing.screen,
        112,
      ),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gap),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.screen,
        AppSpacing.screen,
        112,
      ),
      // Акцентная карточка в стиле «Задания дня».
      child: DecoratedBox(
        decoration: AppDecorations.hero(),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: AppDecorations.iconBadge(AppColors.goldContainer),
                child: const Icon(
                  Icons.edit_note_rounded,
                  size: 32,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 20),
              Text(l10n.todayEmpty, style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                l10n.todayEmptyHint,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.todayAddEntry),
              ),
            ],
          ),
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
