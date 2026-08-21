import React, { useState } from 'react';
import { StyleSheet, Text, View, TouchableOpacity } from 'react-native';

export default function HomeScreen() {
  const [alturaAgua, setAlturaAgua] = useState(0); // Começa com o balde vazio
  const limite = 200; // Limite máximo de altura da água em pixels

  const encher = () => {
    if (alturaAgua < limite) {
      setAlturaAgua((prev) => Math.min(prev + 20, limite));
    }
  };

  const esvaziar = () => {
    setAlturaAgua(0);
  };

  return (
    <View style={styles.container}>
      <Text style={styles.title}>Encher o Balde</Text>
      
      {/* Desenho do Balde */}
      <View style={styles.balde}>
        <View style={[styles.agua, { height: alturaAgua }]} />
      </View>

      <Text style={styles.status}>
        {alturaAgua >= limite ? 'Balde Cheio! 🪣' : `Nível: ${alturaAgua}px`}
      </Text>

      {/* Botões de Ação */}
      <View style={styles.buttonContainer}>
        <TouchableOpacity style={styles.button} onPress={encher}>
          <Text style={styles.buttonText}>Encher Água</Text>
        </TouchableOpacity>

        <TouchableOpacity style={[styles.button, styles.buttonReset]} onPress={esvaziar}>
          <Text style={styles.buttonText}>Esvaziar</Text>
        </TouchableOpacity>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    backgroundColor: '#f5f5f5',
  },
  title: {
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 20,
  },
  balde: {
    width: 150,
    height: 200,
    borderWidth: 4,
    borderColor: '#333',
    borderTopWidth: 0,
    borderBottomLeftRadius: 15,
    borderBottomRightRadius: 15,
    backgroundColor: '#e0e0e0',
    justifyContent: 'flex-end',
    overflow: 'hidden',
  },
  agua: {
    backgroundColor: '#00aaff',
    width: '100%',
  },
  status: {
    fontSize: 18,
    marginVertical: 15,
    fontWeight: '600',
  },
  buttonContainer: {
    flexDirection: 'row',
    gap: 10,
  },
  button: {
    backgroundColor: '#007AFF',
    paddingVertical: 12,
    paddingHorizontal: 20,
    borderRadius: 8,
  },
  buttonReset: {
    backgroundColor: '#FF3B30',
  },
  buttonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: 'bold',
  },
});