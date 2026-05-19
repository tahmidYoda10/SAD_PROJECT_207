import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';
import '../models/user_model.dart';
import '../models/mood_history_model.dart';
import '../utils/firebase_collections.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  Future<Map<String, dynamic>> createPost({
    required String userId,
    required String username,
    required String userAvatar,
    required String content,
    required String mood,
  }) async {
    try {
      final postId = _uuid.v4();
      final now = DateTime.now();

      final post = PostModel(
        postId: postId,
        userId: userId,
        username: username,
        userAvatar: userAvatar,
        content: content,
        mood: mood,
        timestamp: now,
      );

      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .set(post.toMap());

      // Update user's post count
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .update({
        'postCount': FieldValue.increment(1),
      });

      await _saveMoodHistory(userId, mood, postId);

      return {
        'success': true,
        'message': 'Your thoughts have been shared! 🕊️',
        'post': post,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to create post: ${e.toString()}'
      };
    }
  }

  Stream<List<PostModel>> getPosts({int limit = 15}) {
    return _firestore
        .collection(FirebaseCollections.posts)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PostModel.fromDocument(doc))
          .toList();
    });
  }

  Stream<List<PostModel>> getUserPosts(String userId) {
    return _firestore
        .collection(FirebaseCollections.posts)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PostModel.fromDocument(doc))
          .toList();
    });
  }

  Future<PostModel?> getPost(String postId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .get();

      if (doc.exists) {
        return PostModel.fromDocument(doc);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error fetching post: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> updatePost({
    required String postId,
    required String content,
    required String userId,
  }) async {
    try {
      final post = await getPost(postId);

      if (post == null) {
        return {
          'success': false,
          'message': 'Post not found'
        };
      }

      if (post.userId != userId) {
        return {
          'success': false,
          'message': 'You cannot edit this post'
        };
      }

      if (!post.canEdit()) {
        return {
          'success': false,
          'message': 'Edit time limit exceeded (5 minutes)'
        };
      }

      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .update({
        'content': content,
        'editedAt': FieldValue.serverTimestamp(),
        'isEdited': true,
      });

      return {
        'success': true,
        'message': 'Post updated'
      };
    } catch (e) {
      debugPrint('❌ Error updating post: $e');
      return {
        'success': false,
        'message': 'Failed to update post'
      };
    }
  }

  Future<Map<String, dynamic>> deletePost(String postId, String userId) async {
    try {
      final post = await getPost(postId);

      if (post == null) {
        return {
          'success': false,
          'message': 'Post not found'
        };
      }

      if (post.userId != userId) {
        return {
          'success': false,
          'message': 'You cannot delete this post'
        };
      }

      
      await _deletePostComments(postId);


      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .delete();

      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .update({
        'postCount': FieldValue.increment(-1),
      });

      return {
        'success': true,
        'message': 'Post deleted'
      };
    } catch (e) {
      debugPrint('❌ Error deleting post: $e');
      return {
        'success': false,
        'message': 'Failed to delete post'
      };
    }
  }

  Future<void> deleteAllUserPosts(String userId) async {
    try {
      debugPrint('🗑️ Deleting all posts for user: $userId');
      final postsSnapshot = await _firestore
          .collection(FirebaseCollections.posts)
          .where('userId', isEqualTo: userId)
          .get();

      for (var doc in postsSnapshot.docs) {
        await _deletePostComments(doc.id);
        await doc.reference.delete();
      }

      debugPrint('✓ All user posts deleted');
    } catch (e) {
      debugPrint('❌ Error deleting user posts: $e');
    }
  }

  Future<bool> toggleLike(String postId, String userId) async {
    try {
      final postRef = _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId);

      final post = await getPost(postId);

      if (post == null) return false;

      if (post.isLikedBy(userId)) {
        // Unlike
        await postRef.update({
          'likedBy': FieldValue.arrayRemove([userId]),
          'likeCount': FieldValue.increment(-1),
        });
      } else {
        // Like
        await postRef.update({
          'likedBy': FieldValue.arrayUnion([userId]),
          'likeCount': FieldValue.increment(1),
        });
        await _firestore
            .collection(FirebaseCollections.users)
            .doc(post.userId)
            .update({
          'totalLikesReceived': FieldValue.increment(1),
        });
      }

      return true;
    } catch (e) {
      debugPrint('❌ Error toggling like: $e');
      return false;
    }
  }



  Future<Map<String, dynamic>> addComment({
    required String postId,
    required String userId,
    required String username,
    required String userAvatar,
    required String text,
    required String postOwnerId,
  }) async {
    try {
      final commentId = _uuid.v4();

      final comment = CommentModel(
        commentId: commentId,
        postId: postId,
        userId: userId,
        username: username,
        userAvatar: userAvatar,
        text: text,
        timestamp: DateTime.now(),
        isPostOwner: userId == postOwnerId,
      );

      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .collection(FirebaseCollections.postComments)
          .doc(commentId)
          .set(comment.toMap());

      // Update comment count
      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .update({
        'commentCount': FieldValue.increment(1),
      });

      return {
        'success': true,
        'message': 'Comment added',
        'comment': comment,
      };
    } catch (e) {
      debugPrint('❌ Error adding comment: $e');
      return {
        'success': false,
        'message': 'Failed to add comment'
      };
    }
  }

  Stream<List<CommentModel>> getComments(String postId) {
    return _firestore
        .collection(FirebaseCollections.posts)
        .doc(postId)
        .collection(FirebaseCollections.postComments)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CommentModel.fromDocument(doc))
          .toList();
    });
  }

  Future<bool> deleteComment(String postId, String commentId, String userId) async {
    try {
      final commentDoc = await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .collection(FirebaseCollections.postComments)
          .doc(commentId)
          .get();

      if (!commentDoc.exists) return false;

      final comment = CommentModel.fromDocument(commentDoc);

  
      if (comment.userId != userId) return false;

  
      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .collection(FirebaseCollections.postComments)
          .doc(commentId)
          .delete();

      await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .update({
        'commentCount': FieldValue.increment(-1),
      });

      return true;
    } catch (e) {
      debugPrint('❌ Error deleting comment: $e');
      return false;
    }
  }

  Future<void> deleteAllUserComments(String userId) async {
    try {
      debugPrint('🗑️ Deleting all comments for user: $userId');
      final postsSnapshot = await _firestore
          .collection(FirebaseCollections.posts)
          .get();

      for (var postDoc in postsSnapshot.docs) {
        final commentsSnapshot = await postDoc.reference
            .collection(FirebaseCollections.postComments)
            .where('userId', isEqualTo: userId)
            .get();

        for (var commentDoc in commentsSnapshot.docs) {
          await commentDoc.reference.delete();

          // Update post comment count
          await postDoc.reference.update({
            'commentCount': FieldValue.increment(-1),
          });
        }
      }

      debugPrint('✓ All user comments deleted');
    } catch (e) {
      debugPrint('❌ Error deleting user comments: $e');
    }
  }

  Future<void> _deletePostComments(String postId) async {
    try {
      final commentsSnapshot = await _firestore
          .collection(FirebaseCollections.posts)
          .doc(postId)
          .collection(FirebaseCollections.postComments)
          .get();

      for (var doc in commentsSnapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      debugPrint('❌ Error deleting post comments: $e');
    }
  }

  Future<void> _saveMoodHistory(String userId, String mood, String? postId) async {
    try {
      final historyId = _uuid.v4();

      final moodHistory = MoodHistoryModel(
        id: historyId,
        userId: userId,
        mood: mood,
        timestamp: DateTime.now(),
        postId: postId,
      );

      await _firestore
          .collection(FirebaseCollections.moodHistory)
          .doc(historyId)
          .set(moodHistory.toMap());
    } catch (e) {
      debugPrint('❌ Error saving mood history: $e');
    }
  }


  Future<List<MoodHistoryModel>> getMoodHistory(String userId, {int days = 30}) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));

      final snapshot = await _firestore
          .collection(FirebaseCollections.moodHistory)
          .where('userId', isEqualTo: userId)
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => MoodHistoryModel.fromDocument(doc))
          .toList();
    } catch (e) {
      debugPrint('❌ Error fetching mood history: $e');
      return [];
    }
  }

  /// Delete all mood history
  Future<void> deleteAllMoodHistory(String userId) async {
    try {
      debugPrint('🗑️ Deleting all mood history for user: $userId');
      await _firestore
          .collection(FirebaseCollections.moodHistory)
          .where('userId', isEqualTo: userId)
          .get()
          .then((snapshot) {
        for (var doc in snapshot.docs) {
          doc.reference.delete();
        }
      });

      debugPrint('✓ All mood history deleted');
    } catch (e) {
      debugPrint('❌ Error deleting mood history: $e');
    }
  }



  Future<List<PostModel>> searchPosts(String query) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.posts)
          .orderBy('timestamp', descending: true)
          .limit(50)
          .get();

      final allPosts = snapshot.docs
          .map((doc) => PostModel.fromDocument(doc))
          .toList();

      return allPosts.where((post) {
        return post.content.toLowerCase().contains(query.toLowerCase()) ||
            post.username.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      debugPrint('❌ Error searching posts: $e');
      return [];
    }
  }

  
  Stream<List<PostModel>> getPostsByMood(String mood) {
    return _firestore
        .collection(FirebaseCollections.posts)
        .where('mood', isEqualTo: mood)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PostModel.fromDocument(doc))
          .toList();
    });
  }
}