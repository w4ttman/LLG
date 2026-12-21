import { StyleSheet, Text, View } from 'react-native';

import { ScreenBackground } from '@/components/screen-background';
import { ScreenHeader } from '@/components/screen-header';
import { ru } from '@/l10n/ru';
import { colors, fonts, radii, spacing } from '@/theme';

type Props = { title: string; description: string };

/** Временный экран вкладки, пока не свёрстан настоящий. */
export function PlaceholderScreen({ title, description }: Props) {
  return (
    <View style={styles.root}>
      <ScreenBackground />
      <ScreenHeader title={title} />
      <View style={styles.card}>
        <Text style={styles.badge}>{ru.common.soon}</Text>
        <Text style={styles.description}>{description}</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: colors.bg },
  card: {
    margin: spacing.screen,
    marginTop: 16,
    padding: spacing.card,
    gap: spacing.gap,
    borderRadius: radii.card,
    borderWidth: 1,
    borderColor: colors.outline,
    backgroundColor: colors.surface,
  },
  badge: {
    alignSelf: 'flex-start',
    overflow: 'hidden',
    paddingHorizontal: 12,
    paddingVertical: 5,
    borderRadius: 14,
    borderWidth: 1,
    borderColor: colors.goldBorder,
    backgroundColor: colors.goldContainer,
    color: colors.gold,
    fontFamily: fonts.semiBold,
    fontSize: 12,
  },
  description: {
    color: colors.textPrimary,
    fontFamily: fonts.regular,
    fontSize: 15,
    lineHeight: 22,
  },
});
