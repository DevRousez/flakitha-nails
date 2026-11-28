import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Helper para soportar URLs de internet (http/https), imágenes en Base64 locales (data:image) y Assets
class ImageProviderHelper {
  static ImageProvider getImageProvider(String source) {
    final clean = source.trim();
    if (clean.startsWith('data:image')) {
      try {
        final commaIndex = clean.indexOf(',');
        final base64String = commaIndex != -1 ? clean.substring(commaIndex + 1) : clean;
        return MemoryImage(base64Decode(base64String));
      } catch (_) {
        return const AssetImage('assets/images/.gitkeep');
      }
    } else if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return CachedNetworkImageProvider(clean);
    } else {
      return AssetImage(clean);
    }
  }

  static Widget buildAdaptiveImage(
    String source, {
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    double? width,
    double? height,
  }) {
    final clean = source.trim();
    if (clean.startsWith('data:image')) {
      try {
        final commaIndex = clean.indexOf(',');
        final base64String = commaIndex != -1 ? clean.substring(commaIndex + 1) : clean;
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, __, ___) =>
              errorWidget ?? const Icon(Icons.broken_image_outlined),
        );
      } catch (_) {
        return errorWidget ?? const Icon(Icons.broken_image_outlined);
      }
    } else if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: clean,
        fit: fit,
        width: width,
        height: height,
        placeholder: placeholder != null ? (_, __) => placeholder : null,
        errorWidget: errorWidget != null ? (_, __, ___) => errorWidget : null,
      );
    } else {
      return Image.asset(
        clean,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) =>
            errorWidget ?? const Icon(Icons.broken_image_outlined),
      );
    }
  }
}
