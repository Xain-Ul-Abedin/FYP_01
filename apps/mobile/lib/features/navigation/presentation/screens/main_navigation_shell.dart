import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/navigation/root_scaffold_key.dart';
import '../../../../core/theme/colors.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../habits/presentation/screens/habits_screen.dart';
import '../../../squads/presentation/screens/squads_screen.dart';
import '../../../store/presentation/screens/store_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../widgets/pinterest_floating_navbar.dart';
import '../widgets/side_navigation_drawer.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const MainNavigationShell({
    super.key,
    this.initialIndex = 0, // First Tab: Home / Dashboard
  });

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  late int _currentIndex;
  DateTime? _lastBackPressedTime;

  // Modern Left-anchored Home architecture:
  // [0: Dashboard / Home, 1: Habits, 2: Squads, 3: Store, 4: Profile]
  final List<Widget> _screens = const [
    HomeScreen(),
    HabitsScreen(),
    SquadsScreen(),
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

  void _handlePopInvoked(bool didPop, dynamic result) {
    if (didPop) return;

    // 1. If drawer is open, close it
    if (rootScaffoldKey.currentState?.isDrawerOpen == true) {
      rootScaffoldKey.currentState?.closeDrawer();
      return;
    }

    // 2. If on secondary tab (Habits, Squads, Store, Profile), jump back to Home tab (0)
    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
      });
      return;
    }

    // 3. If on Home tab, require double-tap within 2.0s
    final now = DateTime.now();
    if (_lastBackPressedTime == null ||
        now.difference(_lastBackPressedTime!) > const Duration(seconds: 2)) {
      _lastBackPressedTime = now;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tap back once more to exit Syncra',
            style: GoogleFonts.lexend(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          backgroundColor: MatchaColors.obsidian,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.only(bottom: 90, left: 24, right: 24),
        ),
      );
      return;
    }

    // Double-tap confirmed within 2s -> exit app cleanly
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _handlePopInvoked,
      child: Scaffold(
        key: rootScaffoldKey,
        drawer: SideNavigationDrawer(
          onNavigateTab: (index) {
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
      ),
    );
  }
}
