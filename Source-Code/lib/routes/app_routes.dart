import 'package:flutter/material.dart';

import '../app.dart';
import '../screens/create_post_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/splash_screen.dart';

/// Named route definitions for Volenta navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String shell = '/home';
  static const String createPost = '/create-post';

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
      default:
        return null;
    }
  }
}
