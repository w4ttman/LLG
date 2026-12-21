# LLG — Life Like Game

Приложение переписано с Flutter на Expo (декабрь 2026). Старый план на Flutter
(Riverpod, go_router, drift) больше не действует.

## Стек
Expo SDK 58, React Native, TypeScript (strict), Expo Router.
Приложение должно запускаться в Expo Go: пакеты с нативным кодом, которых там нет, не подходят.

## Структура
src/app/ — маршруты Expo Router, только тонкие файлы
src/features/<feature>/ — экран, компоненты, логика
src/components/ — общие компоненты и иконки
src/theme/index.ts — цвета, шрифты, размеры
src/l10n/ru.ts — все тексты
scripts/visual/ — сравнение экранов с макетами
docs/design/references/ — макеты

## Правила
- Все тексты — в src/l10n/ru.ts, русский язык.
- Тёмная тема; цвета только из src/theme/index.ts.
- Новые пакеты — только после согласования; ставить через `npx expo install`.
- API Expo меняется в каждом SDK: сверяться с https://docs.expo.dev/versions/v58.0.0/, не писать по памяти.
- После любых изменений: npm run check.
- После изменений в вёрстке: npm run visual, посмотреть отчёт и приложить `*-compare.png` к PR.
- Новый экран по макету: указать его route в scripts/visual/screens.mjs.
- Секреты и ключи — никогда в репозиторий.
- Каждую фичу — отдельным коммитом.
