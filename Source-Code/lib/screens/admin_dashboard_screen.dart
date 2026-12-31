import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../core/app_constants.dart';
import '../models/user_role.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/responsive_body.dart';
import '../widgets/role_guard.dart';
import '../widgets/stat_badge.dart';

enum _AdminSection { users, ngos, opportunities, reports, activities }

/// Administrative control center displaying platform statistics cards and
/// management tools for users, NGOs, opportunities, reports, and activities.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  _AdminSection _section = _AdminSection.users;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!RoleAccessControl.canAccessDashboard(auth.role, UserRole.admin)) {
      return const AccessDeniedScreen(requiredRole: UserRole.admin);
    }

    final provider = context.watch<CommunityProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(UserRole.admin.icon, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('Admin Dashboard', style: theme.textTheme.titleLarge),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Open Community Feed',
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
                    'Platform Administration',
                    style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage users, verify NGOs, moderate reports, and oversee community activities.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.90),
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
                    icon: Icons.people_rounded,
                    label: 'Users',
                    value: '${provider.managedUsers.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatBadge(
                    icon: Icons.verified_rounded,
                    label: 'Verified NGOs',
                    value: '${provider.verifiedNgosCount}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatBadge(
                    icon: Icons.campaign_rounded,
                    label: 'Opportunities',
                    value: '${provider.allOpportunities.length}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: StatBadge(
                    icon: Icons.flag_rounded,
                    label: 'Open Reports',
                    value: '${provider.openReportsCount}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatBadge(
                    icon: Icons.event_available_rounded,
                    label: 'Activities',
                    value: '${provider.events.length}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Users'),
                  selected: _section == _AdminSection.users,
                  onSelected: (_) => setState(() => _section = _AdminSection.users),
                ),
                FilterChip(
                  label: const Text('NGOs'),
                  selected: _section == _AdminSection.ngos,
                  onSelected: (_) => setState(() => _section = _AdminSection.ngos),
                ),
                FilterChip(
                  label: const Text('Opportunities'),
                  selected: _section == _AdminSection.opportunities,
                  onSelected: (_) =>
                      setState(() => _section = _AdminSection.opportunities),
                ),
                FilterChip(
                  label: const Text('Reports'),
                  selected: _section == _AdminSection.reports,
                  onSelected: (_) => setState(() => _section = _AdminSection.reports),
                ),
                FilterChip(
                  label: const Text('Activities'),
                  selected: _section == _AdminSection.activities,
                  onSelected: (_) =>
                      setState(() => _section = _AdminSection.activities),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ..._buildSectionItems(context, provider, theme, colorScheme),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSectionItems(
    BuildContext context,
    CommunityProvider provider,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    switch (_section) {
      case _AdminSection.users:
        return provider.managedUsers
            .map(
              (user) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(user.role.icon, color: colorScheme.primary),
                  ),
                  title: Text(user.name, style: theme.textTheme.titleSmall),
                  subtitle: Text('${user.role.label} • ${user.email}'),
                  trailing: OutlinedButton(
                    onPressed: () => provider.toggleUserActive(user.id),
                    child: Text(user.isActive ? 'Suspend' : 'Activate'),
                  ),
                ),
              ),
            )
            .toList();

      case _AdminSection.ngos:
        return provider.managedNgos
            .map(
              (ngo) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(Icons.apartment_rounded, color: colorScheme.primary),
                  ),
                  title: Text(ngo.name, style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    '${ngo.district} • ${ngo.isVerified ? 'Verified' : 'Pending Verification'}',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () => provider.toggleNgoVerified(ngo.id),
                    child: Text(ngo.isVerified ? 'Unverify' : 'Verify NGO'),
                  ),
                ),
              ),
            )
            .toList();

      case _AdminSection.opportunities:
        return provider.allOpportunities
            .map(
              (opp) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(opp.title, style: theme.textTheme.titleSmall),
                  subtitle: Text('${opp.organization} • ${opp.category}'),
                  trailing: IconButton(
                    tooltip: 'Remove opportunity',
                    onPressed: () => provider.deleteOpportunity(opp.id),
                    icon: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
                  ),
                ),
              ),
            )
            .toList();

      case _AdminSection.reports:
        return provider.contentReports
            .map(
              (report) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    report.isResolved
                        ? Icons.check_circle_rounded
                        : Icons.flag_rounded,
                    color: report.isResolved ? Colors.green : colorScheme.error,
                  ),
                  title: Text(report.title, style: theme.textTheme.titleSmall),
                  subtitle: Text('${report.reason} (By ${report.reportedBy})'),
                  trailing: report.isResolved
                      ? const Text('Resolved')
                      : FilledButton.tonal(
                          onPressed: () => provider.resolveReport(report.id),
                          child: const Text('Resolve'),
                        ),
                ),
              ),
            )
            .toList();

      case _AdminSection.activities:
        return provider.events
            .map(
              (event) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(event.title, style: theme.textTheme.titleSmall),
                  subtitle: Text('${event.organizer} • ${event.dateLabel}'),
                  trailing: IconButton(
                    tooltip: 'Remove activity',
                    onPressed: () => provider.deleteCommunityEvent(event.id),
                    icon: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
                  ),
                ),
              ),
            )
            .toList();
    }
  }
}
