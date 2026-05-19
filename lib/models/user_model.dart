import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId;
  final String username;
  final String email;
  final String avatarUrl;
  final DateTime createdAt;
  final DateTime? lastActive;
  final int postCount;
  final int totalLikesReceived;
  final bool isVerified;

  UserModel({
    required this.userId,
    required this.username,
    required this.email,
    required this.avatarUrl,
    required this.createdAt,
    this.lastActive,
    this.postCount = 0,
    this.totalLikesReceived = 0,
    this.isVerified = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'email': email,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt,
      'lastActive': lastActive,
      'postCount': postCount,
      'totalLikesReceived': totalLikesReceived,
      'isVerified': isVerified,
    };
  }


  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      createdAt: _parseTimestamp(map['createdAt']),
      lastActive: _parseTimestamp(map['lastActive']),
      postCount: map['postCount'] ?? 0,
      totalLikesReceived: map['totalLikesReceived'] ?? 0,
      isVerified: map['isVerified'] ?? false,
    );
  }

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromMap(data);
  }

  UserModel copyWith({
    String? userId,
    String? username,
    String? email,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? lastActive,
    int? postCount,
    int? totalLikesReceived,
    bool? isVerified,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      postCount: postCount ?? this.postCount,
      totalLikesReceived: totalLikesReceived ?? this.totalLikesReceived,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  @override
  String toString() {
    return 'UserModel(userId: $userId, username: $username, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}

DateTime _parseTimestamp(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}