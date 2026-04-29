import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../route_browse/views/home_map_screen.dart';
import '../route_browse/controllers/route_browse_controller.dart';
import '../trip/views/trips_screen.dart';
import '../trip/controllers/trips_controller.dart';
import '../profile/views/profile_screen.dart';
import '../profile/controllers/profile_controller.dart';
import '../../core/constants/app_colors.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomeMapScreen(),
    TripsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    Get.put(RouteBrowseController());
    Get.put(TripsController());
    Get.put(ProfileController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.map_outlined, color: AppColors.textSecondary),
                selectedIcon: Icon(Icons.map, color: AppColors.textPrimary),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined,
                    color: AppColors.textSecondary),
                selectedIcon:
                    Icon(Icons.receipt_long, color: AppColors.textPrimary),
                label: 'Activity'),
            NavigationDestination(
                icon: Icon(Icons.person_outline,
                    color: AppColors.textSecondary),
                selectedIcon: Icon(Icons.person, color: AppColors.textPrimary),
                label: 'Account'),
          ],
        ),
      ),
    );
  }
}
