import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/claim_request.dart';

part 'claim_request_dto.g.dart';

/// Claim Request DTO
@JsonSerializable()
class ClaimRequestDTO {
  final String id;
  @JsonKey(name: 'school')
  final Map<String, dynamic>? school;
  @JsonKey(name: 'requester_email')
  final String? requesterEmail;
  @JsonKey(name: 'requester_name')
  final String? requesterName;
  @JsonKey(name: 'requester_position')
  final String? requesterPosition;
  @JsonKey(name: 'requester_phone')
  final String? requesterPhone;
  final String status;
  @JsonKey(name: 'verification_status')
  final String verificationStatus;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  
  ClaimRequestDTO({
    required this.id,
    this.school,
    this.requesterEmail,
    this.requesterName,
    this.requesterPosition,
    this.requesterPhone,
    required this.status,
    required this.verificationStatus,
    required this.createdAt,
    this.updatedAt,
  });
  
  factory ClaimRequestDTO.fromJson(Map<String, dynamic> json) => _$ClaimRequestDTOFromJson(json);
  Map<String, dynamic> toJson() => _$ClaimRequestDTOToJson(this);
  
  ClaimRequest toEntity() {
    String? schoolId;
    String? schoolName;
    
    if (school != null) {
      schoolId = school!['id'] as String?;
      schoolName = school!['name'] as String?;
    }
    
    return ClaimRequest(
      id: id,
      schoolId: schoolId,
      schoolName: schoolName,
      requesterEmail: requesterEmail,
      requesterName: requesterName,
      requesterPosition: requesterPosition,
      requesterPhone: requesterPhone,
      status: status,
      verificationStatus: verificationStatus,
      createdAt: DateTime.parse(createdAt),
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
}

