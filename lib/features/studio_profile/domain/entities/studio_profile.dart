class StudioProfile {
  final String id;
  final String name;
  final String specialty;
  final String bio;
  final String schedule;
  final String avatarUrl;
  final String bannerUrl;
  final String address;
  final String mapsUrl;
  final double latitude;
  final double longitude;
  final List<String> categories;
  final String whatsAppNumber;
  final String defaultWhatsAppMessage;
  final String instagramUrl;
  final String facebookUrl;

  const StudioProfile({
    required this.id,
    required this.name,
    required this.specialty,
    required this.bio,
    required this.schedule,
    required this.avatarUrl,
    required this.bannerUrl,
    required this.address,
    required this.mapsUrl,
    this.latitude = 19.4290,
    this.longitude = -99.2078,
    this.categories = const [
      'Todos',
      'Manicure',
      'Pedicure',
      'Acrílico / Gel',
      'Nail Art',
      'Jelish',
      'Soft Gel',
    ],
    required this.whatsAppNumber,
    required this.defaultWhatsAppMessage,
    required this.instagramUrl,
    required this.facebookUrl,
  });

  StudioProfile copyWith({
    String? id,
    String? name,
    String? specialty,
    String? bio,
    String? schedule,
    String? avatarUrl,
    String? bannerUrl,
    String? address,
    String? mapsUrl,
    double? latitude,
    double? longitude,
    List<String>? categories,
    String? whatsAppNumber,
    String? defaultWhatsAppMessage,
    String? instagramUrl,
    String? facebookUrl,
  }) {
    return StudioProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      bio: bio ?? this.bio,
      schedule: schedule ?? this.schedule,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      address: address ?? this.address,
      mapsUrl: mapsUrl ?? this.mapsUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      categories: categories ?? this.categories,
      whatsAppNumber: whatsAppNumber ?? this.whatsAppNumber,
      defaultWhatsAppMessage:
          defaultWhatsAppMessage ?? this.defaultWhatsAppMessage,
      instagramUrl: instagramUrl ?? this.instagramUrl,
      facebookUrl: facebookUrl ?? this.facebookUrl,
    );
  }
}
