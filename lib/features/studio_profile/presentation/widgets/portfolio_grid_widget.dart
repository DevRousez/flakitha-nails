import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../domain/entities/portfolio_item.dart';
import '../../domain/entities/studio_profile.dart';
import 'image_detail_dialog.dart';
import 'video_story_player.dart';

class PortfolioGridWidget extends StatelessWidget {
  final List<PortfolioItem> items;
  final StudioProfile profile;

  const PortfolioGridWidget({
    super.key,
    required this.items,
    required this.profile,
  });

  void _onItemTapped(BuildContext context, PortfolioItem item) {
    if (item.isVideo) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => VideoStoryPlayerDialog(item: item),
      );
    } else {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => ImageDetailDialog(item: item, profile: profile),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.center,
        child: Column(
          children: [
            const Icon(Icons.spa_outlined, size: 48, color: AppColors.roseGold),
            const SizedBox(height: 12),
            Text(
              'No hay diseños en esta categoría todavía.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    // Determinar columnas según breakpoint responsive
    final crossAxisCount = ResponsiveLayout.isDesktop(context)
        ? 4
        : ResponsiveLayout.isTablet(context)
            ? 3
            : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.82, // Proporción editorial alargada para uñas
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _PortfolioCard(
          item: item,
          onTap: () => _onItemTapped(context, item),
        );
      },
    );
  }
}

class _PortfolioCard extends StatefulWidget {
  final PortfolioItem item;
  final VoidCallback onTap;

  const _PortfolioCard({
    required this.item,
    required this.onTap,
  });

  @override
  State<_PortfolioCard> createState() => _PortfolioCardState();
}

class _PortfolioCardState extends State<_PortfolioCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final imageDisplayUrl = widget.item.isVideo
        ? (widget.item.thumbnailUrl ?? widget.item.mediaUrl)
        : widget.item.mediaUrl;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _isHovered
              ? (Matrix4.identity()..translate(0, -4, 0))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered ? AppColors.primaryPink : AppColors.surfaceMuted,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? AppColors.primaryPink.withValues(alpha: 0.18)
                    : AppColors.cardShadow,
                blurRadius: _isHovered ? 16 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Imagen o miniatura
                CachedNetworkImage(
                  imageUrl: imageDisplayUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: AppColors.surfaceMuted,
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.roseGold,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.surfaceMuted,
                    child: const Icon(Icons.broken_image_outlined,
                        color: AppColors.roseGold),
                  ),
                ),

                // Gradiente inferior para legibilidad de títulos
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.55, 1.0],
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.75),
                      ],
                    ),
                  ),
                ),

                // Badge superior (Video/Reel o Categoría)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.item.isVideo) ...[
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Reel',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ] else ...[
                          Text(
                            widget.item.category,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Título y técnica en la parte inferior
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.item.title,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.item.technique != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.item.technique!,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
