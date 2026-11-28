import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../providers/studio_providers.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/header_banner_widget.dart';
import '../widgets/location_card_widget.dart';
import '../widgets/portfolio_grid_widget.dart';
import '../widgets/quick_actions_widget.dart';

class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(studioProfileProvider);
    final portfolioItems = ref.watch(filteredPortfolioProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.spa_rounded,
              size: 20,
              color: AppColors.primaryPink,
            ),
            const SizedBox(width: 8),
            Text(
              'Flakitha Nails',
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryPink),
        ),
        error: (err, stack) => Center(
          child: Text(
            'Error al cargar el perfil: $err',
            style: const TextStyle(color: AppColors.error),
          ),
        ),
        data: (profile) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Cabecera con banner y foto de perfil
                HeaderBannerWidget(profile: profile),

                const SizedBox(height: 24),

                // Contenedor responsivo centrado para las secciones interactivas
                MaxWidthContainer(
                  child: Column(
                    children: [
                      // Acciones Rápidas (WhatsApp Hero, Instagram, Facebook)
                      QuickActionsWidget(profile: profile),

                      const SizedBox(height: 24),

                      // Tarjeta de Ubicación del Estudio con Marcador de Mapa
                      LocationCardWidget(
                        address: profile.address,
                        mapsUrl: profile.mapsUrl,
                        latitude: profile.latitude,
                        longitude: profile.longitude,
                      ),

                      const SizedBox(height: 36),

                      // Sección de Portafolio
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Portafolio de Diseños',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Inspírate en nuestros trabajos recientes',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${portfolioItems.length} trabajos',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.roseGold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Filtros por Categoría dinámicos (Chips)
                      const CategoryFilterChips(),

                      const SizedBox(height: 20),

                      // Cuadrícula responsive de trabajos (Fotos & Videos)
                      PortfolioGridWidget(
                        items: portfolioItems,
                        profile: profile,
                      ),

                      const SizedBox(height: 60),

                      // Footer sutil y elegante con acceso protegido para la dueña
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: AppColors.surfaceMuted,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Flakitha Nails Studio',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Belleza, higiene y diseño en tus manos.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Enlace discreto protegido exclusivamente para la dueña
                            InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.lock_outline_rounded,
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Acceso exclusivo Dueña',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
