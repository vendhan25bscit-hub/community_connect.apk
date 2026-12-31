import 'package:flutter/material.dart';

/// Displays inline authentication error or success feedback.
class AuthMessageBanner extends StatelessWidget {
  const AuthMessageBanner({
    super.key,
    this.errorMessage,
    this.successMessage,
  });

  final String? errorMessage;
  final String? successMessage;

  @override
  Widget build(BuildContext context) {
    final message = errorMessage ?? successMessage;
    if (message == null || message.isEmpty) return const SizedBox.shrink();

    final isError = errorMessage != null;
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isError
        ? colorScheme.errorContainer
        : colorScheme.primary.withValues(alpha: 0.12);
    final fgColor = isError ? colorScheme.onErrorContainer : colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
            color: fgColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: fgColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
