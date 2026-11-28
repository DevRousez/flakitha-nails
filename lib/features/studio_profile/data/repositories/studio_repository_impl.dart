import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/supabase_config.dart';
import '../../domain/entities/portfolio_item.dart';
import '../../domain/entities/studio_profile.dart';
import '../../domain/repositories/studio_repository.dart';
import '../models/portfolio_item_model.dart';
import '../models/studio_profile_model.dart';

class StudioRepositoryImpl implements StudioRepository {
  static const String _profileKey = 'flakitha_nails_studio_profile';
  static const String _portfolioKey = 'flakitha_nails_portfolio_items';

  bool _initialized = false;

  SupabaseClient? get _supabase {
    try {
      if (SupabaseConfig.isConfigured) {
        return Supabase.instance.client;
      }
    } catch (_) {}
    return null;
  }

  // Estado inicial por defecto para primera carga
  StudioProfile _profile = const StudioProfile(
    id: 'studio_flakitha_01',
    name: 'Flakitha Nails',
    specialty: 'Nail Artist • Manicure Ruso • Pedicure Spa • Acrílico & Gel',
    bio:
        'Espacio boutique dedicado al cuidado estético, higiene rigurosa y diseños en tendencia. Especialistas en estructuras perfectas, esmaltado semipermanente y nail art a mano alzada.',
    schedule: 'Lunes a Sábado: 10:00 AM - 7:30 PM • Atención exclusiva con cita previa',
    avatarUrl:
        'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80',
    bannerUrl:
        'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=1200&q=80',
    address: 'Av. Paseo de las Palmas 420, Lomas de Chapultepec, CDMX',
    mapsUrl: 'https://maps.google.com/?q=19.4290,-99.2078',
    latitude: 19.4290,
    longitude: -99.2078,
    categories: [
      'Todos',
      'Manicure',
      'Pedicure',
      'Acrílico / Gel',
      'Nail Art',
      'Jelish',
      'Soft Gel',
    ],
    whatsAppNumber: '5215587654321',
    defaultWhatsAppMessage:
        '¡Hola Flakitha Nails! ✨ Vi tu portafolio y me gustaría consultar disponibilidad para agendar una cita de:',
    instagramUrl: 'https://instagram.com/flakitha_nails',
    facebookUrl: 'https://facebook.com/flakithanails',
  );

  final List<PortfolioItem> _portfolio = [
    PortfolioItem(
      id: 'p1',
      title: 'Glazed Donut & French Sutil',
      category: 'Nail Art',
      mediaUrl:
          'https://images.unsplash.com/photo-1632345031435-8727f6897d53?auto=format&fit=crop&w=800&q=80',
      mediaType: MediaType.image,
      technique: 'Esmaltado semipermanente con polvo perlado cromo',
      description: 'Efecto perlado sobre base nude rosada con línea francesa micro.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      likes: 142,
    ),
    PortfolioItem(
      id: 'p2',
      title: 'Acrílico Escultural Almond Nude',
      category: 'Acrílico / Gel',
      mediaUrl:
          'https://images.unsplash.com/photo-1604654894610-df63bc536371?auto=format&fit=crop&w=800&q=80',
      mediaType: MediaType.image,
      technique: 'Estructura en acrílico cover nude con sellado de cutícula',
      description: 'Forma almendrada clásica con acabado brillante de alta durabilidad.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      likes: 210,
    ),
    PortfolioItem(
      id: 'p3',
      title: 'Brillo High Gloss en Movimiento',
      category: 'Acrílico / Gel',
      mediaUrl:
          'https://assets.mixkit.co/videos/preview/mixkit-woman-showing-her-manicure-40810-large.mp4',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?auto=format&fit=crop&w=800&q=80',
      mediaType: MediaType.video,
      technique: 'Top coat diamante ultrabrillante con micro-destellos',
      description: 'Video corto mostrando el reflejo y la nivelación perfecta de la uña.',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      likes: 389,
    ),
    PortfolioItem(
      id: 'p4',
      title: 'Manicure Ruso & Nude Minimalista',
      category: 'Manicure',
      mediaUrl:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=800&q=80',
      mediaType: MediaType.image,
      technique: 'Manicure combinado con fresas de diamante y esmaltado bajo cutícula',
      description: 'Limpieza profunda que garantiza crecimiento impecable hasta por 4 semanas.',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      likes: 98,
    ),
    PortfolioItem(
      id: 'p5',
      title: 'Pedicure Spa Jelly & Esmaltado Soft Rose',
      category: 'Pedicure',
      mediaUrl:
          'https://images.unsplash.com/photo-1519415510236-718bdfcd89c8?auto=format&fit=crop&w=800&q=80',
      mediaType: MediaType.image,
      technique: 'Exfoliación hidratante con sales marinas y gelatina aromática',
      description: 'Tratamiento completo de callosidades y esmaltado semipermanente duradero.',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      likes: 125,
    ),
    PortfolioItem(
      id: 'p6',
      title: 'Geometría Abstracta & Hoja de Oro',
      category: 'Nail Art',
      mediaUrl:
          'https://images.unsplash.com/photo-1576426863848-c21f53c60b19?auto=format&fit=crop&w=800&q=80',
      mediaType: MediaType.image,
      technique: 'Mano alzada en gel paint y aplicación de pan de oro 24k',
      description: 'Diseño asimétrico elegante sobre tonos beige y rosa palo.',
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      likes: 177,
    ),
  ];

  Future<void> _ensureInitialized() async {
    if (_initialized) return;

    // 1. Cargar caché local primero para rapidez
    try {
      final prefs = await SharedPreferences.getInstance();

      final rawProfile = prefs.getString(_profileKey);
      if (rawProfile != null) {
        final Map<String, dynamic> json = jsonDecode(rawProfile);
        _profile = StudioProfileModel.fromJson(json);
      }

      final rawPortfolio = prefs.getString(_portfolioKey);
      if (rawPortfolio != null) {
        final List<dynamic> list = jsonDecode(rawPortfolio);
        _portfolio.clear();
        _portfolio.addAll(
          list.map((e) => PortfolioItemModel.fromJson(e as Map<String, dynamic>)),
        );
      }
    } catch (_) {}

    // 2. Si Supabase está conectado, sincronizar en la nube
    final client = _supabase;
    if (client != null) {
      try {
        final profileData = await client
            .from('studio_profile')
            .select()
            .eq('id', 'studio_flakitha_01')
            .maybeSingle();

        if (profileData != null) {
          _profile = StudioProfileModel.fromJson(profileData);
          await _saveLocalProfile();
        } else {
          // Si la tabla en Supabase está vacía, subir perfil inicial
          final model = StudioProfileModel.fromEntity(_profile);
          await client.from('studio_profile').upsert(model.toSupabaseJson());
        }

        final List<dynamic> portfolioData = await client
            .from('portfolio_items')
            .select()
            .order('created_at', ascending: false);

        if (portfolioData.isNotEmpty) {
          _portfolio.clear();
          _portfolio.addAll(
            portfolioData
                .map((e) => PortfolioItemModel.fromJson(e as Map<String, dynamic>)),
          );
          await _saveLocalPortfolio();
        } else if (_portfolio.isNotEmpty) {
          // Si la tabla de trabajos en Supabase está vacía, subir los de prueba iniciales
          final listJson = _portfolio
              .map((e) => PortfolioItemModel.fromEntity(e).toSupabaseJson())
              .toList();
          await client.from('portfolio_items').insert(listJson);
        }
      } catch (e) {
        print('Nota: Conexión con Supabase en espera o sin conexión: $e');
      }
    }

    _initialized = true;
  }

  Future<void> _saveLocalProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final model = StudioProfileModel.fromEntity(_profile);
      await prefs.setString(_profileKey, jsonEncode(model.toJson()));
    } catch (_) {}
  }

  Future<void> _saveLocalPortfolio() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final listJson = _portfolio
          .map((e) => PortfolioItemModel.fromEntity(e).toJson())
          .toList();
      await prefs.setString(_portfolioKey, jsonEncode(listJson));
    } catch (_) {}
  }

  @override
  Future<StudioProfile> getStudioProfile() async {
    await _ensureInitialized();
    return _profile;
  }

  @override
  Future<void> updateStudioProfile(StudioProfile profile) async {
    _profile = profile;
    await _saveLocalProfile();

    final client = _supabase;
    if (client != null) {
      try {
        final model = StudioProfileModel.fromEntity(profile);
        await client.from('studio_profile').upsert(model.toSupabaseJson());
      } catch (e) {
        print('Error al guardar en Supabase: $e');
      }
    }
  }

  @override
  Future<void> addCategory(String category) async {
    await _ensureInitialized();
    final cleanCategory = category.trim();
    if (cleanCategory.isEmpty) return;

    final exists = _profile.categories.any(
      (c) => c.toLowerCase() == cleanCategory.toLowerCase(),
    );

    if (!exists) {
      final updatedCategories = List<String>.from(_profile.categories)..add(cleanCategory);
      _profile = _profile.copyWith(categories: updatedCategories);
      await updateStudioProfile(_profile);
    }
  }

  @override
  Future<List<PortfolioItem>> getPortfolioItems({String? category}) async {
    await _ensureInitialized();
    if (category == null || category == 'Todos' || category.isEmpty) {
      return List.unmodifiable(_portfolio);
    }
    return _portfolio
        .where((item) => item.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  @override
  Future<PortfolioItem> addPortfolioItem({
    required String title,
    required String category,
    required String technique,
    required String description,
    required MediaType mediaType,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    await _ensureInitialized();
    await addCategory(category);

    final isBase64Image = fileName.endsWith('.png') || fileName.endsWith('.jpg') || fileName.endsWith('.jpeg');
    final mediaUrl = mediaType == MediaType.video
        ? 'https://assets.mixkit.co/videos/preview/mixkit-woman-showing-her-manicure-40810-large.mp4'
        : (isBase64Image
            ? 'data:image/jpeg;base64,${base64Encode(fileBytes)}'
            : 'https://images.unsplash.com/photo-1632345031435-8727f6897d53?auto=format&fit=crop&w=800&q=80');

    final newItem = PortfolioItem(
      id: 'item_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      technique: technique,
      description: description,
      createdAt: DateTime.now(),
      likes: 0,
    );

    _portfolio.insert(0, newItem);
    await _saveLocalPortfolio();

    final client = _supabase;
    if (client != null) {
      try {
        final model = PortfolioItemModel.fromEntity(newItem);
        await client.from('portfolio_items').insert(model.toSupabaseJson());
      } catch (e) {
        print('Error al insertar trabajo en Supabase: $e');
      }
    }

    return newItem;
  }

  @override
  Future<void> deletePortfolioItem(String itemId) async {
    await _ensureInitialized();
    _portfolio.removeWhere((item) => item.id == itemId);
    await _saveLocalPortfolio();

    final client = _supabase;
    if (client != null) {
      try {
        await client.from('portfolio_items').delete().eq('id', itemId);
      } catch (e) {
        print('Error al eliminar de Supabase: $e');
      }
    }
  }
}
