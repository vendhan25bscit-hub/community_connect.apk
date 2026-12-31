import 'package:flutter/foundation.dart';

import '../models/user_role.dart';
import '../services/auth_service.dart';

/// State container for Firebase Authentication, active [UserRole], and RBAC checks.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _userEmail = _authService.currentEmail;
    _userName = _authService.currentDisplayName;
    _isAuthenticated = _authService.isSignedIn;
  }

  final AuthService _authService;

  bool _isLoading = false;
  bool _isAuthenticated = false;
  UserRole _role = UserRole.volunteer;
  String? _errorMessage;
  String? _successMessage;
  String? _userEmail;
  String? _userName;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  UserRole get role => _role;
  String get dashboardRoute => _role.dashboardRoute;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get userEmail => _userEmail;
  String? get userName => _userName;

  bool hasPermission(AppPermission permission) {
    return RoleAccessControl.hasPermission(_role, permission);
  }

  void clearMessages() {
    if (_errorMessage == null && _successMessage == null) return;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.volunteer,
  }) async {
    _startRequest();
    final result = await _authService.registerWithEmail(
      name: name,
      email: email,
      password: password,
    );
    _finishRequest(result, selectedRole: result.role ?? role);
    return result.success;
  }

  Future<bool> login({
    required String email,
    required String password,
    UserRole role = UserRole.volunteer,
  }) async {
    _startRequest();
    final result = await _authService.loginWithEmail(
      email: email,
      password: password,
    );
    _finishRequest(result, selectedRole: result.role ?? role);
    return result.success;
  }

  Future<bool> sendPasswordReset({required String email}) async {
    _startRequest();
    final result = await _authService.sendPasswordReset(email: email);
    _isLoading = false;
    if (result.success) {
      _successMessage = result.message;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
      _successMessage = null;
    }
    notifyListeners();
    return result.success;
  }

  Future<bool> logout() async {
    _startRequest();
    final result = await _authService.logout();
    _isLoading = false;
    if (result.success) {
      _isAuthenticated = false;
      _role = UserRole.volunteer;
      _userEmail = null;
      _userName = null;
      _successMessage = result.message;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
      _successMessage = null;
    }
    notifyListeners();
    return result.success;
  }

  void _startRequest() {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _finishRequest(AuthResult result, {required UserRole selectedRole}) {
    _isLoading = false;
    if (result.success) {
      _isAuthenticated = true;
      _role = selectedRole;
      _userEmail = result.email;
      _userName = result.displayName;
      _successMessage = result.message;
      _errorMessage = null;
    } else {
      _errorMessage = result.message;
      _successMessage = null;
    }
    notifyListeners();
  }
}
