import { StyleSheet } from 'react-native';
import { Link } from 'expo-router'

import EditScreenInfo from '@/components/EditScreenInfo';
import { Text, View } from '@/components/Themed';

export default function SkillsScreen() {
  return (
    <View style={styles.container}>
      <Text style={styles.title}>Skills Screen</Text>
      <Text>
        
      </Text>
      <Link href='/skills/[id]'> User Based Skill Page </Link>
      <Text>


      </Text>
      <Link href='/skills/skill_rubric'> Skill Rubric Page </Link>
      <Text>


      </Text>
      <Link href='/skills/skill_checkoff'> Skill Checkoff Page </Link>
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
