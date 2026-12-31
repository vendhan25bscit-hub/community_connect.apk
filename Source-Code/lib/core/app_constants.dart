/// Application-wide constants and category definitions for Volenta.
abstract final class AppConstants {
  static const String appName = 'Volenta';
  static const String appFullTitle = 'Volenta - Community Connect';
  static const String tagline = 'Connect locally. Volunteer together.';

  static const List<String> categories = <String>[
    'All',
    'Mutual Aid',
    'Cleanups',
    'Education',
    'Food Drive',
    'Health',
  ];

  static const double pagePadding = 16.0;
  static const double maxContentWidth = 720.0;
  static const double cardRadius = 22.0;
  static const Duration animDuration = Duration(milliseconds: 250);
}
