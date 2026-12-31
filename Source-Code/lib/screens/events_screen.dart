import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/responsive_body.dart';

enum _EventSectionFilter { all, environmental, local }

/// Community Events screen displaying Environmental Programs and
/// Local Volunteering Events with interactive RSVP controls.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  _EventSectionFilter _filter = _EventSectionFilter.all;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final environmental = provider.environmentalEvents;
    final local = provider.localVolunteeringEvents;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final showEnvironmental =
        _filter == _EventSectionFilter.all || _filter == _EventSectionFilter.environmental;
    final showLocal =
        _filter == _EventSectionFilter.all || _filter == _EventSectionFilter.local;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.event_available_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('Community Events', style: theme.textTheme.titleLarge),
          ],
        ),
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
                    child: Icon(Icons.groups_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${provider.events.length} Upcoming Community Events',
                          style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Joined ${provider.joinedEventsCount} event(s) across environmental and local drives.',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All Events'),
                    selected: _filter == _EventSectionFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _EventSectionFilter.all),
                  ),
                  FilterChip(
                    avatar: Icon(Icons.eco_rounded, size: 16, color: colorScheme.primary),
                    label: const Text('Environmental'),
                    selected: _filter == _EventSectionFilter.environmental,
                    onSelected: (_) =>
                        setState(() => _filter = _EventSectionFilter.environmental),
                  ),
                  FilterChip(
                    avatar: Icon(Icons.volunteer_activism_rounded,
                        size: 16, color: colorScheme.primary),
                    label: const Text('Local Volunteering'),
                    selected: _filter == _EventSectionFilter.local,
                    onSelected: (_) =>
                        setState(() => _filter = _EventSectionFilter.local),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (showEnvironmental) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.eco_rounded, size: 18, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Environmental Programs', style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              for (final event in environmental)
                EventCard(
                  event: event,
                  onToggleJoin: () => provider.toggleJoinEvent(event.id),
                ),
              const SizedBox(height: 10),
            ],
            if (showLocal) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.volunteer_activism_rounded,
                        size: 18, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Local Volunteering Events', style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              for (final event in local)
                EventCard(
                  event: event,
                  onToggleJoin: () => provider.toggleJoinEvent(event.id),
                ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
