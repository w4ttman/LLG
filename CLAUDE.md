# LLG — Life Like Game

## Стек
Flutter 3.50, Dart 3, Riverpod, go_router, drift + sqlcipher,
flutter_local_notifications, local_auth, Rive.

## Структура
lib/core/ — тема, роутер, БД, утилиты
lib/features/<feature>/ — экран, виджеты, логика

## Правила
- Все тексты — в ARB-файлы (l10n), русский язык.
- Тёмная тема; цвета только из core/theme/app_colors.dart.
- Новые пакеты — только после согласования.
- После любых изменений: flutter analyze && flutter test.
- Секреты и ключи — никогда в репозиторий.
- Каждую фичу — отдельным коммитом.
