import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/navigation/root_scaffold_key.dart';
import '../../../habits/presentation/screens/habits_screen.dart';
import '../../../squads/presentation/screens/squads_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../store/presentation/screens/store_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../widgets/pinterest_floating_navbar.dart';
import '../widgets/side_navigation_drawer.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const MainNavigationShell({
    super.key,
    this.initialIndex = 2, // Default: Home in the Center
  });

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  late int _currentIndex;

  // Centered Home architecture: [0: Habits, 1: Squads, 2: Home (Center), 3: Store, 4: Profile]
  final List<Widget> _screens = const [
    HabitsScreen(),
    SquadsScreen(),
    HomeScreen(),
    StoreScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: rootScaffoldKey,
      drawer: SideNavigationDrawer(
        onNavigateTab: (index) {
          Navigator.of(context).pop();
          _onTabSelected(index);
        },
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: PinterestFloatingNavbar(
              currentIndex: _currentIndex,
              onTap: _onTabSelected,
            ),
          ),
        ],
      ),
    );
  }
}
