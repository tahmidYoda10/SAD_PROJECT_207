import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
import '../utils/firebase_collections.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final Uuid _uuid = const Uuid();
  Future<void> initialize() async {
    try {
      // Request permission
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

  
      final token = await _messaging.getToken();
      print('FCM Token: $token');


      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    } catch (e) {
      print('FCM initialization error: $e');
    }
  }


  void _handleForegroundMessage(RemoteMessage message) {
    print('Foreground message: ${message.notification?.title}');
   
  }


  Future<bool> createNotification({
    required String userId,
    required String fromUserId,
    required String fromUsername,
    required String fromUserAvatar,
    required NotificationType type,
    String? postId,
    String? commentText,
  }) async {
    try {
     
      if (userId == fromUserId) return false;

      final notificationId = _uuid.v4();

      final notification = NotificationModel(
        notificationId: notificationId,
        userId: userId,
        fromUserId: fromUserId,
        fromUsername: fromUsername,
        fromUserAvatar: fromUserAvatar,
        type: type,
        postId: postId,
        commentText: commentText,
        timestamp: DateTime.now(),
      );

      await _firestore
          .collection(FirebaseCollections.notifications)
          .doc(notificationId)
          .set(notification.toMap());

      return true;

    } catch (e) {
      print('Create notification error: $e');
      return false;
    }
  }

  Stream<List<NotificationModel>> getNotifications(String userId) {
    return _firestore
        .collection(FirebaseCollections.notifications)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(30)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => NotificationModel.fromDocument(doc))
          .toList();
    });
  }

  Stream<int> getUnreadCount(String userId) {
    return _firestore
        .collection(FirebaseCollections.notifications)
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  
  Future<bool> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(FirebaseCollections.notifications)
          .doc(notificationId)
          .update({'isRead': true});

      return true;

    } catch (e) {
      return false;
    }
  }

  
  Future<bool> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();

      final snapshot = await _firestore
          .collection(FirebaseCollections.notifications)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
      return true;

    } catch (e) {
      return false;
    }
  }


  Future<bool> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection(FirebaseCollections.notifications)
          .doc(notificationId)
          .delete();

      return true;

    } catch (e) {
      return false;
    }
  }

  
  Future<bool> clearAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();

      final snapshot = await _firestore
          .collection(FirebaseCollections.notifications)
          .where('userId', isEqualTo: userId)
          .get();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      return true;

    } catch (e) {
      return false;
    }
  }
}