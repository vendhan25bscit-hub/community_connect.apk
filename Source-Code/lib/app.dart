import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/community_provider.dart';
import 'routes/app_routes.dart';
import 'screens/events_screen.dart';
import 'screens/home_feed_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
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

/// Main bottom-navigation shell hosting Feed, Events, and Profile screens.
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

  static const List<Widget> _pages = <Widget>[
    HomeFeedScreen(key: ValueKey<int>(0)),
    EventsScreen(key: ValueKey<int>(1)),
    ProfileScreen(key: ValueKey<int>(2)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: AppConstants.animDuration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
