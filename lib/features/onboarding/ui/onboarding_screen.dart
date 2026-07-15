import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/router/router.dart';
import 'package:focus/uikit/themes/app_theme_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      title: 'Заполните рабочий\nдень за минуту',
      descriptionItems: [
        'Укажите смену, время и ставку.',
        'Добавьте фотографии.',
        'Доход и часы считаются автоматически.',
      ],
      child: const _MockDayFormScreen(),
    ),
    _OnboardingPageData(
      title: 'Все фото работ \nв удобной галерее',
      descriptionItems: [
        'Фото автоматически группируются по дням, месяцам и типу работ.',
        'Отправляйте фото работ в один клик.',
      ],
      child: const _MockGalleryScreen(),
    ),
    _OnboardingPageData(
      title: 'Шаблоны\nэкономят время',
      descriptionItems: [
        'Создайте шаблоны смен с готовыми параметрами.',
        'Выбирайте их при заполнении дня — без лишних вводов.',
        'Категории помогут быстро найти нужные фото в галерее.',
      ],
      child: const _MockTemplatesScreen(),
    ),
  ];

  Future<void> _completeOnboarding(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);

    if (context.mounted) {
      context.router.replace(const TabsRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final textStyle = textTheme.subtitle.copyWith(color: theme.neutralWhite);

    return Scaffold(
      backgroundColor: theme.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Text(
                          page.title,
                          style: textTheme.title.copyWith(
                            fontSize: 24,
                            color: theme.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children:
                              page.descriptionItems.map((item) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '•',
                                        style: textTheme.title.copyWith(
                                          color: theme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          item,
                                          style: textTheme.small.copyWith(
                                            color: theme.textSecondary,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: theme.background,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(24),
                                topRight: Radius.circular(24),
                              ),
                              border: Border.all(
                                color: theme.divider.withOpacity(0.5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 20,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: page.child,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              _currentPage == index
                                  ? theme.textPrimary
                                  : theme.divider,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _completeOnboarding(context);
                      }
                    },
                    style: AppThemeData.primaryButtonStyle(context),
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'Начать' : 'Далее',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      _completeOnboarding(context);
                    },
                    style: AppThemeData.secondaryButtonStyle(context),
                    child: const Text('Пропустить'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final String title;
  final List<String> descriptionItems;
  final Widget child;

  _OnboardingPageData({
    required this.title,
    required this.descriptionItems,
    required this.child,
  });
}

// --- MOCK SCREENS ---

class _MockCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;

  const _MockCard({required this.child, this.padding, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.backgroundLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.divider.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _MockDayFormScreen extends StatelessWidget {
  const _MockDayFormScreen();

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final textStyle = textTheme.subtitle.copyWith(color: theme.neutralWhite);
    return Center(
      child: FittedBox(
        child: SizedBox(
          width: 375,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.arrow_back, color: theme.neutralWhite),
                    Text('19 января', style: textTheme.title),
                    const SizedBox(width: 24), // Balance the back icon
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('Сварка', style: textStyle),
                    const SizedBox(width: 12),
                    Text('Дневная смена', style: textStyle),
                  ],
                ),
                const SizedBox(height: 12),
                _MockCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Начало', style: textTheme.subtitle),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border.all(color: theme.divider),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('09:00', style: textTheme.text),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 24,
                        ),
                        child: Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: Colors.grey,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Конец', style: textTheme.subtitle),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border.all(color: theme.divider),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('18:00', style: textTheme.text),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('Фотографии', style: textStyle),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.divider,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.photo_camera,
                              size: 26,
                              color: theme.neutralWhite,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Камера',
                              style: textTheme.subtitle.copyWith(
                                color: theme.neutralWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.divider,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.photo_library,
                              size: 26,
                              color: theme.neutralWhite,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Галерея',
                              style: textTheme.subtitle.copyWith(
                                color: theme.neutralWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Ставка', style: textStyle),
                const SizedBox(height: 8),
                _MockCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: theme.divider),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'В день',
                                      style: textTheme.text,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(Icons.keyboard_arrow_down, size: 20),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: theme.textPrimary),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '12000.0',
                                      style: textTheme.text,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text('₽', style: textTheme.text),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.divider),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Закупка материала 6 тыс.',
                          style: textTheme.text,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _MockCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text('Часы', style: textTheme.subtitle),
                          Text('9.0', style: textTheme.largeTitle),
                        ],
                      ),
                      Container(width: 1, height: 40, color: theme.divider),
                      Column(
                        children: [
                          Text('Доход', style: textTheme.subtitle),
                          Text(
                            '12000 ₽',
                            style: textTheme.largeTitle.copyWith(
                              color: theme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MockGalleryScreen extends StatelessWidget {
  const _MockGalleryScreen();

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final textStyle = textTheme.subtitle.copyWith(color: theme.neutralWhite);

    return Center(
      child: FittedBox(
        child: SizedBox(
          width: 375,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.arrow_back, color: theme.neutralWhite),
                    Text('Галерея', style: textTheme.title),
                    const SizedBox(width: 24), // Balance the back icon
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildPill(context, 'Январь'),
                    const SizedBox(width: 8),
                    _buildPill(context, '2026'),
                    const SizedBox(width: 8),
                    _buildPill(context, 'Все'),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/foto.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPill(BuildContext context, String text) {
    final textTheme = AppTextTheme.of(context);
    final theme = AppColorTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.divider,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(
            text,
            style: textTheme.subtitle.copyWith(color: theme.neutralWhite),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.white),
        ],
      ),
    );
  }

  Widget _buildPhotoMock(Color color) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _MockTemplatesScreen extends StatelessWidget {
  const _MockTemplatesScreen();

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    final textStyle = textTheme.subtitle.copyWith(color: theme.neutralWhite);

    return Center(
      child: FittedBox(
        child: SizedBox(
          width: 375,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.arrow_back, color: theme.neutralWhite),
                    Text('Шаблоны', style: textTheme.title),
                    const SizedBox(width: 24), // Balance the back icon
                  ],
                ),
                const SizedBox(height: 16),
                _buildTemplateItem(
                  context,
                  'Сварка • День',
                  '9:00 - 18:00 1200 ₽/ч',
                ),
                const SizedBox(height: 12),
                _buildTemplateItem(
                  context,
                  'Электрика • Ночь',
                  '22:00 - 06:00 1500 ₽/ч',
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Категории', style: textStyle),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildCategoryChip(context, 'Сварка', Colors.amber),
                    const SizedBox(width: 8),
                    _buildCategoryChip(context, 'Монтаж', Colors.blue),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateItem(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    final textTheme = AppTextTheme.of(context);
    return _MockCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.textMedium),
                const SizedBox(height: 4),
                Text(subtitle, style: textTheme.smallSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(BuildContext context, String label, Color color) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: textTheme.subtitle.copyWith(color: theme.neutralWhite),
          ),
        ],
      ),
    );
  }
}
