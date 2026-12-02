import { StyleSheet } from 'react-native';
import { Link } from 'expo-router'

import EditScreenInfo from '@/components/EditScreenInfo';
import { Text, View } from '@/components/Themed';

export default function DrugHandbookScreen() {
  return (
    <View style={styles.container}>
      <Text style={styles.title}>Drug Handbook</Text>
      <Text>
        
      </Text>
      <Link href='/drugCards/[id]'> View Drug Card</Link>
            <Text>
      
      
              
            </Text>
            <Link href='/drugCards/create_card'> Create Drug Card</Link>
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
