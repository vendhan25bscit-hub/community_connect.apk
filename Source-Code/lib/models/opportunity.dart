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
    required this.requiredSkills,
    this.isSaved = false,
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
  final List<String> requiredSkills;
  final bool isSaved;

  Opportunity copyWith({bool? isSaved}) {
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
      requiredSkills: requiredSkills,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
