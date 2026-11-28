import 'dart:typed_data';
import '../entities/portfolio_item.dart';
import '../entities/studio_profile.dart';

abstract class StudioRepository {
  /// Obtiene la información del perfil del estudio
  Future<StudioProfile> getStudioProfile();

  /// Actualiza los datos de perfil, redes y ubicación del estudio
  Future<void> updateStudioProfile(StudioProfile profile);

  /// Agrega una nueva categoría/etiqueta personalizada creada por la dueña
  Future<void> addCategory(String category);

  /// Obtiene los elementos del portafolio con filtro opcional de categoría
  Future<List<PortfolioItem>> getPortfolioItems({String? category});

  /// Sube un nuevo trabajo fotográfico o video al portafolio
  Future<PortfolioItem> addPortfolioItem({
    required String title,
    required String category,
    required String technique,
    required String description,
    required MediaType mediaType,
    required Uint8List fileBytes,
    required String fileName,
  });

  /// Elimina un trabajo existente del portafolio
  Future<void> deletePortfolioItem(String itemId);
}
