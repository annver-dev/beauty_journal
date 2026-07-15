import 'package:flutter/material.dart';
import 'package:focus/uikit/common/main_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/text/app_text_theme.dart';

class GridInfoBoxs extends StatelessWidget {
  const GridInfoBoxs({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatisticsBloc, StatisticsState>(
      builder: (context, state) {
        final income = state.stats?.totalIncome ?? 0;
        final clients = state.stats?.totalClients ?? 0;
        final bestCategory = state.stats?.bestCategory;
        final bestCategoryIncome = state.stats?.bestCategoryIncome ?? 0;

        final statsData = [
          {
            'icon': Icons.wallet,
            'title': 'За месяц',
            'value': income.toStringAsFixed(0),
          },
          {
            'icon': Icons.people,
            'title': 'Клиентов',
            'value': clients.toString(),
          },
        ];

        if (bestCategory != null) {
          statsData.add({
            'icon': Icons.star,
            'title': 'Лучшая категория',
            'value': '$bestCategory\n${bestCategoryIncome.toStringAsFixed(0)}',
          });
        }

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2,
          ),
          itemCount: statsData.length,
          itemBuilder:
              (context, index) => InfoBoxWidget(
                icon: statsData[index]['icon'] as IconData,
                title: statsData[index]['title'] as String,
                value: statsData[index]['value'] as String,
              ),
        );
      },
    );
  }
}

class InfoBoxWidget extends StatelessWidget {
  const InfoBoxWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    final textTheme = AppTextTheme.of(context);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.1,
      child: MainContainer(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              Container(
                alignment: Alignment.center,
                child: Icon(icon, size: 24, color: theme.textPrimary),
              ),
              SizedBox(width: 8),

              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.title.copyWith(
                          color: theme.textPrimary,
                        ),
                        maxLines: 2,
                      ),
                      SizedBox(height: 4),
                      Text(
                        value,
                        style: textTheme.title.copyWith(
                          color: theme.textPrimary,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
