import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:focus/router/router.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:focus/domain/repositories/work_data.dart';
import 'package:provider/provider.dart';

@RoutePage()
class DayPhotosScreen extends StatefulWidget {
  const DayPhotosScreen({
    super.key,
    required this.date,
    required this.photoIds,
    required this.photoPaths,
  });

  final DateTime date;
  final List<int> photoIds;
  final List<String> photoPaths;

  @override
  State<DayPhotosScreen> createState() => _DayPhotosScreenState();
}

class _DayPhotosScreenState extends State<DayPhotosScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final date = widget.date;
    final ids = widget.photoIds;
    final paths = widget.photoPaths;
    return Scaffold(
      backgroundColor: theme.scaffold,
      appBar: AppBar(
        backgroundColor: theme.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${date.day}.${date.month}.${date.year}',
          style: textTheme.title.copyWith(color: theme.textPrimary),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: paths.length,
        itemBuilder: (context, index) {
          final id = ids[index];
          final path = paths[index];
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.accent, width: 1),
              boxShadow: [
                BoxShadow(
                  color: theme.accent.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap:
                        () => context.pushRoute(
                          FullscreenPhotoRoute(
                            photoPaths: paths,
                            initialIndex: index,
                          ),
                        ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child:
                          File(path).existsSync()
                              ? Image.file(
                                File(path),
                                fit: BoxFit.cover,
                                cacheWidth: 500,
                              )
                              : Container(
                                color: theme.scaffold.withOpacity(0.2),
                                child: Icon(
                                  Icons.photo,
                                  color: theme.textPrimary.withOpacity(0.2),
                                ),
                              ),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) {
                            final theme2 = AppColorTheme.of(ctx);
                            final txt2 = AppTextTheme.of(ctx);
                            return Dialog(
                              backgroundColor: theme2.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Удалить фото?',
                                      style: txt2.title.copyWith(
                                        color: theme2.textPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Фото будет удалено из отчёта дня',
                                      style: txt2.text.copyWith(
                                        color: theme2.textPrimary.withOpacity(
                                          0.8,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextButton(
                                            onPressed:
                                                () => Navigator.of(
                                                  ctx,
                                                ).pop(false),
                                            child: const Text(
                                              'Отмена',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: false,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: TextButton(
                                            style: TextButton.styleFrom(
                                              backgroundColor: theme2.accent,
                                              foregroundColor:
                                                  theme2.neutralWhite,
                                            ),
                                            onPressed:
                                                () =>
                                                    Navigator.of(ctx).pop(true),
                                            child: const Text(
                                              'Удалить',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: false,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                        if (confirm == true) {
                          if (!mounted) return;
                          await context.read<WorkDatasource>().deletePhoto(id);
                          if (!mounted) return;
                          setState(() {
                            ids.removeAt(index);
                            paths.removeAt(index);
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
