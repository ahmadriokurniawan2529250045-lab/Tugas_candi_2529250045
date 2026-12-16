import 'package:material_ui/material_ui.dart';
import 'favorite_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  int _previousIndex = 0;

  static const _navItems = [
    (icon: Icons.home, label: 'Home'),
    (icon: Icons.search, label: 'Search'),
    (icon: Icons.favorite, label: 'Favorite'),
    (icon: Icons.person, label: 'Profile'),
  ];

  Widget _buildScreen(int index) {
    return switch (index) {
      0 => const HomeScreen(key: ValueKey('tab_home')),
      1 => const SearchScreen(key: ValueKey('tab_search')),
      2 => const FavoriteScreen(key: ValueKey('tab_favorite')),
      _ => const ProfileScreen(key: ValueKey('tab_profile')),
    };
  }

  @override
  Widget build(BuildContext context) {
    final slideDirection = _currentIndex >= _previousIndex ? 0.05 : -0.05;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey('tab_${_navItems[_currentIndex].label.toLowerCase()}');
          final beginOffset = Offset(isIncoming ? slideDirection : -slideDirection, 0);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: _buildScreen(_currentIndex),
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: Colors.deepPurple[50],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index == _currentIndex) return;
            setState(() {
              _previousIndex = _currentIndex;
              _currentIndex = index;
            });
          },
          items: List.generate(_navItems.length, (index) {
            final item = _navItems[index];
            final isSelected = _currentIndex == index;
            return BottomNavigationBarItem(
              icon: AnimatedScale(
                scale: isSelected ? 1.18 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Icon(
                  item.icon,
                  color: isSelected
                      ? Colors.deepPurple
                      : Colors.deepPurple.withValues(alpha: 0.55),
                ),
              ),
              label: item.label,
            );
          }),
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.deepPurple[200],
          showUnselectedLabels: true,
        ),
      ),
    );
  }
}
