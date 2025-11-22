import 'package:json_annotation/json_annotation.dart';

part 'survey_model.g.dart';

@JsonSerializable()
class SurveyModel {
  final String id;
  final String title;
  final String? description;
  final List<SurveyQuestion> questions;
  final List<String> emailRecipients;
  final String status;
  final String? schoolId;
  final DateTime createdAt;
  final DateTime? expiresAt;
  
  SurveyModel({
    required this.id,
    required this.title,
    this.description,
    required this.questions,
    required this.emailRecipients,
    required this.status,
    this.schoolId,
    required this.createdAt,
    this.expiresAt,
  });
  
  factory SurveyModel.fromJson(Map<String, dynamic> json) => _$SurveyModelFromJson(json);
  Map<String, dynamic> toJson() => _$SurveyModelToJson(this);
}

@JsonSerializable()
class SurveyQuestion {
  final String id;
  final String label;
  final String type;
  final bool required;
  final List<String>? options;
  final Map<String, dynamic>? validation;
  
  SurveyQuestion({
    required this.id,
    required this.label,
    required this.type,
    required this.required,
    this.options,
    this.validation,
  });
  
  factory SurveyQuestion.fromJson(Map<String, dynamic> json) => _$SurveyQuestionFromJson(json);
  Map<String, dynamic> toJson() => _$SurveyQuestionToJson(this);
}

