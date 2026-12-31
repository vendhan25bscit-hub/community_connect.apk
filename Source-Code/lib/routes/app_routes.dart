import 'package:flutter/material.dart';

import '../screens/create_post_screen.dart';

/// Named route definitions for Volenta navigation.
abstract final class AppRoutes {
  static const String home = '/';
  static const String createPost = '/create-post';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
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
