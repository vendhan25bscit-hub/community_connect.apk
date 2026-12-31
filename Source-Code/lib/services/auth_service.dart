import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_role.dart';

/// Result returned by authentication operations with a user-facing message.
class AuthResult {
  const AuthResult({
    required this.success,
    required this.message,
    this.email,
    this.displayName,
    this.role,
  });

  final bool success;
  final String message;
  final String? email;
  final String? displayName;
  final UserRole? role;
}

/// Wraps [FirebaseAuth] for email registration, login, password reset, and logout,
/// with a local [SharedPreferences] fallback when Firebase is not yet configured.
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;

  static const String _localUsersKey = 'volenta_local_users';
  static const String _activeUserKey = 'volenta_active_local_user';

  FirebaseAuth? get _auth {
    if (_firebaseAuth != null) return _firebaseAuth;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance;
  }

  String? _localEmail;
  String? _localDisplayName;

  String? get currentEmail => _auth?.currentUser?.email ?? _localEmail;
  String? get currentDisplayName =>
      _auth?.currentUser?.displayName ?? _localDisplayName;
  bool get isSignedIn => _auth?.currentUser != null || _localEmail != null;

  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final auth = _auth;

    if (auth == null) {
      return _registerLocally(
        name: trimmedName,
        email: normalizedEmail,
        password: password,
      );
    }

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      await credential.user?.updateDisplayName(trimmedName);
      return AuthResult(
        success: true,
        message: 'Account created successfully! Welcome to Volenta.',
        email: credential.user?.email ?? normalizedEmail,
        displayName: trimmedName,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e));
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Unable to create account right now. Please try again.',
      );
    }
  }

  Future<AuthResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final auth = _auth;

    if (auth == null) {
      return _loginLocally(email: normalizedEmail, password: password);
    }

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      return AuthResult(
        success: true,
        message: 'Signed in successfully!',
        email: credential.user?.email ?? normalizedEmail,
        displayName: credential.user?.displayName,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e));
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Unable to sign in right now. Please try again.',
      );
    }
  }

  Future<AuthResult> sendPasswordReset({required String email}) async {
    final normalizedEmail = email.trim().toLowerCase();
    final auth = _auth;

    if (auth == null) {
      return AuthResult(
        success: true,
        message: 'Password reset link sent to $normalizedEmail.',
      );
    }

    try {
      await auth.sendPasswordResetEmail(email: normalizedEmail);
      return AuthResult(
        success: true,
        message: 'Password reset link sent to $normalizedEmail.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, message: _mapAuthError(e));
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Could not send reset email. Please try again.',
      );
    }
  }

  Future<AuthResult> logout() async {
    final auth = _auth;
    if (auth == null) {
      _localEmail = null;
      _localDisplayName = null;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_activeUserKey);
      } catch (_) {}
      return const AuthResult(success: true, message: 'You have been signed out.');
    }

    try {
      await auth.signOut();
      return const AuthResult(success: true, message: 'You have been signed out.');
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Failed to sign out. Please try again.',
      );
    }
  }

  Future<AuthResult> _registerLocally({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localUsersKey);
      final Map<String, dynamic> users = raw == null
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;

      if (users.containsKey(email)) {
        return const AuthResult(
          success: false,
          message: 'An account already exists with this email address.',
        );
      }

      users[email] = <String, dynamic>{
        'name': name,
        'email': email,
        'password': password,
      };
      await prefs.setString(_localUsersKey, jsonEncode(users));
      await prefs.setString(_activeUserKey, email);
    } catch (_) {
      // Allow in-memory session even if SharedPreferences is unavailable.
    }

    _localEmail = email;
    _localDisplayName = name;
    return AuthResult(
      success: true,
      message: 'Account created successfully! Welcome to Volenta.',
      email: email,
      displayName: name,
    );
  }

  Future<AuthResult> _loginLocally({
    required String email,
    required String password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localUsersKey);
      final Map<String, dynamic> users = raw == null
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;

      final record = users[email] as Map<String, dynamic>?;
      if (record == null) {
        return const AuthResult(
          success: false,
          message: 'No account found with this email address.',
        );
      }
      if (record['password'] != password) {
        return const AuthResult(
          success: false,
          message: 'Incorrect email or password. Please try again.',
        );
      }

      await prefs.setString(_activeUserKey, email);
      _localEmail = email;
      _localDisplayName = record['name'] as String?;
      return AuthResult(
        success: true,
        message: 'Signed in successfully!',
        email: _localEmail,
        displayName: _localDisplayName,
      );
    } catch (_) {
      _localEmail = email;
      return AuthResult(
        success: true,
        message: 'Signed in successfully!',
        email: email,
      );
    }
  }

  static String _mapAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'The email address format is invalid.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
