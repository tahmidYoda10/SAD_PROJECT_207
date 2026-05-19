import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import '../models/comment_model.dart';
import '../services/database_service.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class PostProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final NotificationService _notificationService = NotificationService();

  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void loadPosts() {
    _databaseService.getPosts().listen((posts) {
      _posts = posts;
      notifyListeners();
    });
  }

  Future<bool> createPost({
    required String userId,
    required String username,
    required String userAvatar,
    required String content,
    required String mood,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _databaseService.createPost(
        userId: userId,
        username: username,
        userAvatar: userAvatar,
        content: content,
        mood: mood,
      );

      _setLoading(false);

      if (result['success']) {
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to create post');
      _setLoading(false);
      return false;
    }
  }


  Future<bool> updatePost({
    required String postId,
    required String content,
    required String userId,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _databaseService.updatePost(
        postId: postId,
        content: content,
        userId: userId,
      );

      _setLoading(false);

      if (result['success']) {
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to update post');
      _setLoading(false);
      return false;
    }
  }

 
  Future<bool> deletePost(String postId, String userId) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _databaseService.deletePost(postId, userId);

      _setLoading(false);

      if (result['success']) {
        _posts.removeWhere((post) => post.postId == postId);
        notifyListeners();
        return true;
      } else {
        _setError(result['message']);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete post');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteComment({
    required String postId,
    required String commentId,
    required String userId,
  }) async {
    try {

      await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .delete();

  
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .update({
        'commentCount': FieldValue.increment(-1),
      });

      // 3. Update local posts list so UI reflects immediately
      final index = _posts.indexWhere((post) => post.postId == postId);
      if (index != -1) {
        final post = _posts[index];
        final updatedPost = post.copyWith(
          commentCount: (post.commentCount - 1).clamp(0, double.infinity).toInt(),
        );
        _posts[index] = updatedPost;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to delete comment');
      return false;
    }
  }


  Future<bool> toggleLike({
    required String postId,
    required String userId,
    required String username,
    required String userAvatar,
    required String postOwnerId,
  }) async {
    try {
      final success = await _databaseService.toggleLike(postId, userId);

      if (success) {
        final index = _posts.indexWhere((post) => post.postId == postId);
        if (index != -1) {
          final post = _posts[index];
          final isLiked = post.isLikedBy(userId);

          if (!isLiked) {
            await _notificationService.createNotification(
              userId: postOwnerId,
              fromUserId: userId,
              fromUsername: username,
              fromUserAvatar: userAvatar,
              type: NotificationType.like,
              postId: postId,
            );
          }
        }
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> addComment({
    required String postId,
    required String userId,
    required String username,
    required String userAvatar,
    required String text,
    required String postOwnerId,
  }) async {
    try {
      final result = await _databaseService.addComment(
        postId: postId,
        userId: userId,
        username: username,
        userAvatar: userAvatar,
        text: text,
        postOwnerId: postOwnerId,
      );

      if (result['success']) {
        await _notificationService.createNotification(
          userId: postOwnerId,
          fromUserId: userId,
          fromUsername: username,
          fromUserAvatar: userAvatar,
          type: NotificationType.comment,
          postId: postId,
          commentText: text,
        );
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  
  Future<PostModel?> getPost(String postId) async {
    return await _databaseService.getPost(postId);
  }


  Future<List<PostModel>> searchPosts(String query) async {
    try {
      _setLoading(true);
      final results = await _databaseService.searchPosts(query);
      _setLoading(false);
      return results;
    } catch (e) {
      _setLoading(false);
      return [];
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Clear all data (for logout)
  void clear() {
    _posts.clear();
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}