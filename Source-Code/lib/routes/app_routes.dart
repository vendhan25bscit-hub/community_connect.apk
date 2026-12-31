import 'package:flutter/material.dart';

import '../app.dart';
import '../models/user_role.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/create_post_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/events_screen.dart';
import '../screens/login_screen.dart';
import '../screens/ngo_dashboard_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/register_screen.dart';
import '../screens/role_dashboards.dart';
import '../screens/splash_screen.dart';
import '../screens/volunteer_dashboard_screen.dart';

/// Named route definitions for Volenta navigation, including role dashboards.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String shell = '/home';
  static const String createPost = '/create-post';
  static const String editProfile = '/edit-profile';
  static const String events = '/events';
  static const String chat = '/chat';

  static const String volunteerDashboard = '/dashboard/volunteer';
  static const String studentDashboard = '/dashboard/student';
  static const String ngoDashboard = '/dashboard/ngo';
  static const String adminDashboard = '/dashboard/admin';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case onboarding:
        return MaterialPageRoute<void>(
          builder: (_) => const OnboardingScreen(),
          settings: settings,
        );
      case login:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case register:
        return MaterialPageRoute<void>(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case shell:
        return MaterialPageRoute<void>(
          builder: (_) => const VolentaShell(),
          settings: settings,
        );
      case createPost:
        return MaterialPageRoute<void>(
          builder: (_) => const CreatePostScreen(),
          settings: settings,
        );
      case editProfile:
        return MaterialPageRoute<void>(
          builder: (_) => const EditProfileScreen(),
          settings: settings,
        );
      case events:
        return MaterialPageRoute<void>(
          builder: (_) => const EventsScreen(),
          settings: settings,
        );
      case chat:
        return MaterialPageRoute<void>(
          builder: (_) => const ChatThreadsScreen(),
          settings: settings,
        );
      case volunteerDashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const VolunteerDashboardScreen(),
          settings: settings,
        );
      case studentDashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const RoleDashboardScreen(targetRole: UserRole.student),
          settings: settings,
        );
      case ngoDashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const NgoDashboardScreen(),
          settings: settings,
        );
      case adminDashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const AdminDashboardScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const VolentaShell(),
          settings: settings,
        );
    }
  }
}
