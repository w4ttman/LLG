/**
 * Единственный источник цветов, шрифтов и размеров.
 * Значения сняты с макетов из docs/design/references/ (1 px здесь = 2 px на макете).
 */
export const colors = {
  // Фон и поверхности
  bg: '#0E1015',
  surface: '#181A1F',
  navBar: '#181A20',
  outline: '#33353B',
  divider: '#2A2C31',

  // Свечение фона: фиолетовое сверху справа, тёплое снизу слева
  glowTop: '#24224A',
  glowBottom: '#2B251D',

  // Золото: главный акцент
  gold: '#F2C26B',
  goldDark: '#C79441',
  goldContainer: '#3A3227',
  goldBorder: '#6B5636',
  onGold: '#16130E',

  // Вторичные акценты
  purple: '#9B91E6',
  purpleContainer: '#2E2C4D',
  purpleBorder: '#4A4590',
  teal: '#5FD9C6',
  tealContainer: '#203739',

  // Текст
  textPrimary: '#F2F2F7',
  textMuted: '#A0A2AE',
} as const;

export const fonts = {
  regular: 'Inter_400Regular',
  medium: 'Inter_500Medium',
  semiBold: 'Inter_600SemiBold',
  bold: 'Inter_700Bold',
} as const;

export const spacing = {
  /** Отступ контента от края экрана */
  screen: 20,
  card: 18,
  gap: 12,
} as const;

export const radii = {
  card: 20,
  icon: 12,
  navBar: 28,
} as const;

export const layout = {
  headerHeight: 46,
  /** Отступ шапки сверху, если у устройства нет выреза */
  headerMinTop: 16,
  navBarHeight: 64,
  navBarSide: 16,
  navBarMinBottom: 18,
} as const;
