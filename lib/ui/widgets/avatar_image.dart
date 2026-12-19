import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/media_storage_service.dart';

/// Displays an image stored in private app storage or a newly picked preview file.
class PrivateMediaImage extends StatelessWidget {
  const PrivateMediaImage({
    super.key,
    this.storedPath,
    this.localPreviewPath,
    this.width = 56,
    this.height = 56,
    this.borderRadius = 12,
    this.fallbackIcon = Icons.person_outline_rounded,
    this.fallbackLabel,
    this.isCircular = false,
  });

  final String? storedPath;
  final String? localPreviewPath;
  final double width;
  final double height;
  final double borderRadius;
  final IconData fallbackIcon;
  final String? fallbackLabel;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (localPreviewPath != null && localPreviewPath!.isNotEmpty) {
      final previewFile = File(localPreviewPath!);
      if (previewFile.existsSync()) {
        return _wrapShape(
          Image.file(
            previewFile,
            width: width,
            height: height,
            fit: BoxFit.cover,
          ),
        );
      }
    }

    if (storedPath == null || storedPath!.trim().isEmpty) {
      return _buildFallback(colorScheme);
    }

    final mediaService = context.read<MediaStorageService>();
    return FutureBuilder<File?>(
      future: mediaService.resolveImageFile(storedPath),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) {
          return _buildFallback(colorScheme);
        }
        return _wrapShape(
          Image.file(
            file,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallback(colorScheme),
          ),
        );
      },
    );
  }

  Widget _wrapShape(Widget child) {
    if (isCircular) {
      return ClipOval(
        child: SizedBox(width: width, height: height, child: child),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: child),
    );
  }

  Widget _buildFallback(ColorScheme colorScheme) {
    final initials = _extractInitials(fallbackLabel);
    final content = Container(
      width: width,
      height: height,
      color: colorScheme.primary.withAlpha(26),
      alignment: Alignment.center,
      child: initials != null
          ? Text(
              initials,
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: (width * 0.34).clamp(14, 28),
              ),
            )
          : Icon(
              fallbackIcon,
              color: colorScheme.primary,
              size: (width * 0.45).clamp(20, 44),
            ),
    );
    return _wrapShape(content);
  }

  String? _extractInitials(String? label) {
    if (label == null || label.trim().isEmpty) return null;
    final parts = label.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
