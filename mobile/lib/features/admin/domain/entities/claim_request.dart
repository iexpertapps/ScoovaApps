import 'package:equatable/equatable.dart';

/// Claim request entity
class ClaimRequest extends Equatable {
  final String id;
  final String? schoolId;
  final String? schoolName;
  final String? requesterEmail;
  final String? requesterName;
  final String? requesterPosition;
  final String? requesterPhone;
  final String status;
  final String verificationStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  const ClaimRequest({
    required this.id,
    this.schoolId,
    this.schoolName,
    this.requesterEmail,
    this.requesterName,
    this.requesterPosition,
    this.requesterPhone,
    required this.status,
    required this.verificationStatus,
    required this.createdAt,
    this.updatedAt,
  });
  
  @override
  List<Object?> get props => [
    id,
    schoolId,
    schoolName,
    requesterEmail,
    requesterName,
    requesterPosition,
    requesterPhone,
    status,
    verificationStatus,
    createdAt,
    updatedAt,
  ];
}

