import '../../domain/entities/review_reply.dart';

/// Review Reply DTO
class ReviewReplyDTO {
  final String id;
  final String reviewId;
  final String replyText;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? moderatedAt;

  ReviewReplyDTO({
    required this.id,
    required this.reviewId,
    required this.replyText,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.moderatedAt,
  });

  factory ReviewReplyDTO.fromJson(Map<String, dynamic> json) {
    return ReviewReplyDTO(
      id: json['id'] as String,
      reviewId: json['review'] as String? ?? json['review_id'] as String? ?? '',
      replyText: json['reply_text'] as String,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      moderatedAt: json['moderated_at'] != null
          ? DateTime.parse(json['moderated_at'] as String)
          : null,
    );
  }

  ReviewReply toEntity() {
    return ReviewReply(
      id: id,
      reviewId: reviewId,
      replyText: replyText,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      moderatedAt: moderatedAt,
    );
  }
}
