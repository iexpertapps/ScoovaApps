import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/survey.dart';

part 'survey_dto.g.dart';

/// Survey DTO
@JsonSerializable()
class SurveyDTO {
  final String id;
  @JsonKey(name: 'school_id')
  final String schoolId;
  final String title;
  final String? description;
  final List<Map<String, dynamic>> fields;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'expires_at')
  final String? expiresAt;
  @JsonKey(name: 'responses_count')
  final int? responsesCount;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  
  SurveyDTO({
    required this.id,
    required this.schoolId,
    required this.title,
    this.description,
    required this.fields,
    required this.isActive,
    this.expiresAt,
    this.responsesCount,
    required this.createdAt,
    this.updatedAt,
  });
  
  factory SurveyDTO.fromJson(Map<String, dynamic> json) => _$SurveyDTOFromJson(json);
  Map<String, dynamic> toJson() => _$SurveyDTOToJson(this);
  
  Survey toEntity() {
    return Survey(
      id: id,
      schoolId: schoolId,
      title: title,
      description: description,
      fields: fields.map((f) => SurveyField(
        id: f['id'] as String,
        type: f['type'] as String,
        label: f['label'] as String,
        placeholder: f['placeholder'] as String?,
        required: f['required'] as bool? ?? false,
        options: f['options'] as Map<String, dynamic>?,
        order: f['order'] as int?,
      )).toList(),
      isActive: isActive,
      expiresAt: expiresAt != null ? DateTime.parse(expiresAt!) : null,
      responsesCount: responsesCount ?? 0,
      createdAt: DateTime.parse(createdAt),
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
}

/// Survey Response DTO
@JsonSerializable()
class SurveyResponseDTO {
  final String id;
  @JsonKey(name: 'survey_id')
  final String surveyId;
  final String? email;
  final Map<String, dynamic> responses;
  @JsonKey(name: 'submitted_at')
  final String submittedAt;
  final String? token;
  
  SurveyResponseDTO({
    required this.id,
    required this.surveyId,
    this.email,
    required this.responses,
    required this.submittedAt,
    this.token,
  });
  
  factory SurveyResponseDTO.fromJson(Map<String, dynamic> json) => _$SurveyResponseDTOFromJson(json);
  Map<String, dynamic> toJson() => _$SurveyResponseDTOToJson(this);
  
  SurveyResponse toEntity() {
    return SurveyResponse(
      id: id,
      surveyId: surveyId,
      email: email,
      responses: responses,
      submittedAt: DateTime.parse(submittedAt),
      token: token,
    );
  }
}

