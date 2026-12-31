import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:volenta_community_connect/app.dart';
import 'package:volenta_community_connect/models/user_role.dart';
import 'package:volenta_community_connect/screens/login_screen.dart';
import 'package:volenta_community_connect/screens/register_screen.dart';
import 'package:volenta_community_connect/services/auth_service.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService();

  String? _email;
  String? _name;

  @override
  String? get currentEmail => _email;

  @override
  String? get currentDisplayName => _name;

  @override
  bool get isSignedIn => _email != null;

  @override
  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _name = name;
    _email = email;
    return AuthResult(
      success: true,
      message: 'Account created successfully! Welcome to Volenta.',
      email: email,
      displayName: name,
    );
  }

  @override
  Future<AuthResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _email = email;
    return AuthResult(
      success: true,
      message: 'Signed in successfully!',
      email: email,
      displayName: 'Aarav Sharma',
    );
  }

  @override
  Future<AuthResult> sendPasswordReset({required String email}) async {
    return AuthResult(
      success: true,
      message: 'Password reset link sent to $email.',
    );
  }

  @override
  Future<AuthResult> logout() async {
    _email = null;
    _name = null;
    return const AuthResult(
      success: true,
      message: 'You have been signed out.',
    );
  }
}

void main() {
  testWidgets('Splash navigates through 3-step onboarding to Login', (tester) async {
    await tester.pumpWidget(VolentaApp(authService: _FakeAuthService()));

    expect(find.text('Volenta'), findsOneWidget);
    expect(find.text('Community Connect'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Volunteer Opportunities'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Community Connections'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Helping People'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('Login navigates to role dashboard and enforces RBAC permissions',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('NGO'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'ngo@volenta.org');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('NGO Dashboard'), findsOneWidget);
    expect(find.text('Manage Drives'), findsOneWidget);
    expect(find.text('Verify NGOs'), findsNothing);
  });

  testWidgets('Student role hides restricted create-post action via RoleGuard',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Student'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'student@volenta.org');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Student Dashboard'), findsOneWidget);
    expect(find.text('Create Post'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Community Feed'));
    await tester.pumpAndSettle();

    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('New Post'), findsNothing);
  });

  test('RoleAccessControl enforces permissions across all four roles', () {
    expect(RoleAccessControl.hasPermission(UserRole.volunteer, AppPermission.createPost), isTrue);
    expect(RoleAccessControl.hasPermission(UserRole.student, AppPermission.createPost), isFalse);
    expect(RoleAccessControl.hasPermission(UserRole.ngo, AppPermission.manageEvents), isTrue);
    expect(
      RoleAccessControl.hasPermission(UserRole.ngo, AppPermission.verifyOrganizations),
      isFalse,
    );
    expect(
      RoleAccessControl.hasPermission(UserRole.admin, AppPermission.verifyOrganizations),
      isTrue,
    );
  });

  testWidgets('Register validates confirm password and Profile logs out', (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const RegisterScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Aarav Sharma');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin@volenta.org');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tester.enterText(find.byType(TextFormField).at(3), 'different');
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(3), 'secret123');
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Verify NGOs'), findsAtLeastNWidgets(1));

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Community Feed'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('admin@volenta.org'), findsOneWidget);

    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
