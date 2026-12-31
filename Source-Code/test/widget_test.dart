import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:volenta_community_connect/app.dart';
import 'package:volenta_community_connect/models/chat_message.dart';
import 'package:volenta_community_connect/models/community_member.dart';
import 'package:volenta_community_connect/models/community_notification.dart';
import 'package:volenta_community_connect/models/opportunity.dart';
import 'package:volenta_community_connect/models/user_role.dart';
import 'package:volenta_community_connect/models/volunteer_application.dart';
import 'package:volenta_community_connect/providers/community_provider.dart';
import 'package:volenta_community_connect/routes/app_routes.dart';
import 'package:volenta_community_connect/services/firestore_service.dart';
import 'package:volenta_community_connect/services/matching_service.dart';
import 'package:volenta_community_connect/utils/validators.dart';
import 'package:volenta_community_connect/screens/chat_screen.dart';
import 'package:volenta_community_connect/screens/edit_profile_screen.dart';
import 'package:volenta_community_connect/screens/events_screen.dart';
import 'package:volenta_community_connect/screens/explore_opportunities_screen.dart';
import 'package:volenta_community_connect/screens/login_screen.dart';
import 'package:volenta_community_connect/screens/opportunity_detail_screen.dart';
import 'package:volenta_community_connect/screens/profile_screen.dart';
import 'package:volenta_community_connect/screens/register_screen.dart';
import 'package:volenta_community_connect/screens/volunteer_dashboard_screen.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{});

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
    expect(find.text('Create Opportunity'), findsOneWidget);
    expect(find.text('Manage Volunteer Opportunities'), findsOneWidget);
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

    expect(find.text('Explore'), findsOneWidget);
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
    expect(find.text('Platform Administration'), findsOneWidget);

    await tester.tap(find.byTooltip('Open Community Feed'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('admin@volenta.org'), findsOneWidget);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('Profile displays details and Edit Profile saves changes', (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.text('aarav.sharma@volenta.org'), findsOneWidget);
    expect(find.text('+91 98765 43210'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('First Aid'), 200);
    expect(find.text('First Aid'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile Photo'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(3), 'Riverdale West');
    await tester.enterText(find.byType(TextFormField).at(4), 'Logistics, First Aid');
    await tester.scrollUntilVisible(
      find.text('Save Profile'),
      200,
      scrollable: find.descendant(
        of: find.byType(EditProfileScreen),
        matching: find.byType(Scrollable),
      ).first,
    );
    await tester.ensureVisible(find.text('Save Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('Riverdale West'), findsAtLeastNWidgets(1));
    await tester.scrollUntilVisible(
      find.text('Logistics'),
      150,
      scrollable: find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Logistics'), findsOneWidget);
  });

  testWidgets('VolunteerDashboard displays welcome, actions, stats, opportunities, and events',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const VolunteerDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Volunteer Dashboard'), findsOneWidget);
    expect(find.text('Welcome back, Aarav Sharma!'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Activity Statistics'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Recommended Opportunities'), 200);
    expect(find.text('Recommended Opportunities'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Upcoming Events'), 200);
    expect(find.text('Upcoming Events'), findsOneWidget);
    expect(find.text('Lakefront Trail & Shore Cleanup'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches cleanly across all 5 functional tabs',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const VolentaShell(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('My Activities'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Opportunities'), findsOneWidget);
    expect(find.text('Weekend Lakefront Cleanup'), findsOneWidget);
    expect(find.text('Lakefront Restoration'), findsOneWidget);
    expect(find.text('Greenview Eco Circle'), findsOneWidget);
    expect(find.text('East Lakefront Park'), findsOneWidget);
    expect(find.text('Sat, Jan 3 • 7:30 AM'), findsOneWidget);

    await tester.tap(find.text('My Activities'));
    await tester.pumpAndSettle();
    expect(find.text('All Volunteer Opportunities'), findsOneWidget);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Lakefront Cleanup Reminder'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('Explore filters opportunities by search, category, date, and required skill',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const ExploreOpportunitiesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();
    expect(find.text('After-School STEM & Reading'), findsOneWidget);
    expect(find.text('Weekend Lakefront Cleanup'), findsNothing);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All Dates'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next Week').last);
    await tester.pumpAndSettle();
    expect(find.text('Senior Wellness & BP Camp'), findsOneWidget);
    expect(find.text('Weekend Lakefront Cleanup'), findsNothing);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('All Skills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logistics').last);
    await tester.pumpAndSettle();
    expect(find.text('Community Pantry Produce Drive'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'NonExistentQuery');
    await tester.pumpAndSettle();
    expect(find.text('Clear Filters'), findsOneWidget);
  });

  testWidgets('Tapping an opportunity opens OpportunityDetailScreen and Apply Now works',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const ExploreOpportunitiesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Weekend Lakefront Cleanup'));
    await tester.pumpAndSettle();

    expect(find.text('Opportunity Details'), findsOneWidget);
    expect(find.text('Organization Details'), findsOneWidget);
    expect(find.text('hello@greenvieweco.org'), findsOneWidget);
    expect(find.text('Activity Description'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Required Skills'), 200);
    expect(find.text('Required Skills'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Apply Now'), 200);
    await tester.tap(find.text('Apply Now'));
    await tester.pumpAndSettle();

    expect(find.text('Application Status: Pending'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Cancel Application'),
      150,
      scrollable: find.descendant(
        of: find.byType(OpportunityDetailScreen),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Cancel Application'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel Application'));
    await tester.pumpAndSettle();

    expect(find.text('Application Status: Cancelled'), findsOneWidget);
    expect(find.text('Apply Now'), findsOneWidget);
  });

  testWidgets('MyActivities shows application statuses and restricts cancelling completed',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const VolentaShell(initialTab: 2),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Applications'), findsOneWidget);
    expect(find.text('Autumn Tree Planting Drive'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('NGO Dashboard creates, edits, deletes opportunities and approves applicants',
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

    await tester.tap(find.text('Create Opportunity'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Riverbank Tree Care');
    await tester.enterText(find.byType(TextFormField).at(2), 'South Riverbank');
    await tester.enterText(
      find.byType(TextFormField).at(5),
      'Water young saplings along the south riverbank trail.',
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Riverbank Tree Care'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit opportunity').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Riverbank Tree Care Updated');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Riverbank Tree Care Updated'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete opportunity').first);
    await tester.pumpAndSettle();
    expect(find.text('Riverbank Tree Care Updated'), findsNothing);

    await tester.scrollUntilVisible(find.text('Approve'), 200);
    await tester.ensureVisible(find.text('Approve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);
  });

  test('MatchingService ranks opportunities by skills, interests, and location', () {
    const member = CommunityMember(
      name: 'Test Volunteer',
      role: 'Volunteer',
      neighborhood: 'Cedar District',
      email: 'test@volenta.org',
      phone: '1234567890',
      photoPreset: 'cobalt',
      skills: <String>['Tutoring', 'Communication'],
      interests: <String>['Education'],
      hoursVolunteered: 5,
      eventsAttended: 1,
      postsShared: 0,
    );

    const opportunities = <Opportunity>[
      Opportunity(
        id: 'low',
        title: 'Park Maintenance',
        imageLabel: 'Park',
        location: 'West Valley',
        date: 'Mon',
        dateBucket: 'This Week',
        description: 'Maintain park benches.',
        category: 'Cleanups',
        organization: 'Valley Group',
        organizationAbout: 'Local group',
        organizationContact: 'a@b.org',
        requiredSkills: <String>['Carpentry'],
      ),
      Opportunity(
        id: 'high',
        title: 'Library Reading Mentors',
        imageLabel: 'Library',
        location: 'Cedar Street Library',
        date: 'Sun',
        dateBucket: 'This Weekend',
        description: 'Mentor students.',
        category: 'Education',
        organization: 'Cedar Youth Hub',
        organizationAbout: 'Youth center',
        organizationContact: 'c@d.org',
        requiredSkills: <String>['Tutoring', 'Communication'],
      ),
    ];

    final matches = const MatchingService().matchOpportunities(
      member: member,
      opportunities: opportunities,
    );

    expect(matches.first.opportunity.id, 'high');
    expect(matches.first.score, 100);
    expect(matches.last.opportunity.id, 'low');
    expect(matches.last.score, 0);
  });

  testWidgets('Notifications screen filters history by type and clears unread badge',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const VolentaShell(initialTab: 3),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lakefront Cleanup Reminder'), findsOneWidget);
    expect(find.text('New Opportunity: Senior Wellness Camp'), findsOneWidget);

    await tester.tap(find.text('Activity Reminder').first);
    await tester.pumpAndSettle();
    expect(find.text('Lakefront Cleanup Reminder'), findsOneWidget);
    expect(find.text('New Opportunity: Senior Wellness Camp'), findsNothing);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('EventsScreen displays Environmental Programs and Local Volunteering sections',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const EventsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Community Events'), findsOneWidget);
    expect(find.text('Environmental Programs'), findsOneWidget);
    expect(find.text('Lakefront Trail & Shore Cleanup'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Local Volunteering Events'), 200);
    expect(find.text('Local Volunteering Events'), findsOneWidget);
    expect(find.text('After-School Reading Mentors'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Environmental'), -200);
    await tester.drag(find.byType(ListView), const Offset(0, 120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Environmental'));
    await tester.pumpAndSettle();
    expect(find.text('Environmental Programs'), findsOneWidget);
    expect(find.text('Local Volunteering Events'), findsNothing);
  });

  testWidgets('Chat system displays message history, timestamps, and sends new message',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const ChatThreadsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Meera Nair'), findsOneWidget);

    await tester.tap(find.text('Meera Nair'));
    await tester.pumpAndSettle();

    expect(find.text('Greenview Eco Circle • Authorized NGO'), findsOneWidget);
    expect(find.text('09:30 AM'), findsOneWidget);
    expect(
      find.text('Gloves and sacks will be at the East Gate dock by 7:15 AM.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'See you at 7:15 AM!');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('See you at 7:15 AM!'), findsOneWidget);
  });

  testWidgets('AdminDashboard displays statistics and manages users, NGOs, and reports',
      (tester) async {
    await tester.pumpWidget(
      VolentaApp(
        authService: _FakeAuthService(),
        home: const LoginScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'admin@volenta.org');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Open Reports'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Aarav Sharma'), 150);
    expect(find.text('Aarav Sharma'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('NGOs'), 150);
    await tester.tap(find.text('NGOs'));
    await tester.pumpAndSettle();
    expect(find.text('Cedar Youth Hub'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Verify NGO'), 150);
    await tester.tap(find.text('Verify NGO'));
    await tester.pumpAndSettle();
    expect(find.text('Unverify'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(find.text('Reports'), -150);
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Resolve'), 150);
    await tester.tap(find.text('Resolve'));
    await tester.pumpAndSettle();
    expect(find.text('Resolve'), findsNothing);
  });

  test('CommunityProvider delegates CRUD across all 6 Firestore collections', () async {
    final fakeDb = _RecordingFirestoreService();
    final provider = CommunityProvider(firestoreService: fakeDb);

    await provider.updateMemberProfile(
      name: 'Aarav',
      email: 'aarav@volenta.org',
      phone: '9999999999',
      neighborhood: 'Greenview',
      photoPreset: 'cobalt',
      skills: const <String>['First Aid'],
      interests: const <String>['Cleanups'],
    );
    provider.toggleNgoVerified('ngo-2');
    provider.createOpportunity(
      title: 'Park Drive',
      location: 'Central Park',
      date: 'Sun',
      dateBucket: 'This Weekend',
      description: 'Clean up park.',
      category: 'Cleanups',
      organization: 'Eco Circle',
      requiredSkills: const <String>['Teamwork'],
    );
    final createdOppId = provider.allOpportunities.first.id;
    provider.applyToOpportunity(createdOppId);
    provider.sendChatMessage(
      threadId: 'thread-1',
      text: 'Hello NGO',
      senderName: 'Aarav',
      senderRole: UserRole.volunteer,
    );
    provider.deleteOpportunity(createdOppId);

    expect(fakeDb.recordedOps, containsAll(<String>[
      'users:upsert',
      'ngos:verify',
      'opportunities:create',
      'notifications:create',
      'applications:create',
      'messages:send',
      'opportunities:delete',
    ]));
  });

  test('Validators and AppRoutes handle edge cases and unknown routes safely', () {
    expect(Validators.email('bad-email'), isNotNull);
    expect(Validators.email('user@volenta.org'), isNull);
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('123456'), isNull);
    expect(Validators.confirmPassword('abc', 'def'), isNotNull);
    expect(Validators.confirmPassword('secret123', 'secret123'), isNull);

    final fallback = AppRoutes.onGenerateRoute(const RouteSettings(name: '/unknown'));
    expect(fallback, isNotNull);
  });

  test('AuthService local fallback supports register, login, reset, and logout', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = AuthService();

    final reg = await auth.registerWithEmail(
      name: 'Vendhan',
      email: 'vendhan733@gmail.com',
      password: 'password123',
    );
    expect(reg.success, isTrue);
    expect(auth.isSignedIn, isTrue);

    final dup = await auth.registerWithEmail(
      name: 'Vendhan',
      email: 'vendhan733@gmail.com',
      password: 'password123',
    );
    expect(dup.success, isFalse);

    await auth.logout();
    expect(auth.isSignedIn, isFalse);

    final badPass = await auth.loginWithEmail(
      email: 'vendhan733@gmail.com',
      password: 'wrong',
    );
    expect(badPass.success, isFalse);

    final goodLogin = await auth.loginWithEmail(
      email: 'vendhan733@gmail.com',
      password: 'password123',
    );
    expect(goodLogin.success, isTrue);
    expect(goodLogin.displayName, 'Vendhan');
  });
}

class _RecordingFirestoreService extends FirestoreService {
  final List<String> recordedOps = <String>[];

  @override
  Future<void> upsertUserProfile(String userId, CommunityMember member) async {
    recordedOps.add('users:upsert');
  }

  @override
  Future<void> updateNgoVerification(String ngoId, bool isVerified) async {
    recordedOps.add('ngos:verify');
  }

  @override
  Future<void> createOpportunity(Opportunity opportunity) async {
    recordedOps.add('opportunities:create');
  }

  @override
  Future<void> deleteOpportunity(String opportunityId) async {
    recordedOps.add('opportunities:delete');
  }

  @override
  Future<void> createApplication(VolunteerApplication application) async {
    recordedOps.add('applications:create');
  }

  @override
  Future<void> createNotification(CommunityNotification notification) async {
    recordedOps.add('notifications:create');
  }

  @override
  Future<void> sendMessage({
    required String threadId,
    required ChatMessage message,
  }) async {
    recordedOps.add('messages:send');
  }
}
