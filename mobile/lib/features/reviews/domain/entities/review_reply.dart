/// Review Reply entity (Domain layer)
class ReviewReply {
  final String id;
  final String reviewId;
  final String replyText;
  final String status; // 'pending', 'approved', 'rejected'
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? moderatedAt;

  const ReviewReply({
    required this.id,
    required this.reviewId,
    required this.replyText,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.moderatedAt,
  });

  /// Check if reply is approved
  bool get isApproved => status == 'approved';

  /// Check if reply is pending moderation
  bool get isPending => status == 'pending';

  /// Check if reply is rejected
  bool get isRejected => status == 'rejected';
}
