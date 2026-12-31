import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../providers/community_provider.dart';
import '../widgets/responsive_body.dart';

/// Displays community alerts, event reminders, and read/unread controls.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final items = provider.notifications;
    final unreadCount = provider.unreadNotificationsCount;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.notifications_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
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
        child: items.isEmpty
            ? Center(
                child: Text(
                  'You are all caught up!',
                  style: theme.textTheme.bodyMedium,
                ),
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
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      onTap: () => provider.markNotificationRead(item.id),
                      leading: CircleAvatar(
                        backgroundColor: item.isRead
                            ? colorScheme.surfaceContainerHighest
                            : colorScheme.primary.withValues(alpha: 0.14),
                        child: Icon(
                          item.isRead
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_rounded,
                          color: item.isRead
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(item.body),
                          const SizedBox(height: 4),
                          Text(
                            item.timeAgo,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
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
    );
  }
}
