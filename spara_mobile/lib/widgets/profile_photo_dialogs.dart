import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ProfilePhotoViewerDialog extends StatefulWidget {
  const ProfilePhotoViewerDialog({
    super.key,
    required this.name,
    required this.initials,
    this.photoUrl,
    this.onPickCamera,
    this.onPickGallery,
  });

  final String name;
  final String initials;
  final String? photoUrl;
  final VoidCallback? onPickCamera;
  final VoidCallback? onPickGallery;

  @override
  State<ProfilePhotoViewerDialog> createState() =>
      _ProfilePhotoViewerDialogState();
}

class _ProfilePhotoViewerDialogState extends State<ProfilePhotoViewerDialog> {
  final TransformationController _transformationController =
      TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final current = _transformationController.value;
    if (current != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      _transformationController.value = Matrix4.diagonal3Values(2.0, 2.0, 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photoUrl;
    return Dialog.fullscreen(
      backgroundColor: Colors.black.withValues(alpha: 0.94),
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: GestureDetector(
                onDoubleTap: _toggleZoom,
                child: InteractiveViewer(
                  key: const ValueKey('profile-photo-interactive-viewer'),
                  transformationController: _transformationController,
                  minScale: 0.8,
                  maxScale: 4.5,
                  child: SizedBox(
                    width: double.infinity,
                    height: double.infinity,
                    child: photo != null && photo.isNotEmpty
                        ? Image.network(
                            photo,
                            fit: BoxFit.contain,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.fallback,
                            errorBuilder: (_, _, _) => _buildInitialsFallback(),
                          )
                        : _buildInitialsFallback(),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: const CircleBorder(),
                    child: IconButton(
                      key: const ValueKey('profile-photo-close'),
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: const Text(
                      'Cubit atau ketuk 2x untuk memperbesar foto',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (widget.onPickCamera != null ||
                      widget.onPickGallery != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (widget.onPickCamera != null)
                          Expanded(
                            child: FilledButton.icon(
                              key: const ValueKey('profile-photo-camera'),
                              onPressed: () {
                                Navigator.of(context).pop();
                                widget.onPickCamera!();
                              },
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 18,
                              ),
                              label: const Text('Kamera'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        if (widget.onPickCamera != null &&
                            widget.onPickGallery != null)
                          const SizedBox(width: 10),
                        if (widget.onPickGallery != null)
                          Expanded(
                            child: FilledButton.icon(
                              key: const ValueKey('profile-photo-gallery'),
                              onPressed: () {
                                Navigator.of(context).pop();
                                widget.onPickGallery!();
                              },
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 18,
                              ),
                              label: const Text('Galeri'),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.16,
                                ),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 46),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialsFallback() {
    return Center(
      child: Container(
        width: 180,
        height: 180,
        decoration: const BoxDecoration(
          color: Color(0xFFDDF3EF),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          widget.initials,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 56,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class ProfilePhotoCropDialog extends StatefulWidget {
  const ProfilePhotoCropDialog({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<ProfilePhotoCropDialog> createState() => _ProfilePhotoCropDialogState();
}

class _ProfilePhotoCropDialogState extends State<ProfilePhotoCropDialog> {
  final TransformationController _controller = TransformationController();
  ui.Image? _decodedImage;
  bool _isCropping = false;
  bool _initializedTransform = false;
  double _lastCropSize = 0;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(widget.imageBytes, completer.complete);
    final image = await completer.future;
    if (!mounted) {
      image.dispose();
      return;
    }
    setState(() => _decodedImage = image);
  }

  @override
  void dispose() {
    _controller.dispose();
    _decodedImage?.dispose();
    super.dispose();
  }

  void _ensureInitialTransform(double cropSize, ui.Image image) {
    if (_initializedTransform && _lastCropSize == cropSize) return;
    _initializedTransform = true;
    _lastCropSize = cropSize;

    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    final baseScale = math.max(cropSize / imgW, cropSize / imgH);
    final dispW = imgW * baseScale;
    final dispH = imgH * baseScale;
    final tx = (cropSize - dispW) / 2;
    final ty = (cropSize - dispH) / 2;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.value = Matrix4.identity()..translateByDouble(tx, ty, 0, 1);
    });
  }

  Future<void> _confirmCrop() async {
    final image = _decodedImage;
    if (image == null || _isCropping || _lastCropSize <= 0) return;

    setState(() => _isCropping = true);
    try {
      final cropSize = _lastCropSize;
      final imgW = image.width.toDouble();
      final imgH = image.height.toDouble();
      final baseScale = math.max(cropSize / imgW, cropSize / imgH);

      final matrix = _controller.value;
      final scale = matrix.getMaxScaleOnAxis().clamp(0.5, 10.0);
      final translation = matrix.getTranslation();

      final childLeft = -translation.x / scale;
      final childTop = -translation.y / scale;
      final childSide = cropSize / scale;

      final srcLeft = (childLeft / baseScale).clamp(0.0, imgW - 1);
      final srcTop = (childTop / baseScale).clamp(0.0, imgH - 1);
      final srcRight = ((childLeft + childSide) / baseScale).clamp(
        srcLeft + 1,
        imgW,
      );
      final srcBottom = ((childTop + childSide) / baseScale).clamp(
        srcTop + 1,
        imgH,
      );

      final srcRect = Rect.fromLTRB(srcLeft, srcTop, srcRight, srcBottom);
      const outputSize = 512.0;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        srcRect,
        const Rect.fromLTWH(0, 0, outputSize, outputSize),
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final cropped = await picture.toImage(
        outputSize.toInt(),
        outputSize.toInt(),
      );
      final byteData = await cropped.toByteData(format: ui.ImageByteFormat.png);
      cropped.dispose();

      if (!mounted) return;
      Navigator.of(context).pop(byteData?.buffer.asUint8List());
    } finally {
      if (mounted) setState(() => _isCropping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _decodedImage;

    return Dialog.fullscreen(
      backgroundColor: const Color(0xFF0A1413),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('profile-crop-cancel'),
                    onPressed: _isCropping
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Sesuaikan Foto Profil',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilledButton(
                    key: const ValueKey('profile-crop-confirm'),
                    onPressed: (image == null || _isCropping)
                        ? null
                        : _confirmCrop,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isCropping
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Gunakan',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Geser dan cubit foto untuk memposisikan wajah di dalam lingkaran.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
            ),
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cropSize = math
                        .min(constraints.maxWidth, constraints.maxHeight)
                        .clamp(180.0, 320.0);

                    if (image == null) {
                      return const CircularProgressIndicator(
                        color: AppColors.primary,
                      );
                    }

                    _ensureInitialTransform(cropSize, image);
                    final baseScale = math.max(
                      cropSize / image.width,
                      cropSize / image.height,
                    );
                    final dispW = image.width * baseScale;
                    final dispH = image.height * baseScale;

                    return SizedBox(
                      width: cropSize,
                      height: cropSize,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            InteractiveViewer(
                              transformationController: _controller,
                              constrained: false,
                              boundaryMargin: EdgeInsets.all(cropSize * 0.75),
                              minScale: 1.0,
                              maxScale: 4.0,
                              child: SizedBox(
                                width: dispW,
                                height: dispH,
                                child: RawImage(
                                  image: image,
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                            IgnorePointer(
                              child: CustomPaint(
                                painter: _CircleCropOverlayPainter(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _CircleCropOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;

    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      overlayPath,
      Paint()..color = Colors.black.withValues(alpha: 0.56),
    );

    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
