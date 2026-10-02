import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../home/presentation/widgets/quick_action_modal.dart';
import '../../../habits/presentation/screens/habits_screen.dart';
import '../../../squads/presentation/screens/squads_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../widgets/pinterest_floating_navbar.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const MainNavigationShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  late int _currentIndex;

  final List<Widget> _screens = const [
    HomeScreen(),
    HabitsScreen(),
    SquadsScreen(),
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

  void _onCenterAction() {
    QuickActionModal.show(
      context,
      onAddHabit: (title, category, duration) {
        ref
            .read(homeControllerProvider.notifier)
            .addHabit(title, category, duration);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              onCenterAction: _onCenterAction,
            ),
          ),
        ],
      ),
    );
  }
}
