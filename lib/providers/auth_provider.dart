import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus {
  uninitialized,
  authenticated,
  unauthenticated,
  loading,
}

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _rememberMe = false;

  // Getters
  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  AuthProvider() {
    _initializeAuth();
  }
  Future<void> _initializeAuth() async {
    try {
      final rememberData = await _authService.getRememberMeData();
      _rememberMe = rememberData['rememberMe'];
      _authService.authStateChanges.listen(_onAuthStateChanged);
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
      _currentUser = null;
    } else {
      _currentUser = await _authService.getUserData(firebaseUser.uid);
      _status = AuthStatus.authenticated;
    }
    notifyListeners();
  }


  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _authService.signUp(
        email: email,
        password: password,
        username: username,
      );

      if (result['success']) {
        _currentUser = result['user'];
        _status = AuthStatus.authenticated;
        _setLoading(false);
        return true;
      } else {
        _setError(result['message']);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Something went wrong: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }


  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _authService.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );

      if (result['success']) {
        _currentUser = result['user'];
        _rememberMe = rememberMe;
        _status = AuthStatus.authenticated;
        _setLoading(false);
        return true;
      } else {
        _setError(result['message']);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Something went wrong: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  
  Future<void> logout() async {
    try {
      _setLoading(true);
      await _authService.logout();
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _rememberMe = false;
      _setLoading(false);
    } catch (e) {
      _setError('Failed to log out');
      _setLoading(false);
    }
  }


  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _authService.sendPasswordResetEmail(email);

      if (result['success']) {
        _setLoading(false);
        return true;
      } else {
        _setError(result['message']);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to send email');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendEmailVerification() async {
    try {
      final result = await _authService.sendEmailVerification();

      if (!result['success']) {
        _setError(result['message']);
      }

      return result['success'];
    } catch (e) {
      _setError('Failed to send verification email');
      return false;
    }
  }

  Future<bool> updateUserData(Map<String, dynamic> data) async {
    try {
      if (_currentUser == null) return false;

      final success = await _authService.updateUserData(
        _currentUser!.userId,
        data,
      );

      if (success) {
        _currentUser = await _authService.getUserData(_currentUser!.userId);
        notifyListeners();
      }

      return success;
    } catch (e) {
      return false;
    }
  }


  Future<bool> deleteAccount(String password) async {
    try {
      _setLoading(true);
      _clearError();

      final result = await _authService.deleteAccount(password);

      if (result['success']) {
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
        _rememberMe = false;
        _setLoading(false);
        return true;
      } else {
        _setError(result['message']);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete account');
      _setLoading(false);
      return false;
    }
  }

  Future<void> refreshUserData() async {
    try {
      if (_currentUser != null) {
        _currentUser = await _authService.getUserData(_currentUser!.userId);
        notifyListeners();
      }
    } catch (e) {
      // Silent fail
    }
  }

  void _setLoading(bool loading) {
    if (loading) {
      _status = AuthStatus.loading;
    }
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }
}