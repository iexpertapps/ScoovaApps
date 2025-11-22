/// Person entity (Domain layer)
class Person {
  final String id;
  final String name;
  final String? title;
  final String? bio;
  final String? imageUrl;
  final String? schoolId;
  final String? schoolName;
  final double? averageRating;
  final int reviewsCount;
  final String? email;
  final String? linkedinUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  const Person({
    required this.id,
    required this.name,
    this.title,
    this.bio,
    this.imageUrl,
    this.schoolId,
    this.schoolName,
    this.averageRating,
    this.reviewsCount = 0,
    this.email,
    this.linkedinUrl,
    this.createdAt,
    this.updatedAt,
  });
  
  /// Get display title
  String get displayTitle {
    if (title != null && title!.isNotEmpty) {
      return title!;
    }
    return 'School Administrator';
  }
  
  /// Get school context
  String? get schoolContext {
    if (schoolName != null) {
      return schoolName;
    }
    return null;
  }
  
  Person copyWith({
    String? id,
    String? name,
    String? title,
    String? bio,
    String? imageUrl,
    String? schoolId,
    String? schoolName,
    double? averageRating,
    int? reviewsCount,
    String? email,
    String? linkedinUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Person(
      id: id ?? this.id,
      name: name ?? this.name,
      title: title ?? this.title,
      bio: bio ?? this.bio,
      imageUrl: imageUrl ?? this.imageUrl,
      schoolId: schoolId ?? this.schoolId,
      schoolName: schoolName ?? this.schoolName,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      email: email ?? this.email,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

