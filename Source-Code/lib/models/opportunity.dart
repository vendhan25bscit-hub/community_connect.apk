/// Represents a discoverable volunteer opportunity on the Explore screen.
class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.imageLabel,
    required this.location,
    required this.date,
    required this.description,
    required this.category,
    required this.organization,
    this.isSaved = false,
  });

  final String id;
  final String title;
  final String imageLabel;
  final String location;
  final String date;
  final String description;
  final String category;
  final String organization;
  final bool isSaved;

  Opportunity copyWith({bool? isSaved}) {
    return Opportunity(
      id: id,
      title: title,
      imageLabel: imageLabel,
      location: location,
      date: date,
      description: description,
      category: category,
      organization: organization,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
