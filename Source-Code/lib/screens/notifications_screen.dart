import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../models/community_notification.dart';
import '../providers/community_provider.dart';
import '../widgets/app_states.dart';
import '../widgets/responsive_body.dart';
import 'opportunity_detail_screen.dart';

/// Displays notification history across updates, new opportunities, and reminders,
/// with unread badges and read controls.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final allItems = provider.notifications;
    final items = _selectedType == null
        ? allItems
        : allItems.where((n) => n.type == _selectedType).toList();
    final unreadCount = provider.unreadNotificationsCount;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: Icon(Icons.notifications_rounded, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Text('Notifications', style: theme.textTheme.titleLarge),
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: provider.markAllNotificationsRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                children: [
                  FilterChip(
                    label: Text('All (${allItems.length})'),
                    selected: _selectedType == null,
                    onSelected: (_) => setState(() => _selectedType = null),
                  ),
                  const SizedBox(width: 8),
                  for (final type in NotificationType.values) ...[
                    FilterChip(
                      avatar: Icon(type.icon, size: 16, color: colorScheme.primary),
                      label: Text(type.label),
                      selected: _selectedType == type,
                      onSelected: (_) => setState(() => _selectedType = type),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.notifications_none_rounded,
                      message: 'No notifications in this category.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppConstants.pagePadding),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          color: item.isRead
                              ? null
                              : colorScheme.primary.withValues(alpha: 0.05),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            onTap: () {
                              provider.markNotificationRead(item.id);
                              if (item.opportunityId != null &&
                                  provider.opportunityById(item.opportunityId!) != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => OpportunityDetailScreen(
                                      opportunityId: item.opportunityId!,
                                    ),
                                  ),
                                );
                              }
                            },
                            leading: CircleAvatar(
                              backgroundColor: item.isRead
                                  ? colorScheme.surfaceContainerHighest
                                  : colorScheme.primary.withValues(alpha: 0.14),
                              child: Icon(
                                item.type.icon,
                                color: item.isRead
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.primary,
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight:
                                    item.isRead ? FontWeight.w600 : FontWeight.w800,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(item.body),
                                const SizedBox(height: 6),
                                Text(
                                  '${item.type.label} • ${item.timeAgo}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            trailing: item.isRead
                                ? null
                                : Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
