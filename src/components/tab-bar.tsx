import type { BottomTabBarProps } from 'expo-router/js-tabs';
import type { ComponentType } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import {
  BookIcon,
  CalendarIcon,
  CompassIcon,
  PeopleIcon,
  type IconProps,
} from '@/components/icons';
import { colors, fonts, layout, radii } from '@/theme';

const icons: Record<string, ComponentType<IconProps>> = {
  index: CalendarIcon,
  character: PeopleIcon,
  path: CompassIcon,
  diary: BookIcon,
};

/** Нижняя навигация с макетов: плавающая панель с золотой меткой над активной вкладкой. */
export function TabBar({ state, descriptors, emitter, navigateToTab, insets }: BottomTabBarProps) {
  return (
    <View style={[styles.root, { bottom: Math.max(insets.bottom, layout.navBarMinBottom) }]}>
      {state.routes.map((route, index) => {
        const focused = index === state.index;
        const label = descriptors[route.key].options.title ?? route.name;
        const TabIcon = icons[route.name];
        const color = focused ? colors.gold : colors.textMuted;

        const onPress = () => {
          const event = emitter.emit({
            type: 'tabPress',
            target: route.key,
            canPreventDefault: true,
          });
          if (!focused && !event.defaultPrevented) navigateToTab(route.key);
        };

        return (
          <Pressable
            key={route.key}
            accessibilityRole="tab"
            accessibilityLabel={label}
            accessibilityState={{ selected: focused }}
            onPress={onPress}
            style={styles.item}>
            {focused && <View style={styles.indicator} />}
            {TabIcon && <TabIcon color={color} />}
            <Text numberOfLines={1} style={[styles.label, { color }]}>
              {label}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    position: 'absolute',
    left: layout.navBarSide,
    right: layout.navBarSide,
    height: layout.navBarHeight,
    flexDirection: 'row',
    borderRadius: radii.navBar,
    borderWidth: 1,
    borderColor: colors.outline,
    backgroundColor: colors.navBar,
  },
  item: {
    flex: 1,
    alignItems: 'center',
    paddingTop: 11,
    gap: 1,
  },
  indicator: {
    position: 'absolute',
    top: 5,
    width: 44,
    height: 2,
    borderRadius: 1,
    backgroundColor: colors.gold,
    boxShadow: `0 0 12px ${colors.gold}`,
  },
  label: {
    fontFamily: fonts.medium,
    fontSize: 11,
    lineHeight: 14,
  },
});
