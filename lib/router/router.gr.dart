// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'router.dart';

/// generated route for
/// [AppointmentEditScreen]
class AppointmentEditRoute extends PageRouteInfo<AppointmentEditRouteArgs> {
  AppointmentEditRoute({
    Key? key,
    required DateTime selectedDate,
    AppointmentModel? existingAppointment,
    List<PageRouteInfo>? children,
  }) : super(
         AppointmentEditRoute.name,
         args: AppointmentEditRouteArgs(
           key: key,
           selectedDate: selectedDate,
           existingAppointment: existingAppointment,
         ),
         initialChildren: children,
       );

  static const String name = 'AppointmentEditRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AppointmentEditRouteArgs>();
      return AppointmentEditScreen(
        key: args.key,
        selectedDate: args.selectedDate,
        existingAppointment: args.existingAppointment,
      );
    },
  );
}

class AppointmentEditRouteArgs {
  const AppointmentEditRouteArgs({
    this.key,
    required this.selectedDate,
    this.existingAppointment,
  });

  final Key? key;

  final DateTime selectedDate;

  final AppointmentModel? existingAppointment;

  @override
  String toString() {
    return 'AppointmentEditRouteArgs{key: $key, selectedDate: $selectedDate, existingAppointment: $existingAppointment}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AppointmentEditRouteArgs) return false;
    return key == other.key &&
        selectedDate == other.selectedDate &&
        existingAppointment == other.existingAppointment;
  }

  @override
  int get hashCode =>
      key.hashCode ^ selectedDate.hashCode ^ existingAppointment.hashCode;
}

/// generated route for
/// [BeforeAfterCollageScreen]
class BeforeAfterCollageRoute
    extends PageRouteInfo<BeforeAfterCollageRouteArgs> {
  BeforeAfterCollageRoute({
    Key? key,
    required String? before,
    required String after,
    List<PageRouteInfo>? children,
  }) : super(
         BeforeAfterCollageRoute.name,
         args: BeforeAfterCollageRouteArgs(
           key: key,
           before: before,
           after: after,
         ),
         initialChildren: children,
       );

  static const String name = 'BeforeAfterCollageRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<BeforeAfterCollageRouteArgs>();
      return BeforeAfterCollageScreen(
        key: args.key,
        before: args.before,
        after: args.after,
      );
    },
  );
}

class BeforeAfterCollageRouteArgs {
  const BeforeAfterCollageRouteArgs({
    this.key,
    required this.before,
    required this.after,
  });

  final Key? key;

  final String? before;

  final String after;

  @override
  String toString() {
    return 'BeforeAfterCollageRouteArgs{key: $key, before: $before, after: $after}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BeforeAfterCollageRouteArgs) return false;
    return key == other.key && before == other.before && after == other.after;
  }

  @override
  int get hashCode => key.hashCode ^ before.hashCode ^ after.hashCode;
}

/// generated route for
/// [CalendarScreen]
class CalendarRoute extends PageRouteInfo<void> {
  const CalendarRoute({List<PageRouteInfo>? children})
    : super(CalendarRoute.name, initialChildren: children);

  static const String name = 'CalendarRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CalendarScreen();
    },
  );
}

/// generated route for
/// [ClientsScreen]
class ClientsRoute extends PageRouteInfo<void> {
  const ClientsRoute({List<PageRouteInfo>? children})
    : super(ClientsRoute.name, initialChildren: children);

  static const String name = 'ClientsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ClientsScreen();
    },
  );
}

/// generated route for
/// [CreatePortfolioScreen]
class CreatePortfolioRoute extends PageRouteInfo<CreatePortfolioRouteArgs> {
  CreatePortfolioRoute({
    Key? key,
    PortfolioModel? portfolio,
    List<PageRouteInfo>? children,
  }) : super(
         CreatePortfolioRoute.name,
         args: CreatePortfolioRouteArgs(key: key, portfolio: portfolio),
         initialChildren: children,
       );

  static const String name = 'CreatePortfolioRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CreatePortfolioRouteArgs>(
        orElse: () => const CreatePortfolioRouteArgs(),
      );
      return CreatePortfolioScreen(key: args.key, portfolio: args.portfolio);
    },
  );
}

class CreatePortfolioRouteArgs {
  const CreatePortfolioRouteArgs({this.key, this.portfolio});

  final Key? key;

  final PortfolioModel? portfolio;

  @override
  String toString() {
    return 'CreatePortfolioRouteArgs{key: $key, portfolio: $portfolio}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatePortfolioRouteArgs) return false;
    return key == other.key && portfolio == other.portfolio;
  }

  @override
  int get hashCode => key.hashCode ^ portfolio.hashCode;
}

/// generated route for
/// [CreatePriceListScreen]
class CreatePriceListRoute extends PageRouteInfo<CreatePriceListRouteArgs> {
  CreatePriceListRoute({
    Key? key,
    PriceListModel? existingPriceList,
    List<PageRouteInfo>? children,
  }) : super(
         CreatePriceListRoute.name,
         args: CreatePriceListRouteArgs(
           key: key,
           existingPriceList: existingPriceList,
         ),
         initialChildren: children,
       );

  static const String name = 'CreatePriceListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CreatePriceListRouteArgs>(
        orElse: () => const CreatePriceListRouteArgs(),
      );
      return CreatePriceListScreen(
        key: args.key,
        existingPriceList: args.existingPriceList,
      );
    },
  );
}

class CreatePriceListRouteArgs {
  const CreatePriceListRouteArgs({this.key, this.existingPriceList});

  final Key? key;

  final PriceListModel? existingPriceList;

  @override
  String toString() {
    return 'CreatePriceListRouteArgs{key: $key, existingPriceList: $existingPriceList}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreatePriceListRouteArgs) return false;
    return key == other.key && existingPriceList == other.existingPriceList;
  }

  @override
  int get hashCode => key.hashCode ^ existingPriceList.hashCode;
}

/// generated route for
/// [DayPhotosScreen]
class DayPhotosRoute extends PageRouteInfo<DayPhotosRouteArgs> {
  DayPhotosRoute({
    Key? key,
    required DateTime date,
    required List<int> photoIds,
    required List<String> photoPaths,
    List<PageRouteInfo>? children,
  }) : super(
         DayPhotosRoute.name,
         args: DayPhotosRouteArgs(
           key: key,
           date: date,
           photoIds: photoIds,
           photoPaths: photoPaths,
         ),
         initialChildren: children,
       );

  static const String name = 'DayPhotosRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DayPhotosRouteArgs>();
      return DayPhotosScreen(
        key: args.key,
        date: args.date,
        photoIds: args.photoIds,
        photoPaths: args.photoPaths,
      );
    },
  );
}

class DayPhotosRouteArgs {
  const DayPhotosRouteArgs({
    this.key,
    required this.date,
    required this.photoIds,
    required this.photoPaths,
  });

  final Key? key;

  final DateTime date;

  final List<int> photoIds;

  final List<String> photoPaths;

  @override
  String toString() {
    return 'DayPhotosRouteArgs{key: $key, date: $date, photoIds: $photoIds, photoPaths: $photoPaths}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DayPhotosRouteArgs) return false;
    return key == other.key &&
        date == other.date &&
        const ListEquality<int>().equals(photoIds, other.photoIds) &&
        const ListEquality<String>().equals(photoPaths, other.photoPaths);
  }

  @override
  int get hashCode =>
      key.hashCode ^
      date.hashCode ^
      const ListEquality<int>().hash(photoIds) ^
      const ListEquality<String>().hash(photoPaths);
}

/// generated route for
/// [DayScreen]
class DayRoute extends PageRouteInfo<DayRouteArgs> {
  DayRoute({
    Key? key,
    required DateTime selectedDate,
    List<PageRouteInfo>? children,
  }) : super(
         DayRoute.name,
         args: DayRouteArgs(key: key, selectedDate: selectedDate),
         initialChildren: children,
       );

  static const String name = 'DayRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<DayRouteArgs>();
      return DayScreen(key: args.key, selectedDate: args.selectedDate);
    },
  );
}

class DayRouteArgs {
  const DayRouteArgs({this.key, required this.selectedDate});

  final Key? key;

  final DateTime selectedDate;

  @override
  String toString() {
    return 'DayRouteArgs{key: $key, selectedDate: $selectedDate}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DayRouteArgs) return false;
    return key == other.key && selectedDate == other.selectedDate;
  }

  @override
  int get hashCode => key.hashCode ^ selectedDate.hashCode;
}

/// generated route for
/// [FullscreenPhotoScreen]
class FullscreenPhotoRoute extends PageRouteInfo<FullscreenPhotoRouteArgs> {
  FullscreenPhotoRoute({
    Key? key,
    required List<String> photoPaths,
    required int initialIndex,
    List<PageRouteInfo>? children,
  }) : super(
         FullscreenPhotoRoute.name,
         args: FullscreenPhotoRouteArgs(
           key: key,
           photoPaths: photoPaths,
           initialIndex: initialIndex,
         ),
         initialChildren: children,
       );

  static const String name = 'FullscreenPhotoRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<FullscreenPhotoRouteArgs>();
      return FullscreenPhotoScreen(
        key: args.key,
        photoPaths: args.photoPaths,
        initialIndex: args.initialIndex,
      );
    },
  );
}

class FullscreenPhotoRouteArgs {
  const FullscreenPhotoRouteArgs({
    this.key,
    required this.photoPaths,
    required this.initialIndex,
  });

  final Key? key;

  final List<String> photoPaths;

  final int initialIndex;

  @override
  String toString() {
    return 'FullscreenPhotoRouteArgs{key: $key, photoPaths: $photoPaths, initialIndex: $initialIndex}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! FullscreenPhotoRouteArgs) return false;
    return key == other.key &&
        const ListEquality<String>().equals(photoPaths, other.photoPaths) &&
        initialIndex == other.initialIndex;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      const ListEquality<String>().hash(photoPaths) ^
      initialIndex.hashCode;
}

/// generated route for
/// [GalleryScreen]
class GalleryRoute extends PageRouteInfo<void> {
  const GalleryRoute({List<PageRouteInfo>? children})
    : super(GalleryRoute.name, initialChildren: children);

  static const String name = 'GalleryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const GalleryScreen();
    },
  );
}

/// generated route for
/// [OnboardingScreen]
class OnboardingRoute extends PageRouteInfo<void> {
  const OnboardingRoute({List<PageRouteInfo>? children})
    : super(OnboardingRoute.name, initialChildren: children);

  static const String name = 'OnboardingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const OnboardingScreen();
    },
  );
}

/// generated route for
/// [PaywallScreen]
class PaywallRoute extends PageRouteInfo<void> {
  const PaywallRoute({List<PageRouteInfo>? children})
    : super(PaywallRoute.name, initialChildren: children);

  static const String name = 'PaywallRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PaywallScreen();
    },
  );
}

/// generated route for
/// [PortfolioListScreen]
class PortfolioListRoute extends PageRouteInfo<void> {
  const PortfolioListRoute({List<PageRouteInfo>? children})
    : super(PortfolioListRoute.name, initialChildren: children);

  static const String name = 'PortfolioListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PortfolioListScreen();
    },
  );
}

/// generated route for
/// [PriceListListScreen]
class PriceListListRoute extends PageRouteInfo<void> {
  const PriceListListRoute({List<PageRouteInfo>? children})
    : super(PriceListListRoute.name, initialChildren: children);

  static const String name = 'PriceListListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PriceListListScreen();
    },
  );
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsScreen();
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}

/// generated route for
/// [StatisticsScreen]
class StatisticsRoute extends PageRouteInfo<void> {
  const StatisticsRoute({List<PageRouteInfo>? children})
    : super(StatisticsRoute.name, initialChildren: children);

  static const String name = 'StatisticsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const StatisticsScreen();
    },
  );
}

/// generated route for
/// [TabsScreen]
class TabsRoute extends PageRouteInfo<void> {
  const TabsRoute({List<PageRouteInfo>? children})
    : super(TabsRoute.name, initialChildren: children);

  static const String name = 'TabsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TabsScreen();
    },
  );
}
