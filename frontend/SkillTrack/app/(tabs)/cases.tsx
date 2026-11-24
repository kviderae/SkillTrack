import { StyleSheet } from 'react-native';
import { Link } from 'expo-router'

import EditScreenInfo from '@/components/EditScreenInfo';
import { Text, View } from '@/components/Themed';

export default function CasesScreen() {
  return (
    <View style={styles.container}>
      <Text style={styles.title}>Cases Screen</Text>
      <Text>
        
      </Text>
      <Link href='/cases/create_case'> Create Case Page</Link>
      <Text>



      </Text>
      <Link href='/cases/[id]'> Case Details Page</Link>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  title: {
    fontSize: 20,
    fontWeight: 'bold',
  },
  separator: {
    marginVertical: 30,
    height: 1,
    width: '80%',
  },
});