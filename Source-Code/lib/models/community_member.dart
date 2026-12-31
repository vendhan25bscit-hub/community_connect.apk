/// Represents the active community member's profile, contact info, skills, and impact.
class CommunityMember {
  const CommunityMember({
    required this.name,
    required this.role,
    required this.neighborhood,
    required this.email,
    required this.phone,
    required this.photoPreset,
    required this.skills,
    required this.interests,
    required this.hoursVolunteered,
    required this.eventsAttended,
    required this.postsShared,
  });

  final String name;
  final String role;
  final String neighborhood;
  final String email;
  final String phone;
  final String photoPreset;
  final List<String> skills;
  final List<String> interests;
  final int hoursVolunteered;
  final int eventsAttended;
  final int postsShared;

  CommunityMember copyWith({
    String? name,
    String? role,
    String? neighborhood,
    String? email,
    String? phone,
    String? photoPreset,
    List<String>? skills,
    List<String>? interests,
    int? hoursVolunteered,
    int? eventsAttended,
    int? postsShared,
  }) {
    return CommunityMember(
      name: name ?? this.name,
      role: role ?? this.role,
      neighborhood: neighborhood ?? this.neighborhood,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoPreset: photoPreset ?? this.photoPreset,
      skills: skills ?? this.skills,
      interests: interests ?? this.interests,
      hoursVolunteered: hoursVolunteered ?? this.hoursVolunteered,
      eventsAttended: eventsAttended ?? this.eventsAttended,
      postsShared: postsShared ?? this.postsShared,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'role': role,
        'neighborhood': neighborhood,
        'email': email,
        'phone': phone,
        'photoPreset': photoPreset,
        'skills': skills,
        'interests': interests,
        'hoursVolunteered': hoursVolunteered,
        'eventsAttended': eventsAttended,
        'postsShared': postsShared,
      };

  factory CommunityMember.fromJson(Map<String, dynamic> json) {
    return CommunityMember(
      name: json['name'] as String,
      role: json['role'] as String,
      neighborhood: json['neighborhood'] as String,
      email: json['email'] as String? ?? 'aarav@volenta.org',
      phone: json['phone'] as String? ?? '+91 98765 43210',
      photoPreset: json['photoPreset'] as String? ?? 'cobalt',
      skills: (json['skills'] as List<dynamic>?)?.cast<String>() ??
          const <String>['First Aid', 'Event Coordination'],
      interests: (json['interests'] as List<dynamic>?)?.cast<String>() ??
          const <String>['Cleanups', 'Education'],
      hoursVolunteered: json['hoursVolunteered'] as int? ?? 24,
      eventsAttended: json['eventsAttended'] as int? ?? 6,
      postsShared: json['postsShared'] as int? ?? 3,
    );
  }
}
