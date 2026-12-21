import { StyleSheet, View } from 'react-native';
import Svg, { Defs, Ellipse, RadialGradient, Stop } from 'react-native-svg';

import { colors } from '@/theme';

/** Фон экрана: тёмная база, фиолетовое свечение сверху справа и тёплое снизу слева. */
export function ScreenBackground() {
  return (
    <View style={styles.root}>
      <Svg width="100%" height="100%" viewBox="0 0 390 844" preserveAspectRatio="none">
        <Defs>
          <RadialGradient id="glowTop" cx="50%" cy="50%" rx="50%" ry="50%">
            <Stop offset="0" stopColor={colors.glowTop} stopOpacity={1} />
            <Stop offset="1" stopColor={colors.glowTop} stopOpacity={0} />
          </RadialGradient>
          <RadialGradient id="glowBottom" cx="50%" cy="50%" rx="50%" ry="50%">
            <Stop offset="0" stopColor={colors.glowBottom} stopOpacity={1} />
            <Stop offset="1" stopColor={colors.glowBottom} stopOpacity={0} />
          </RadialGradient>
        </Defs>
        <Ellipse cx={328} cy={65} rx={290} ry={225} fill="url(#glowTop)" />
        <Ellipse cx={0} cy={860} rx={310} ry={215} fill="url(#glowBottom)" />
      </Svg>
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    ...StyleSheet.absoluteFill,
    backgroundColor: colors.bg,
    pointerEvents: 'none',
  },
});
