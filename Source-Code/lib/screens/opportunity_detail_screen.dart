import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../models/volunteer_application.dart';
import '../providers/community_provider.dart';
import '../widgets/category_icon.dart';
import '../widgets/responsive_body.dart';

/// Detailed view of a volunteer opportunity with organization info, description,
/// date, location, required skills, and an Apply Now action.
class OpportunityDetailScreen extends StatelessWidget {
  const OpportunityDetailScreen({
    super.key,
    required this.opportunityId,
  });

  final String opportunityId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CommunityProvider>();
    final opportunity = provider.opportunityById(opportunityId);
    final application = provider.applicationForOpportunity(opportunityId);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (opportunity == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Opportunity Details')),
        body: const Center(child: Text('Opportunity not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Opportunity Details', style: theme.textTheme.titleLarge),
        actions: [
          IconButton(
            tooltip: opportunity.isSaved ? 'Remove bookmark' : 'Save opportunity',
            onPressed: () => provider.toggleSaveOpportunity(opportunity.id),
            icon: Icon(
              opportunity.isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: colorScheme.primary,
            ),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[colorScheme.primary, colorScheme.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          categoryIconFor(opportunity.category),
                          size: 15,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          opportunity.category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    opportunity.title,
                    style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    opportunity.imageLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.apartment_rounded, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Text('Organization Details', style: theme.textTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      opportunity.organization,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(opportunity.organizationAbout, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.email_outlined, size: 16, color: colorScheme.primary),
                        const SizedBox(width: 6),
                        Text(
                          opportunity.organizationContact,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Activity Description', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(opportunity.description, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            size: 18, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Date & Time', style: theme.textTheme.labelSmall),
                              Text(
                                '${opportunity.date} (${opportunity.dateBucket})',
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            size: 18, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Location', style: theme.textTheme.labelSmall),
                              Text(
                                opportunity.location,
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Required Skills', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: opportunity.requiredSkills
                          .map(
                            (skill) => Chip(
                              avatar: Icon(Icons.check_circle_outline_rounded,
                                  size: 16, color: colorScheme.primary),
                              label: Text(skill),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (application != null) ...[
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.assignment_turned_in_rounded,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    'Application Status: ${application.status.label}',
                    style: theme.textTheme.titleSmall,
                  ),
                  subtitle: Text('Submitted ${application.appliedAtLabel}'),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (application != null && application.status.canCancel)
              OutlinedButton.icon(
                onPressed: () {
                  final cancelled = provider.cancelApplication(application.id);
                  if (cancelled) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Application cancelled for ${opportunity.title}.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancel Application'),
              )
            else
              FilledButton.icon(
                onPressed: application?.status == ApplicationStatus.completed
                    ? null
                    : () {
                        provider.applyToOpportunity(opportunity.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Application submitted for ${opportunity.title}!'),
                          ),
                        );
                      },
                icon: Icon(
                  application?.status == ApplicationStatus.completed
                      ? Icons.check_circle_rounded
                      : Icons.volunteer_activism_rounded,
                ),
                label: Text(
                  application?.status == ApplicationStatus.completed
                      ? 'Completed'
                      : 'Apply Now',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
