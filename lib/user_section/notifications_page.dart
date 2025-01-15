import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/theme.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> notifications = [
    {
      'category': 'Booking Update',
      'message':
          'Your service with Ram Electricals is confirmed for 4:00 PM today.',
      'time': '2 hours ago',
      'icon': LucideIcons.bell
    },
    {
      'category': 'Promotion',
      'message': 'Get 20% off on your next plumbing service!',
      'time': '1 day ago',
      'icon': LucideIcons.gift
    },
    {
      'category': 'System Alert',
      'message':
          'New app update available. Please update to access new features.',
      'time': '2 days ago',
      'icon': LucideIcons.alertCircle
    },
    {
      'category': 'Booking Update',
      'message': 'Your plumbing service is scheduled for 11:00 AM tomorrow.',
      'time': '3 hours ago',
      'icon': LucideIcons.bell
    },
  ];

  void _clearAllNotifications() {
    setState(() {
      notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundColor.withAlpha(25),
              AppTheme.surfaceColor.withAlpha(13),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(
                  'Notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth > 600 ? 28 : 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: _clearAllNotifications,
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth > 600 ? 18 : 16,
                      ),
                    ),
                  ),
                ],
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _buildNotificationItem(index, screenWidth);
                  },
                  childCount: notifications.length,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem(int index, double screenWidth) {
    final notification = notifications[index];
    final screenHeight = MediaQuery.of(context).size.height;
    final containerHeight = screenHeight * 0.15;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: screenWidth > 600 ? 40 : 20, vertical: 10),
      child: GlassmorphicContainer(
        width: double.infinity,
        borderRadius: 15,
        blur: 20,
        alignment: Alignment.center,
        border: 2,
        linearGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withAlpha(38),
            Colors.white.withAlpha(13),
          ],
        ),
        borderGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withAlpha(153),
            Colors.white.withAlpha(153),
          ],
        ),
        height: containerHeight,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth > 600 ? 16 : 12),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: Icon(notification['icon'],
                    color: Colors.white, size: screenWidth > 600 ? 28 : 24),
              ),
              SizedBox(width: screenWidth > 600 ? 20 : 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification['category'],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth > 600 ? 16 : 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: screenWidth > 600 ? 10 : 8),
                    Text(
                      notification['message'],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth > 600 ? 18 : 16,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                    SizedBox(height: screenWidth > 600 ? 10 : 8),
                    Text(
                      notification['time'],
                      style: TextStyle(
                        color: Colors.white.withAlpha(153),
                        fontSize: screenWidth > 600 ? 14 : 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
