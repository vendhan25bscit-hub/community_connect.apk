import 'package:flutter/material.dart';

import '../models/community_event.dart';

/// Card displaying a volunteer event with capacity progress and RSVP action.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onToggleJoin,
  });

  final CommunityEvent event;
  final VoidCallback onToggleJoin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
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
                    event.title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Chip(
                  label: Text(event.category),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Hosted by ${event.organizer}',
              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.schedule, size: 16, color: colorScheme.primary),
                const SizedBox(width: 6),
                Text(event.dateLabel, style: theme.textTheme.bodySmall),
                const SizedBox(width: 16),
                Icon(Icons.place_outlined, size: 16, color: colorScheme.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    event.location,
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: event.fillProgress,
              borderRadius: BorderRadius.circular(8),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${event.volunteersJoined} / ${event.volunteersNeeded} volunteers joined',
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                FilledButton.tonalIcon(
                  onPressed: onToggleJoin,
                  icon: Icon(event.isJoined ? Icons.check_circle : Icons.volunteer_activism),
                  label: Text(event.isJoined ? 'Joined' : 'Join'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
