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
      id: (json['id'] as String?) ?? 'studio_flakitha_01',
      name: (json['name'] as String?) ?? 'Flakitha Nails',
      specialty: (json['specialty'] as String?) ?? 'Nail Artist • Manicure • Pedicure',
      bio: (json['bio'] as String?) ?? '',
      schedule: (json['schedule'] as String?) ?? '',
      avatarUrl: (json['avatar_url'] ?? json['avatarUrl'] ?? '') as String,
      bannerUrl: (json['banner_url'] ?? json['bannerUrl'] ?? '') as String,
      address: (json['address'] as String?) ?? '',
      mapsUrl: (json['maps_url'] ?? json['mapsUrl'] ?? '') as String,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 19.4290,
      longitude: (json['longitude'] as num?)?.toDouble() ?? -99.2078,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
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
      whatsAppNumber: (json['whatsapp_number'] ?? json['whatsAppNumber'] ?? '') as String,
      defaultWhatsAppMessage: (json['default_whatsapp_message'] ?? json['defaultWhatsAppMessage'] ?? '') as String,
      instagramUrl: (json['instagram_url'] ?? json['instagramUrl'] ?? '') as String,
      facebookUrl: (json['facebook_url'] ?? json['facebookUrl'] ?? '') as String,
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

  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'bio': bio,
      'schedule': schedule,
      'avatar_url': avatarUrl,
      'banner_url': bannerUrl,
      'address': address,
      'maps_url': mapsUrl,
      'latitude': latitude,
      'longitude': longitude,
      'categories': categories,
      'whatsapp_number': whatsAppNumber,
      'default_whatsapp_message': defaultWhatsAppMessage,
      'instagram_url': instagramUrl,
      'facebook_url': facebookUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
