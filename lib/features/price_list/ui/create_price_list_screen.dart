import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/data/models/models.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/router/router.dart';
import '../bloc/bloc.dart';
import 'package:focus/settings/utils/price_list_pdf_generator.dart';
import 'package:focus/uikit/themes/themes.dart';

@RoutePage()
class CreatePriceListScreen extends StatefulWidget {
  final PriceListModel? existingPriceList;

  const CreatePriceListScreen({super.key, this.existingPriceList});

  @override
  State<CreatePriceListScreen> createState() => _CreatePriceListScreenState();
}

class _CreatePriceListScreenState extends State<CreatePriceListScreen> {
  late TextEditingController _titleController;
  final List<Map<String, TextEditingController>> _items = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingPriceList?.title ?? 'Мои услуги',
    );

    if (widget.existingPriceList != null) {
      for (final item in widget.existingPriceList!.items) {
        final nameCtrl = TextEditingController(text: item.name);
        final priceCtrl = TextEditingController(text: item.price);
        _items.add({'name': nameCtrl, 'price': priceCtrl});
      }
    } else {
      _addItem();
    }
  }

  void _addItem() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    setState(() {
      _items.add({'name': nameCtrl, 'price': priceCtrl});
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items[index]['name']?.dispose();
      _items[index]['price']?.dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _save() async {
    final title = _titleController.text;
    final itemsToSave =
        _items
            .map(
              (e) => {
                'name': e['name']?.text ?? '',
                'price': e['price']?.text ?? '',
              },
            )
            .where((e) => e['name']!.isNotEmpty)
            .toList();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Введите название прайса')));
      return;
    }

    if (itemsToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавьте хотя бы одну услугу')),
      );
      return;
    }

    if (widget.existingPriceList != null) {
      context.read<PriceListBloc>().add(
        PriceListUpdated(
          id: widget.existingPriceList!.id,
          title: title,
          items: itemsToSave,
        ),
      );
    } else {
      context.read<PriceListBloc>().add(
        PriceListCreated(title: title, items: itemsToSave),
      );
    }

    context.maybePop();
  }

  Future<void> _share() async {
    final isPremium = context.read<ShopBloc>().state.isPremium;
    if (!isPremium) {
      context.pushRoute(const PaywallRoute());
      return;
    }

    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    final items =
        _items
            .map(
              (e) => {
                'name': e['name']?.text ?? '',
                'price': e['price']?.text ?? '',
              },
            )
            .where((e) => e['name']!.isNotEmpty)
            .toList();

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавьте хотя бы одну услугу')),
      );
      return;
    }

    try {
      await PriceListPdfGenerator().generateAndShare(
        title: _titleController.text,
        items: items,
        theme: theme,
        textTheme: textTheme,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка создания PDF: $e')));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (var item in _items) {
      item['name']?.dispose();
      item['price']?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final shopState = context.watch<ShopBloc>().state;
    final isPremium = shopState.isPremium;

    return Scaffold(
      backgroundColor: theme.scaffold,
      appBar: AppBar(
        backgroundColor: theme.scaffold,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.textPrimary),
          onPressed: () => context.maybePop(),
        ),
        title: Text(
          widget.existingPriceList != null
              ? 'Редактировать прайс'
              : 'Создать прайс',
          style: textTheme.title.copyWith(
            color: theme.textPrimary,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.check, color: theme.textPrimary),
            onPressed: _save,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Название прайса', style: textTheme.subtitle),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Например "Мои услуги"',
                hintStyle: textTheme.small,
              ),
              style: textTheme.text,
            ),
            const SizedBox(height: 20),
            ..._items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: item['name'],
                        decoration: InputDecoration(
                          hintText: 'Услуга',
                          hintStyle: textTheme.small,
                        ),
                        style: textTheme.text,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: item['price'],
                        decoration: InputDecoration(
                          hintText: 'Цена',
                          hintStyle: textTheme.small,
                        ),
                        style: textTheme.text,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeItem(index),
                      icon: Icon(Icons.clear, color: theme.error),
                    ),
                  ],
                ),
              );
            }).toList(),
            Center(
              child: TextButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Добавить услугу'),
                style: AppThemeData.secondaryButtonStyle(context),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            isPremium ? _share : () => context.pushRoute(const PaywallRoute()),
        backgroundColor:
            isPremium ? theme.divider : theme.error.withOpacity(0.9),
        elevation: 0,
        label: Text(
          isPremium ? 'Отправить PDF' : 'Только для премиум',
          style: textTheme.text.copyWith(color: theme.neutralWhite),
        ),
        icon: Icon(
          isPremium ? Icons.picture_as_pdf : Icons.lock,
          color: theme.neutralWhite,
        ),
      ),
    );
  }
}
