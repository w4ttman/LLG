import { fireEvent, renderRouter, screen } from 'expo-router/testing-library';

import TabsLayout from '@/app/(tabs)/_layout';
import CharacterRoute from '@/app/(tabs)/character';
import DiaryRoute from '@/app/(tabs)/diary';
import TodayRoute from '@/app/(tabs)/index';
import PathRoute from '@/app/(tabs)/path';
import { ru } from '@/l10n/ru';

const routes = {
  '(tabs)/_layout': TabsLayout,
  '(tabs)/index': TodayRoute,
  '(tabs)/character': CharacterRoute,
  '(tabs)/path': PathRoute,
  '(tabs)/diary': DiaryRoute,
};

describe('нижняя навигация', () => {
  it('показывает четыре вкладки в порядке макета и открывает «Сегодня»', async () => {
    await renderRouter(routes, { initialUrl: '/' });

    const labels = screen.getAllByRole('tab').map((tab) => tab.props.accessibilityLabel);
    expect(labels).toEqual(['Сегодня', 'Персонаж', 'Мой путь', 'Дневник']);
    expect(screen.getByRole('tab', { name: ru.tabs.today })).toBeSelected();
    expect(screen.getByText(ru.today.placeholder)).toBeOnTheScreen();
  });

  it.each([
    ['character', '/character'],
    ['path', '/path'],
    ['diary', '/diary'],
  ] as const)('открывает вкладку %s по нажатию', async (key, pathname) => {
    await renderRouter(routes, { initialUrl: '/' });

    await fireEvent.press(screen.getByRole('tab', { name: ru.tabs[key] }));

    expect(screen).toHavePathname(pathname);
    expect(screen.getByRole('tab', { name: ru.tabs[key] })).toBeSelected();
    expect(screen.getByText(ru[key].placeholder)).toBeOnTheScreen();
  });
});
