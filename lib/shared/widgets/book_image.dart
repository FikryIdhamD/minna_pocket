// @reusable ui: Gambar scan buku di atas kartu putih dengan batas ukuran inline dan dialog zoom (pinch & double-tap).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/content_service/domain/providers/content_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/strings.dart';
import 'app_icon.dart';

class BookImage extends ConsumerWidget {
  const BookImage(
    this.relativePath, {
    super.key,
    this.semanticLabel,
    this.padding = Sp.x3,
    this.maxHeight = 240,
    this.zoomable = true,
  });

  final String relativePath; // path dari JSON, mis. "img/L01/kaiwa.webp"
  final String? semanticLabel;
  final double padding;
  final double? maxHeight;
  final bool zoomable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvProvider);
    final p = context.palette;
    final assetPath = env.asset(relativePath);
    Widget image = Image.asset(
      assetPath,
      scale: 1.5,
      fit: BoxFit.contain,
      semanticLabel: semanticLabel,
    );
    if (maxHeight != null) {
      image = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight!),
        child: image,
      );
    }

    final card = Container(
      padding: EdgeInsets.all(padding),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.imageBg,
        borderRadius: Radii.lgAll,
        border: Border.all(color: p.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: image,
          ),
          if (zoomable)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(Sp.x1),
                decoration: BoxDecoration(
                  color: p.surface.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  border: Border.all(color: p.border),
                ),
                child: AppIcon(AppIcons.search, size: 14, color: p.inkMuted),
              ),
            ),
        ],
      ),
    );

    if (!zoomable) return card;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => _ZoomImageDialog(
          assetPath: assetPath,
          semanticLabel: semanticLabel,
        ),
      ),
      child: card,
    );
  }
}

class _ZoomImageDialog extends StatefulWidget {
  const _ZoomImageDialog({required this.assetPath, this.semanticLabel});
  final String assetPath;
  final String? semanticLabel;

  @override
  State<_ZoomImageDialog> createState() => _ZoomImageDialogState();
}

class _ZoomImageDialogState extends State<_ZoomImageDialog> {
  final TransformationController _ctl = TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _toggleDoubleTap() {
    if (_ctl.value.getMaxScaleOnAxis() > 1.1) {
      _ctl.value = Matrix4.identity();
      return;
    }
    final pos = _doubleTapDetails?.localPosition ?? Offset.zero;
    const scale = 2.5;
    _ctl.value = Matrix4.identity()
      ..translate(-pos.dx * (scale - 1), -pos.dy * (scale - 1))
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Dialog(
      insetPadding: const EdgeInsets.all(Sp.x3),
      backgroundColor: p.imageBg,
      shape: const RoundedRectangleBorder(borderRadius: Radii.lgAll),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          GestureDetector(
            onDoubleTapDown: (d) => _doubleTapDetails = d,
            onDoubleTap: _toggleDoubleTap,
            child: InteractiveViewer(
              transformationController: _ctl,
              minScale: 0.8,
              maxScale: 5.0,
              child: Padding(
                padding: const EdgeInsets.all(Sp.x3),
                child: Center(
                  child: Image.asset(
                    widget.assetPath,
                    fit: BoxFit.contain,
                    semanticLabel: widget.semanticLabel,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: Sp.x2,
            right: Sp.x2,
            child: IconButton.filledTonal(
              tooltip: S.close,
              style: IconButton.styleFrom(
                backgroundColor: p.surface.withValues(alpha: 0.9),
              ),
              onPressed: () => Navigator.of(context).pop(),
              icon: AppIcon(AppIcons.close, size: 20, color: p.ink),
            ),
          ),
        ],
      ),
    );
  }
}
