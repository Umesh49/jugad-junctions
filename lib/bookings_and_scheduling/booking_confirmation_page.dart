import 'package:flutter/material.dart';
import 'package:jugad_junction/components/premium_card.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_button.dart';

class BookingConfirmationPage extends StatelessWidget {
  const BookingConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppTheme.primaryGradient,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.mediumSpacing),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    LucideIcons.checkCircle,
                    size: 100,
                    color: Colors.green,
                  ),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  Text(
                    'Booking Confirmed!',
                    style: AppTheme.textTheme.headlineMedium
                        ?.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.smallSpacing),
                  Text(
                    'Your service has been booked successfully.',
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.textColor.withValues(alpha: 0.7)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.largeSpacing),
                  PremiumCard(
                    child: Column(
                      children: [
                        _buildBookingDetailRow(LucideIcons.calendar,
                            'Date & Time', 'May 15, 2023 at 2:00 PM'),
                        _buildBookingDetailRow(
                            LucideIcons.user, 'Service Provider', 'John Doe'),
                        _buildBookingDetailRow(
                            LucideIcons.wrench, 'Service', 'Plumbing Repair'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.largeSpacing),
                  PremiumButton(
                    text: 'View Booking Details',
                    onPressed: () {
                      // TODO: Implement view booking details functionality
                    },
                  ),
                  const SizedBox(height: AppTheme.mediumSpacing),
                  PremiumButton(
                    text: 'Return to Home',
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/');
                    },
                    isOutlined: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingDetailRow(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
