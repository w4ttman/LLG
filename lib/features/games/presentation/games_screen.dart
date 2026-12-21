import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_placeholder.dart';
import '../../../l10n/app_localizations.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionPlaceholder(title: AppLocalizations.of(context).tabGames);
  }
}
