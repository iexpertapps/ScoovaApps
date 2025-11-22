/// Notification entity (Domain layer)
class Notification {
  final String id;
  final String? userId;
  final String type; // 'review', 'subscription', 'survey', 'claim', etc.
  final String title;
  final String message;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  
  const Notification({
    required this.id,
    this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.data,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
  });
  
  /// Check if notification is unread
  bool get isUnread => !isRead;
}

