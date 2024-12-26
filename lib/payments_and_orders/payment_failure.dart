// payment_confirmation_page.dart
import 'package:flutter/material.dart';

import '../bottom_nav_bar.dart';
import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../theme/theme.dart';

// payment_failure_page.dart
class PaymentFailurePage extends StatelessWidget {
  final int userId;
  final String errorMessage;
  final bool isCancelled;
  final String? paymentId;

  const PaymentFailurePage({
    Key? key,
    required this.userId,
    required this.errorMessage,
    this.isCancelled = false,
    this.paymentId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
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
                children: [
                  Icon(
                    isCancelled ? Icons.cancel_outlined : Icons.error_outline,
                    size: 100,
                    color: Colors.white,
                  ),
                  SizedBox(height: AppTheme.mediumSpacing),
                  Text(
                    isCancelled ? 'Payment Cancelled' : 'Payment Failed',
                    style: AppTheme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: AppTheme.smallSpacing),
                  Text(
                    errorMessage,
                    style: AppTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (paymentId != null) ...[
                    SizedBox(height: AppTheme.smallSpacing),
                    Text(
                      'Reference ID: $paymentId',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: AppTheme.largeSpacing),
                  PremiumCard(
                    useGlassmorphism: true,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.smallSpacing),
                      child: Text(
                        isCancelled
                            ? 'You have cancelled the payment. If you want to try again, please click the button below.'
                            : 'We apologize for the inconvenience. Please try again or contact support if the problem persists.',
                        style: AppTheme.textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(height: AppTheme.largeSpacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: PremiumButton(
                          text: 'Try Again',
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      SizedBox(width: AppTheme.mediumSpacing),
                      Expanded(
                        child: PremiumButton(
                          text: 'Go Home',
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    BottomNavBar(userId: userId),
                              ),
                              (route) => false,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
