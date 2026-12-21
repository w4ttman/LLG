import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';

/// Цвет тега: как метки «Переезд», «Идеи», «Работа» в макетах.
enum AppTagTone {
  gold(AppColors.gold, AppColors.goldContainer, AppColors.goldBorder),
  purple(AppColors.purple, AppColors.purpleContainer, AppColors.purpleBorder),
  teal(AppColors.teal, AppColors.tealContainer, AppColors.teal);

  const AppTagTone(this.foreground, this.background, this.border);

  final Color foreground;
  final Color background;
  final Color border;
}

/// Небольшая метка-«пилюля» в карточке.
class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.label, this.tone = AppTagTone.gold});

  final String label;
  final AppTagTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppRadii.chip),
        border: Border.all(color: tone.border.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: tone.foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}
