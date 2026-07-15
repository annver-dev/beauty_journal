import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';

@RoutePage()
class FullscreenPhotoScreen extends StatefulWidget {
  const FullscreenPhotoScreen({
    super.key,
    required this.photoPaths,
    required this.initialIndex,
  });

  final List<String> photoPaths;
  final int initialIndex;

  @override
  State<FullscreenPhotoScreen> createState() => _FullscreenPhotoScreenState();
}

class _FullscreenPhotoScreenState extends State<FullscreenPhotoScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.photoPaths.length,
                itemBuilder: (context, index) {
                  final path = widget.photoPaths[index];
                  return InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child:
                        File(path).existsSync()
                            ? Image.file(File(path), fit: BoxFit.contain)
                            : Center(child: Icon(Icons.photo, size: 64)),
                  );
                },
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: GestureDetector(
                onTap: () => context.maybePop(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.close, color: theme.neutralWhite, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
