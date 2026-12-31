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
import 'opportunity_detail_screen.dart';

/// Explore screen showcasing local volunteer opportunities with search and
/// category, date, and required-skills filters.
class ExploreOpportunitiesScreen extends StatefulWidget {
  const ExploreOpportunitiesScreen({super.key});

  @override
  State<ExploreOpportunitiesScreen> createState() =>
      _ExploreOpportunitiesScreenState();
}

class _ExploreOpportunitiesScreenState extends State<ExploreOpportunitiesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
          if (provider.hasActiveOpportunityFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                provider.clearOpportunityFilters();
              },
              child: const Text('Reset'),
            ),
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
                controller: _searchController,
                hintText: 'Search title, location, NGO, or skill...',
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: provider.selectedDateFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: CommunityProvider.dateFilterOptions
                          .map(
                            (date) => DropdownMenuItem<String>(
                              value: date,
                              child: Text(date, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) provider.setDateFilter(value);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: provider.selectedSkillFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Required Skill',
                        prefixIcon: Icon(Icons.build_rounded, size: 18),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: provider.skillFilterOptions
                          .map(
                            (skill) => DropdownMenuItem<String>(
                              value: skill,
                              child: Text(skill, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) provider.setSkillFilter(value);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppConstants.animDuration,
                child: opportunities.isEmpty
                    ? Center(
                        key: const ValueKey<String>('empty-opportunities'),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'No volunteer opportunities match your filters.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  provider.clearOpportunityFilters();
                                },
                                child: const Text('Clear Filters'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey<String>(
                          '${provider.selectedCategory}-${provider.selectedDateFilter}-${provider.selectedSkillFilter}-${opportunities.length}',
                        ),
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: opportunities.length,
                        itemBuilder: (context, index) {
                          final opportunity = opportunities[index];
                          return OpportunityCard(
                            opportunity: opportunity,
                            onToggleSave: () =>
                                provider.toggleSaveOpportunity(opportunity.id),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => OpportunityDetailScreen(
                                  opportunityId: opportunity.id,
                                ),
                              ),
                            ),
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
