import { useState } from 'react';
import { StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import Bucket from '../../src/components/Bucket';

export default function HomeScreen() {
  const [waterLevel, setWaterLevel] = useState(0);

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Encher o Balde</Text>

      <View style={styles.bucketContainer}>
        <Bucket x={0} y={0} waterLevel={waterLevel} />
      </View>

      <Text style={styles.levelText}>Nível: {waterLevel}px</Text>

      <View style={styles.buttonContainer}>
        <TouchableOpacity 
          style={styles.fillButton} 
          onPress={() => setWaterLevel((prev) => Math.min(prev + 20, 150))}
        >
          <Text style={styles.buttonText}>Encher Água</Text>
        </TouchableOpacity>

        <TouchableOpacity 
          style={styles.emptyButton} 
          onPress={() => setWaterLevel(0)}
        >
          <Text style={styles.buttonText}>Esvaziar</Text>
        </TouchableOpacity>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#F5F5F5',
    alignItems: 'center',
    justifyContent: 'center',
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 20,
    color: '#000',
  },
  bucketContainer: {
    alignItems: 'center',
    justifyContent: 'center',
    marginVertical: 10,
  },
  levelText: {
    fontSize: 18,
    fontWeight: '600',
    marginVertical: 15,
    color: '#000',
  },
  buttonContainer: {
    flexDirection: 'row',
    gap: 12,
  },
  fillButton: {
    backgroundColor: '#007AFF',
    paddingVertical: 12,
    paddingHorizontal: 20,
    borderRadius: 8,
  },
  emptyButton: {
    backgroundColor: '#FF3B30',
    paddingVertical: 12,
    paddingHorizontal: 20,
    borderRadius: 8,
  },
  buttonText: {
    color: '#FFF',
    fontWeight: 'bold',
    fontSize: 16,
  },
});