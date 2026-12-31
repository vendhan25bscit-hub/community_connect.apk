import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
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
        title: const Text(
          'My Impact',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      member.name.characters.first.toUpperCase(),
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          member.role,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          member.neighborhood,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              StatBadge(
                icon: Icons.access_time_filled,
                label: 'Hours Given',
                value: '${member.hoursVolunteered}',
              ),
              const SizedBox(width: 10),
              StatBadge(
                icon: Icons.event_available,
                label: 'Events Joined',
                value: '${member.eventsAttended}',
              ),
              const SizedBox(width: 10),
              StatBadge(
                icon: Icons.forum_outlined,
                label: 'Posts Shared',
                value: '${member.postsShared}',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(Icons.verified_user_outlined, color: colorScheme.primary),
              title: const Text('Active Volunteer Badge'),
              subtitle: Text(
                '${provider.joinedEventsCount} upcoming event RSVP(s) in ${member.neighborhood}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
