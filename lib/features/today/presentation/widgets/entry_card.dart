import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../diary/data/diary_database.dart';

enum _EntryAction { edit, delete }

/// Карточка записи дневника: заголовок, превью текста, время создания
/// и настроение тегом — по образцу карточек «Заметок» и «Мыслей».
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
    final hasTitle = title != null && title.isNotEmpty;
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
          color: AppColors.dangerContainer,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.danger,
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.card,
              AppSpacing.card - 4,
              4,
              AppSpacing.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: hasTitle
                          ? Text(
                              title,
                              style: textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.entryTime(created), style: textTheme.bodySmall),
                    _EntryMenu(onEdit: onTap, onDelete: _deleteFromMenu),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.card - 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.body,
                        style: textTheme.bodyLarge,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (entry.mood != null) ...[
                        const SizedBox(height: 12),
                        AppTag(
                          label: l10n.entryMoodValue(entry.mood!),
                          tone: AppTagTone.purple,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EntryMenu extends StatelessWidget {
  const _EntryMenu({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<_EntryAction>(
      tooltip: l10n.entryActions,
      icon: const Icon(Icons.more_horiz_rounded),
      iconColor: AppColors.textMuted,
      onSelected: (action) => switch (action) {
        _EntryAction.edit => onEdit(),
        _EntryAction.delete => onDelete(),
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _EntryAction.edit,
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, color: AppColors.textMuted),
              const SizedBox(width: 12),
              Text(l10n.entryEdit),
            ],
          ),
        ),
        PopupMenuItem(
          value: _EntryAction.delete,
          child: Row(
            children: [
              const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              const SizedBox(width: 12),
              Text(
                l10n.entryDelete,
                style: const TextStyle(color: AppColors.danger),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
