import 'package:flutter/material.dart';
import 'package:jugad_junction/bookings_and_scheduling/booking_payment_page.dart';
import 'package:jugad_junction/home_page.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'category/category_list.dart';
import 'user_section/profile_page.dart';

class BottomNavBar extends StatefulWidget {
  final int userId; // Add userId as a parameter to the constructor

  const BottomNavBar(
      {super.key, required this.userId}); // Pass userId to the constructor

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _currentIndex = 0;

  // Update _children list to pass userId to each page
  late final List<Widget> _children;

  @override
  void initState() {
    super.initState();
    _children = [
      HomePage(userId: widget.userId), // Pass userId to HomePage
      CategoryList(
        userId: widget.userId,
      ), // Pass userId to CategoryList
      BookingPaymentPage(
          userId: widget.userId), // Pass userId to OrderPaymentPage
      ProfilePage(userId: widget.userId), // Pass userId to ProfilePage
    ];
  }

  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _children[_currentIndex], // Shows the selected page
      ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: onTabTapped,
        currentIndex: _currentIndex,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textColorLight,
        backgroundColor: AppTheme.backgroundColor,
        type: BottomNavigationBarType.fixed,
        elevation: 10.0, // Adds shadow for visual depth
        items: [
          _buildNavItem(LucideIcons.home, 'Home', 0),
          _buildNavItem(LucideIcons.grid, 'Categories', 1),
          _buildNavItem(LucideIcons.clipboardList, 'Orders', 2),
          _buildNavItem(LucideIcons.user, 'Profile', 3),
        ],
      ),
    );
  }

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
