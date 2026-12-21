import type { ReactNode } from 'react';
import type { ColorValue } from 'react-native';
import Svg, { Circle, G, Path, Rect } from 'react-native-svg';

/** Иконки, перерисованные с макетов. Сетка 24x24, обводка 1.6. */
export type IconProps = { color: ColorValue; size?: number };

function Icon({ color, size = 24, children }: IconProps & { children: ReactNode }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24">
      <G
        fill="none"
        stroke={color}
        strokeWidth={1.6}
        strokeLinecap="round"
        strokeLinejoin="round">
        {children}
      </G>
    </Svg>
  );
}

export function CalendarIcon(props: IconProps) {
  return (
    <Icon {...props}>
      <Rect x={4.7} y={5.6} width={14.6} height={13.7} rx={2.2} />
      <Path d="M4.7 10.25H19.3M8.35 3.7V7.3M15.7 3.7V7.3" />
      <Path d="M9.3 14.7L11.15 16.6L14.8 12.9" />
    </Icon>
  );
}

export function PeopleIcon(props: IconProps) {
  return (
    <Icon {...props}>
      <Circle cx={9.25} cy={8.3} r={3} />
      <Path d="M3.75 19.25A5.5 5 0 0 1 14.75 19.25" />
      <Circle cx={16.6} cy={9.2} r={2.3} />
      <Path d="M16.6 14.25A3.6 4.2 0 0 1 20.2 18.45" />
    </Icon>
  );
}

export function CompassIcon(props: IconProps) {
  return (
    <Icon {...props}>
      <Circle cx={12} cy={12} r={8.25} />
      <Path d="M15.2 8.8L13.6 13.6L8.8 15.2L10.4 10.4Z" />
    </Icon>
  );
}

export function BookIcon(props: IconProps) {
  return (
    <Icon {...props}>
      <Path d="M6.6 17.5V4.75H17.4V19.3H8.4A1.8 1.8 0 0 1 6.6 17.5A1.8 1.8 0 0 1 8.4 15.7H17.4" />
    </Icon>
  );
}
