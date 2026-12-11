import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'product_providers.dart';

/// Square product photo with a placeholder for "no photo", a missing file
/// or a corrupt image. Decodes at display size only (never full size).
class ProductPhoto extends ConsumerWidget {
  const ProductPhoto({
    required this.relativePath,
    required this.size,
    this.bytes,
    this.semanticLabel,
    super.key,
  });

  /// Stored photo, or null.
  final String? relativePath;

  /// Unsaved picked photo (form preview); wins over [relativePath].
  final Uint8List? bytes;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final cache = (size * MediaQuery.devicePixelRatioOf(context)).round();
    Widget placeholder(BuildContext context, [Object? _, StackTrace? _]) =>
        Container(
          width: size,
          height: size,
          color: scheme.surfaceContainerHighest,
          child: Icon(
            Icons.inventory_2_outlined,
            size: size * 0.5,
            color: scheme.onSurfaceVariant,
          ),
        );

    Widget image;
    final b = bytes;
    final path = relativePath;
    if (b != null) {
      image = Image.memory(
        b,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cache,
        errorBuilder: placeholder,
      );
    } else if (path != null) {
      final file = () {
        try {
          return ref.watch(photoStorageProvider).fileFor(path);
        } on ArgumentError {
          return null;
        }
      }();
      image = file == null
          ? placeholder(context)
          : Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: cache,
              errorBuilder: placeholder,
            );
    } else {
      image = placeholder(context);
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: image),
    );
  }
}
