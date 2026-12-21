/**
 * Какие экраны сравниваем и с какими макетами.
 *
 * route    адрес экрана в приложении; null, если экран ещё не свёрстан
 * mockup   файл из docs/design/references/; null, если макета нет
 * crop     область макета с самим экраном (px макета), если вокруг есть рамка телефона
 * ignore   области, которые не сравниваем (pt экрана 390x844)
 */
export const viewport = { width: 390, height: 844 };

/** Зоны экрана по вертикали (pt): по ним считаются отдельные оценки. */
export const zones = {
  header: [0, 63],
  content: [63, 756],
  navigation: [756, 844],
};

export const screens = [
  { id: '01_today', title: 'Сегодня', route: '/', mockup: '01_today.png' },
  {
    id: '07_profile',
    title: 'Персонаж',
    route: '/character',
    mockup: '07_profile.jpg',
    // Вырезаем экран из рамки телефона, без строки состояния.
    crop: { x: 108, y: 113, width: 540, height: 1168.6 },
    ignore: [
      { x: 0, y: 0, width: 390, height: 14 }, // низ «острова»
      { x: 0, y: 800, width: 44, height: 44 }, // скруглённые углы телефона
      { x: 346, y: 800, width: 44, height: 44 },
    ],
  },
  { id: 'path', title: 'Мой путь', route: '/path', mockup: null },
  { id: 'diary', title: 'Дневник', route: '/diary', mockup: null },

  { id: '02_daily_quest', title: 'Задание дня', route: null, mockup: '02_daily_quest.png' },
  { id: '03_reminder', title: 'Напоминание', route: null, mockup: '03_reminder.png' },
  { id: '04_notes', title: 'Заметки', route: null, mockup: '04_notes.png' },
  { id: '05_side_quests', title: 'Побочные квесты', route: null, mockup: '05_side_quests.png' },
  { id: '06_thoughts', title: 'Мысли', route: null, mockup: '06_thoughts.png' },
];
