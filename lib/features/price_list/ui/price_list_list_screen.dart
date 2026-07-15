import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/ui/paywall_screen.dart';
import 'package:focus/router/router.dart';
import 'package:focus/settings/utils/price_list_pdf_generator.dart';
import 'package:focus/uikit/common/main_container.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';
import 'package:intl/intl.dart';

@RoutePage()
class PriceListListScreen extends StatefulWidget {
  const PriceListListScreen({super.key});

  @override
  State<PriceListListScreen> createState() => _PriceListListScreenState();
}

class _PriceListListScreenState extends State<PriceListListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PriceListBloc>().add(const PriceListsSubscriptionRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final isPremium = context.watch<ShopBloc>().state.isPremium;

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
          'Мои прайсы',
          style: textTheme.title.copyWith(color: theme.textPrimary),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: theme.textPrimary),
            onPressed: () => context.pushRoute(CreatePriceListRoute()),
          ),
        ],
      ),
      body: BlocBuilder<PriceListBloc, PriceListState>(
        builder: (context, state) {
          if (state.status == PriceListStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.priceLists.isEmpty) {
            return Center(
              child: Text(
                'Нет созданных прайс-листов',
                style: textTheme.textSecondary,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.priceLists.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final priceList = state.priceLists[index];
              return Dismissible(
                key: ValueKey(priceList.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  context.read<PriceListBloc>().add(
                    PriceListDeleted(priceList.id),
                  );
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: MainContainer(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    title: Text(
                      priceList.title,
                      style: textTheme.small.copyWith(fontSize: 18),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          'Позиций: ${priceList.items.length}',
                          style: textTheme.smallSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat(
                            'd MMMM yyyy',
                            'ru_RU',
                          ).format(priceList.createdAt),
                          style: textTheme.smallSecondary,
                        ),
                      ],
                    ),
                    onTap: () {
                      context.pushRoute(
                        CreatePriceListRoute(existingPriceList: priceList),
                      );
                    },
                    trailing: IconButton(
                      icon: Icon(Icons.ios_share, color: theme.textPrimary),
                      onPressed: () async {
                        if (!isPremium) {
                          context.pushRoute(const PaywallRoute());
                          return;
                        }
                        try {
                          final items =
                              priceList.items
                                  .map(
                                    (e) => {'name': e.name, 'price': e.price},
                                  )
                                  .toList();

                          await PriceListPdfGenerator().generateAndShare(
                            title: priceList.title,
                            items: items,
                            theme: theme,
                            textTheme: textTheme,
                          );
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Ошибка: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
