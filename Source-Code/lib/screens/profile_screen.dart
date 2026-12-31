import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
import '../widgets/responsive_body.dart';
import '../widgets/stat_badge.dart';

/// Displays the active member's profile, neighborhood, and impact metrics.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final member = provider.member;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.person_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('My Impact', style: theme.textTheme.titleLarge),
          ],
        ),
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
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    foregroundColor: colorScheme.primary,
                    child: Text(
                      member.name.characters.first.toUpperCase(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          member.role,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                size: 14, color: Colors.white70),
                            const SizedBox(width: 4),
                            Text(
                              member.neighborhood,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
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
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                  child: Icon(Icons.verified_user_rounded, color: colorScheme.primary),
                ),
                title: Text('Active Volunteer Badge', style: theme.textTheme.titleSmall),
                subtitle: Text(
                  '${provider.joinedEventsCount} upcoming event RSVP(s) in ${member.neighborhood}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
