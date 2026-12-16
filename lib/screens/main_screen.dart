import 'package:flutter/material.dart';
import 'package:listku/providers/shopping_provider.dart';
import 'package:listku/screens/dashboard_screen.dart';
import 'package:listku/screens/history_screen.dart';
import 'package:listku/screens/shopping_lists_screen.dart';
import 'package:listku/screens/statistics_screen.dart';
import 'package:listku/widgets/custom_bottom_navigation.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<ShoppingProvider>().loadData();
    });
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardScreen(
        onOpenListsTab: () => _onTabSelected(1),
      ),
      const ShoppingListsScreen(),
      const StatisticsScreen(),
      const HistoryScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}
