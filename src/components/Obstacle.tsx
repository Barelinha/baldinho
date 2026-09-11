import { StyleSheet, View } from 'react-native';

interface ObstacleProps {
  x: number;
  y: number;
  width?: number;
  height?: number;
}

export const Obstacle = ({ x, y, width = 100, height = 20 }: ObstacleProps) => {
  return <View style={[styles.obstacle, { left: x, top: y, width, height }]} />;
};

const styles = StyleSheet.create({
  obstacle: {
    position: 'absolute',
    backgroundColor: '#e74c3c',
    borderRadius: 5,
  },
});