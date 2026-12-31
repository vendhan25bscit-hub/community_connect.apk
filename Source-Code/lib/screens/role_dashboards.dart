import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../core/app_constants.dart';
import '../models/user_role.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/responsive_body.dart';
import '../widgets/role_guard.dart';
import '../widgets/stat_badge.dart';

/// Role-specific dashboard entry screen that enforces RBAC and links into [VolentaShell].
class RoleDashboardScreen extends StatelessWidget {
  const RoleDashboardScreen({
    super.key,
    required this.targetRole,
  });

  final UserRole targetRole;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!RoleAccessControl.canAccessDashboard(auth.role, targetRole)) {
      return AccessDeniedScreen(requiredRole: targetRole);
    }

    final community = context.watch<CommunityProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final permissions = RoleAccessControl.permissionsFor(auth.role);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(targetRole.icon, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('${targetRole.label} Dashboard', style: theme.textTheme.titleLarge),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Open Community App',
            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.shell),
            icon: Icon(Icons.explore_rounded, color: colorScheme.primary),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            icon: Icon(Icons.logout_rounded, color: colorScheme.primary),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[colorScheme.primary, colorScheme.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white24,
                        child: Icon(targetRole.icon, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${targetRole.label} Workspace',
                              style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              targetRole.subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _RoleMetricsRow(targetRole: targetRole, community: community),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Role Actions & Permissions', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: permissions
                          .map(
                            (p) => Chip(
                              avatar: Icon(Icons.check_circle_rounded,
                                  size: 16, color: colorScheme.primary),
                              label: Text(_permissionLabel(p)),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              Navigator.pushReplacementNamed(context, AppRoutes.shell),
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('Open Community Feed'),
                        ),
                        RoleGuard(
                          permission: AppPermission.createPost,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                Navigator.pushNamed(context, AppRoutes.createPost),
                            icon: const Icon(Icons.edit_rounded),
                            label: const Text('Create Post'),
                          ),
                        ),
                        RoleGuard(
                          permission: AppPermission.manageEvents,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const VolentaShell(initialTab: 1),
                              ),
                            ),
                            icon: const Icon(Icons.event_note_rounded),
                            label: const Text('Manage Drives'),
                          ),
                        ),
                        RoleGuard(
                          permission: AppPermission.verifyOrganizations,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('All registered NGOs are verified.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified_rounded),
                            label: const Text('Verify NGOs'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _permissionLabel(AppPermission permission) {
    switch (permission) {
      case AppPermission.viewFeed:
        return 'View Feed';
      case AppPermission.createPost:
        return 'Create Posts';
      case AppPermission.joinEvent:
        return 'Join Events';
      case AppPermission.manageEvents:
        return 'Manage Events';
      case AppPermission.verifyOrganizations:
        return 'Verify NGOs';
      case AppPermission.moderateContent:
        return 'Moderate Content';
      case AppPermission.viewAnalytics:
        return 'View Analytics';
    }
  }
}

class _RoleMetricsRow extends StatelessWidget {
  const _RoleMetricsRow({
    required this.targetRole,
    required this.community,
  });

  final UserRole targetRole;
  final CommunityProvider community;

  @override
  Widget build(BuildContext context) {
    switch (targetRole) {
      case UserRole.volunteer:
        return Row(
          children: [
            Expanded(
              child: StatBadge(
                icon: Icons.access_time_filled_rounded,
                label: 'Hours Logged',
                value: '${community.member.hoursVolunteered}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatBadge(
                icon: Icons.event_available_rounded,
                label: 'Active Drives',
                value: '${community.events.length}',
              ),
            ),
          ],
        );
      case UserRole.student:
        return Row(
          children: [
            Expanded(
              child: StatBadge(
                icon: Icons.school_rounded,
                label: 'Service Hours',
                value: '${community.member.hoursVolunteered}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatBadge(
                icon: Icons.menu_book_rounded,
                label: 'Events Joined',
                value: '${community.joinedEventsCount}',
              ),
            ),
          ],
        );
      case UserRole.ngo:
        return Row(
          children: [
            Expanded(
              child: StatBadge(
                icon: Icons.campaign_rounded,
                label: 'Hosted Drives',
                value: '${community.events.length}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatBadge(
                icon: Icons.groups_rounded,
                label: 'Community Posts',
                value: '${community.filteredPosts.length}',
              ),
            ),
          ],
        );
      case UserRole.admin:
        return Row(
          children: [
            Expanded(
              child: StatBadge(
                icon: Icons.verified_user_rounded,
                label: 'Verified NGOs',
                value: '12',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatBadge(
                icon: Icons.analytics_rounded,
                label: 'Total Posts',
                value: '${community.filteredPosts.length}',
              ),
            ),
          ],
        );
    }
  }
}
