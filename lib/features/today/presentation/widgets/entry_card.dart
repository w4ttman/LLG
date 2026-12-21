import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../diary/data/diary_database.dart';

enum _EntryAction { edit, delete }

/// Карточка записи дневника: заголовок, превью текста, время создания.
///
/// Удаление — свайпом влево или через меню; оба пути спрашивают
/// подтверждение через [confirmDelete].
class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.confirmDelete,
    required this.onDelete,
  });

  final DiaryEntry entry;
  final VoidCallback onTap;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;

  Future<void> _deleteFromMenu() async {
    if (await confirmDelete()) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final title = entry.title?.trim();
    final created = DateTime.fromMillisecondsSinceEpoch(entry.createdAt);

    return Dismissible(
      key: ValueKey('dismiss-${entry.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(),
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.textPrimary),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null && title.isNotEmpty) ...[
                        Text(
                          title,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        entry.body,
                        style: textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        [
                          l10n.entryTime(created),
                          if (entry.mood != null)
                            l10n.entryMoodValue(entry.mood!),
                        ].join(' · '),
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_EntryAction>(
                  tooltip: l10n.entryActions,
                  icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
                  color: AppColors.surfaceAlt,
                  onSelected: (action) => switch (action) {
                    _EntryAction.edit => onTap(),
                    _EntryAction.delete => _deleteFromMenu(),
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _EntryAction.edit,
                      child: Text(l10n.entryEdit),
                    ),
                    PopupMenuItem(
                      value: _EntryAction.delete,
                      child: Text(
                        l10n.entryDelete,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
