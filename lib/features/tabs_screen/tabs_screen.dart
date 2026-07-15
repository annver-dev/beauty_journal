import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:focus/assets/strings/app_strings.dart';
import 'package:focus/features/calendar/ui/calendar_screen.dart';
import 'package:focus/features/clients/ui/clients_screen.dart';
import 'package:focus/features/gallery/ui/gallery_screen.dart';
import 'package:focus/settings/ui/settings_screen.dart';
import 'package:focus/uikit/images/svg_picture_widget.dart';
import 'package:focus/uikit/themes/colors/app_color_theme.dart';
import 'package:focus/uikit/themes/app_theme_data.dart';

@RoutePage()
class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const CalendarScreen(),
    const GalleryScreen(),
    const ClientsScreen(),
    const SettingsScreen(),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabelSize = AppThemeData.bottomNavSelectedLabelFontSize(
      context,
    );
    final unselectedLabelSize = AppThemeData.bottomNavUnselectedLabelFontSize(
      context,
    );
    final baseTheme = Theme.of(context);
    final bnbTheme = baseTheme.bottomNavigationBarTheme;
    final selectedStyle = (bnbTheme.selectedLabelStyle ?? const TextStyle())
        .copyWith(fontSize: selectedLabelSize, fontWeight: FontWeight.w700);
    final unselectedStyle = (bnbTheme.unselectedLabelStyle ?? const TextStyle())
        .copyWith(fontSize: unselectedLabelSize, fontWeight: FontWeight.normal);
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Theme(
        data: baseTheme.copyWith(
          bottomNavigationBarTheme: bnbTheme.copyWith(
            selectedLabelStyle: selectedStyle,
            unselectedLabelStyle: unselectedStyle,
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          items: [
            BottomNavigationBarItem(
              icon: SvgPictureWidget('assets/icons/nav_bar/calendar.svg'),
              activeIcon: _ActiveIcon(
                child: SvgPictureWidget('assets/icons/nav_bar/calendar.svg'),
              ),
              label: AppStrings.bottomNavCalendar,
            ),
            BottomNavigationBarItem(
              icon: SvgPictureWidget('assets/icons/nav_bar/photo.svg'),
              activeIcon: _ActiveIcon(
                child: SvgPictureWidget('assets/icons/nav_bar/photo.svg'),
              ),
              label: AppStrings.bottomNavGallery,
            ),
            BottomNavigationBarItem(
              icon: SvgPictureWidget('assets/icons/nav_bar/list.svg'),
              activeIcon: _ActiveIcon(
                child: SvgPictureWidget('assets/icons/nav_bar/list_full.svg'),
              ),
              label: 'Клиенты',
            ),

            BottomNavigationBarItem(
              icon: SvgPictureWidget('assets/icons/nav_bar/settings.svg'),
              activeIcon: _ActiveIcon(
                child: SvgPictureWidget('assets/icons/nav_bar/settings.svg'),
              ),
              label: AppStrings.bottomNavSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveIcon extends StatelessWidget {
  const _ActiveIcon({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AppColorTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.accent.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
