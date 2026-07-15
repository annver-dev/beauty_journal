import 'dart:io';
import 'dart:ui' as ui;
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

@RoutePage()
class BeforeAfterCollageScreen extends StatefulWidget {
  const BeforeAfterCollageScreen({
    super.key,
    required this.before,
    required this.after,
  });

  final String? before;
  final String after;

  @override
  State<BeforeAfterCollageScreen> createState() =>
      _BeforeAfterCollageScreenState();
}

enum _CollageOrientation { horizontal, vertical }

class _BeforeAfterCollageScreenState extends State<BeforeAfterCollageScreen> {
  final _repaintKey = GlobalKey();
  _CollageOrientation _orientation = _CollageOrientation.horizontal;
  final TransformationController _beforeCtrl = TransformationController();
  final TransformationController _afterCtrl = TransformationController();
  Size _aspect = const Size(4, 5);
  bool _showGrid = true;
  bool _showWatermark = true;
  String _watermarkText = 'beauty_master';
  double _watermarkPadding = 12;

  @override
  void dispose() {
    _beforeCtrl.dispose();
    _afterCtrl.dispose();
    super.dispose();
  }

  void _toggleOrientation() {
    setState(() {
      _orientation =
          _orientation == _CollageOrientation.horizontal
              ? _CollageOrientation.vertical
              : _CollageOrientation.horizontal;
    });
  }

  void _resetZoom() {
    _beforeCtrl.value = Matrix4.identity();
    _afterCtrl.value = Matrix4.identity();
    setState(() {});
  }

  Future<String> _captureToFile() async {
    final boundary =
        _repaintKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/collage_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<void> _shareCollage() async {
    final path = await _captureToFile();
    await Share.shareXFiles([XFile(path)], text: 'Мои работы');
  }

  void _chooseAspect(Size s) {
    setState(() {
      _aspect = s;
    });
  }

  void _openWatermarkSettings() {
    final textController = TextEditingController(text: _watermarkText);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final theme = AppColorTheme.of(context);
        final textTheme = AppTextTheme.of(context);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Водяной знак', style: textTheme.subtitle),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _showWatermark,
                onChanged: (v) => setState(() => _showWatermark = v),
                title: const Text('Показывать'),
                activeColor: theme.accent,
              ),
              TextField(
                controller: textController,
                decoration: const InputDecoration(
                  labelText: 'Текст (ник/бренд)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Text('Отступ', style: textTheme.small),
              Slider(
                value: _watermarkPadding,
                min: 0,
                max: 32,
                onChanged: (v) => setState(() => _watermarkPadding = v),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _watermarkText = textController.text.trim();
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Готово'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffold,
      appBar: AppBar(
        backgroundColor: theme.background,
        elevation: 0,
        title: Text('Коллаж до/после', style: textTheme.title),
        actions: [
          IconButton(
            tooltip: 'Ориентация',
            onPressed: _toggleOrientation,
            icon: Icon(
              _orientation == _CollageOrientation.horizontal
                  ? Icons.swap_horiz
                  : Icons.swap_vert,
            ),
          ),
          IconButton(
            tooltip: _showGrid ? 'Скрыть сетку' : 'Показать сетку',
            onPressed: () => setState(() => _showGrid = !_showGrid),
            icon: Icon(_showGrid ? Icons.grid_on : Icons.grid_off),
          ),
          PopupMenuButton<String>(
            tooltip: 'Соотношение сторон',
            onSelected: (v) {
              if (v == '1:1') _chooseAspect(const Size(1, 1));
              if (v == '4:5') _chooseAspect(const Size(4, 5));
              if (v == '16:9') _chooseAspect(const Size(16, 9));
            },
            itemBuilder:
                (context) => const [
                  PopupMenuItem(value: '1:1', child: Text('1:1')),
                  PopupMenuItem(value: '4:5', child: Text('4:5')),
                  PopupMenuItem(value: '16:9', child: Text('16:9')),
                ],
            icon: const Icon(Icons.aspect_ratio),
          ),
          IconButton(
            tooltip: 'Водяной знак',
            onPressed: _openWatermarkSettings,
            icon: const Icon(Icons.title),
          ),
          IconButton(
            tooltip: 'Сброс масштаба',
            onPressed: _resetZoom,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Поделиться',
            onPressed: _shareCollage,
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: RepaintBoundary(
          key: _repaintKey,
          child: AspectRatio(
            aspectRatio: _aspect.width / _aspect.height,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [theme.scaffold, theme.backgroundLight],
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child:
                        _orientation == _CollageOrientation.horizontal
                            ? Row(
                              children: [
                                Expanded(
                                  child: _PhotoPanel(
                                    label: 'До',
                                    path: widget.before,
                                    controller: _beforeCtrl,
                                    showGrid: _showGrid,
                                  ),
                                ),
                                Expanded(
                                  child: _PhotoPanel(
                                    label: 'После',
                                    path: widget.after,
                                    controller: _afterCtrl,
                                    showGrid: _showGrid,
                                  ),
                                ),
                              ],
                            )
                            : Column(
                              children: [
                                Expanded(
                                  child: _PhotoPanel(
                                    label: 'До',
                                    path: widget.before,
                                    controller: _beforeCtrl,
                                    showGrid: _showGrid,
                                  ),
                                ),
                                Expanded(
                                  child: _PhotoPanel(
                                    label: 'После',
                                    path: widget.after,
                                    controller: _afterCtrl,
                                    showGrid: _showGrid,
                                  ),
                                ),
                              ],
                            ),
                  ),
                  if (_showWatermark)
                    Positioned(
                      right: _watermarkPadding,
                      bottom: _watermarkPadding,
                      child: Opacity(
                        opacity: 0.85,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: theme.background.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _watermarkText,
                            style: textTheme.extraSmall.copyWith(
                              color: theme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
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
    );
  }
}

class _PhotoPanel extends StatelessWidget {
  const _PhotoPanel({
    required this.label,
    required this.path,
    required this.controller,
    required this.showGrid,
  });

  final String label;
  final String? path;
  final TransformationController controller;
  final bool showGrid;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            style: textTheme.smallBold.copyWith(color: theme.textPrimary),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: theme.backgroundLight,
                  child:
                      path != null && File(path!).existsSync()
                          ? InteractiveViewer(
                            transformationController: controller,
                            minScale: 1.0,
                            maxScale: 8.0,
                            panEnabled: true,
                            scaleEnabled: true,
                            trackpadScrollCausesScale: true,
                            boundaryMargin: const EdgeInsets.all(80),
                            clipBehavior: Clip.hardEdge,
                            child: Image.file(File(path!), fit: BoxFit.cover),
                          )
                          : Center(
                            child: Icon(
                              Icons.photo,
                              color: theme.textPrimary.withOpacity(0.25),
                              size: 40,
                            ),
                          ),
                ),
                if (showGrid) CustomPaint(painter: _GridOverlayPainter(theme)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GridOverlayPainter extends CustomPainter {
  _GridOverlayPainter(this.theme);
  final AppColorTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = theme.textPrimary.withOpacity(0.12)
          ..strokeWidth = 1;
    // Rule of thirds grid (2 vertical, 2 horizontal lines)
    final dx1 = size.width / 3;
    final dx2 = 2 * size.width / 3;
    final dy1 = size.height / 3;
    final dy2 = 2 * size.height / 3;
    // Vertical
    canvas.drawLine(Offset(dx1, 0), Offset(dx1, size.height), paint);
    canvas.drawLine(Offset(dx2, 0), Offset(dx2, size.height), paint);
    // Horizontal
    canvas.drawLine(Offset(0, dy1), Offset(size.width, dy1), paint);
    canvas.drawLine(Offset(0, dy2), Offset(size.width, dy2), paint);
  }

  @override
  bool shouldRepaint(covariant _GridOverlayPainter oldDelegate) => false;
}
