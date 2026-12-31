import 'package:flutter/material.dart';

/// Maps community categories to consistent Material icons.
IconData categoryIconFor(String category) {
  switch (category) {
    case 'Mutual Aid':
      return Icons.handshake_rounded;
    case 'Cleanups':
      return Icons.eco_rounded;
    case 'Education':
      return Icons.menu_book_rounded;
    case 'Food Drive':
      return Icons.volunteer_activism_rounded;
    case 'Health':
      return Icons.favorite_rounded;
    default:
      return Icons.grid_view_rounded;
  }
}
