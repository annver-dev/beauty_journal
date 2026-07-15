import 'package:focus/data/datasources/local/local.dart';
import 'package:focus/data/repositories/appointment_repository_impl.dart';
import 'package:focus/data/repositories/client_repository_impl.dart';
import 'package:focus/data/repositories/portfolio_repository_impl.dart';
import 'package:focus/data/repositories/price_list_repository_impl.dart';
import 'package:focus/domain/repositories/appointment_repository.dart';
import 'package:focus/domain/repositories/category_db.dart';
import 'package:focus/domain/repositories/client_repository.dart';
import 'package:focus/domain/repositories/portfolio_repository.dart';
import 'package:focus/domain/repositories/price_list_repository.dart';
import 'package:focus/domain/repositories/settings_db.dart';
import 'package:focus/domain/repositories/work_data.dart';
import 'package:focus/features/calendar/bloc/calendar_bloc.dart';
import 'package:focus/features/category/bloc/category_bloc.dart';
import 'package:focus/features/clients/bloc/clients_bloc.dart';
import 'package:focus/features/clients/bloc/clients_event.dart';
import 'package:focus/features/day/bloc/day_bloc.dart';
import 'package:focus/features/portfolio/bloc/bloc.dart';
import 'package:focus/features/price_list/bloc/bloc.dart';
import 'package:focus/features/shop/bloc/shop_event.dart';
import 'package:focus/features/statistics/bloc/statistics_bloc.dart';
import 'package:focus/features/shop/services/rustore_service.dart';
import 'package:focus/features/shop/bloc/shop_bloc.dart';
import 'package:focus/settings/bloc/settings_bloc.dart';
import 'package:focus/settings/data/theme_repository.dart';
import 'package:focus/settings/domain/i_theme_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'package:shared_preferences/shared_preferences.dart';

abstract class AppDependencies {
  static List<SingleChildWidget> providers(
    AppDatabase db,
    SharedPreferences prefs,
  ) {
    final themeRepository = ThemeRepository();
    themeRepository.initialize();
    return [
      Provider<AppDatabase>.value(value: db),
      Provider<WorkDatasource>(create: (context) => DriftWorkDatasource(db)),
      Provider<SettingsLocalDatasource>(
        create: (context) => DriftSettingsDatasource(db),
      ),
      Provider<CategoryDatasource>(
        create: (context) => DriftCategoryDatasource(db),
      ),
      Provider<PortfolioRepository>(
        create: (context) => PortfolioRepositoryImpl(db),
      ),
      Provider<PriceListRepository>(
        create: (context) => PriceListRepositoryImpl(db),
      ),
      Provider<ClientRepository>(create: (context) => ClientRepositoryImpl(db)),
      Provider<AppointmentRepository>(
        create: (context) => AppointmentRepositoryImpl(db),
      ),
      BlocProvider<CalendarBloc>(
        create:
            (context) => CalendarBloc(context.read<AppointmentRepository>()),
      ),
      BlocProvider<DayBloc>(
        create: (context) => DayBloc(context.read<AppointmentRepository>()),
      ),
      BlocProvider<ClientsBloc>(
        create:
            (context) =>
                ClientsBloc(context.read<ClientRepository>())
                  ..add(const ClientsSubscriptionRequested()),
      ),
      BlocProvider<CategoryBloc>(
        create:
            (context) =>
                CategoryBloc(context.read<CategoryDatasource>())
                  ..add(const CategoriesRequested()),
      ),
      BlocProvider<SettingsBloc>(
        create:
            (context) =>
                SettingsBloc(context.read<SettingsLocalDatasource>())
                  ..add(const SettingsRequested()),
      ),
      BlocProvider<StatisticsBloc>(
        create:
            (context) =>
                StatisticsBloc(context.read<AppointmentRepository>())..add(
                  StatisticsMonthRequested(
                    year: DateTime.now().year,
                    month: DateTime.now().month,
                  ),
                ),
      ),
      BlocProvider<PortfolioBloc>(
        create:
            (context) =>
                PortfolioBloc(context.read<PortfolioRepository>())
                  ..add(const PortfoliosRequested()),
      ),
      BlocProvider<PriceListBloc>(
        create:
            (context) =>
                PriceListBloc(context.read<PriceListRepository>())
                  ..add(const PriceListsSubscriptionRequested()),
      ),
      BlocProvider<ShopBloc>(
        lazy: false,
        create:
            (context) =>
                ShopBloc(RuStoreService())..add(CheckSubscriptionStatus()),
      ),
      ChangeNotifierProvider<ThemeRepository>(create: (_) => themeRepository),
      Provider<IThemeRepository>(
        create: (context) => context.read<ThemeRepository>(),
      ),
    ];
  }
}
