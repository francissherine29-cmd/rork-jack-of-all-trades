import { StyleSheet, Text, View, ScrollView, TouchableOpacity, Dimensions } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { router } from 'expo-router';
import {
  ArrowLeft,
  Leaf,
  Car,
  Baby,
  UtensilsCrossed,
  Wrench,
  Home,
  Dog,
  Sparkles,
  Truck,
  Hammer,
  CarFront,
  Settings,
  GraduationCap,
  Scissors,
  Waves,
  Flower2,
  Calculator,
} from 'lucide-react-native';
import { SERVICE_CATEGORIES } from '@/constants/services';

const ICONS: Record<string, React.ElementType> = {
  Leaf,
  Car,
  Baby,
  UtensilsCrossed,
  Wrench,
  Home,
  Dog,
  Sparkles,
  Truck,
  Hammer,
  CarFront,
  Settings,
  GraduationCap,
  Scissors,
  Waves,
  Flower2,
  Calculator,
};

const { width } = Dimensions.get('window');

export default function AllServicesScreen() {
  return (
    <View style={styles.container}>
      <StatusBar style="dark" />

      {/* Header */}
      <View style={styles.header}>
        <TouchableOpacity
          style={styles.backButton}
          onPress={() => router.back()}
          testID="all-services-back"
        >
          <ArrowLeft size={22} color="#0F172A" />
        </TouchableOpacity>
        <Text style={styles.headerTitle}>All Services</Text>
        <View style={styles.headerSpacer} />
      </View>

      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={styles.grid}>
        <View style={styles.categoriesGrid}>
          {SERVICE_CATEGORIES.map((category) => {
            const IconComponent = ICONS[category.icon];
            return (
              <TouchableOpacity
                key={category.id}
                style={styles.categoryCard}
                onPress={() => router.push({ pathname: '/service/[category]', params: { category: category.id } })}
                activeOpacity={0.8}
              >
                <View style={[styles.categoryIconContainer, { backgroundColor: category.bgGradient[0] }]}>
                  {IconComponent && <IconComponent size={24} color={category.color} strokeWidth={2} />}
                </View>
                <Text style={styles.categoryName}>{category.name}</Text>
                <Text style={styles.categoryDesc} numberOfLines={2}>{category.description}</Text>
              </TouchableOpacity>
            );
          })}
        </View>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#F8FAFC',
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingTop: 56,
    paddingBottom: 12,
    paddingHorizontal: 16,
    backgroundColor: '#fff',
    borderBottomWidth: 1,
    borderBottomColor: '#E2E8F0',
  },
  backButton: {
    width: 40,
    height: 40,
    alignItems: 'center',
    justifyContent: 'center',
    marginLeft: -8,
  },
  headerTitle: {
    fontSize: 18,
    fontWeight: '700',
    color: '#0F172A',
  },
  headerSpacer: {
    width: 40,
  },
  grid: {
    padding: 16,
    paddingBottom: 40,
  },
  categoriesGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 12,
  },
  categoryCard: {
    width: (width - 56) / 2,
    backgroundColor: '#fff',
    borderRadius: 16,
    padding: 16,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.05,
    shadowRadius: 8,
    elevation: 2,
    borderWidth: 1,
    borderColor: '#F1F5F9',
  },
  categoryIconContainer: {
    width: 48,
    height: 48,
    borderRadius: 12,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 12,
  },
  categoryName: {
    fontSize: 15,
    fontWeight: '700',
    color: '#0F172A',
    marginBottom: 4,
  },
  categoryDesc: {
    fontSize: 12,
    color: '#64748B',
    lineHeight: 16,
  },
});
