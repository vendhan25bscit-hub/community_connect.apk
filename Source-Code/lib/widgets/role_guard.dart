import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_role.dart';
import '../providers/auth_provider.dart';

/// Conditionally renders [child] only when the signed-in role holds [permission].
class RoleGuard extends StatelessWidget {
  const RoleGuard({
    super.key,
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  final AppPermission permission;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final hasAccess = context.watch<AuthProvider>().hasPermission(permission);
    return hasAccess ? child : fallback;
  }
}

/// Screen displayed when a user navigates to a route outside their role permissions.
class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({
    super.key,
    required this.requiredRole,
  });

  final UserRole requiredRole;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentRole = context.watch<AuthProvider>().role;

    return Scaffold(
      appBar: AppBar(title: const Text('Access Restricted')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_person_rounded, size: 48, color: colorScheme.error),
                  const SizedBox(height: 14),
                  Text('Access Denied', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Your current role (${currentRole.label}) does not have permission to open the ${requiredRole.label} dashboard.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      currentRole.dashboardRoute,
                    ),
                    child: Text('Go to ${currentRole.label} Dashboard'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
