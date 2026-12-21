import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_decorations.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../diary/data/diary_database.dart';
import '../../../diary/data/diary_repository.dart';

/// Открывает форму записи. Без [entry] — создание записи за [day],
/// с [entry] — редактирование существующей.
Future<void> showEntryFormSheet(
  BuildContext context, {
  required DateTime day,
  DiaryEntry? entry,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => EntryFormSheet(day: day, entry: entry),
  );
}

class EntryFormSheet extends ConsumerStatefulWidget {
  const EntryFormSheet({super.key, required this.day, this.entry});

  final DateTime day;
  final DiaryEntry? entry;

  @override
  ConsumerState<EntryFormSheet> createState() => _EntryFormSheetState();
}

class _EntryFormSheetState extends ConsumerState<EntryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  int? _mood;
  bool _saving = false;

  bool get _isEdit => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.entry?.title ?? '');
    _body = TextEditingController(text: widget.entry?.body ?? '');
    _mood = widget.entry?.mood;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final title = _title.text.trim();
    final body = _body.text.trim();
    final repo = ref.read(diaryRepositoryProvider);
    final entry = widget.entry;
    if (entry == null) {
      await repo.add(
        day: widget.day,
        title: title.isEmpty ? null : title,
        text: body,
        mood: _mood,
      );
    } else {
      await repo.update(
        entry.copyWith(
          title: Value(title.isEmpty ? null : title),
          body: body,
          mood: Value(_mood),
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      // Поднимаем форму над клавиатурой.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        // Верхний отступ даёт ручка шторки из темы.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.screen,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEdit ? l10n.entryFormEditTitle : l10n.entryFormNewTitle,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('entryTitleField'),
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.entryFieldTitle),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('entryBodyField'),
                controller: _body,
                autofocus: !_isEdit,
                minLines: 3,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.entryFieldBody,
                  alignLabelWithHint: true,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.entryBodyRequired
                    : null,
              ),
              const SizedBox(height: 24),
              // Подпись секции капсом, как «НАГРАДА» и «ШАГИ» в макетах.
              Text(l10n.entryMood.toUpperCase(), style: textTheme.labelSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var value = 1; value <= 5; value++)
                    ChoiceChip(
                      key: Key('moodChip$value'),
                      label: Text('$value'),
                      selected: _mood == value,
                      // Повторный тап снимает выбор: настроение необязательно.
                      onSelected: (selected) =>
                          setState(() => _mood = selected ? value : null),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.entryCancel),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.entrySave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
