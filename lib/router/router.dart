import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:focus/data/models/appointment_model.dart';
import 'package:focus/features/calendar/ui/calendar_screen.dart';
import 'package:focus/features/clients/ui/clients_screen.dart';
import 'package:focus/features/day/ui/appointment_edit_screen.dart';
import 'package:focus/features/day/ui/day_screen.dart';
import 'package:focus/features/gallery/ui/day_photos_screen.dart';
import 'package:focus/features/gallery/ui/fullscreen_photo_screen.dart';
import 'package:focus/features/gallery/ui/gallery_screen.dart';
import 'package:focus/features/gallery/ui/before_after_collage_screen.dart';
import 'package:focus/features/onboarding/ui/onboarding_screen.dart';
import 'package:focus/features/portfolio/ui/portfolio_list_screen.dart';
import 'package:focus/features/price_list/ui/create_price_list_screen.dart';
import 'package:focus/features/price_list/ui/price_list_list_screen.dart';
import 'package:focus/features/shop/ui/paywall_screen.dart';
import 'package:focus/features/statistics/ui/create_portfolio_screen.dart';
import 'package:focus/features/statistics/ui/statistics_screen.dart';
import 'package:focus/features/tabs_screen/tabs_screen.dart';
import 'package:focus/settings/ui/settings_screen.dart';
import 'package:focus/features/splash/ui/splash_screen.dart';
import 'package:focus/data/models/models.dart';

part 'router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter();

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, path: '/', initial: true),
    AutoRoute(
      page: TabsRoute.page,
      path: '/tabs',
      children: [AutoRoute(page: CalendarRoute.page, path: 'calendar')],
    ),
    AutoRoute(page: StatisticsRoute.page, path: '/stats'),
    AutoRoute(page: GalleryRoute.page, path: '/gallery'),
    AutoRoute(page: DayRoute.page, path: '/day'),
    AutoRoute(page: AppointmentEditRoute.page, path: '/appointment-edit'),
    AutoRoute(page: DayPhotosRoute.page, path: '/day-photos'),
    AutoRoute(page: BeforeAfterCollageRoute.page, path: '/before-after'),
    AutoRoute(page: FullscreenPhotoRoute.page, path: '/photo'),
    AutoRoute(page: CreatePortfolioRoute.page, path: '/create-portfolio'),
    AutoRoute(page: CreatePriceListRoute.page, path: '/create-price-list'),
    AutoRoute(page: PriceListListRoute.page, path: '/price-lists'),
    AutoRoute(page: PortfolioListRoute.page, path: '/portfolios'),
    AutoRoute(page: PaywallRoute.page, path: '/paywall'),
  ];
}
