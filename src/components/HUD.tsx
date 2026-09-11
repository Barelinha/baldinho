import { StyleSheet, Text, View } from 'react-native';

interface HUDProps {
  score: number;
  lives: number;
}

export default function HUD({ score, lives }: HUDProps) {
  return (
    <View style={styles.hudContainer}>
      <Text style={styles.text}>Pontos: {score}</Text>
      <Text style={styles.text}>Vidas: {lives}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  hudContainer: {
    width: '90%',
    flexDirection: 'row',
    justifyContent: 'space-between',
    paddingHorizontal: 20,
    paddingVertical: 10,
    backgroundColor: 'rgba(255, 255, 255, 0.8)',
    borderRadius: 10,
  },
  text: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#333',
  },
});