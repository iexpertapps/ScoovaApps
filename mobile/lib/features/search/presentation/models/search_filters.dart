import 'package:equatable/equatable.dart';

/// Search filters model
class SearchFilters extends Equatable {
  // School filters
  final String? country;
  final String? city;
  final String? curriculum;
  final String? schoolType;
  final bool? isVerified;
  final String? ordering;

  // People filters
  final String? schoolId;
  final String? position;

  const SearchFilters({
    this.country,
    this.city,
    this.curriculum,
    this.schoolType,
    this.isVerified,
    this.ordering,
    this.schoolId,
    this.position,
  });

  SearchFilters copyWith({
    String? country,
    String? city,
    String? curriculum,
    String? schoolType,
    bool? isVerified,
    String? ordering,
    String? schoolId,
    String? position,
  }) {
    return SearchFilters(
      country: country ?? this.country,
      city: city ?? this.city,
      curriculum: curriculum ?? this.curriculum,
      schoolType: schoolType ?? this.schoolType,
      isVerified: isVerified ?? this.isVerified,
      ordering: ordering ?? this.ordering,
      schoolId: schoolId ?? this.schoolId,
      position: position ?? this.position,
    );
  }

  bool get hasFilters {
    return country != null ||
        city != null ||
        curriculum != null ||
        schoolType != null ||
        isVerified != null ||
        ordering != null ||
        schoolId != null ||
        position != null;
  }

  SearchFilters clear() {
    return const SearchFilters();
  }

  @override
  List<Object?> get props => [
        country,
        city,
        curriculum,
        schoolType,
        isVerified,
        ordering,
        schoolId,
        position,
      ];
}
