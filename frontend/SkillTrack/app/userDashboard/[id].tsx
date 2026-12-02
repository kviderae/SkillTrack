
import { useLocalSearchParams, Stack, router } from 'expo-router';
import { StyleSheet, Text, View, Pressable } from 'react-native';

export default function UserProfileScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();

  return (
    <>
      <Stack.Screen options={{ title: 'User Profile' }} />

      <View style={styles.container}>
        <Text style={styles.title}>User Profile Screen</Text>

        <Text style={styles.subtitle}>
          This is a placeholder page for the Profile page based on the {id}.

          Here is where API will call a specific user information and display it (name, email, etc). Will give options to change mutable fields about the profile.

          Will also display information specific to the user (skills completed, skills in progress, courses taken, etc).
        </Text>

        <View style={styles.card}>
          <Text style={styles.cardTitle}>Content Placeholder</Text>
          <Text style={styles.description}>
            Add the information for this item here later.
          </Text>
        </View>

        <Pressable
          style={styles.button}
          onPress={() => router.back()}
        >
          <Text style={styles.buttonText}>Go Back</Text>
        </Pressable>
      </View>
    </>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: 24,
    justifyContent: 'center',
    backgroundColor: '#f5f5f5',
  },
  title: {
    fontSize: 28,
    fontWeight: 'bold',
    marginBottom: 8,
  },
  subtitle: {
    fontSize: 16,
    color: '#666',
    marginBottom: 24,
  },
  card: {
    padding: 20,
    borderRadius: 12,
    backgroundColor: '#fff',
    marginBottom: 24,
  },
  cardTitle: {
    fontSize: 18,
    fontWeight: '600',
    marginBottom: 8,
  },
  description: {
    fontSize: 15,
    color: '#555',
  },
  button: {
    backgroundColor: '#2563eb',
    padding: 14,
    borderRadius: 8,
    alignItems: 'center',
  },
  buttonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
});
