import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../core/app_constants.dart';
import '../models/opportunity.dart';
import '../models/user_role.dart';
import '../models/volunteer_application.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/category_icon.dart';
import '../widgets/responsive_body.dart';
import '../widgets/role_guard.dart';
import '../widgets/stat_badge.dart';

/// Dedicated NGO dashboard for creating, editing, deleting volunteer
/// opportunities and reviewing applicants with their application status.
class NgoDashboardScreen extends StatelessWidget {
  const NgoDashboardScreen({super.key});

  Future<void> _openOpportunityForm(
    BuildContext context, {
    Opportunity? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _OpportunityFormDialog(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!RoleAccessControl.canAccessDashboard(auth.role, UserRole.ngo)) {
      return const AccessDeniedScreen(requiredRole: UserRole.ngo);
    }

    final provider = context.watch<CommunityProvider>();
    final opportunities = provider.allOpportunities;
    final applications = provider.applications;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(UserRole.ngo.icon, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('NGO Dashboard', style: theme.textTheme.titleLarge),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Messages',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.chat),
            icon: Icon(Icons.forum_rounded, color: colorScheme.primary),
          ),
          IconButton(
            tooltip: 'Explore Opportunities',
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const VolentaShell(initialTab: 1),
              ),
            ),
            icon: Icon(Icons.explore_rounded, color: colorScheme.primary),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            icon: Icon(Icons.logout_rounded, color: colorScheme.primary),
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
                  Text(
                    'NGO Management Hub',
                    style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create, edit, and manage volunteer opportunities and review applicant statuses.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.90),
                    ),
                  ),
                  const SizedBox(height: 14),
                  RoleGuard(
                    permission: AppPermission.manageEvents,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colorScheme.primary,
                      ),
                      onPressed: () => _openOpportunityForm(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create Opportunity'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatBadge(
                    icon: Icons.campaign_rounded,
                    label: 'Opportunities',
                    value: '${opportunities.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatBadge(
                    icon: Icons.people_alt_rounded,
                    label: 'Applicants',
                    value: '${applications.length}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Manage Volunteer Opportunities', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final opp in opportunities)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(categoryIconFor(opp.category), color: colorScheme.primary),
                  ),
                  title: Text(opp.title, style: theme.textTheme.titleSmall),
                  subtitle: Text('${opp.category} • ${opp.location}\n${opp.date}'),
                  isThreeLine: true,
                  trailing: RoleGuard(
                    permission: AppPermission.manageEvents,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit opportunity',
                          onPressed: () =>
                              _openOpportunityForm(context, existing: opp),
                          icon: Icon(Icons.edit_rounded, color: colorScheme.primary),
                        ),
                        IconButton(
                          tooltip: 'Delete opportunity',
                          onPressed: () {
                            provider.deleteOpportunity(opp.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Deleted "${opp.title}".')),
                            );
                          },
                          icon: Icon(Icons.delete_outline_rounded,
                              color: colorScheme.error),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Applicants & Application Status', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (applications.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'No volunteer applications yet.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              )
            else
              for (final app in applications)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(app.applicantName, style: theme.textTheme.titleSmall),
                                  Text(
                                    app.applicantEmail,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text(app.status.label),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Applied for: ${app.opportunityTitle}',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        if (app.status == ApplicationStatus.pending ||
                            app.status == ApplicationStatus.approved)
                          Wrap(
                            spacing: 8,
                            children: [
                              if (app.status == ApplicationStatus.pending)
                                FilledButton.tonal(
                                  onPressed: () => provider.updateApplicationStatus(
                                    app.id,
                                    ApplicationStatus.approved,
                                  ),
                                  child: const Text('Approve'),
                                ),
                              if (app.status == ApplicationStatus.approved)
                                FilledButton.tonal(
                                  onPressed: () => provider.updateApplicationStatus(
                                    app.id,
                                    ApplicationStatus.completed,
                                  ),
                                  child: const Text('Mark Completed'),
                                ),
                              OutlinedButton(
                                onPressed: () => provider.updateApplicationStatus(
                                  app.id,
                                  ApplicationStatus.cancelled,
                                ),
                                child: const Text('Decline'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _OpportunityFormDialog extends StatefulWidget {
  const _OpportunityFormDialog({this.existing});

  final Opportunity? existing;

  @override
  State<_OpportunityFormDialog> createState() => _OpportunityFormDialogState();
}

class _OpportunityFormDialogState extends State<_OpportunityFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController =
      TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _orgController =
      TextEditingController(text: widget.existing?.organization ?? 'Volenta Partner NGO');
  late final TextEditingController _locationController =
      TextEditingController(text: widget.existing?.location ?? '');
  late final TextEditingController _dateController =
      TextEditingController(text: widget.existing?.date ?? 'Sat, Jan 17 • 9:00 AM');
  late final TextEditingController _skillsController = TextEditingController(
    text: widget.existing?.requiredSkills.join(', ') ?? 'Teamwork, Communication',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.existing?.description ?? '');

  late String _category = widget.existing?.category ?? 'Cleanups';
  late String _dateBucket = widget.existing?.dateBucket ?? 'This Weekend';

  @override
  void dispose() {
    _titleController.dispose();
    _orgController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    _skillsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final provider = context.read<CommunityProvider>();
    if (widget.existing == null) {
      provider.createOpportunity(
        title: _titleController.text,
        location: _locationController.text,
        date: _dateController.text,
        dateBucket: _dateBucket,
        description: _descriptionController.text,
        category: _category,
        organization: _orgController.text,
        requiredSkills: skills,
      );
    } else {
      provider.updateOpportunity(
        id: widget.existing!.id,
        title: _titleController.text,
        location: _locationController.text,
        date: _dateController.text,
        dateBucket: _dateBucket,
        description: _descriptionController.text,
        category: _category,
        organization: _orgController.text,
        requiredSkills: skills,
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = AppConstants.categories.where((c) => c != 'All').toList();
    final buckets = CommunityProvider.dateFilterOptions
        .where((d) => d != 'All Dates')
        .toList();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(widget.existing == null ? 'New Opportunity' : 'Edit Opportunity'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _orgController,
                  decoration: const InputDecoration(labelText: 'Organization'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter organization' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter location' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(labelText: 'Date & Time'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter date' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _dateBucket,
                  decoration: const InputDecoration(labelText: 'Date Window'),
                  items: buckets
                      .map((b) => DropdownMenuItem<String>(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _dateBucket = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _skillsController,
                  decoration: const InputDecoration(labelText: 'Required Skills'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'Enter at least 8 characters'
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.existing == null ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
