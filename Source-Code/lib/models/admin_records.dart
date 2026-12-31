import 'user_role.dart';

/// Represents a user account managed by platform administrators.
class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool isActive;

  ManagedUser copyWith({bool? isActive}) {
    return ManagedUser(
      id: id,
      name: name,
      email: email,
      role: role,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Represents a partner NGO awaiting or holding platform verification.
class ManagedNgo {
  const ManagedNgo({
    required this.id,
    required this.name,
    required this.district,
    this.isVerified = false,
  });

  final String id;
  final String name;
  final String district;
  final bool isVerified;

  ManagedNgo copyWith({bool? isVerified}) {
    return ManagedNgo(
      id: id,
      name: name,
      district: district,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

/// Represents a user-submitted moderation or safety report.
class ContentReport {
  const ContentReport({
    required this.id,
    required this.title,
    required this.reason,
    required this.reportedBy,
    this.isResolved = false,
  });

  final String id;
  final String title;
  final String reason;
  final String reportedBy;
  final bool isResolved;

  ContentReport copyWith({bool? isResolved}) {
    return ContentReport(
      id: id,
      title: title,
      reason: reason,
      reportedBy: reportedBy,
      isResolved: isResolved ?? this.isResolved,
    );
  }
}
