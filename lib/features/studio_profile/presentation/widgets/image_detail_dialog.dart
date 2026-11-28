import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/portfolio_item.dart';
import '../../domain/entities/studio_profile.dart';

class ImageDetailDialog extends StatelessWidget {
  final PortfolioItem item;
  final StudioProfile profile;

  const ImageDetailDialog({
    super.key,
    required this.item,
    required this.profile,
  });

  void _inquireDesignViaWhatsApp(BuildContext context) async {
    final cleanPhone = profile.whatsAppNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final message =
        '¡Hola Flakitha Nails! ✨ Me encantó este diseño de tu portafolio: "*${item.title}*" (${item.category}). ¿Podrías darme informes de precio y disponibilidad para agendar?';
    final url = 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';
    final uri = Uri.parse(url);

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580, maxHeight: 780),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 30,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Cabecera del diálogo
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            item.category,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryPinkDark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 22),
                          color: AppColors.textPrimary,
                        ),
                      ],
                    ),
                  ),

                  // Imagen con InteractiveViewer para zoom detallado
                  Flexible(
                    child: Container(
                      color: AppColors.surfaceMuted.withValues(alpha: 0.3),
                      child: InteractiveViewer(
                        panEnabled: true,
                        minScale: 1.0,
                        maxScale: 3.5,
                        child: CachedNetworkImage(
                          imageUrl: item.mediaUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const SizedBox(
                            height: 300,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryPink,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => const SizedBox(
                            height: 300,
                            child: Center(
                              child: Icon(Icons.broken_image_outlined, size: 50),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Información del trabajo y botón de WhatsApp
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (item.technique != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Técnica: ${item.technique!}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.roseGold,
                            ),
                          ),
                        ],
                        if (item.description != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            item.description!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),

                        // Botón de Cotizar / Agendar este diseño
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _inquireDesignViaWhatsApp(context),
                            icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                            label: const Text('Pedir cita para este diseño'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryPink,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              textStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
