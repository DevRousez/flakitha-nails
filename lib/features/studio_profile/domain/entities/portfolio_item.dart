enum MediaType { image, video }

class PortfolioItem {
  final String id;
  final String title;
  final String category;
  final String mediaUrl;
  final String? thumbnailUrl;
  final MediaType mediaType;
  final String? technique;
  final String? description;
  final DateTime createdAt;
  final int likes;

  const PortfolioItem({
    required this.id,
    required this.title,
    required this.category,
    required this.mediaUrl,
    this.thumbnailUrl,
    this.mediaType = MediaType.image,
    this.technique,
    this.description,
    required this.createdAt,
    this.likes = 0,
  });

  bool get isVideo => mediaType == MediaType.video;

  PortfolioItem copyWith({
    String? id,
    String? title,
    String? category,
    String? mediaUrl,
    String? thumbnailUrl,
    MediaType? mediaType,
    String? technique,
    String? description,
    DateTime? createdAt,
    int? likes,
  }) {
    return PortfolioItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mediaType: mediaType ?? this.mediaType,
      technique: technique ?? this.technique,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
    );
  }
}
