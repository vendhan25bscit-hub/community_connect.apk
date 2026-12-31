import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/community_event.dart';
import 'category_icon.dart';

/// Rounded card displaying a volunteer event with animated capacity progress.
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(categoryIconFor(event.category), color: colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Hosted by ${event.organizer}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: colorScheme.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    event.category,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 16, color: colorScheme.primary),
                const SizedBox(width: 6),
                Text(event.dateLabel, style: theme.textTheme.bodySmall),
                const SizedBox(width: 16),
                Icon(Icons.place_rounded, size: 16, color: colorScheme.primary),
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
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: event.fillProgress),
              duration: AppConstants.animDuration,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                );
              },
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${event.volunteersJoined} / ${event.volunteersNeeded} volunteers joined',
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                AnimatedSwitcher(
                  duration: AppConstants.animDuration,
                  child: event.isJoined
                      ? OutlinedButton.icon(
                          key: const ValueKey<String>('joined'),
                          onPressed: onToggleJoin,
                          icon: const Icon(Icons.check_circle_rounded, size: 18),
                          label: const Text('Joined'),
                        )
                      : FilledButton.icon(
                          key: const ValueKey<String>('join'),
                          onPressed: onToggleJoin,
                          icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
                          label: const Text('Join Event'),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
