/// Represents a local volunteer or environmental community event.
class CommunityEvent {
  const CommunityEvent({
    required this.id,
    required this.title,
    required this.organizer,
    required this.category,
    required this.dateLabel,
    required this.location,
    required this.volunteersJoined,
    required this.volunteersNeeded,
    this.isEnvironmental = false,
    this.isJoined = false,
  });

  final String id;
  final String title;
  final String organizer;
  final String category;
  final String dateLabel;
  final String location;
  final int volunteersJoined;
  final int volunteersNeeded;
  final bool isEnvironmental;
  final bool isJoined;

  double get fillProgress =>
      volunteersNeeded == 0 ? 1.0 : (volunteersJoined / volunteersNeeded).clamp(0.0, 1.0);

  CommunityEvent copyWith({
    String? id,
    String? title,
    String? organizer,
    String? category,
    String? dateLabel,
    String? location,
    int? volunteersJoined,
    int? volunteersNeeded,
    bool? isEnvironmental,
    bool? isJoined,
  }) {
    return CommunityEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      organizer: organizer ?? this.organizer,
      category: category ?? this.category,
      dateLabel: dateLabel ?? this.dateLabel,
      location: location ?? this.location,
      volunteersJoined: volunteersJoined ?? this.volunteersJoined,
      volunteersNeeded: volunteersNeeded ?? this.volunteersNeeded,
      isEnvironmental: isEnvironmental ?? this.isEnvironmental,
      isJoined: isJoined ?? this.isJoined,
    );
  }
}
