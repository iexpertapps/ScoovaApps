import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/review.dart';

part 'review_dto.g.dart';

/// Review DTO (Data Transfer Object)
@JsonSerializable()
class ReviewDTO {
  final String id;
  @JsonKey(name: 'school_id')
  final String? schoolId;
  @JsonKey(name: 'person_id')
  final String? personId;
  @JsonKey(name: 'school_name')
  final String? schoolName;
  final String title;
  final String content;
  @JsonKey(name: 'overall_rating')
  final int overallRating;
  @JsonKey(name: 'reviewer_type')
  final String reviewerType;
  @JsonKey(name: 'review_form')
  final String reviewForm;
  @JsonKey(name: 'academics_rating')
  final int? academicsRating;
  @JsonKey(name: 'facilities_rating')
  final int? facilitiesRating;
  @JsonKey(name: 'staff_rating')
  final int? staffRating;
  @JsonKey(name: 'value_rating')
  final int? valueRating;
  final String? pros;
  final String? cons;
  @JsonKey(name: 'would_recommend')
  final bool? wouldRecommend;
  @JsonKey(name: 'attendance_years')
  final String? attendanceYears;
  final String? status;
  @JsonKey(name: 'is_anonymous')
  final bool? isAnonymous;
  @JsonKey(name: 'unlock_eligible')
  final bool? unlockEligible;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'moderated_at')
  final String? moderatedAt;
  
  ReviewDTO({
    required this.id,
    this.schoolId,
    this.personId,
    this.schoolName,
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
    this.status,
    this.isAnonymous,
    this.unlockEligible,
    this.createdAt,
    this.moderatedAt,
  });
  
  factory ReviewDTO.fromJson(Map<String, dynamic> json) => _$ReviewDTOFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewDTOToJson(this);
  
  /// Convert DTO to Domain Entity
  Review toEntity() {
    return Review(
      id: id,
      schoolId: schoolId,
      personId: personId,
      title: title,
      content: content,
      overallRating: overallRating,
      reviewerType: reviewerType,
      reviewForm: reviewForm,
      academicsRating: academicsRating,
      facilitiesRating: facilitiesRating,
      staffRating: staffRating,
      valueRating: valueRating,
      pros: pros,
      cons: cons,
      wouldRecommend: wouldRecommend,
      attendanceYears: attendanceYears,
      status: status ?? 'pending',
      isAnonymous: isAnonymous ?? true,
      unlockEligible: unlockEligible ?? false,
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : DateTime.now(),
      moderatedAt: moderatedAt != null ? DateTime.parse(moderatedAt!) : null,
    );
  }
}

