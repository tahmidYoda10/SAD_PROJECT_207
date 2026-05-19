import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  like,
  comment,
  system,
}

class NotificationModel {
  final String notificationId;
  final String userId; // Receiver's userId
  final String fromUserId; // Sender's userId
  final String fromUsername;
  final String fromUserAvatar;
  final NotificationType type;
  final String? postId; // Related post (if any)
  final String? commentText; // Comment text (if type is comment)
  final DateTime timestamp;
  final bool isRead;

  NotificationModel({
    required this.notificationId,
    required this.userId,
    required this.fromUserId,
    required this.fromUsername,
    required this.fromUserAvatar,
    required this.type,
    this.postId,
    this.commentText,
    required this.timestamp,
    this.isRead = false,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'notificationId': notificationId,
      'userId': userId,
      'fromUserId': fromUserId,
      'fromUsername': fromUsername,
      'fromUserAvatar': fromUserAvatar,
      'type': type.toString().split('.').last,
      'postId': postId,
      'commentText': commentText,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }

  // Create from Map
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      notificationId: map['notificationId'] ?? '',
      userId: map['userId'] ?? '',
      fromUserId: map['fromUserId'] ?? '',
      fromUsername: map['fromUsername'] ?? '',
      fromUserAvatar: map['fromUserAvatar'] ?? '',
      type: _parseNotificationType(map['type']),
      postId: map['postId'],
      commentText: map['commentText'],
      timestamp: _parseTimestamp(map['timestamp']),
      isRead: map['isRead'] ?? false,
    );
  }

  // Parse notification type from string
  static NotificationType _parseNotificationType(String? typeString) {
    switch (typeString) {
      case 'like':
        return NotificationType.like;
      case 'comment':
        return NotificationType.comment;
      case 'system':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }

  // Create from DocumentSnapshot
  factory NotificationModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel.fromMap(data);
  }

  // Copy with
  NotificationModel copyWith({
    String? notificationId,
    String? userId,
    String? fromUserId,
    String? fromUsername,
    String? fromUserAvatar,
    NotificationType? type,
    String? postId,
    String? commentText,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return NotificationModel(
      notificationId: notificationId ?? this.notificationId,
      userId: userId ?? this.userId,
      fromUserId: fromUserId ?? this.fromUserId,
      fromUsername: fromUsername ?? this.fromUsername,
      fromUserAvatar: fromUserAvatar ?? this.fromUserAvatar,
      type: type ?? this.type,
      postId: postId ?? this.postId,
      commentText: commentText ?? this.commentText,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  // Get notification message in Bangla
  String getMessage() {
    switch (type) {
      case NotificationType.like:
        return '$fromUsername আপনার পোস্টে লাইক দিয়েছে';
      case NotificationType.comment:
        return '$fromUsername মন্তব্য করেছে: "${commentText ?? ''}"';
      case NotificationType.system:
        return 'সিস্টেম বার্তা';
    }
  }

  @override
  String toString() {
    return 'NotificationModel(notificationId: $notificationId, type: $type, fromUsername: $fromUsername)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationModel && other.notificationId == notificationId;
  }

  @override
  int get hashCode => notificationId.hashCode;
}

// Helper function to parse timestamps
DateTime _parseTimestamp(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}