import { Tabs } from 'expo-router';

import { TabBar } from '@/components/tab-bar';
import { ru } from '@/l10n/ru';

export default function TabsLayout() {
  return (
    <Tabs screenOptions={{ headerShown: false }} tabBar={(props) => <TabBar {...props} />}>
      <Tabs.Screen name="index" options={{ title: ru.tabs.today }} />
      <Tabs.Screen name="character" options={{ title: ru.tabs.character }} />
      <Tabs.Screen name="path" options={{ title: ru.tabs.path }} />
      <Tabs.Screen name="diary" options={{ title: ru.tabs.diary }} />
    </Tabs>
  );
}
