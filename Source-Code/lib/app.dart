import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_constants.dart';
import 'models/user_role.dart';
import 'providers/auth_provider.dart';
import 'providers/community_provider.dart';
import 'routes/app_routes.dart';
import 'screens/explore_opportunities_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/my_activities_screen.dart';
import 'screens/ngo_dashboard_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/role_dashboards.dart';
import 'screens/splash_screen.dart';
import 'screens/volunteer_dashboard_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

/// Root widget for Volenta - Community Connect.
class VolentaApp extends StatelessWidget {
  const VolentaApp({
    super.key,
    this.home,
    this.authService,
  });

  /// Optional override used in tests to start directly at a specific screen.
  final Widget? home;

  /// Optional [AuthService] override for dependency injection in tests.
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService: authService),
        ),
        ChangeNotifierProvider<CommunityProvider>(
          create: (_) => CommunityProvider()..loadSavedState(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appFullTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: home ?? const SplashScreen(),
      ),
    );
  }
}

/// Main 5-tab bottom-navigation shell: Home, Explore, My Activities, Notifications, Profile.
class VolentaShell extends StatefulWidget {
  const VolentaShell({
    super.key,
    this.initialTab = 0,
  });

  final int initialTab;

  @override
  State<VolentaShell> createState() => _VolentaShellState();
}

class _VolentaShellState extends State<VolentaShell> {
  late int _selectedIndex = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final unreadCount = context.watch<CommunityProvider>().unreadNotificationsCount;

    final Widget homeScreen;
    if (auth.role == UserRole.volunteer) {
      homeScreen = const VolunteerDashboardScreen(key: ValueKey<int>(0));
    } else if (auth.role == UserRole.ngo) {
      homeScreen = const NgoDashboardScreen(key: ValueKey<int>(0));
    } else if (auth.role == UserRole.admin) {
      homeScreen = const AdminDashboardScreen(key: ValueKey<int>(0));
    } else {
      homeScreen = RoleDashboardScreen(
        key: const ValueKey<int>(0),
        targetRole: auth.role,
      );
    }

    final pages = <Widget>[
      homeScreen,
      const ExploreOpportunitiesScreen(key: ValueKey<int>(1)),
      const MyActivitiesScreen(key: ValueKey<int>(2)),
      const NotificationsScreen(key: ValueKey<int>(3)),
      const ProfileScreen(key: ValueKey<int>(4)),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: AppConstants.animDuration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: <NavigationDestination>[
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          const NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'My Activities',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Notifications',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
