import '../../../schools/domain/entities/school.dart';
import '../../../people/domain/entities/person.dart';

/// Dashboard data entity (Domain layer)
class DashboardData {
  final List<School> featuredSchools;
  final List<School> recentSchools;
  final List<Person> featuredPeople;
  final List<Person> recentPeople;
  final int totalSchools;
  final int totalPeople;
  final DateTime? lastUpdated;
  
  const DashboardData({
    required this.featuredSchools,
    required this.recentSchools,
    required this.featuredPeople,
    required this.recentPeople,
    this.totalSchools = 0,
    this.totalPeople = 0,
    this.lastUpdated,
  });
  
  /// Check if dashboard has data
  bool get hasData => 
    featuredSchools.isNotEmpty || 
    recentSchools.isNotEmpty || 
    featuredPeople.isNotEmpty || 
    recentPeople.isNotEmpty;
  
  /// Check if dashboard is empty
  bool get isEmpty => !hasData;
}

