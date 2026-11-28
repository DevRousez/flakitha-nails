# Flakitha Nails • Portafolio y Agenda Multiplataforma

Aplicación profesional multiplataforma (Web Responsive, Android e iOS) diseñada para el estudio boutique de uñas **"Flakitha Nails"** (especializado en Manicure, Pedicure y Nail Art).

---

## 🎨 1. Identidad Visual & Sistema de Diseño (UI/UX)
- **Concepto:** Femenino, moderno, boutique spa, estético e higiénico.
- **Paleta de Colores:**
  - `Fondo Principal`: Blanco hueso `#FAF9F6`
  - `Fondo Secundario`: Beige crema cálido `#F5EBE0`
  - `Acento Principal`: Palo de rosa empolvado `#D8A7B1`
  - `Detalles & Bordes`: Oro rosado / Terracota suave `#C89F9C`
  - `Texto Principal`: Gris carbón `#2B2D42` (máximo contraste y legibilidad)
- **Tipografía:**
  - Títulos y Marca: *Playfair Display*
  - Textos de contenido, badges y botones: *Plus Jakarta Sans*
- **Componentes:**
  - Tarjetas redondeadas `BorderRadius.circular(16)`
  - Sombras difusas tenues (`BoxShadow(color: Color(0x0C2B2D42), blurRadius: 16)`)
  - Breakpoints responsivos para Celular (<650px), Tablet (650-1024px) y Escritorio (>1024px).

---

## 🏗️ 2. Arquitectura de Software (Clean Architecture)
El proyecto está estructurado bajo las capas de **Domain**, **Data** y **Presentation** gestionadas reactivamente con **Riverpod**:

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart            # Paleta cromática oficial
│   │   └── app_constants.dart         # Categorías y mensajes de WhatsApp
│   ├── theme/
│   │   └── app_theme.dart             # ThemeData con Playfair y Plus Jakarta Sans
│   └── utils/
│       └── responsive_layout.dart     # Breakpoints y contenedor de ancho máximo
│
├── features/
│   ├── auth/                          # Módulo de Autenticación de la Dueña
│   │   └── presentation/screens/
│   │       └── login_screen.dart
│   │
│   └── studio_profile/                # Módulo Principal del Estudio
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── portfolio_item.dart
│       │   │   └── studio_profile.dart
│       │   └── repositories/
│       │       └── studio_repository.dart
│       ├── data/
│       │   ├── models/
│       │   │   ├── portfolio_item_model.dart
│       │   │   └── studio_profile_model.dart
│       │   └── repositories/
│       │       └── studio_repository_impl.dart
│       └── presentation/
│           ├── providers/
│           │   └── studio_providers.dart
│           ├── screens/
│           │   ├── public_profile_screen.dart   # Vista Clientas
│           │   └── admin_dashboard_screen.dart  # Vista Dueña
│           └── widgets/
│               ├── header_banner_widget.dart
│               ├── quick_actions_widget.dart    # WhatsApp, IG, FB
│               ├── location_card_widget.dart    # Google Maps / Apple Maps
│               ├── category_filter_chips.dart   # Filtros de uñas
│               ├── portfolio_grid_widget.dart   # Grid responsive
│               ├── video_story_player.dart      # Reproductor video Reels (≤30s)
│               ├── image_detail_dialog.dart     # Zoom interactivo + cotización
│               └── upload_work_modal.dart       # Formulario de subida
│
└── main.dart
```

---

## 🚀 3. Ejecución del Proyecto

### Requisitos previos
- Flutter SDK (versión 3.10+ o superior)
- Navegador Google Chrome (para Web) o Emulador Android/iOS

### Pasos locales
1. Instalar dependencias:
   ```bash
   flutter pub get
   ```
2. Ejecutar en Web:
   ```bash
   flutter run -d chrome
   ```
3. Ejecutar en Android:
   ```bash
   flutter run -d android
   ```

---

## 🔒 4. Seguridad y Control de Acceso (Solo Dueña)
- **Vista de Clientas:** No expone botones de administración en la cabecera. Es un portafolio limpio, estético y profesional.
- **Acceso Dueña:** Enlace discreto con icono de candado en el pie de página (`/admin`).
- **Credenciales autorizadas por defecto:**
  - **Correo:** `dueña@flakithanails.com`
  - **Contraseña:** `Flakitha2026!`
- **Cierre de sesión:** Botón directo en la barra superior del panel que invalida la sesión y regresa a la vista de clientas.

---

## 🏷️ 5. Etiquetas Dinámicas y Mapa con Pinpoint
- **Etiquetas y Servicios Personalizados:** La dueña puede registrar nuevas técnicas o combinaciones en cualquier momento (ej. *Manicure + Gel*, *Jelish*, *Kapping*, *Soft Gel*). Se reflejan automáticamente tanto en los filtros de la web pública como en el selector al subir nuevos trabajos.
- **Ubicación en el Mapa:** La dueña puede seleccionar zonas predefinidas o ingresar coordenadas exactas (Latitud y Longitud). El mapa muestra el pin interactivo del estudio con botón directo para abrir la ruta en Google Maps y Apple Maps.

---

## 🌐 6. Publicación en Vercel (Producción Web)

El proyecto incluye la configuración [`vercel.json`](vercel.json) optimizada para Single Page Applications (SPA) con reglas de reescritura de URLs y cabeceras de caché.

### Opción A: Despliegue con Vercel CLI
1. Compilar la versión de producción web de Flutter:
   ```bash
   flutter build web --release
   ```
2. Desplegar en Vercel:
   ```bash
   npx vercel --prod
   ```

### Opción B: Despliegue automático vía GitHub / Vercel Git Integration
1. Sube el repositorio a GitHub o GitLab.
2. Importa el proyecto en [vercel.com](https://vercel.com).
3. En la configuración de build de Vercel:
   - **Framework Preset:** Other
   - **Output Directory:** `build/web`
   - Si usas un runner con Flutter instalado (o GitHub Actions que ejecute `flutter build web --release` y envíe a Vercel), la web se actualizará automáticamente con cada push.
