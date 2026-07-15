import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rustore_pay/model/product.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/features/shop/bloc/shop_event.dart';
import 'package:focus/features/shop/bloc/shop_state.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

@RoutePage()
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _selectedProductId;

  @override
  void initState() {
    super.initState();
    context.read<ShopBloc>().add(const CheckSubscriptionStatus());
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Scaffold(
      backgroundColor: theme.background,
      body: BlocConsumer<ShopBloc, ShopState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Ошибка: ${state.error}')));
          }

          if (_selectedProductId == null &&
              state.availableProducts.isNotEmpty) {
            final forever =
                state.availableProducts
                    .where((p) => p.productId == ShopBloc.premiumForever)
                    .firstOrNull;
            final year =
                state.availableProducts
                    .where((p) => p.productId == ShopBloc.subYear)
                    .firstOrNull;
            final month =
                state.availableProducts
                    .where((p) => p.productId == ShopBloc.subMonth)
                    .firstOrNull;

            setState(() {
              _selectedProductId =
                  (forever ?? year ?? month ?? state.availableProducts.first)
                      .productId;
            });
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null && state.availableProducts.isEmpty) {
            return _buildErrorState(context, state.error!);
          }

          if (state.availableProducts.isEmpty) {
            return _buildEmptyState(context);
          }

          final selectedProduct =
              state.availableProducts
                  .where((p) => p.productId == _selectedProductId)
                  .firstOrNull;

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _PremiumFeaturesList(),
                      const SizedBox(height: 32),
                      Text(
                        'Выберите план',
                        style: textTheme.textMedium.copyWith(
                          color: theme.neutralWhite,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...state.availableProducts.map((product) {
                        String? badge;
                        int? discount;

                        if (product.productId == ShopBloc.premiumForever) {
                          badge = 'ВЫГОДНО';
                        } else if (product.productId == ShopBloc.subYear) {
                          final monthProduct =
                              state.availableProducts
                                  .where(
                                    (p) => p.productId == ShopBloc.subMonth,
                                  )
                                  .firstOrNull;
                          if (monthProduct?.price != null &&
                              product.price != null &&
                              monthProduct!.price! > 0) {
                            final yearlyTotal = monthProduct.price! * 12;
                            final yearPrice = product.price!;
                            if (yearPrice < yearlyTotal) {
                              discount =
                                  ((1 - (yearPrice / yearlyTotal)) * 100)
                                      .round();
                            }
                          }
                        }

                        return _PlanCard(
                          product: product,
                          isSelected: product.productId == _selectedProductId,
                          discountPercent: discount,
                          badgeText: badge,
                          onTap: () {
                            setState(() {
                              _selectedProductId = product.productId;
                            });
                          },
                        );
                      }),
                      const SizedBox(height: 24),
                      if (state.isPremium)
                        Container(
                          width: double.infinity,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.green),
                          ),
                          child: Text(
                            'Подписка активна',
                            style: textTheme.button.copyWith(
                              color: Colors.green,
                              fontSize: 18,
                            ),
                          ),
                        )
                      else if (selectedProduct != null)
                        _buildCTAButton(context, selectedProduct),
                      const SizedBox(height: 16),
                      _buildFooter(context),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(
        top: 20, // Safe area padding simulation
        bottom: 30,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        color: theme.accent,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.black, size: 24),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),

                child: const SizedBox(
                  height: 100,
                  width: 100,
                  child: Image(image: AssetImage('assets/images/icon.png')),
                ),
              ),

              Text(
                'Мастер PRO',
                style: textTheme.title.copyWith(
                  color: theme.background,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Полный доступ ко всем\nинструментам и функциям',
                style: textTheme.text.copyWith(
                  fontSize: 16,
                  height: 1.4,
                  color: theme.background,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.wifi_off_rounded, size: 48, color: theme.error),
            ),
            const SizedBox(height: 24),
            Text(
              'Нет интернета',
              style: textTheme.title.copyWith(color: theme.neutralWhite),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Не удалось загрузить тарифы.\nПроверьте соединение и попробуйте снова.',
              style: textTheme.text.copyWith(
                color: theme.neutralWhite.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.accent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                onPressed: () {
                  context.read<ShopBloc>().add(const CheckSubscriptionStatus());
                },
                child: Text(
                  'Повторить',
                  style: textTheme.button.copyWith(
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Закрыть',
                style: textTheme.button.copyWith(
                  color: theme.neutralWhite.withOpacity(0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Нет доступных тарифов',
            style: TextStyle(color: theme.textPrimary),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<ShopBloc>().add(const CheckSubscriptionStatus());
            },
            child: const Text('Обновить'),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Widget _buildCTAButton(BuildContext context, Product product) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final isLifetime = product.productId == ShopBloc.premiumForever;

    String buttonText;
    if (isLifetime) {
      buttonText = 'Купить навсегда';
    } else {
      buttonText = 'Оформить подписку';
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.accent,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 0,
        ),
        onPressed: () {
          context.read<ShopBloc>().add(
            PurchaseProduct(product.productId, isConsumable: false),
          );
        },
        child: Text(
          buttonText,
          style: textTheme.button.copyWith(color: Colors.black, fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Column(children: [

      ],
    );
  }
}

class _PremiumFeaturesList extends StatelessWidget {
  const _PremiumFeaturesList();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Премиум функции',
          style: AppTextTheme.of(
            context,
          ).textMedium.copyWith(color: AppColorTheme.of(context).neutralWhite),
        ),
        const SizedBox(height: 16),
        const _FeatureItem(
          icon: Icons.photo_library,
          color: Colors.orange,
          title: 'Больше фото',
          description: 'Загружайте несколько фото в день',
        ),
        const SizedBox(height: 16),
        const _FeatureItem(
          icon: Icons.bar_chart,
          color: Colors.purple,
          title: 'Статистика',
          description: 'Подробная аналитика доходов',
        ),
        const SizedBox(height: 16),
        const _FeatureItem(
          icon: Icons.work,
          color: Colors.blue,
          title: 'Портфолио',
          description: 'Создавайте красивое портфолио в PDF',
        ),
        const SizedBox(height: 16),
        const _FeatureItem(
          icon: Icons.list_alt,
          color: Colors.green,
          title: 'Прайс-лист',
          description: 'Отправляйте прайс-лист клиентам в PDF',
        ),
        const SizedBox(height: 16),
        const _FeatureItem(
          icon: Icons.share,
          color: Colors.lightBlue,
          title: 'Фотоотчет',
          description: 'Отправляйте фотоотчет за день в один клик',
        ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.textMedium.copyWith(color: theme.neutralWhite),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: textTheme.small.copyWith(
                  color: theme.neutralWhite.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final Product product;
  final bool isSelected;
  final VoidCallback onTap;
  final int? discountPercent;
  final String? badgeText;

  const _PlanCard({
    required this.product,
    required this.isSelected,
    required this.onTap,
    this.discountPercent,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    final isBestValue =
        product.productId == ShopBloc.premiumForever ||
        product.productId == ShopBloc.subYear;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? theme.accent.withOpacity(0.05)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isSelected
                        ? theme.accent
                        : theme.neutralWhite.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getProductTitle(product),
                        style: textTheme.textMedium.copyWith(
                          color: theme.neutralWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getProductDescription(product),
                        style: textTheme.small.copyWith(
                          color: theme.neutralWhite.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.amountLabel,
                        style: textTheme.textMedium.copyWith(
                          color: theme.accent,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          isSelected
                              ? theme.accent
                              : theme.neutralWhite.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child:
                      isSelected
                          ? Center(
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.accent,
                              ),
                            ),
                          )
                          : null,
                ),
              ],
            ),
          ),
          if (badgeText != null || discountPercent != null)
            Positioned(
              top: -8,
              right: 32,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: theme.accent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  badgeText ?? 'Выгода $discountPercent%',
                  style: textTheme.small.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getProductTitle(Product product) {
    // Custom mapping for titles to ensure they look good
    if (product.productId == ShopBloc.premiumForever) return 'Навсегда';
    if (product.productId == ShopBloc.subYear) return 'Год';
    if (product.productId == ShopBloc.subMonth) return 'Месяц';
    return product.title;
  }

  String _getProductDescription(Product product) {
    if (product.productId == ShopBloc.premiumForever) {
      return 'Оплата один раз. Доступ навсегда.';
    }
    if (product.productId == ShopBloc.subYear) {
      return 'Оплата раз в год.';
    }
    if (product.productId == ShopBloc.subMonth) {
      return 'Оплата раз в месяц.';
    }
    return product.description ?? '';
  }
}
