import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/studio_repository_impl.dart';
import '../../domain/entities/portfolio_item.dart';
import '../../domain/entities/studio_profile.dart';
import '../../domain/repositories/studio_repository.dart';

/// Instancia única del repositorio
final studioRepositoryProvider = Provider<StudioRepository>((ref) {
  return StudioRepositoryImpl();
});

/// Proveedor del perfil del estudio
final studioProfileProvider =
    AsyncNotifierProvider<StudioProfileNotifier, StudioProfile>(
  StudioProfileNotifier.new,
);

class StudioProfileNotifier extends AsyncNotifier<StudioProfile> {
  @override
  Future<StudioProfile> build() async {
    final repository = ref.watch(studioRepositoryProvider);
    return repository.getStudioProfile();
  }

  Future<void> updateProfile(StudioProfile updated) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(studioRepositoryProvider);
      await repository.updateStudioProfile(updated);
      return updated;
    });
  }

  Future<void> addNewCategory(String category) async {
    final repository = ref.read(studioRepositoryProvider);
    await repository.addCategory(category);
    final current = state.value;
    if (current != null && !current.categories.contains(category)) {
      final updatedCategories = List<String>.from(current.categories)..add(category);
      state = AsyncValue.data(current.copyWith(categories: updatedCategories));
    }
  }
}

/// Categorías disponibles dinámicamente gestionadas por la dueña
final availableCategoriesProvider = Provider<List<String>>((ref) {
  final profileAsync = ref.watch(studioProfileProvider);
  return profileAsync.maybeWhen(
    data: (p) => p.categories,
    orElse: () => const [
      'Todos',
      'Manicure',
      'Pedicure',
      'Acrílico / Gel',
      'Nail Art',
      'Jelish',
      'Soft Gel',
    ],
  );
});

/// Categoría actualmente seleccionada en los filtros
final selectedCategoryProvider = StateProvider<String>((ref) => 'Todos');

/// Proveedor de la lista de trabajos del portafolio
final portfolioListProvider =
    AsyncNotifierProvider<PortfolioNotifier, List<PortfolioItem>>(
  PortfolioNotifier.new,
);

class PortfolioNotifier extends AsyncNotifier<List<PortfolioItem>> {
  @override
  Future<List<PortfolioItem>> build() async {
    final repository = ref.watch(studioRepositoryProvider);
    return repository.getPortfolioItems();
  }

  Future<void> addItem({
    required String title,
    required String category,
    required String technique,
    required String description,
    required MediaType mediaType,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    final repository = ref.read(studioRepositoryProvider);
    final newItem = await repository.addPortfolioItem(
      title: title,
      category: category,
      technique: technique,
      description: description,
      mediaType: mediaType,
      fileBytes: fileBytes,
      fileName: fileName,
    );

    // Si la categoría es nueva, refrescamos el perfil del estudio para que aparezca en chips
    ref.invalidate(studioProfileProvider);

    state = AsyncValue.data([newItem, ...?state.value]);
  }

  Future<void> deleteItem(String id) async {
    final repository = ref.read(studioRepositoryProvider);
    await repository.deletePortfolioItem(id);
    state = AsyncValue.data(
      (state.value ?? []).where((item) => item.id != id).toList(),
    );
  }
}

/// Proveedor filtrado reactivamente por categoría
final filteredPortfolioProvider = Provider<List<PortfolioItem>>((ref) {
  final category = ref.watch(selectedCategoryProvider);
  final itemsAsync = ref.watch(portfolioListProvider);

  return itemsAsync.maybeWhen(
    data: (items) {
      if (category == 'Todos') return items;
      return items
          .where((item) => item.category.toLowerCase() == category.toLowerCase())
          .toList();
    },
    orElse: () => [],
  );
});
