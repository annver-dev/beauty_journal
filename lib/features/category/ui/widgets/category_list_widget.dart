import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/models.dart';
import 'package:focus/features/category/bloc/category_bloc.dart';
import 'package:focus/features/category/ui/widgets/create_category_widget.dart';
import 'package:focus/uikit/common/dashed_add_button.dart';
import 'package:focus/uikit/common/main_container.dart';
import 'package:focus/uikit/themes/app_theme_data.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class CategoryListWidget extends StatefulWidget {
  const CategoryListWidget({super.key});

  @override
  State<CategoryListWidget> createState() => _CategoryListWidgetState();
}

class _CategoryListWidgetState extends State<CategoryListWidget> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const CategoriesRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final size = MediaQuery.of(context).size;
    return BlocListener<CategoryBloc, CategoryState>(
      listenWhen: (prev, curr) =>
          curr.status == CategoryStatus.failure &&
          curr.error != null &&
          curr.error != prev.error,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error ?? 'Ошибка')),
        );
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DashedAddButton(
              label: 'Добавить категорию',
              onTap:
                  () => showDialog(
                    context: context,
                    builder: (ctx) => const CreateCategoryWidget(),
                  ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                if (state.categories.isEmpty) {
                  return const Center(child: Text('Нет категорий'));
                }
                return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: state.categories.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final c = state.categories[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: theme.accent, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: theme.accent.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap:
                              () => showDialog(
                                context: context,
                                builder:
                                    (ctx) => CreateCategoryWidget(category: c),
                              ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.name,
                                    style: textTheme.subtitle.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: theme.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: theme.error,
                                  ),
                                  onPressed: () async {
                                    final bloc = context.read<CategoryBloc>();
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    final result = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) {
                                        final theme2 = AppColorTheme.of(ctx);
                                        final txt2 = AppTextTheme.of(ctx);
                                        return Dialog(
                                          backgroundColor: theme2.surface,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(24),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Удалить категорию?',
                                                  style: txt2.title.copyWith(
                                                    color: theme2.textPrimary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                Text(
                                                  'Вы действительно хотите удалить категорию "${c.name}"?',
                                                  style: txt2.text.copyWith(
                                                    color: theme2.textPrimary
                                                        .withOpacity(0.8),
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: TextButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              ctx,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'Отмена',
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          softWrap: false,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: TextButton(
                                                        style: TextButton.styleFrom(
                                                          backgroundColor:
                                                              theme2.accent,
                                                          foregroundColor:
                                                              theme2
                                                                  .neutralWhite,
                                                        ),
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              ctx,
                                                              true,
                                                            ),
                                                        child: const Text(
                                                          'Удалить',
                                                          maxLines: 1,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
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
                                    if (result == true) {
                                      bloc.add(CategoryDeleted(c.id));
                                      messenger.showSnackBar(
                                        const SnackBar(
                                          content: Text('Категория удалена'),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
