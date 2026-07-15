import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/domain/repositories/work_data.dart';
import 'package:focus/features/shop/bloc/shop_event.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/features/statistics/utils/portfolio_pdf_generator.dart';
import 'package:focus/uikit/themes/themes.dart';
import 'package:focus/data/models/models.dart';
import 'package:focus/features/portfolio/bloc/bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/router/router.dart';

@RoutePage()
class CreatePortfolioScreen extends StatefulWidget {
  final PortfolioModel? portfolio;

  const CreatePortfolioScreen({super.key, this.portfolio});

  @override
  State<CreatePortfolioScreen> createState() => _CreatePortfolioScreenState();
}

class _CreatePortfolioScreenState extends State<CreatePortfolioScreen> {
  final TextEditingController _titleController = TextEditingController(
    text: 'Мои работы',
  );
  List<WorkPhotoModel> _photos = [];
  final Set<int> _selectedPhotoIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.portfolio != null) {
      _titleController.text = widget.portfolio!.title;
      _selectedPhotoIds.addAll(widget.portfolio!.photos.map((e) => e.id));
    }
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    try {
      final photos = await context.read<WorkDatasource>().getAllPhotos();
      photos.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      setState(() {
        _photos = photos;
        if (widget.portfolio == null) {
          _selectedPhotoIds.addAll(photos.map((e) => e.id));
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ошибка загрузки фото: $e')));
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final isPremium = context.read<ShopBloc>().state.isPremium;
    if (!isPremium) {
      context.pushRoute(const PaywallRoute());
      return;
    }

    if (_selectedPhotoIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы одно фото')),
      );
      return;
    }

    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    final selectedPhotos =
        _photos.where((p) => _selectedPhotoIds.contains(p.id)).toList();

    final files = selectedPhotos.map((p) => File(p.path)).toList();
    final descriptions = List.filled(selectedPhotos.length, '');
    final categories = List.filled(selectedPhotos.length, '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await PortfolioPdfGenerator().generateAndShare(
        fileName: _titleController.text,
        photos: files,
        descriptions: descriptions,
        categories: categories,
        theme: theme,
        textTheme: textTheme,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ошибка создания PDF: $e')));
      }
    }
  }

  void _togglePhoto(int id) {
    setState(() {
      if (_selectedPhotoIds.contains(id)) {
        _selectedPhotoIds.remove(id);
      } else {
        _selectedPhotoIds.add(id);
      }
    });
  }

  Future<void> _save() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название портфолио')),
      );
      return;
    }

    if (_selectedPhotoIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите хотя бы одно фото')),
      );
      return;
    }

    if (widget.portfolio != null) {
      context.read<PortfolioBloc>().add(
        PortfolioUpdated(
          id: widget.portfolio!.id,
          title: _titleController.text,
          photoIds: _selectedPhotoIds.toList(),
        ),
      );
    } else {
      context.read<PortfolioBloc>().add(
        PortfolioCreated(
          title: _titleController.text,
          photoIds: _selectedPhotoIds.toList(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<PortfolioBloc, PortfolioState>(
          listener: (context, state) {
            if (state.status == PortfolioStatus.success) {
              context.maybePop();
            }
          },
        ),
        BlocListener<ShopBloc, ShopState>(
          listener: (context, state) {
            if (state.isPremium) {
              setState(() {});
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: theme.scaffold,
        appBar: AppBar(
          backgroundColor: theme.scaffold,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.textPrimary),
            onPressed: () => context.maybePop(),
          ),
          title: Text(
            widget.portfolio != null
                ? 'Редактировать портфолио'
                : 'Создать портфолио',
            style: textTheme.title.copyWith(
              color: theme.textPrimary,
              fontSize: 20,
            ),
          ),
          actions: [
            IconButton(
              onPressed: _save,
              icon: Icon(Icons.check, color: theme.textPrimary),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Название портфолио', style: textTheme.subtitle),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: 'Например "Мои работы"',
                      hintStyle: textTheme.small,
                    ),
                    style: textTheme.text,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Фотографии (${_selectedPhotoIds.length})',
                    style: textTheme.subtitle,
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (_selectedPhotoIds.length == _photos.length) {
                          _selectedPhotoIds.clear();
                        } else {
                          _selectedPhotoIds.addAll(_photos.map((e) => e.id));
                        }
                      });
                    },
                    // Fix for conflicting constraints
                    style: AppThemeData.secondaryButtonStyle(context).copyWith(
                      minimumSize: const WidgetStatePropertyAll(Size.zero),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _selectedPhotoIds.length == _photos.length
                          ? 'Снять все'
                          : 'Выбрать все',
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _photos.isEmpty
                      ? Center(
                        child: Text(
                          'Нет фотографий',
                          style: textTheme.text.copyWith(
                            color: theme.textSecondary,
                          ),
                        ),
                      )
                      : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                        itemCount: _photos.length,
                        itemBuilder: (context, index) {
                          final photo = _photos[index];
                          final isSelected = _selectedPhotoIds.contains(
                            photo.id,
                          );
                          return GestureDetector(
                            onTap: () => _togglePhoto(photo.id),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(photo.path),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: theme.background,
                                        child: Icon(
                                          Icons.broken_image,
                                          color: theme.textSecondary,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: theme.textPrimary,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.check_circle,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _share,
          backgroundColor: theme.divider,
          label: Text('Отправить PDF', style: textTheme.buttonContrast),
          icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
        ),
      ),
    );
  }
}
