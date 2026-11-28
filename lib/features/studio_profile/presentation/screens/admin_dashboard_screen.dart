import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/supabase_config.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/utils/image_provider_helper.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import 'public_profile_screen.dart';
import '../providers/studio_providers.dart';
import '../widgets/upload_work_modal.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controladores de perfil del estudio
  late TextEditingController _nameController;
  late TextEditingController _specialtyController;
  late TextEditingController _bioController;
  late TextEditingController _scheduleController;
  late TextEditingController _addressController;
  late TextEditingController _mapsUrlController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _whatsAppController;
  late TextEditingController _whatsAppMsgController;
  late TextEditingController _instagramController;
  late TextEditingController _facebookController;
  late TextEditingController _avatarUrlController;
  late TextEditingController _bannerUrlController;
  final TextEditingController _newTagController = TextEditingController();
  late TextEditingController _supabaseUrlController;
  late TextEditingController _supabaseKeyController;
  final ImagePicker _imagePicker = ImagePicker();
  bool _showAvatarUrlInput = false;
  bool _showBannerUrlInput = false;

  bool _isSavingProfile = false;
  bool _isSavingSupabase = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    final currentProfile = ref.read(studioProfileProvider).value;
    _nameController = TextEditingController(text: currentProfile?.name ?? '');
    _specialtyController =
        TextEditingController(text: currentProfile?.specialty ?? '');
    _bioController = TextEditingController(text: currentProfile?.bio ?? '');
    _scheduleController =
        TextEditingController(text: currentProfile?.schedule ?? '');
    _addressController =
        TextEditingController(text: currentProfile?.address ?? '');
    _mapsUrlController =
        TextEditingController(text: currentProfile?.mapsUrl ?? '');
    _latitudeController = TextEditingController(
        text: (currentProfile?.latitude ?? 19.4290).toString());
    _longitudeController = TextEditingController(
        text: (currentProfile?.longitude ?? -99.2078).toString());
    _whatsAppController =
        TextEditingController(text: currentProfile?.whatsAppNumber ?? '');
    _whatsAppMsgController = TextEditingController(
        text: currentProfile?.defaultWhatsAppMessage ?? '');
    _instagramController =
        TextEditingController(text: currentProfile?.instagramUrl ?? '');
    _facebookController =
        TextEditingController(text: currentProfile?.facebookUrl ?? '');
    _avatarUrlController =
        TextEditingController(text: currentProfile?.avatarUrl ?? '');
    _bannerUrlController =
        TextEditingController(text: currentProfile?.bannerUrl ?? '');
    _supabaseUrlController =
        TextEditingController(text: SupabaseConfig.url);
    _supabaseKeyController =
        TextEditingController(text: SupabaseConfig.anonKey);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _specialtyController.dispose();
    _bioController.dispose();
    _scheduleController.dispose();
    _addressController.dispose();
    _mapsUrlController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _whatsAppController.dispose();
    _whatsAppMsgController.dispose();
    _instagramController.dispose();
    _facebookController.dispose();
    _avatarUrlController.dispose();
    _bannerUrlController.dispose();
    _supabaseUrlController.dispose();
    _supabaseKeyController.dispose();
    _newTagController.dispose();
    super.dispose();
  }

  void _saveProfileChanges() async {
    setState(() => _isSavingProfile = true);
    final current = ref.read(studioProfileProvider).value;

    if (current != null) {
      final lat = double.tryParse(_latitudeController.text.trim()) ?? current.latitude;
      final lng = double.tryParse(_longitudeController.text.trim()) ?? current.longitude;

      final updated = current.copyWith(
        name: _nameController.text.trim(),
        specialty: _specialtyController.text.trim(),
        bio: _bioController.text.trim(),
        schedule: _scheduleController.text.trim(),
        address: _addressController.text.trim(),
        mapsUrl: _mapsUrlController.text.trim(),
        latitude: lat,
        longitude: lng,
        whatsAppNumber: _whatsAppController.text.trim(),
        defaultWhatsAppMessage: _whatsAppMsgController.text.trim(),
        instagramUrl: _instagramController.text.trim(),
        facebookUrl: _facebookController.text.trim(),
        avatarUrl: _avatarUrlController.text.trim(),
        bannerUrl: _bannerUrlController.text.trim(),
      );

      await ref.read(studioProfileProvider.notifier).updateProfile(updated);

      if (mounted) {
        setState(() => _isSavingProfile = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Datos y ubicación del estudio guardados con éxito!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  void _handleAddNewTag() async {
    final newTag = _newTagController.text.trim();
    if (newTag.isEmpty) return;

    await ref.read(studioProfileProvider.notifier).addNewCategory(newTag);
    _newTagController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Etiqueta "$newTag" dada de alta correctamente!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _selectPresetLocation(String name, String address, double lat, double lng) {
    setState(() {
      _addressController.text = address;
      _latitudeController.text = lat.toString();
      _longitudeController.text = lng.toString();
      _mapsUrlController.text = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ubicación preseleccionada: $name'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveSupabaseCredentials() async {
    final url = _supabaseUrlController.text.trim();
    final key = _supabaseKeyController.text.trim();

    if (url.isEmpty || key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa tanto la URL como la Anon Key de Supabase.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSavingSupabase = true);

    try {
      await SupabaseConfig.saveConfig(url, key);

      // Re-inicializar o inicializar el cliente
      try {
        await Supabase.initialize(
          url: url,
          anonKey: key,
        );
      } catch (e) {
        // Puede que ya esté inicializado
        debugPrint('Nota Supabase init: $e');
      }

      // Forzar recarga en el provider
      ref.invalidate(studioProfileProvider);
      ref.invalidate(portfolioListProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Conexión con Supabase configurada y sincronizada!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al conectar Supabase: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingSupabase = false);
      }
    }
  }

  Future<void> _pickAvatarImage() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setState(() {
          _avatarUrlController.text = base64Image;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Logo / Foto de perfil seleccionada! Recuerda guardar los cambios.'),
              backgroundColor: AppColors.success,
            ),
          );
        }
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

  Future<void> _pickBannerImage() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setState(() {
          _bannerUrlController.text = base64Image;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Imagen de Banner seleccionada! Recuerda guardar los cambios.'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al seleccionar banner: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _openUploadWorkModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => const UploadWorkModal(),
    );
  }

  void _logout() {
    ref.read(authProvider.notifier).logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PublicProfileScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // Protección de acceso: si no está autenticada, expulsar al Login
    if (!authState.isAuthenticated) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.gpp_bad_rounded, size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text(
                'Acceso No Autorizado',
                style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text('Inicia sesión como dueña para continuar.'),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const PublicProfileScreen(),
                        ),
                      );
                    },
                    child: const Text('Volver al Portafolio'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text('Iniciar Sesión'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final portfolioAsync = ref.watch(portfolioListProvider);
    final currentCategories = ref.watch(availableCategoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Panel de Dueña • Flakitha Nails',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: [
          // Botón Cerrar Sesión
          TextButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
            label: Text(
              'Cerrar Sesión',
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryPink,
          labelColor: AppColors.primaryPinkDark,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          tabs: const [
            Tab(
              icon: Icon(Icons.storefront_outlined, size: 20),
              text: 'Datos & Ubicación',
            ),
            Tab(
              icon: Icon(Icons.photo_library_outlined, size: 20),
              text: 'Gestor de Portafolio',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // PESTAÑA 1: Formulario reactivo de perfil del estudio y ubicación
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: MaxWidthContainer(
              maxWidth: 780,
              child: Card(
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Información del Estudio y Ubicación en Mapa',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Actualiza tu portafolio, redes y selecciona el punto exacto de tu estudio en el mapa.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Divider(height: 32, color: AppColors.surfaceMuted),

                      // Identidad
                      _buildSectionTitle('Identidad Visual'),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Estudio / Marca',
                          prefixIcon: Icon(Icons.badge_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _specialtyController,
                        decoration: const InputDecoration(
                          labelText: 'Especialidades (Separadas por puntos)',
                          hintText: 'Nail Artist • Manicure • Pedicure',
                          prefixIcon: Icon(Icons.spa_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Tarjeta de Selección y Vista Previa del Logo / Foto de Perfil
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surfaceMuted, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.roseGold, width: 2),
                                  ),
                                  child: CircleAvatar(
                                    radius: 32,
                                    backgroundColor: AppColors.surfaceMuted,
                                    backgroundImage: ImageProviderHelper.getImageProvider(
                                      _avatarUrlController.text,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Logo o Foto de Perfil',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Elige una imagen de tu celular o computadora (JPG o PNG).',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton.icon(
                                        onPressed: _pickAvatarImage,
                                        icon: const Icon(Icons.add_photo_alternate_rounded, size: 16),
                                        label: const Text('Subir Logo desde tus Archivos'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryPink,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                          textStyle: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _showAvatarUrlInput = !_showAvatarUrlInput;
                                  });
                                },
                                icon: Icon(
                                  _showAvatarUrlInput ? Icons.keyboard_arrow_up : Icons.link_rounded,
                                  size: 16,
                                  color: AppColors.primaryPinkDark,
                                ),
                                label: Text(
                                  _showAvatarUrlInput ? 'Ocultar campo URL' : 'O pegar enlace / URL externa',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: AppColors.primaryPinkDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            if (_showAvatarUrlInput) ...[
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _avatarUrlController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'URL o Data de Foto de Perfil',
                                  prefixIcon: Icon(Icons.link_rounded, size: 20),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Tarjeta de Selección y Vista Previa de la Imagen de Banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surfaceMuted, width: 1.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Imagen de Banner Superior',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Esta imagen aparece de cabecera detrás de tu perfil en la web.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                height: 95,
                                width: double.infinity,
                                child: ImageProviderHelper.buildAdaptiveImage(
                                  _bannerUrlController.text,
                                  fit: BoxFit.cover,
                                  placeholder: Container(color: AppColors.surfaceMuted),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _pickBannerImage,
                                  icon: const Icon(Icons.panorama_rounded, size: 16),
                                  label: const Text('Subir Banner desde tus Archivos'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryPink,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                    textStyle: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _showBannerUrlInput = !_showBannerUrlInput;
                                    });
                                  },
                                  icon: Icon(
                                    _showBannerUrlInput ? Icons.keyboard_arrow_up : Icons.link_rounded,
                                    size: 16,
                                    color: AppColors.primaryPinkDark,
                                  ),
                                  label: Text(
                                    _showBannerUrlInput ? 'Ocultar campo URL' : 'O pegar URL externa',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: AppColors.primaryPinkDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_showBannerUrlInput) ...[
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _bannerUrlController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'URL o Data de Imagen de Banner',
                                  prefixIcon: Icon(Icons.link_rounded, size: 20),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Gestión de Etiquetas / Categorías Dinámicas
                      _buildSectionTitle('Etiquetas y Tipos de Trabajo Activos'),
                      const SizedBox(height: 8),
                      Text(
                        'Crea etiquetas personalizadas si hiciste un servicio combinado (ej. Manicure + Gel, Jelish, Kapping, Soft Gel).',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Chips de categorías actuales
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: currentCategories.map((cat) {
                          return Chip(
                            label: Text(cat),
                            backgroundColor: AppColors.surfaceMuted,
                            labelStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 14),

                      // Input para dar de alta una nueva etiqueta
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _newTagController,
                              decoration: const InputDecoration(
                                labelText: 'Nueva etiqueta o combinación',
                                hintText: 'Ej. Manicure + Gel, Jelish...',
                                prefixIcon: Icon(Icons.new_label_outlined, size: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: _handleAddNewTag,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Dar de Alta'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roseGold,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // Ubicación Física y Punto en el Mapa
                      _buildSectionTitle('Punto en el Mapa y Dirección Física'),
                      const SizedBox(height: 8),
                      Text(
                        'Ingresa la dirección y las coordenadas (Latitud y Longitud) para colocar el pin en el mapa.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Selector rápido de zonas de ejemplo para pruebas
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ActionChip(
                              avatar: const Icon(Icons.pin_drop_rounded, size: 16),
                              label: const Text('Lomas de Chapultepec'),
                              onPressed: () => _selectPresetLocation(
                                'Lomas de Chapultepec',
                                'Av. Paseo de las Palmas 420, Lomas de Chapultepec, CDMX',
                                19.4290,
                                -99.2078,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ActionChip(
                              avatar: const Icon(Icons.pin_drop_rounded, size: 16),
                              label: const Text('Polanco'),
                              onPressed: () => _selectPresetLocation(
                                'Polanco',
                                'Av. Presidente Masaryk 310, Polanco, CDMX',
                                19.4326,
                                -99.1915,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ActionChip(
                              avatar: const Icon(Icons.pin_drop_rounded, size: 16),
                              label: const Text('Condesa / Roma'),
                              onPressed: () => _selectPresetLocation(
                                'Condesa',
                                'Av. Amsterdam 180, Hipódromo Condesa, CDMX',
                                19.4105,
                                -99.1695,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ActionChip(
                              avatar: const Icon(Icons.pin_drop_rounded, size: 16),
                              label: const Text('Del Valle / Insurgentes'),
                              onPressed: () => _selectPresetLocation(
                                'Del Valle',
                                'Av. Insurgentes Sur 1450, Col. Actipan, CDMX',
                                19.3712,
                                -99.1788,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Dirección Completa',
                          prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _latitudeController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Latitud (°)',
                                prefixIcon: Icon(Icons.explore_outlined, size: 20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextFormField(
                              controller: _longitudeController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Longitud (°)',
                                prefixIcon: Icon(Icons.explore_outlined, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _mapsUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Enlace Google Maps / Apple Maps',
                          prefixIcon: Icon(Icons.map_outlined, size: 20),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Biografía y Horarios
                      _buildSectionTitle('Biografía & Horarios'),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _bioController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Biografía del Estudio',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _scheduleController,
                        decoration: const InputDecoration(
                          labelText: 'Horario de Atención',
                          hintText: 'Lunes a Sábado: 10:00 AM - 7:00 PM',
                          prefixIcon: Icon(Icons.schedule_rounded, size: 20),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Canales de Contacto & Redes
                      _buildSectionTitle('WhatsApp y Redes Sociales'),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _whatsAppController,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono de WhatsApp (Con código de país)',
                          hintText: '5215587654321',
                          prefixIcon: Icon(Icons.chat_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _whatsAppMsgController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Mensaje Predeterminado de Cita',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _instagramController,
                        decoration: const InputDecoration(
                          labelText: 'URL Perfil de Instagram',
                          prefixIcon: Icon(Icons.camera_alt_outlined, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _facebookController,
                        decoration: const InputDecoration(
                          labelText: 'URL Página de Facebook',
                          prefixIcon: Icon(Icons.facebook_outlined, size: 20),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Botón Guardar Cambios
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSavingProfile ? null : _saveProfileChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryPink,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isSavingProfile
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Guardar Cambios del Estudio',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 36),
                      const Divider(height: 32, color: AppColors.surfaceMuted),

                      // SECCIÓN BASE DE DATOS EN LA NUBE (SUPABASE)
                      _buildSectionTitle('Conexión a Base de Datos en la Nube (Supabase)'),
                      const SizedBox(height: 6),
                      Text(
                        'Conecta tu base de datos Supabase para que los clientes vean tus fotos, videos y cambios de forma permanente en cualquier dispositivo.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: SupabaseConfig.isConfigured ? AppColors.success.withValues(alpha: 0.5) : AppColors.surfaceMuted,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  SupabaseConfig.isConfigured ? Icons.cloud_done_rounded : Icons.cloud_queue_rounded,
                                  color: SupabaseConfig.isConfigured ? AppColors.success : AppColors.roseGold,
                                  size: 24,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    SupabaseConfig.isConfigured
                                        ? 'Base de Datos Conectada y Sincronizada'
                                        : 'Modo Local (Sin Supabase conectado aún)',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _supabaseUrlController,
                              decoration: const InputDecoration(
                                labelText: 'Project URL de Supabase',
                                hintText: 'https://xyzcompany.supabase.co',
                                prefixIcon: Icon(Icons.link_rounded, size: 20),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _supabaseKeyController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'API Anon Key de Supabase',
                                hintText: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
                                prefixIcon: Icon(Icons.key_rounded, size: 20),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _isSavingSupabase ? null : _saveSupabaseCredentials,
                                icon: _isSavingSupabase
                                    ? const SizedBox(
                                        height: 16,
                                        width: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.save_rounded, size: 18),
                                label: Text(
                                  _isSavingSupabase ? 'Guardando...' : 'Guardar y Vincular Supabase',
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primaryPinkDark,
                                  side: const BorderSide(color: AppColors.roseGold),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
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

          // PESTAÑA 2: Gestor de Portafolio
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: MaxWidthContainer(
              maxWidth: 900,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner de acción para subir nuevo trabajo
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.surfaceMuted, width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.cardShadow,
                          blurRadius: 14,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Gestor de Trabajos y Diseños',
                                style: GoogleFonts.playfairDisplay(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sube fotos de alta calidad o videos cortos (Reels ≤30s) con etiquetas dinámicas.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _openUploadWorkModal,
                          icon: const Icon(Icons.add_photo_alternate_rounded,
                              size: 18),
                          label: const Text('Subir Trabajo'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryPink,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Lista de Trabajos existentes
                  portfolioAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryPink),
                    ),
                    error: (err, _) => Text('Error: $err'),
                    data: (items) {
                      if (items.isEmpty) {
                        return const Center(
                          child: Text('No hay trabajos en el portafolio.'),
                        );
                      }

                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            color: AppColors.surface,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  // Miniatura de la foto o video
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 65,
                                      height: 65,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ImageProviderHelper.buildAdaptiveImage(
                                            item.isVideo
                                                ? (item.thumbnailUrl ??
                                                    item.mediaUrl)
                                                : item.mediaUrl,
                                            fit: BoxFit.cover,
                                            placeholder:
                                                Container(color: AppColors.surfaceMuted),
                                            errorWidget:
                                                const Icon(Icons.broken_image),
                                          ),
                                          if (item.isVideo)
                                            Container(
                                              color: Colors.black38,
                                              child: const Icon(
                                                Icons.play_arrow_rounded,
                                                color: Colors.white,
                                                size: 24,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Datos del trabajo
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2.5),
                                              decoration: BoxDecoration(
                                                color: AppColors.surfaceMuted,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                item.category,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      AppColors.primaryPinkDark,
                                                ),
                                              ),
                                            ),
                                            if (item.isVideo) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2.5),
                                                decoration: BoxDecoration(
                                                  color: Colors.black87,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  'Reel ≤30s',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.title,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        if (item.technique != null)
                                          Text(
                                            item.technique!,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),

                                  // Botón eliminar trabajo
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.error,
                                    ),
                                    tooltip: 'Eliminar trabajo',
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('¿Eliminar diseño?'),
                                          content: Text(
                                              '¿Estás segura de eliminar "${item.title}" del portafolio?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(false),
                                              child: const Text('Cancelar'),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.error,
                                              ),
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(true),
                                              child: const Text('Eliminar'),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        await ref
                                            .read(portfolioListProvider.notifier)
                                            .deleteItem(item.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Trabajo eliminado correctamente.'),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryPinkDark,
        letterSpacing: 0.3,
      ),
    );
  }
}
