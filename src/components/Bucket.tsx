import { StyleSheet, View } from 'react-native';

interface BucketProps {
  x?: number;
  y?: number;
  waterLevel?: number;
}

export default function Bucket({ waterLevel = 0 }: BucketProps) {
  return (
    <View style={styles.bucketOuter}>
      {/* Água subindo dentro do balde */}
      <View style={[styles.water, { height: waterLevel }]} />
    </View>
  );
}

const styles = StyleSheet.create({
  bucketOuter: {
    width: 140,
    height: 160,
    borderWidth: 4,
    borderColor: '#333',
    borderTopWidth: 0, // Topo aberto
    borderBottomLeftRadius: 24,
    borderBottomRightRadius: 24,
    backgroundColor: '#E0E0E0',
    justifyContent: 'flex-end',
    overflow: 'hidden',
  },
  water: {
    width: '100%',
    backgroundColor: '#007AFF',
  },
});