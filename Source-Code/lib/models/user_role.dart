import 'package:flutter/material.dart';

/// Supported user roles in Volenta - Community Connect.
enum UserRole {
  volunteer,
  student,
  ngo,
  admin;

  String get label {
    switch (this) {
      case UserRole.volunteer:
        return 'Volunteer';
      case UserRole.student:
        return 'Student';
      case UserRole.ngo:
        return 'NGO';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get subtitle {
    switch (this) {
      case UserRole.volunteer:
        return 'Join local drives & share community updates';
      case UserRole.student:
        return 'Explore learning drives & track service hours';
      case UserRole.ngo:
        return 'Organize drives & coordinate volunteers';
      case UserRole.admin:
        return 'Moderate content & verify organizations';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.volunteer:
        return Icons.volunteer_activism_rounded;
      case UserRole.student:
        return Icons.school_rounded;
      case UserRole.ngo:
        return Icons.apartment_rounded;
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
    }
  }

  String get dashboardRoute {
    switch (this) {
      case UserRole.volunteer:
        return '/dashboard/volunteer';
      case UserRole.student:
        return '/dashboard/student';
      case UserRole.ngo:
        return '/dashboard/ngo';
      case UserRole.admin:
        return '/dashboard/admin';
    }
  }
}

/// Fine-grained capabilities enforced by [RoleAccessControl].
enum AppPermission {
  viewFeed,
  createPost,
  joinEvent,
  manageEvents,
  verifyOrganizations,
  moderateContent,
  viewAnalytics,
}

/// Central role-based access control policy for Volenta.
abstract final class RoleAccessControl {
  static const Map<UserRole, Set<AppPermission>> _rolePermissions =
      <UserRole, Set<AppPermission>>{
    UserRole.volunteer: <AppPermission>{
      AppPermission.viewFeed,
      AppPermission.createPost,
      AppPermission.joinEvent,
    },
    UserRole.student: <AppPermission>{
      AppPermission.viewFeed,
      AppPermission.joinEvent,
    },
    UserRole.ngo: <AppPermission>{
      AppPermission.viewFeed,
      AppPermission.createPost,
      AppPermission.joinEvent,
      AppPermission.manageEvents,
    },
    UserRole.admin: <AppPermission>{
      AppPermission.viewFeed,
      AppPermission.createPost,
      AppPermission.joinEvent,
      AppPermission.manageEvents,
      AppPermission.verifyOrganizations,
      AppPermission.moderateContent,
      AppPermission.viewAnalytics,
    },
  };

  static bool hasPermission(UserRole role, AppPermission permission) {
    return _rolePermissions[role]?.contains(permission) ?? false;
  }

  static Set<AppPermission> permissionsFor(UserRole role) {
    return _rolePermissions[role] ?? const <AppPermission>{};
  }

  static bool canAccessDashboard(UserRole currentRole, UserRole targetDashboardRole) {
    return currentRole == UserRole.admin || currentRole == targetDashboardRole;
  }
}
