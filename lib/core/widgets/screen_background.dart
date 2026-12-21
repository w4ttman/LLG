import 'package:flutter/widgets.dart';

import '../theme/app_decorations.dart';

/// Фон экрана из макетов: тёмная база с фиолетовым свечением сверху
/// и тёплым снизу. Scaffold внутри должен быть с прозрачным фоном.
class ScreenBackground extends StatelessWidget {
  const ScreenBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppDecorations.screenBackground,
      child: child,
    );
  }
}
