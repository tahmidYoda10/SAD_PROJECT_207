import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String postId;
  final String userId;
  final String username;
  final String userAvatar;
  final String content;
  final String mood;
  final DateTime timestamp;
  final DateTime? editedAt;
  final int likeCount;
  final int commentCount;
  final List<String> likedBy;
  final bool isEdited;

  PostModel({
    required this.postId,
    required this.userId,
    required this.username,
    required this.userAvatar,
    required this.content,
    required this.mood,
    required this.timestamp,
    this.editedAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedBy = const [],
    this.isEdited = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'userId': userId,
      'username': username,
      'userAvatar': userAvatar,
      'content': content,
      'mood': mood,
      'timestamp': timestamp,
      'editedAt': editedAt,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'likedBy': likedBy,
      'isEdited': isEdited,
    };
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userAvatar: map['userAvatar'] ?? '',
      content: map['content'] ?? '',
      mood: map['mood'] ?? '😤',
      timestamp: _parseTimestamp(map['timestamp']) ?? DateTime.now(),
      editedAt: _parseTimestampNullable(map['editedAt']),
      likeCount: map['likeCount'] ?? 0,
      commentCount: map['commentCount'] ?? 0,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      isEdited: map['isEdited'] ?? false,
    );
  }

  factory PostModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel.fromMap(data);
  }

  PostModel copyWith({
    String? postId,
    String? userId,
    String? username,
    String? userAvatar,
    String? content,
    String? mood,
    DateTime? timestamp,
    DateTime? editedAt,
    int? likeCount,
    int? commentCount,
    List<String>? likedBy,
    bool? isEdited,
  }) {
    return PostModel(
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      timestamp: timestamp ?? this.timestamp,
      editedAt: editedAt ?? this.editedAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedBy: likedBy ?? this.likedBy,
      isEdited: isEdited ?? this.isEdited,
    );
  }

  bool canEdit() {
    final now = DateTime.now();
    final difference = now.difference(timestamp).inSeconds;
    return difference <= 300;
  }

  bool isLikedBy(String userId) {
    return likedBy.contains(userId);
  }

  @override
  String toString() {
    return 'PostModel(postId: $postId, userId: $userId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PostModel && other.postId == postId;
  }

  @override
  int get hashCode => postId.hashCode;
}

DateTime _parseTimestamp(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}

DateTime? _parseTimestampNullable(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}