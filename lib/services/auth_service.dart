import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/firebase_collections.dart';
import 'avatar_service.dart';
import 'database_service.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseService _dbService = DatabaseService();

  User? get currentUser => _auth.currentUser;

 
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      debugPrint('🔐 SignUp started for: $username');

      final emailTrimmed = email.trim();
      final usernameTrimmed = username.trim();

      if (usernameTrimmed.isEmpty) {
        return {'success': false, 'message': 'Please enter username'};
      }

      if (emailTrimmed.isEmpty) {
        return {'success': false, 'message': 'Please enter email'};
      }

      if (password.isEmpty || password.length < 8) {
        return {
          'success': false,
          'message': 'Password must be at least 8 characters'
        };
      }

      debugPrint('✓ Checking username...');
      final usernameExists = await _checkUsernameExists(usernameTrimmed);
      if (usernameExists) {
        debugPrint('❌ Username already exists');
        return {
          'success': false,
          'message': 'This username is already taken'
        };
      }

      debugPrint('✓ Checking email...');
      final emailExists = await _checkEmailExists(emailTrimmed);
      if (emailExists) {
        debugPrint('❌ Email already exists');
        return {
          'success': false,
          'message': 'This email is already registered'
        };
      }

      debugPrint('✓ Creating Firebase user...');
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: emailTrimmed,
        password: password,
      );

      final User? user = userCredential.user;

      if (user == null) {
        debugPrint('❌ User creation returned null');
        return {'success': false, 'message': 'Failed to create account'};
      }

      debugPrint('✓ Firebase user created: ${user.uid}');

      final avatarUrl = AvatarService.generateAvatar(usernameTrimmed);

      debugPrint('✓ Creating Firestore user document...');
      final userModel = UserModel(
        userId: user.uid,
        username: usernameTrimmed,
        email: emailTrimmed,
        avatarUrl: avatarUrl,
        createdAt: DateTime.now(),
        lastActive: DateTime.now(),
        postCount: 0,
        totalLikesReceived: 0,
        isVerified: false,
      );

      await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .set(userModel.toMap());

      debugPrint('✓ Firestore document created');

      debugPrint('✓ Sending email verification...');
      try {
        await user.sendEmailVerification();
        debugPrint('✓ Email verification sent');
      } catch (e) {
        debugPrint('⚠️ Email verification error: $e');
      }

      debugPrint('✅ SignUp successful!');
      return {
        'success': true,
        'message': 'Account created! Please verify your email',
        'user': userModel,
      };
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      return {
        'success': false,
        'message': 'Something went wrong: ${e.toString()}'
      };
    }
  }


  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      debugPrint('🔐 Login started for: ${email.trim()}');

      final emailTrimmed = email.trim();

      if (emailTrimmed.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'message': 'Please enter email and password'
        };
      }

      debugPrint('✓ Attempting Firebase sign in...');
      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: emailTrimmed,
        password: password,
      );

      final User? user = userCredential.user;

      if (user == null) {
        debugPrint('❌ Login returned null user');
        return {'success': false, 'message': 'Login failed'};
      }

      debugPrint('✓ Firebase user signed in: ${user.uid}');

      debugPrint('✓ Updating last active time...');
      try {
        await _firestore
            .collection(FirebaseCollections.users)
            .doc(user.uid)
            .update({
          'lastActive': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        debugPrint('⚠️ Last active update error: $e');
      }

      if (rememberMe) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('rememberMe', true);
        await prefs.setString('userEmail', emailTrimmed);
        debugPrint('✓ Remember me saved');
      }

      debugPrint('✓ Fetching user data...');
      final userDoc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        debugPrint('❌ User document not found');
        return {'success': false, 'message': 'User data not found'};
      }

      final userModel = UserModel.fromDocument(userDoc);

      debugPrint('✅ Login successful!');
      return {
        'success': true,
        'message': 'Welcome back, ${userModel.username}!',
        'user': userModel,
      };
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      return {'success': false, 'message': 'Failed to log in'};
    }
  }


  Future<void> logout() async {
    try {
      debugPrint('🔐 Logout started');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('rememberMe');
      await _auth.signOut();
      debugPrint('✅ Logout successful');
    } catch (e) {
      debugPrint('❌ Logout error: $e');
      throw Exception('Failed to log out');
    }
  }

  Future<Map<String, dynamic>> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;

      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        return {'success': true, 'message': 'Verification email sent'};
      }

      return {'success': false, 'message': 'Email is already verified'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to send email'};
    }
  }

  Future<Map<String, dynamic>> sendPasswordResetEmail(String email) async {
    try {
      debugPrint('🔐 Password reset started for: $email');
      await _auth.sendPasswordResetEmail(email: email.trim());
      debugPrint('✅ Password reset email sent');

      return {
        'success': true,
        'message': 'Password reset link sent to your email'
      };
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      return {'success': false, 'message': 'Failed to send email'};
    }
  }


  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;

      if (user != null && user.email != null) {
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: currentPassword,
        );

        await user.reauthenticateWithCredential(credential);
        await user.updatePassword(newPassword);

        return {'success': true, 'message': 'Password changed successfully'};
      }

      return {'success': false, 'message': 'User not found'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'message': 'Failed to change password'};
    }
  }

  Future<Map<String, dynamic>> deleteAccount(String password) async {
    try {
      debugPrint('🔐 Account deletion started');
      final user = _auth.currentUser;

      if (user == null || user.email == null) {
        return {'success': false, 'message': 'User not found'};
      }

      final String userId = user.uid;

      // Step 1: Reauthenticate user first
      debugPrint('✓ Reauthenticating user...');
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);
      debugPrint('✓ Reauthentication successful');

      // Step 2: Delete user's posts (while still authenticated)
      debugPrint('✓ Deleting user posts...');
      await _dbService.deleteAllUserPosts(userId);
      debugPrint('✓ All user posts deleted');

      // Step 3: Delete user's comments (while still authenticated)
      debugPrint('✓ Deleting user comments...');
      await _dbService.deleteAllUserComments(userId);
      debugPrint('✓ All user comments deleted');

      // Step 4: Delete mood history (while still authenticated)
      debugPrint('✓ Deleting mood history...');
      final moodSnapshot = await _firestore
          .collection(FirebaseCollections.moodHistory)
          .where('userId', isEqualTo: userId)
          .get();

      // Use batch for mood history deletion
      if (moodSnapshot.docs.isNotEmpty) {
        final WriteBatch moodBatch = _firestore.batch();
        for (var doc in moodSnapshot.docs) {
          moodBatch.delete(doc.reference);
        }
        await moodBatch.commit();
      }
      debugPrint('✓ Mood history deleted');

      // Step 5: Delete Firestore user document (while still authenticated)
      debugPrint('✓ Deleting Firestore user document...');
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .delete();
      debugPrint('✓ Firestore user document deleted');

      // Step 6: Delete Firebase Auth user LAST
      debugPrint('✓ Deleting Firebase Auth user...');
      await user.delete();
      debugPrint('✓ Firebase Auth user deleted');

      // Step 7: Clear local preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('rememberMe');
      await prefs.remove('userEmail');

      debugPrint('✅ Account deleted successfully!');
      return {
        'success': true,
        'message': 'Your account has been deleted permanently'
      };
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException: ${e.code} - ${e.message}');
      return {'success': false, 'message': _getAuthErrorMessage(e.code)};
    } catch (e) {
      debugPrint('❌ Error deleting account: $e');
      return {'success': false, 'message': 'Failed to delete account: ${e.toString()}'};
    }
  }

  Future<UserModel?> getUserData(String userId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .get();

      if (doc.exists) {
        return UserModel.fromDocument(doc);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error fetching user data: $e');
      return null;
    }
  }

  Future<bool> updateUserData(
    String userId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(userId)
          .update(data);
      return true;
    } catch (e) {
      debugPrint('❌ Error updating user data: $e');
      return false;
    }
  }

  Future<bool> _checkUsernameExists(String username) async {
    try {
      final query = await _firestore
          .collection(FirebaseCollections.users)
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      debugPrint('❌ Error checking username: $e');
      return false;
    }
  }

  Future<bool> _checkEmailExists(String email) async {
    try {
      final query = await _firestore
          .collection(FirebaseCollections.users)
          .where('email', isEqualTo: email.toLowerCase())
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      debugPrint('❌ Error checking email: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> getRememberMeData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rememberMe = prefs.getBool('rememberMe') ?? false;
      final email = prefs.getString('userEmail') ?? '';

      return {'rememberMe': rememberMe, 'email': email};
    } catch (e) {
      return {'rememberMe': false, 'email': ''};
    }
  }


  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'operation-not-allowed':
        return 'This operation is not allowed';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      case 'invalid-credential':
        return 'Invalid email or password';
      default:
        return 'Something went wrong. Please try again';
    }
  }
}