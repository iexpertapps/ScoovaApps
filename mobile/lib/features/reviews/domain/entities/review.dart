/// Review entity (Domain layer)
class Review {
  final String id;
  final String? schoolId;
  final String? personId;
  final String title;
  final String content;
  final int overallRating;
  final String reviewerType; // 'alumni', 'parent', 'educator'
  final String reviewForm; // 'short' or 'long'
  final int? academicsRating;
  final int? facilitiesRating;
  final int? staffRating;
  final int? valueRating;
  final String? pros;
  final String? cons;
  final bool? wouldRecommend;
  final String? attendanceYears;
  final String status; // 'pending', 'approved', 'rejected'
  final bool isAnonymous;
  final bool unlockEligible;
  final DateTime createdAt;
  final DateTime? moderatedAt;
  
  const Review({
    required this.id,
    this.schoolId,
    this.personId,
    required this.title,
    required this.content,
    required this.overallRating,
    required this.reviewerType,
    required this.reviewForm,
    this.academicsRating,
    this.facilitiesRating,
    this.staffRating,
    this.valueRating,
    this.pros,
    this.cons,
    this.wouldRecommend,
    this.attendanceYears,
    this.status = 'pending',
    this.isAnonymous = true,
    this.unlockEligible = false,
    required this.createdAt,
    this.moderatedAt,
  });
  
  /// Check if review is for a school
  bool get isSchoolReview => schoolId != null;
  
  /// Check if review is for a person
  bool get isPersonReview => personId != null;
  
  /// Check if review is approved
  bool get isApproved => status == 'approved';
  
  /// Check if review is pending moderation
  bool get isPending => status == 'pending';
  
  /// Get formatted reviewer type
  String get reviewerTypeFormatted {
    switch (reviewerType) {
      case 'alumni':
        return 'Alumni';
      case 'parent':
        return 'Parent';
      case 'educator':
        return 'Educator';
      default:
        return reviewerType;
    }
  }
}

