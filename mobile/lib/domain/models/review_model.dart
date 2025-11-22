import 'package:json_annotation/json_annotation.dart';

part 'review_model.g.dart';

@JsonSerializable()
class ReviewModel {
  final String id;
  final String schoolId;
  final String? personId;
  final String userType;
  final String reviewType;
  final int rating;
  final String? comments;
  final String status;
  final Map<String, int>? categoryRatings;
  final String? pros;
  final String? cons;
  final bool? wouldRecommend;
  final String? attendanceYears;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  ReviewModel({
    required this.id,
    required this.schoolId,
    this.personId,
    required this.userType,
    required this.reviewType,
    required this.rating,
    this.comments,
    required this.status,
    this.categoryRatings,
    this.pros,
    this.cons,
    this.wouldRecommend,
    this.attendanceYears,
    required this.createdAt,
    this.updatedAt,
  });
  
  factory ReviewModel.fromJson(Map<String, dynamic> json) => _$ReviewModelFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewModelToJson(this);
}

