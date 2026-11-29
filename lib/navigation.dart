import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/library/arcana_library_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'widgets/yummy_nav_bar.dart';
import 'screens/numerology/destiny_matrix_screen.dart';
import 'screens/numerology/numerology_hub_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final List<Widget> _screens = const [
    HomeScreen(),
    NumerologyHubScreen(),
    DestinyMatrixScreen(),
    ArcanaLibraryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _screens[_currentIndex],
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: YummyNavBar(
          selectedIndex: _currentIndex,
          onSelected: (i) => setState(() => _currentIndex = i),
          icons: const [
            Icons.home_outlined,
            Icons.calculate_outlined,
            Icons.auto_awesome_outlined,
            Icons.menu_book_outlined,
            Icons.settings_outlined,
          ],
          activeIcons: const [
            Icons.home_rounded,
            Icons.calculate_rounded,
            Icons.auto_awesome_rounded,
            Icons.menu_book_rounded,
            Icons.settings_rounded,
          ],
          labels: const ['Inicio', 'Números', 'Matriz', 'Arcanos', 'Ajustes'],
        ),
      ),
    );
  }
}
