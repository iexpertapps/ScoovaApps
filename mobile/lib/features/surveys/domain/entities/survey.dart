/// Survey entity (Domain layer)
class Survey {
  final String id;
  final String schoolId;
  final String title;
  final String? description;
  final List<SurveyField> fields;
  final bool isActive;
  final DateTime? expiresAt;
  final int responsesCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  const Survey({
    required this.id,
    required this.schoolId,
    required this.title,
    this.description,
    required this.fields,
    this.isActive = true,
    this.expiresAt,
    this.responsesCount = 0,
    required this.createdAt,
    this.updatedAt,
  });
  
  /// Check if survey is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
  
  /// Check if survey can be responded to
  bool get canRespond => isActive && !isExpired;
}

/// Survey Field entity
class SurveyField {
  final String id;
  final String type; // 'text', 'number', 'rating', 'choice', 'boolean'
  final String label;
  final String? placeholder;
  final bool required;
  final Map<String, dynamic>? options; // For choice fields
  final int? order;
  
  const SurveyField({
    required this.id,
    required this.type,
    required this.label,
    this.placeholder,
    this.required = false,
    this.options,
    this.order,
  });
}

/// Survey Response entity
class SurveyResponse {
  final String id;
  final String surveyId;
  final String? email;
  final Map<String, dynamic> responses;
  final DateTime submittedAt;
  final String? token; // For anonymous responses
  
  const SurveyResponse({
    required this.id,
    required this.surveyId,
    this.email,
    required this.responses,
    required this.submittedAt,
    this.token,
  });
}

