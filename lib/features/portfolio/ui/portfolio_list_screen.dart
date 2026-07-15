import 'dart:io';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/portfolio/bloc/portfolio_bloc.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/ui/paywall_screen.dart';
import 'package:focus/features/statistics/ui/create_portfolio_screen.dart';
import 'package:focus/features/statistics/utils/portfolio_pdf_generator.dart';
import 'package:focus/router/router.dart';
import 'package:focus/uikit/common/common.dart';
import 'package:focus/uikit/themes/themes.dart';
import 'package:intl/intl.dart';

@RoutePage()
class PortfolioListScreen extends StatefulWidget {
  const PortfolioListScreen({super.key});

  @override
  State<PortfolioListScreen> createState() => _PortfolioListScreenState();
}

class _PortfolioListScreenState extends State<PortfolioListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PortfolioBloc>().add(const PortfoliosRequested());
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
          'Портфолио',
          style: textTheme.title.copyWith(color: theme.textPrimary),
        ),
      ),
      body: BlocBuilder<PortfolioBloc, PortfolioState>(
        builder: (context, state) {
          if (state.status == PortfolioStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.portfolios.isEmpty) {
            return Center(
              child: Text(
                'Нет созданных портфолио',
                style: textTheme.textSecondary,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.portfolios.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final portfolio = state.portfolios[index];
              return Dismissible(
                key: ValueKey(portfolio.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  context.read<PortfolioBloc>().add(
                    PortfolioDeleted(portfolio.id),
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
                      portfolio.title,
                      style: textTheme.title.copyWith(fontSize: 18),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          'Фотографий: ${portfolio.photos.length}',
                          style: textTheme.smallSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat(
                            'd MMMM yyyy',
                            'ru_RU',
                          ).format(portfolio.createdAt),
                          style: textTheme.smallSecondary,
                        ),
                      ],
                    ),
                    onTap: () {
                      context.pushRoute(
                        CreatePortfolioRoute(portfolio: portfolio),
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
                          final files =
                              portfolio.photos
                                  .map((p) => File(p.path))
                                  .toList();
                          final descriptions = List.filled(files.length, '');
                          final categories = List.filled(files.length, '');

                          await PortfolioPdfGenerator().generateAndShare(
                            fileName: portfolio.title,
                            photos: files,
                            descriptions: descriptions,
                            categories: categories,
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.pushRoute(CreatePortfolioRoute());
        },
        backgroundColor: theme.divider,
        elevation: 0,
        child: Icon(Icons.add, color: theme.textPrimary),
      ),
    );
  }
}
