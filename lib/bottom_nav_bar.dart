import 'package:flutter/material.dart';
import 'package:jugad_junction/home_page.dart';
import 'package:jugad_junction/payments_and_orders/user_payments.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'bookings_and_scheduling/booking_page.dart';
import 'category/category_list.dart';
import 'user_section/profile_page.dart';

class BottomNavBar extends StatefulWidget {
  final int userId; // User ID passed to constructor

  const BottomNavBar({super.key, required this.userId});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _currentIndex = 0;

  // List of pages for navigation
  late final List<Widget> _children;

  @override
  void initState() {
    super.initState();
    _children = [
      HomePage(userId: widget.userId), // Home page
      CategoryList(userId: widget.userId), // Categories page
      BookingsPage(userId: widget.userId), // Bookings/Payments page
      PaymentsPage(userId: widget.userId), // Bookings/Payments page
      ProfilePage(userId: widget.userId), // Profile page
    ];
  }

  // Handle tab selection
  void onTabTapped(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  // Show confirmation dialog when the user tries to exit
  Future<bool> _onWillPop() async {
    bool exitConfirmed = await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirm Exit'),
              content: const Text('Are you sure you want to exit?'),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Yes'),
                ),
              ],
            );
          },
        ) ??
        false;
    return exitConfirmed;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop, // Hook for handling back button
      child: Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _children[_currentIndex], // Display the current selected page
        ),
        bottomNavigationBar: BottomNavigationBar(
          onTap: onTabTapped, // Tab selection handler
          currentIndex: _currentIndex,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.textColorLight,
          backgroundColor: AppTheme.backgroundColor,
          type: BottomNavigationBarType.fixed,
          elevation: 10.0, // Add shadow to give depth
          items: [
            _buildNavItem(LucideIcons.home, 'Home', 0),
            _buildNavItem(LucideIcons.grid, 'Categories', 1),
            _buildNavItem(LucideIcons.clipboardList, 'Bookings', 2),
            _buildNavItem(LucideIcons.creditCard, 'Payments',
                3), // Updated icon for Payments
            _buildNavItem(LucideIcons.user, 'Profile', 4),
          ],
        ),
      ),
    );
  }

  // Utility method to create each BottomNavigationBarItem
  BottomNavigationBarItem _buildNavItem(
      IconData icon, String label, int index) {
    return BottomNavigationBarItem(
      icon: AnimatedScale(
        duration: const Duration(milliseconds: 300),
        scale: _currentIndex == index ? 1.2 : 1.0,
        child: Icon(
          icon,
          size: 28.0, // Icon size
        ),
      ),
      label: label,
    );
  }
}
