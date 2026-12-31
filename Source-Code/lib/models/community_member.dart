/// Represents the active community member's profile and impact summary.
class CommunityMember {
  const CommunityMember({
    required this.name,
    required this.role,
    required this.neighborhood,
    required this.hoursVolunteered,
    required this.eventsAttended,
    required this.postsShared,
  });

  final String name;
  final String role;
  final String neighborhood;
  final int hoursVolunteered;
  final int eventsAttended;
  final int postsShared;

  CommunityMember copyWith({
    String? name,
    String? role,
    String? neighborhood,
    int? hoursVolunteered,
    int? eventsAttended,
    int? postsShared,
  }) {
    return CommunityMember(
      name: name ?? this.name,
      role: role ?? this.role,
      neighborhood: neighborhood ?? this.neighborhood,
      hoursVolunteered: hoursVolunteered ?? this.hoursVolunteered,
      eventsAttended: eventsAttended ?? this.eventsAttended,
      postsShared: postsShared ?? this.postsShared,
    );
  }
}
