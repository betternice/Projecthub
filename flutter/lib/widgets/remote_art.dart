import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme.dart';

/// Network image with disk cache on native; plain [Image.network] on web
/// (cached_network_image is less reliable in browsers / CORS edge cases).
class RemoteArt extends StatelessWidget {
  const RemoteArt({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.fallback,
  });

  final String url;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final Widget? fallback;

  Widget get _placeholder => fallback ?? const ColoredBox(color: themeRaised);

  @override
  Widget build(BuildContext context) {
    final resolved = url.trim();
    if (resolved.isEmpty) return SizedBox(width: width, height: height, child: _placeholder);

    if (kIsWeb) {
      return Image.network(
        resolved,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        filterQuality: FilterQuality.medium,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(width: width, height: height, child: _placeholder);
        },
        errorBuilder: (_, __, ___) => SizedBox(width: width, height: height, child: _placeholder),
      );
    }

    return CachedNetworkImage(
      imageUrl: resolved,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 180),
      fadeOutDuration: const Duration(milliseconds: 120),
      placeholder: (_, __) => _placeholder,
      errorWidget: (_, __, ___) => _placeholder,
    );
  }
}
