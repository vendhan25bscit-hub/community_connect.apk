/// Lifecycle states for a volunteer's opportunity application.
enum ApplicationStatus {
  pending,
  approved,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case ApplicationStatus.pending:
        return 'Pending';
      case ApplicationStatus.approved:
        return 'Approved';
      case ApplicationStatus.completed:
        return 'Completed';
      case ApplicationStatus.cancelled:
        return 'Cancelled';
    }
  }

  /// Applications may only be cancelled while pending or approved.
  bool get canCancel =>
      this == ApplicationStatus.pending || this == ApplicationStatus.approved;
}

/// Tracks a volunteer's application to an opportunity and its current status.
class VolunteerApplication {
  const VolunteerApplication({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.organization,
    required this.date,
    required this.location,
    required this.status,
    required this.appliedAtLabel,
  });

  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String organization;
  final String date;
  final String location;
  final ApplicationStatus status;
  final String appliedAtLabel;

  VolunteerApplication copyWith({ApplicationStatus? status}) {
    return VolunteerApplication(
      id: id,
      opportunityId: opportunityId,
      opportunityTitle: opportunityTitle,
      organization: organization,
      date: date,
      location: location,
      status: status ?? this.status,
      appliedAtLabel: appliedAtLabel,
    );
  }
}
