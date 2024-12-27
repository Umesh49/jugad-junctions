import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_button.dart';
import '../components/premium_card.dart';
import '../components/premium_textfield.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({Key? key}) : super(key: key);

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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.largeSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppTheme.largeSpacing),
                  _buildHeader(),
                  const SizedBox(height: AppTheme.largeSpacing * 2),
                  _buildRegistrationForm(context),
                  const SizedBox(height: AppTheme.largeSpacing * 2),
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Account',
          style: AppTheme.textTheme.displaySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppTheme.smallSpacing),
        Text(
          'Join the Jugaad Junction community',
          style: AppTheme.textTheme.titleMedium?.copyWith(
            color: Colors.white.withAlpha(204),
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationForm(BuildContext context) {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PremiumTextField(
            label: 'Full Name',
            hint: 'Enter your full name',
            prefixIcon: Icon(LucideIcons.user, color: AppTheme.accentColor),
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Email',
            hint: 'Enter your email',
            prefixIcon: Icon(LucideIcons.mail, color: AppTheme.accentColor),
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Phone Number',
            hint: 'Enter your phone number',
            prefixIcon: Icon(LucideIcons.phone, color: AppTheme.accentColor),
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Password',
            hint: 'Enter your password',
            obscureText: true,
            prefixIcon: Icon(LucideIcons.lock, color: AppTheme.accentColor),
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            label: 'Confirm Password',
            hint: 'Confirm your password',
            obscureText: true,
            prefixIcon: Icon(LucideIcons.lock, color: AppTheme.accentColor),
          ),
          const SizedBox(height: AppTheme.largeSpacing),
          PremiumButton(
            text: 'REGISTER',
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/home');
            },
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          _buildSocialButtons(context),
        ],
      ),
    );
  }

  Widget _buildSocialButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialButton(LucideIcons.facebook, Colors.blue, context),
        const SizedBox(width: AppTheme.mediumSpacing),
        _buildSocialButton(LucideIcons.twitter, Colors.lightBlue, context),
        const SizedBox(width: AppTheme.mediumSpacing),
        _buildSocialButton(LucideIcons.github, Colors.black, context),
      ],
    );
  }

  Widget _buildSocialButton(IconData icon, Color color, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withAlpha(26),
      ),
      child: IconButton(
        icon: Icon(icon, color: color),
        onPressed: () {
          // Navigate to the bottom navigation bar in future updates
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Social login coming soon")),
          );
        },
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account? ",
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Login',
            style: AppTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.secondaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
