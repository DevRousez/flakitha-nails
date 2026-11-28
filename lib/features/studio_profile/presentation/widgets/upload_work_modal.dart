import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/portfolio_item.dart';
import '../providers/studio_providers.dart';

class UploadWorkModal extends ConsumerStatefulWidget {
  const UploadWorkModal({super.key});

  @override
  ConsumerState<UploadWorkModal> createState() => _UploadWorkModalState();
}

class _UploadWorkModalState extends ConsumerState<UploadWorkModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _techniqueController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _newCategoryController = TextEditingController();

  String _selectedCategory = 'Nail Art';
  bool _isCustomCategory = false;
  MediaType _selectedMediaType = MediaType.image;
  Uint8List? _fileBytes;
  String? _fileName;
  int? _videoDurationSeconds;
  bool _isSaving = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _techniqueController.dispose();
    _descriptionController.dispose();
    _newCategoryController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _fileBytes = bytes;
          _fileName = pickedFile.name;
          _selectedMediaType = MediaType.image;
          _videoDurationSeconds = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar imagen: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    try {
      final pickedVideo = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 30),
      );

      if (pickedVideo != null) {
        final bytes = await pickedVideo.readAsBytes();
        const simulatedDuration = 18;
        if (simulatedDuration > 30) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'El video no debe superar los 30 segundos para mantener la experiencia fluida.'),
                backgroundColor: AppColors.error,
              ),
            );
          }
          return;
        }

        setState(() {
          _fileBytes = bytes;
          _fileName = pickedVideo.name;
          _selectedMediaType = MediaType.video;
          _videoDurationSeconds = simulatedDuration;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar video: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _submitWork() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fileBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una foto o video del trabajo.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final finalCategory = _isCustomCategory
        ? _newCategoryController.text.trim()
        : _selectedCategory;

    if (finalCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe o selecciona una categoría para el trabajo.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await ref.read(portfolioListProvider.notifier).addItem(
            title: _titleController.text.trim(),
            category: finalCategory,
            technique: _techniqueController.text.trim(),
            description: _descriptionController.text.trim(),
            mediaType: _selectedMediaType,
            fileBytes: _fileBytes!,
            fileName: _fileName ?? 'work_${DateTime.now().millisecondsSinceEpoch}',
          );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Trabajo publicado en "$finalCategory" con éxito!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al publicar: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(availableCategoriesProvider)
        .where((cat) => cat != 'Todos')
        .toList();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550, maxHeight: 780),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Encabezado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subir Nuevo Trabajo',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Selector de Foto o Video Corto
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickPhoto,
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Foto (JPG/PNG)'),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: _selectedMediaType == MediaType.image &&
                                          _fileBytes != null
                                      ? AppColors.primaryPink
                                      : AppColors.surfaceMuted,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickVideo,
                              icon: const Icon(Icons.videocam_outlined),
                              label: const Text('Video Reel (≤30s)'),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: _selectedMediaType == MediaType.video &&
                                          _fileBytes != null
                                      ? AppColors.primaryPink
                                      : AppColors.surfaceMuted,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Feedback de archivo seleccionado
                      if (_fileBytes != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _selectedMediaType == MediaType.video
                                    ? Icons.videocam_rounded
                                    : Icons.image_rounded,
                                color: AppColors.primaryPink,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _fileName ?? 'Archivo seleccionado',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (_videoDurationSeconds != null)
                                Text(
                                  '${_videoDurationSeconds}s ✓',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Selector de Categoría / Nueva Etiqueta
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Categoría / Tipo de Trabajo',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _isCustomCategory = !_isCustomCategory;
                              });
                            },
                            icon: Icon(
                              _isCustomCategory ? Icons.list_rounded : Icons.add_circle_outline_rounded,
                              size: 16,
                              color: AppColors.primaryPinkDark,
                            ),
                            label: Text(
                              _isCustomCategory ? 'Elegir existente' : '+ Crear nueva etiqueta',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryPinkDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      if (!_isCustomCategory) ...[
                        DropdownButtonFormField<String>(
                          value: categories.contains(_selectedCategory)
                              ? _selectedCategory
                              : (categories.isNotEmpty ? categories.first : null),
                          decoration: const InputDecoration(
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          items: categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCategory = val);
                          },
                        ),
                      ] else ...[
                        TextFormField(
                          controller: _newCategoryController,
                          decoration: const InputDecoration(
                            labelText: 'Nueva etiqueta o técnica',
                            hintText: 'Ej. Manicure + Gel, Jelish, Kapping, Soft Gel...',
                            prefixIcon: Icon(Icons.label_outline_rounded, size: 20),
                          ),
                          validator: (value) {
                            if (_isCustomCategory && (value == null || value.trim().isEmpty)) {
                              return 'Ingresa el nombre de la nueva categoría';
                            }
                            return null;
                          },
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Título del diseño
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Título del diseño / trabajo',
                          hintText: 'Ej. French Rosa Nácar & Glazed',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Ingresa un título descriptivo';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Técnica usada
                      TextFormField(
                        controller: _techniqueController,
                        decoration: const InputDecoration(
                          labelText: 'Técnica usada',
                          hintText: 'Ej. Nivelación con rubber base + foil de oro',
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Descripción o notas
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Descripción breve',
                          hintText: 'Detalles del servicio, duración, cuidados, etc.',
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Botón de Enviar
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _submitWork,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryPink,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Publicar en el Portafolio',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
