import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../models/user_role.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/opportunity_card.dart';
import '../widgets/responsive_body.dart';
import '../widgets/role_guard.dart';

/// Explore screen showcasing local volunteer opportunities with search and category filters.
class ExploreOpportunitiesScreen extends StatelessWidget {
  const ExploreOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final opportunities = provider.filteredOpportunities;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.explore_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('Explore Opportunities', style: theme.textTheme.titleLarge),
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
                hintText: 'Search opportunities, locations, or NGOs...',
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
                child: opportunities.isEmpty
                    ? Center(
                        key: const ValueKey<String>('empty-opportunities'),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No volunteer opportunities match your filter.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey<String>(
                          '${provider.selectedCategory}-${opportunities.length}',
                        ),
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: opportunities.length,
                        itemBuilder: (context, index) {
                          final opportunity = opportunities[index];
                          return OpportunityCard(
                            opportunity: opportunity,
                            onToggleSave: () =>
                                provider.toggleSaveOpportunity(opportunity.id),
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
