/// Represents a neighborhood update, help request, or community story.
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.timeAgo,
    required this.likesCount,
    this.isLiked = false,
    this.commentsCount = 0,
  });

  final String id;
  final String authorName;
  final String authorRole;
  final String title;
  final String description;
  final String category;
  final String location;
  final String timeAgo;
  final int likesCount;
  final bool isLiked;
  final int commentsCount;

  CommunityPost copyWith({
    String? id,
    String? authorName,
    String? authorRole,
    String? title,
    String? description,
    String? category,
    String? location,
    String? timeAgo,
    int? likesCount,
    bool? isLiked,
    int? commentsCount,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      timeAgo: timeAgo ?? this.timeAgo,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      commentsCount: commentsCount ?? this.commentsCount,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'authorName': authorName,
        'authorRole': authorRole,
        'title': title,
        'description': description,
        'category': category,
        'location': location,
        'timeAgo': timeAgo,
        'likesCount': likesCount,
        'isLiked': isLiked,
        'commentsCount': commentsCount,
      };

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      id: json['id'] as String,
      authorName: json['authorName'] as String,
      authorRole: json['authorRole'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      location: json['location'] as String,
      timeAgo: json['timeAgo'] as String,
      likesCount: json['likesCount'] as int,
      isLiked: json['isLiked'] as bool? ?? false,
      commentsCount: json['commentsCount'] as int? ?? 0,
    );
  }
}
