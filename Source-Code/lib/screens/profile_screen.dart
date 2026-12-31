import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/responsive_body.dart';
import '../widgets/stat_badge.dart';

/// Displays the member's photo, contact details, location, skills, interests, and impact.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.logout();
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.successMessage ?? 'Signed out.')),
      );
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  static IconData _photoIconFor(String preset) {
    switch (preset) {
      case 'leaf':
        return Icons.eco_rounded;
      case 'heart':
        return Icons.volunteer_activism_rounded;
      case 'star':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final auth = context.watch<AuthProvider>();
    final member = provider.member;
    final displayName = (auth.userName != null && auth.userName!.isNotEmpty)
        ? auth.userName!
        : member.name;
    final displayEmail = (auth.userEmail != null && auth.userEmail!.isNotEmpty)
        ? auth.userEmail!
        : member.email;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Home',
          onPressed: () => Navigator.pushReplacementNamed(context, auth.dashboardRoute),
          icon: Icon(Icons.home_rounded, color: colorScheme.primary),
        ),
        title: Text('My Profile', style: theme.textTheme.titleLarge),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.editProfile),
            icon: Icon(Icons.edit_rounded, color: colorScheme.primary),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: auth.isLoading ? null : () => _handleLogout(context),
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
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: Colors.white,
                          foregroundColor: colorScheme.primary,
                          child: Icon(
                            _photoIconFor(member.photoPreset),
                            size: 34,
                            color: colorScheme.primary,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${auth.role.label} • ${member.role}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                size: 14, color: Colors.white70),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                member.neighborhood,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final stats = <Widget>[
                  StatBadge(
                    icon: Icons.access_time_filled_rounded,
                    label: 'Hours Given',
                    value: '${member.hoursVolunteered}',
                  ),
                  StatBadge(
                    icon: Icons.event_available_rounded,
                    label: 'Events Joined',
                    value: '${member.eventsAttended}',
                  ),
                  StatBadge(
                    icon: Icons.forum_rounded,
                    label: 'Posts Shared',
                    value: '${member.postsShared}',
                  ),
                ];

                if (constraints.maxWidth < 340) {
                  return Column(
                    children: [
                      for (final stat in stats) ...[
                        stat,
                        const SizedBox(height: 10),
                      ],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: stats[0]),
                    const SizedBox(width: 10),
                    Expanded(child: stats[1]),
                    const SizedBox(width: 10),
                    Expanded(child: stats[2]),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Contact & Location', style: theme.textTheme.titleMedium),
                        TextButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.editProfile),
                          icon: const Icon(Icons.edit_rounded, size: 16),
                          label: const Text('Edit Profile'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(Icons.email_rounded, color: colorScheme.primary),
                      title: const Text('Email'),
                      subtitle: Text(displayEmail),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(Icons.phone_rounded, color: colorScheme.primary),
                      title: const Text('Phone'),
                      subtitle: Text(member.phone),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(Icons.location_on_rounded, color: colorScheme.primary),
                      title: const Text('Location'),
                      subtitle: Text(member.neighborhood),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Skills', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: member.skills
                          .map((skill) => Chip(label: Text(skill)))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    Text('Interests', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: member.interests
                          .map(
                            (interest) => Chip(
                              avatar: Icon(Icons.favorite_rounded,
                                  size: 15, color: colorScheme.primary),
                              label: Text(interest),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: auth.isLoading ? null : () => _handleLogout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log Out'),
            ),
          ],
        ),
      ),
    );
  }
}
