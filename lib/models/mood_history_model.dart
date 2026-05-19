import 'package:cloud_firestore/cloud_firestore.dart';

class MoodHistoryModel {
  final String id;
  final String userId;
  final String mood; // Emoji
  final DateTime timestamp;
  final String? postId; // Associated post (if any)

  MoodHistoryModel({
    required this.id,
    required this.userId,
    required this.mood,
    required this.timestamp,
    this.postId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'mood': mood,
      'timestamp': timestamp,
      'postId': postId,
    };
  }

  factory MoodHistoryModel.fromMap(Map<String, dynamic> map) {
    return MoodHistoryModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      mood: map['mood'] ?? '😤',
      timestamp: _parseTimestamp(map['timestamp']),
      postId: map['postId'],
    );
  }

  factory MoodHistoryModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodHistoryModel.fromMap(data);
  }

  MoodHistoryModel copyWith({
    String? id,
    String? userId,
    String? mood,
    DateTime? timestamp,
    String? postId,
  }) {
    return MoodHistoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      mood: mood ?? this.mood,
      timestamp: timestamp ?? this.timestamp,
      postId: postId ?? this.postId,
    );
  }

  @override
  String toString() {
    return 'MoodHistoryModel(id: $id, mood: $mood, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MoodHistoryModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Helper function to parse timestamps
DateTime _parseTimestamp(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}