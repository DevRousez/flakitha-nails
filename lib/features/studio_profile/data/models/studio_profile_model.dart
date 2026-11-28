import '../../domain/entities/studio_profile.dart';

class StudioProfileModel extends StudioProfile {
  const StudioProfileModel({
    required super.id,
    required super.name,
    required super.specialty,
    required super.bio,
    required super.schedule,
    required super.avatarUrl,
    required super.bannerUrl,
    required super.address,
    required super.mapsUrl,
    super.latitude,
    super.longitude,
    super.categories,
    required super.whatsAppNumber,
    required super.defaultWhatsAppMessage,
    required super.instagramUrl,
    required super.facebookUrl,
  });

  factory StudioProfileModel.fromEntity(StudioProfile profile) {
    return StudioProfileModel(
      id: profile.id,
      name: profile.name,
      specialty: profile.specialty,
      bio: profile.bio,
      schedule: profile.schedule,
      avatarUrl: profile.avatarUrl,
      bannerUrl: profile.bannerUrl,
      address: profile.address,
      mapsUrl: profile.mapsUrl,
      latitude: profile.latitude,
      longitude: profile.longitude,
      categories: profile.categories,
      whatsAppNumber: profile.whatsAppNumber,
      defaultWhatsAppMessage: profile.defaultWhatsAppMessage,
      instagramUrl: profile.instagramUrl,
      facebookUrl: profile.facebookUrl,
    );
  }

  factory StudioProfileModel.fromJson(Map<String, dynamic> json) {
    return StudioProfileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      specialty: json['specialty'] as String,
      bio: json['bio'] as String,
      schedule: json['schedule'] as String,
      avatarUrl: json['avatarUrl'] as String,
      bannerUrl: json['bannerUrl'] as String,
      address: json['address'] as String,
      mapsUrl: json['mapsUrl'] as String,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 19.4290,
      longitude: (json['longitude'] as num?)?.toDouble() ?? -99.2078,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [
            'Todos',
            'Manicure',
            'Pedicure',
            'Acrílico / Gel',
            'Nail Art',
            'Jelish',
            'Soft Gel',
          ],
      whatsAppNumber: json['whatsAppNumber'] as String,
      defaultWhatsAppMessage: json['defaultWhatsAppMessage'] as String,
      instagramUrl: json['instagramUrl'] as String,
      facebookUrl: json['facebookUrl'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'bio': bio,
      'schedule': schedule,
      'avatarUrl': avatarUrl,
      'bannerUrl': bannerUrl,
      'address': address,
      'mapsUrl': mapsUrl,
      'latitude': latitude,
      'longitude': longitude,
      'categories': categories,
      'whatsAppNumber': whatsAppNumber,
      'defaultWhatsAppMessage': defaultWhatsAppMessage,
      'instagramUrl': instagramUrl,
      'facebookUrl': facebookUrl,
    };
  }
}
