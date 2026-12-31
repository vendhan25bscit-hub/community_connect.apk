import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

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

/// Wraps [FirebaseAuth] for email registration, login, password reset, and logout.
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;

  FirebaseAuth? get _auth {
    if (_firebaseAuth != null) return _firebaseAuth;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance;
  }

  String? get currentEmail => _auth?.currentUser?.email;
  String? get currentDisplayName => _auth?.currentUser?.displayName;
  bool get isSignedIn => _auth?.currentUser != null;

  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      return const AuthResult(
        success: false,
        message: 'Firebase is not configured yet. Add google-services.json to enable auth.',
      );
    }

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      return AuthResult(
        success: true,
        message: 'Account created successfully! Welcome to Volenta.',
        email: credential.user?.email ?? email.trim(),
        displayName: name.trim(),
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
    final auth = _auth;
    if (auth == null) {
      return const AuthResult(
        success: false,
        message: 'Firebase is not configured yet. Add google-services.json to enable auth.',
      );
    }

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult(
        success: true,
        message: 'Signed in successfully!',
        email: credential.user?.email ?? email.trim(),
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
    final auth = _auth;
    if (auth == null) {
      return const AuthResult(
        success: false,
        message: 'Firebase is not configured yet. Add google-services.json to enable auth.',
      );
    }

    try {
      await auth.sendPasswordResetEmail(email: email.trim());
      return AuthResult(
        success: true,
        message: 'Password reset link sent to ${email.trim()}.',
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
      return const AuthResult(success: true, message: 'Signed out.');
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
