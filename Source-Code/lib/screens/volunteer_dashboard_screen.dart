import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../core/app_constants.dart';
import '../models/community_post.dart';
import '../models/user_role.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/category_icon.dart';
import '../widgets/event_card.dart';
import '../widgets/responsive_body.dart';
import '../widgets/role_guard.dart';
import '../widgets/stat_badge.dart';

/// Dedicated dashboard for volunteers featuring welcome banner, quick actions,
/// activity statistics, recommended opportunities, and upcoming events.
class VolunteerDashboardScreen extends StatelessWidget {
  const VolunteerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!RoleAccessControl.canAccessDashboard(auth.role, UserRole.volunteer)) {
      return const AccessDeniedScreen(requiredRole: UserRole.volunteer);
    }

    final community = context.watch<CommunityProvider>();
    final member = community.member;
    final displayName = (auth.userName != null && auth.userName!.isNotEmpty)
        ? auth.userName!
        : member.name;

    final recommended = _recommendedOpportunities(
      posts: community.filteredPosts,
      interests: member.interests,
    );
    final upcomingEvents = community.events;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(UserRole.volunteer.icon, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('Volunteer Dashboard', style: theme.textTheme.titleLarge),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'My Profile',
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const VolentaShell(initialTab: 4),
              ),
            ),
            icon: Icon(Icons.person_rounded, color: colorScheme.primary),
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${member.neighborhood} • Volunteer',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome back, $displayName!',
                    style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ready to make an impact today? Explore opportunities tailored to your interests.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.90),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Quick Actions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickActionTile(
                  icon: Icons.home_rounded,
                  label: 'Community Feed',
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const VolentaShell(initialTab: 1),
                    ),
                  ),
                ),
                RoleGuard(
                  permission: AppPermission.createPost,
                  child: _QuickActionTile(
                    icon: Icons.edit_rounded,
                    label: 'Create Post',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.createPost),
                  ),
                ),
                _QuickActionTile(
                  icon: Icons.event_rounded,
                  label: 'All Events',
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const VolentaShell(initialTab: 2),
                    ),
                  ),
                ),
                _QuickActionTile(
                  icon: Icons.person_rounded,
                  label: 'Edit Profile',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('Activity Statistics', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatBadge(
                    icon: Icons.access_time_filled_rounded,
                    label: 'Hours Given',
                    value: '${member.hoursVolunteered}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatBadge(
                    icon: Icons.event_available_rounded,
                    label: 'Events Joined',
                    value: '${member.eventsAttended}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatBadge(
                    icon: Icons.forum_rounded,
                    label: 'Posts Shared',
                    value: '${member.postsShared}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recommended Opportunities', style: theme.textTheme.titleMedium),
                TextButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.shell),
                  child: const Text('See All'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final post in recommended)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(categoryIconFor(post.category), color: colorScheme.primary),
                  ),
                  title: Text(post.title, style: theme.textTheme.titleSmall),
                  subtitle: Text('${post.category} • ${post.location}'),
                  trailing: IconButton(
                    tooltip: 'Support opportunity',
                    onPressed: () => community.toggleLikePost(post.id),
                    icon: Icon(
                      post.isLiked
                          ? Icons.thumb_up_alt_rounded
                          : Icons.thumb_up_alt_outlined,
                      color: post.isLiked
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Upcoming Events', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            for (final event in upcomingEvents)
              EventCard(
                event: event,
                onToggleJoin: () => community.toggleJoinEvent(event.id),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  static List<CommunityPost> _recommendedOpportunities({
    required List<CommunityPost> posts,
    required List<String> interests,
  }) {
    final lowerInterests = interests.map((i) => i.toLowerCase()).toSet();
    final matched = posts
        .where((post) => lowerInterests.contains(post.category.toLowerCase()))
        .toList();
    final source = matched.isNotEmpty ? matched : posts;
    return source.take(2).toList();
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: colorScheme.primary),
              ),
              const SizedBox(width: 8),
              Text(label, style: theme.textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
