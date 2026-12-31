import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/responsive_body.dart';

/// Displays the user's joined volunteer drives and available community activities.
class MyActivitiesScreen extends StatelessWidget {
  const MyActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final events = provider.events;
    final joined = events.where((e) => e.isJoined).toList();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.event_note_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('My Activities', style: theme.textTheme.titleLarge),
          ],
        ),
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              padding: const EdgeInsets.all(18),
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
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.check_circle_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${joined.length} Active Commitment(s)',
                          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Manage your joined events or sign up for upcoming drives below.',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (joined.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text('Joined Drives', style: theme.textTheme.titleMedium),
              ),
              for (final event in joined)
                EventCard(
                  event: event,
                  onToggleJoin: () => provider.toggleJoinEvent(event.id),
                ),
              const SizedBox(height: 10),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text('All Volunteer Opportunities', style: theme.textTheme.titleMedium),
            ),
            for (final event in events)
              EventCard(
                event: event,
                onToggleJoin: () => provider.toggleJoinEvent(event.id),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
