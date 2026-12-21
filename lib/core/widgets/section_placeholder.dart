import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Временная заглушка экрана: название раздела по центру.
class SectionPlaceholder extends StatelessWidget {
  const SectionPlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
