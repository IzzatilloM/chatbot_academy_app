import 'package:flutter/material.dart';

import '../../core/widgets/custom_bottom_nav.dart';
import 'courses/courses_page.dart';
import 'home/home_page.dart';
import 'lab/lab_page.dart';
import 'learning/learning_page.dart';
import 'profile/profile_page.dart';

/// Root scaffold holding the five primary tabs and the floating bottom nav.
/// Tabs are kept alive with an [IndexedStack] so scroll/state is preserved
/// when switching. Home can request a tab switch (e.g. "See all courses").
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _navItems = [
    BottomNavItem(Icons.home_outlined, Icons.home_rounded, 'Bosh'),
    BottomNavItem(Icons.menu_book_outlined, Icons.menu_book_rounded, 'Kurslar'),
    BottomNavItem(Icons.science_outlined, Icons.science_rounded, 'AI Lab'),
    BottomNavItem(Icons.insights_outlined, Icons.insights_rounded, 'Progress'),
    BottomNavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
  ];

  void _goTo(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            HomePage(onNavigateToTab: _goTo),
            const CoursesPage(),
            const LabPage(),
            const LearningPage(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _index,
        items: _navItems,
        onTap: _goTo,
      ),
    );
  }
}
