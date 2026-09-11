import { StyleSheet, View } from 'react-native';

export default function WaterDrop() {
  return <View style={styles.drop} />;
}

const styles = StyleSheet.create({
  drop: {
    width: 25,
    height: 25,
    backgroundColor: '#1E90FF',
    borderRadius: 12.5,
  },
});