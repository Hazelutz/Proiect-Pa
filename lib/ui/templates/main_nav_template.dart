import 'package:flutter/material.dart';
import '../../config/app_settings.dart';

class MainNavTemplate extends StatelessWidget {
  final bool isAdmin;
  final int currentIndex;
  final ValueChanged<int> onTabChanged;
  final List<Widget> pages;

  const MainNavTemplate({
    super.key,
    required this.isAdmin,
    required this.currentIndex,
    required this.onTabChanged,
    required this.pages,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppSettings.instance;
    final safeIndex = currentIndex >= pages.length ? 0 : currentIndex;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: onTabChanged,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: s.tr('Evenimente', 'Events'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline),
            selectedIcon: const Icon(Icons.add_circle),
            label: isAdmin
                ? s.tr('Adaugă', 'Add')
                : s.tr('Organizează', 'Organize'),
          ),
          if (isAdmin)
            NavigationDestination(
              icon: const Icon(Icons.checklist_outlined),
              selectedIcon: const Icon(Icons.checklist),
              label: s.tr('Administrare', 'Admin'),
            ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: s.tr('Cont', 'Account'),
          ),
        ],
      ),
    );
  }
}