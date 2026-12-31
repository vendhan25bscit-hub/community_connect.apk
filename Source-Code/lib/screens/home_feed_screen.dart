import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../models/user_role.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/post_card.dart';
import '../widgets/responsive_body.dart';
import '../widgets/role_guard.dart';

/// Main neighborhood feed showing community updates, mutual aid, and search.
class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final posts = provider.filteredPosts;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.hub_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppConstants.appName, style: theme.textTheme.titleLarge),
                Text(
                  AppConstants.tagline,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          RoleGuard(
            permission: AppPermission.createPost,
            child: IconButton(
              tooltip: 'Create post',
              onPressed: () => Navigator.pushNamed(context, AppRoutes.createPost),
              icon: Icon(Icons.add_circle_rounded, color: colorScheme.primary),
            ),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: SearchBar(
                hintText: 'Search neighborhood posts or locations...',
                leading: Icon(Icons.search_rounded, color: colorScheme.primary),
                backgroundColor: WidgetStatePropertyAll<Color>(colorScheme.surface),
                side: WidgetStatePropertyAll<BorderSide>(
                  BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
                ),
                elevation: const WidgetStatePropertyAll<double>(0),
                onChanged: provider.setSearchQuery,
              ),
            ),
            CategoryChipBar(
              categories: AppConstants.categories,
              selectedCategory: provider.selectedCategory,
              onSelected: provider.setCategory,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppConstants.animDuration,
                child: posts.isEmpty
                    ? Center(
                        key: const ValueKey<String>('empty-feed'),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 44,
                                color: colorScheme.primary.withValues(alpha: 0.6),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No community posts match your current filter.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey<String>(
                          '${provider.selectedCategory}-${posts.length}',
                        ),
                        padding: const EdgeInsets.only(bottom: 92),
                        itemCount: posts.length,
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          return PostCard(
                            post: post,
                            onToggleLike: () => provider.toggleLikePost(post.id),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: RoleGuard(
        permission: AppPermission.createPost,
        child: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.createPost),
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          icon: const Icon(Icons.edit_rounded),
          label: const Text('New Post'),
        ),
      ),
    );
  }
}
