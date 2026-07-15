import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/models.dart';
import 'package:focus/features/category/bloc/category_bloc.dart';
import 'package:focus/uikit/themes/app_theme_data.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class CreateCategoryWidget extends StatefulWidget {
  final CategoryModel? category;

  const CreateCategoryWidget({super.key, this.category});

  @override
  State<CreateCategoryWidget> createState() => _CreateCategoryWidgetState();
}

class _CreateCategoryWidgetState extends State<CreateCategoryWidget> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.category?.name;
    if (initial != null) {
      _controller.text = initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final size = MediaQuery.of(context).size;
    return Dialog(
      backgroundColor: theme.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: size.height * 0.9),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                widget.category == null
                    ? 'Новая категория'
                    : 'Редактирование категории',
                style: textTheme.title.copyWith(
                  color: theme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                style: textTheme.text.copyWith(color: theme.textPrimary),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.scaffold,
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    color: theme.textPrimary,
                    size: 20,
                  ),
                  labelText: 'Название категории',
                  labelStyle: textTheme.subtitle.copyWith(
                    color: theme.textPrimary,
                  ),
                  hintText: 'Введите название',
                  hintStyle: textTheme.inputHint.copyWith(
                    color: theme.textPrimary.withOpacity(0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.textPrimary.withOpacity(0.2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.textPrimary.withOpacity(0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: theme.textPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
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
                        backgroundColor: theme.accent,
                      ),
                      onPressed: () {
                        final name = _controller.text.trim();
                        if (name.isNotEmpty) {
                          if (widget.category == null) {
                            context.read<CategoryBloc>().add(
                              CategoryAdded(name),
                            );
                          } else {
                            context.read<CategoryBloc>().add(
                              CategoryUpdated(widget.category!.id, name),
                            );
                          }
                          Navigator.of(context).pop();
                        }
                      },
                      child: const Text(
                        'Добавить',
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
      ),
    );
  }
}
