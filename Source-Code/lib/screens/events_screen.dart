import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/community_provider.dart';
import '../widgets/event_card.dart';

/// Displays upcoming neighborhood volunteer events and RSVP status.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final events = provider.events;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Volunteer Events',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return EventCard(
            event: event,
            onToggleJoin: () => provider.toggleJoinEvent(event.id),
          );
        },
      ),
    );
  }
}
