import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String commentId;
  final String postId;
  final String userId;
  final String username;
  final String userAvatar;
  final String text;
  final DateTime timestamp;
  final bool isPostOwner; // If comment is by post owner

  CommentModel({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.timestamp,
    this.isPostOwner = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'commentId': commentId,
      'postId': postId,
      'userId': userId,
      'username': username,
      'userAvatar': userAvatar,
      'text': text,
      'timestamp': timestamp,
      'isPostOwner': isPostOwner,
    };
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      commentId: map['commentId'] ?? '',
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      userAvatar: map['userAvatar'] ?? '',
      text: map['text'] ?? '',
      timestamp: _parseTimestamp(map['timestamp']),
      isPostOwner: map['isPostOwner'] ?? false,
    );
  }

  factory CommentModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommentModel.fromMap(data);
  }

  CommentModel copyWith({
    String? commentId,
    String? postId,
    String? userId,
    String? username,
    String? userAvatar,
    String? text,
    DateTime? timestamp,
    bool? isPostOwner,
  }) {
    return CommentModel(
      commentId: commentId ?? this.commentId,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isPostOwner: isPostOwner ?? this.isPostOwner,
    );
  }

  @override
  String toString() {
    return 'CommentModel(commentId: $commentId, username: $username, text: ${text.substring(0, 20)}...)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CommentModel && other.commentId == commentId;
  }

  @override
  int get hashCode => commentId.hashCode;
}


DateTime _parseTimestamp(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}