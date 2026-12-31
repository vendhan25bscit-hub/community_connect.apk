/// Represents a discoverable volunteer opportunity on the Explore screen.
class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.imageLabel,
    required this.location,
    required this.date,
    required this.dateBucket,
    required this.description,
    required this.category,
    required this.organization,
    required this.organizationAbout,
    required this.organizationContact,
    required this.requiredSkills,
    this.isSaved = false,
    this.isApplied = false,
  });

  final String id;
  final String title;
  final String imageLabel;
  final String location;
  final String date;
  final String dateBucket;
  final String description;
  final String category;
  final String organization;
  final String organizationAbout;
  final String organizationContact;
  final List<String> requiredSkills;
  final bool isSaved;
  final bool isApplied;

  Opportunity copyWith({
    bool? isSaved,
    bool? isApplied,
  }) {
    return Opportunity(
      id: id,
      title: title,
      imageLabel: imageLabel,
      location: location,
      date: date,
      dateBucket: dateBucket,
      description: description,
      category: category,
      organization: organization,
      organizationAbout: organizationAbout,
      organizationContact: organizationContact,
      requiredSkills: requiredSkills,
      isSaved: isSaved ?? this.isSaved,
      isApplied: isApplied ?? this.isApplied,
    );
  }
}
