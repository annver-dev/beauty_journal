import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:focus/uikit/common/main_container.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/features/shop/ui/paywall_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PhotoReportWidget extends StatelessWidget {
  final List<String> photoPaths;
  final ValueChanged<List<String>> onPhotosChanged;
  final String title;
  final String filenamePrefix;

  const PhotoReportWidget({
    super.key,
    required this.photoPaths,
    required this.onPhotosChanged,
    this.title = 'Добавить фото',
    this.filenamePrefix = '',
  });

  Future<void> _pickImages(BuildContext context) async {
    final shopState = context.read<ShopBloc>().state;
    final isPremium = shopState.isPremium;
    final isLoading = shopState.isLoading;
    if (isLoading) {
      return;
    }
    if (!isPremium) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const PaywallScreen()));
      return;
    }

    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage(
      imageQuality: 65,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (images.isNotEmpty) {
      final XFile img = images.first;
      final savedPath = await _persistImage(img);
      onPhotosChanged([savedPath]);
    }
  }

  Future<void> _captureImage(BuildContext context) async {
    final shopState = context.read<ShopBloc>().state;
    final isPremium = shopState.isPremium;
    final isLoading = shopState.isLoading;
    if (isLoading) {
      return;
    }
    if (!isPremium) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const PaywallScreen()));
      return;
    }

    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 65,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (image != null) {
      final savedPath = await _persistImage(image);
      onPhotosChanged([savedPath]);
    }
  }

  void _removePhoto(int index) {
    final newPaths = List<String>.from(photoPaths)..removeAt(index);
    onPhotosChanged(newPaths);
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonColor = isDark ? theme.inactive : theme.scaffold;
    final contentColor = isDark ? theme.neutralWhite : theme.textPrimary;
    final textColor = isDark ? theme.neutralWhite : theme.textPrimary;
    final borderColor =
        isDark ? Colors.transparent : theme.textPrimary.withOpacity(0.2);

    return BlocBuilder<ShopBloc, ShopState>(
      builder: (context, shopState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Text(title, style: textTheme.subtitle),
                  if (shopState.isLoading) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        if (shopState.isLoading) return;
                        await _captureImage(context);
                      },
                      child: Opacity(
                        opacity: shopState.isLoading ? 0.5 : 1.0,
                        child: _DashedContainer(
                          color: buttonColor,
                          radius: 12,
                          dashColor: AppColorTheme.of(context).accent,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_camera,
                                  size: 26,
                                  color: contentColor,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Камера',
                                  style: textTheme.text.copyWith(
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        if (shopState.isLoading) return;
                        await _pickImages(context);
                      },
                      child: Opacity(
                        opacity: shopState.isLoading ? 0.5 : 1.0,
                        child: _DashedContainer(
                          color: buttonColor,
                          radius: 12,
                          dashColor: AppColorTheme.of(context).accent,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_library,
                                  size: 26,
                                  color: contentColor,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Галерея',
                                  style: textTheme.text.copyWith(
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            if (photoPaths.isNotEmpty)
              MainContainer(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...photoPaths.asMap().entries.map((entry) {
                            final index = entry.key;
                            final path = entry.value;
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child:
                                      File(path).existsSync()
                                          ? Image.file(
                                            File(path),
                                            height: size.width * 0.25,
                                            width: size.width * 0.25,
                                            cacheWidth:
                                                300, // Optimize memory usage
                                            fit: BoxFit.cover,
                                          )
                                          : Container(
                                            height: size.width * 0.25,
                                            width: size.width * 0.25,
                                            color:
                                                AppColorTheme.of(
                                                  context,
                                                ).divider,
                                            child: Icon(
                                              Icons.photo,
                                              color:
                                                  AppColorTheme.of(
                                                    context,
                                                  ).icon,
                                            ),
                                          ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () => _removePhoto(index),
                                    child: Container(
                                      padding: EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<String> _persistImage(XFile image) async {
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(dir.path, 'photos'));
    if (!photosDir.existsSync()) {
      photosDir.createSync(recursive: true);
    }
    final ts = DateTime.now().millisecondsSinceEpoch;
    final safePrefix = filenamePrefix.isNotEmpty ? '${filenamePrefix}__' : '';
    final fileName = '$safePrefix${ts}_${p.basename(image.path)}';
    final targetPath = p.join(photosDir.path, fileName);
    final saved = await File(image.path).copy(targetPath);
    return saved.path;
  }
}

class _DashedContainer extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final Color dashColor;
  final double strokeWidth;
  final double dash;
  final double gap;

  const _DashedContainer({
    required this.child,
    required this.color,
    required this.radius,
    required this.dashColor,
    this.strokeWidth = 2,
    this.dash = 8,
    this.gap = 6,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(
        color: dashColor,
        strokeWidth: strokeWidth,
        gap: gap,
        dash: dash,
        radius: radius,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final double radius;

  _DashedRectPainter({
    required this.color,
    this.strokeWidth = 1.0,
    this.gap = 5.0,
    this.dash = 5.0,
    this.radius = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;

    final RRect rect = RRect.fromLTRBR(
      0,
      0,
      size.width,
      size.height,
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rect);
    final Path dashedPath = Path();

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(_DashedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.gap != gap ||
        oldDelegate.dash != dash ||
        oldDelegate.radius != radius;
  }
}
