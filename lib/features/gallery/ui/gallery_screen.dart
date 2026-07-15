import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/models.dart';
import 'package:focus/domain/repositories/work_data.dart';
import 'package:focus/features/category/bloc/category_bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/uikit/themes/themes.dart';
import 'package:focus/router/router.dart';
import 'package:focus/uikit/common/common.dart';
import 'package:focus/assets/strings/app_strings.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

@RoutePage()
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return BlocListener<ShopBloc, ShopState>(
      listener: (context, state) {
        if (state.isPremium) {
          setState(() {});
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffold,
        appBar: AppBar(
          backgroundColor: theme.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text('Галерея', style: textTheme.title),
        ),
        body: FutureBuilder<List<WorkDayModel>>(
          future: context.read<WorkDatasource>().getDays(_year, _month),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Ошибка: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }
            final days = snapshot.data!;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FiltersRow(
                    month: _month,
                    year: _year,
                    selectedCategory: _selectedCategory,
                    onMonthChanged: (m) => setState(() => _month = m),
                    onYearChanged: (y) => setState(() => _year = y),
                    onCategoryChanged:
                        (c) => setState(() => _selectedCategory = c),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final filteredDays =
                            days.where((d) {
                              final category = d.category ?? 'Без категории';
                              final sel = _selectedCategory;
                              if (sel == null || sel == 'Все') return true;
                              return category == sel;
                            }).toList();
                        final withPhotos =
                            filteredDays
                                .where((d) => d.photos.isNotEmpty)
                                .toList();
                        if (withPhotos.isEmpty) {
                          return Center(
                            child: Text(
                              'Фото пока нет',
                              style: textTheme.textMedium,
                            ),
                          );
                        }
                        return ListView.separated(
                          itemCount: withPhotos.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final d = withPhotos[index];
                            return _DayGalleryItem(day: d);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FiltersRow extends StatelessWidget {
  final int month;
  final int year;
  final String? selectedCategory;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<String?> onCategoryChanged;

  const _FiltersRow({
    required this.month,
    required this.year,
    required this.selectedCategory,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PillSpinnerDropdown<int>(
          value: month,
          items: List.generate(12, (i) => i + 1),
          labelBuilder: (m) => _monthName(m),
          onSelected: onMonthChanged,
          textStyle: AppTextTheme.of(context).text,
          expand: false,
        ),
        const SizedBox(width: 8),
        PillSpinnerDropdown<int>(
          value: year,
          items: List.generate(71, (i) => 2000 + i),
          labelBuilder: (y) => y.toString(),
          onSelected: onYearChanged,
          textStyle: AppTextTheme.of(context).text,
          expand: false,
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              final categories = [
                'Все',
                ...state.categories.map((c) => c.name),
                'Без категории',
              ];
              final value = selectedCategory ?? 'Все';
              return PillSpinnerDropdown<String>(
                value: value,
                items: categories,
                labelBuilder: (c) => c == 'Все' ? 'Все' : c,
                onSelected: (c) => onCategoryChanged(c == 'Все' ? null : c),
                textStyle: AppTextTheme.of(context).text,
              );
            },
          ),
        ),
      ],
    );
  }

  String _monthName(int m) {
    final name = AppStrings.monthsNominative[m - 1];
    return name[0].toUpperCase() + name.substring(1);
  }
}

class _DayGalleryItem extends StatelessWidget {
  final WorkDayModel day;

  const _DayGalleryItem({required this.day});

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final d = day;
    final dateText =
        '${d.date.day} ${AppStrings.monthsGenitive[d.date.month - 1]}';
    final priceText =
        d.dayRate != null
            ? '${NumberFormat.decimalPattern('ru_RU').format(d.dayRate!.round())} ₽'
            : null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.accent),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.scaffold.withOpacity(0.25),
                  theme.background.withOpacity(0.1),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.accent.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap:
                      () => context.pushRoute(DayRoute(selectedDate: d.date)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateText,
                        style: textTheme.subtitle.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          if (priceText != null) _PriceChip(text: priceText),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                            color: theme.textPrimary.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (d.category?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.scaffold.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      d.category!,
                      style: textTheme.extraSmall.copyWith(
                        color: theme.textPrimary.withOpacity(0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: d.photos.length,
                    itemBuilder: (context, i) {
                      final photo = d.photos[i];
                      final path = photo.path;
                      final allPaths = d.photos.map((p) => p.path).toList();

                      return GestureDetector(
                        onTap: () {
                          context.pushRoute(
                            FullscreenPhotoRoute(
                              photoPaths: allPaths,
                              initialIndex: i,
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          width: 120,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                File(path).existsSync()
                                    ? Image.file(File(path), fit: BoxFit.cover)
                                    : Container(
                                      color: theme.scaffold.withOpacity(0.2),
                                      child: Icon(
                                        Icons.photo,
                                        color: theme.textPrimary.withOpacity(
                                          0.2,
                                        ),
                                      ),
                                    ),
                                if (priceText != null)
                                  Positioned(
                                    top: 6,
                                    left: 6,
                                    child: _PriceChip(text: priceText),
                                  ),
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: theme.accent.withOpacity(0.1),
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                BlocBuilder<ShopBloc, ShopState>(
                  builder: (context, shopState) {
                    return InkWell(
                      onTap: () async {
                        if (shopState.isLoading) return;
                        if (!shopState.isPremium) {
                          context.pushRoute(const PaywallRoute());
                          return;
                        }
                        final files =
                            d.photos
                                .where((photo) => File(photo.path).existsSync())
                                .map((photo) => XFile(photo.path))
                                .toList();
                        if (files.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Нет доступных фото для отправки',
                                style: textTheme.snackBarContent.copyWith(
                                  color: theme.neutralWhite,
                                ),
                              ),
                              backgroundColor: theme.background,
                            ),
                          );
                          return;
                        }
                        await Share.shareXFiles(files);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.ios_share, size: 18, color: theme.error),
                          const SizedBox(width: 6),
                          Text(
                            'Поделиться фото',
                            style: textTheme.subtitle.copyWith(
                              color: theme.error,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceChip extends StatelessWidget {
  final String text;
  const _PriceChip({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.accent.withOpacity(0.92),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: theme.accent.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: textTheme.extraSmall.copyWith(
          color:
              theme.accent.computeLuminance() > 0.5
                  ? Colors.black
                  : Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
