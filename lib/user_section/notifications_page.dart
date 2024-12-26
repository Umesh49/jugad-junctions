import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/theme.dart'; // Assuming you already have your theme defined

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor, // Keep background color as blue
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundColor.withValues(alpha: 0.1),
              AppTheme.surfaceColor.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                foregroundColor:
                    Colors.white, // Change app bar icon/text color to white
                snap: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text(
                  'Notifications',
                  style: TextStyle(
                    color: Colors.white, // White text in AppBar
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Clear All',
                      style: TextStyle(
                        color: Colors.white, // White color for the button text
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _buildNotificationItem(index);
                  },
                  childCount: 4, // Number of sample notifications
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Build individual notification item with sample data
  Widget _buildNotificationItem(int index) {
    // Sample data based on index
    String category;
    String message;
    String time;
    IconData icon;

    switch (index) {
      case 0:
        category = 'Booking Update';
        message =
            'Your service with Ram Electricals is confirmed for 4:00 PM today.';
        time = '2 hours ago';
        icon = LucideIcons.bell;
        break;
      case 1:
        category = 'Promotion';
        message = 'Get 20% off on your next plumbing service!';
        time = '1 day ago';
        icon = LucideIcons.gift;
        break;
      case 2:
        category = 'System Alert';
        message =
            'New app update available. Please update to access new features.';
        time = '2 days ago';
        icon = LucideIcons.alertCircle;
        break;
      case 3:
        category = 'Booking Update';
        message = 'Your plumbing service is scheduled for 11:00 AM tomorrow.';
        time = '3 hours ago';
        icon = LucideIcons.bell;
        break;
      default:
        category = 'Unknown';
        message = 'No information available.';
        time = 'N/A';
        icon = LucideIcons.info;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 135,
        borderRadius: 15,
        blur: 20,
        alignment: Alignment.center,
        border: 2,
        linearGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.1),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        borderGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.5),
            Colors.white.withValues(alpha: 0.5),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Container
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white
                      .withValues(alpha: 0.1), // White background for icon
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white), // White icon
              ),
              const SizedBox(width: 15),
              // Notification Texts Container
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category,
                      style: const TextStyle(
                        color: Colors.white, // White text for category
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Flexible(
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: Colors.white, // White text for message
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      time,
                      style: TextStyle(
                        color: Colors.white
                            .withOpacity(0.6), // Light white for time
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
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
