class FirebaseCollections {
  // Collection Names
  static const String users = 'users';
  static const String posts = 'posts';
  static const String comments = 'comments';
  static const String notifications = 'notifications';
  static const String moodHistory = 'mood_history';
  static const String otpVerifications = 'otp_verifications';

  // Sub-collections
  static const String postComments = 'comments'; // Sub-collection under posts

  // Field Names (for queries)
  static const String userIdField = 'userId';
  static const String usernameField = 'username';
  static const String emailField = 'email';
  static const String createdAtField = 'createdAt';
  static const String lastActiveField = 'lastActive';

  static const String postIdField = 'postId';
  static const String postUserIdField = 'userId';
  static const String timestampField = 'timestamp';
  static const String likeCountField = 'likeCount';
  static const String commentCountField = 'commentCount';
  static const String likedByField = 'likedBy';
  static const String moodField = 'mood';

  static const String notificationUserIdField = 'userId';
  static const String notificationTimestampField = 'timestamp';
  static const String isReadField = 'isRead';
}