import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_constants.dart';
import 'providers/community_provider.dart';
import 'routes/app_routes.dart';
import 'screens/events_screen.dart';
import 'screens/home_feed_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';

/// Root widget for Volenta - Community Connect.
class VolentaApp extends StatelessWidget {
  const VolentaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CommunityProvider>(
      create: (_) => CommunityProvider()..loadSavedState(),
      child: MaterialApp(
        title: AppConstants.appFullTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const _VolentaShell(),
      ),
    );
  }
}

class _VolentaShell extends StatefulWidget {
  const _VolentaShell();

  @override
  State<_VolentaShell> createState() => _VolentaShellState();
}

class _VolentaShellState extends State<_VolentaShell> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    HomeFeedScreen(),
    EventsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
