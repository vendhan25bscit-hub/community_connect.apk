import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../models/volunteer_application.dart';
import '../providers/community_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/responsive_body.dart';

/// Displays the user's volunteer applications, joined drives, and available activities.
class MyActivitiesScreen extends StatelessWidget {
  const MyActivitiesScreen({super.key});

  Color _statusColor(ApplicationStatus status, ColorScheme scheme) {
    switch (status) {
      case ApplicationStatus.pending:
        return scheme.primary;
      case ApplicationStatus.approved:
        return const Color(0xFF0284C7);
      case ApplicationStatus.completed:
        return const Color(0xFF15803D);
      case ApplicationStatus.cancelled:
        return scheme.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final events = provider.events;
    final joined = events.where((e) => e.isJoined).toList();
    final applications = provider.applications;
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
            if (applications.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text('My Applications', style: theme.textTheme.titleMedium),
              ),
              for (final app in applications)
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                app.opportunityTitle,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _statusColor(app.status, colorScheme)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                app.status.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _statusColor(app.status, colorScheme),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${app.organization} • ${app.location}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${app.date} • ${app.appliedAtLabel}',
                              style: theme.textTheme.labelSmall,
                            ),
                            if (app.status.canCancel)
                              OutlinedButton(
                                onPressed: () {
                                  provider.cancelApplication(app.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Cancelled application for ${app.opportunityTitle}.',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Cancel'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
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
