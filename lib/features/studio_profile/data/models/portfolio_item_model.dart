import '../../domain/entities/portfolio_item.dart';

class PortfolioItemModel extends PortfolioItem {
  const PortfolioItemModel({
    required super.id,
    required super.title,
    required super.category,
    required super.mediaUrl,
    super.thumbnailUrl,
    super.mediaType,
    super.technique,
    super.description,
    required super.createdAt,
    super.likes,
  });

  factory PortfolioItemModel.fromEntity(PortfolioItem item) {
    return PortfolioItemModel(
      id: item.id,
      title: item.title,
      category: item.category,
      mediaUrl: item.mediaUrl,
      thumbnailUrl: item.thumbnailUrl,
      mediaType: item.mediaType,
      technique: item.technique,
      description: item.description,
      createdAt: item.createdAt,
      likes: item.likes,
    );
  }

  factory PortfolioItemModel.fromJson(Map<String, dynamic> json) {
    final rawType = json['media_type'] ?? json['mediaType'];
    final rawCreatedAt = json['created_at'] ?? json['createdAt'];

    return PortfolioItemModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      mediaUrl: (json['media_url'] ?? json['mediaUrl']) as String,
      thumbnailUrl: (json['thumbnail_url'] ?? json['thumbnailUrl']) as String?,
      mediaType: rawType == 'video' ? MediaType.video : MediaType.image,
      technique: json['technique'] as String?,
      description: json['description'] as String?,
      createdAt: rawCreatedAt != null
          ? DateTime.parse(rawCreatedAt as String)
          : DateTime.now(),
      likes: (json['likes'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'mediaUrl': mediaUrl,
      'thumbnailUrl': thumbnailUrl,
      'mediaType': mediaType == MediaType.video ? 'video' : 'image',
      'technique': technique,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
    };
  }

  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'media_url': mediaUrl,
      'thumbnail_url': thumbnailUrl,
      'media_type': mediaType == MediaType.video ? 'video' : 'image',
      'technique': technique,
      'description': description,
      'likes': likes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
