// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'LLG';

  @override
  String get tabToday => 'Сегодня';

  @override
  String get tabDiary => 'Дневник';

  @override
  String get tabGames => 'Карта игр';

  @override
  String get tabSettings => 'Настройки';
}
