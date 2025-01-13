import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/util/login_page.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../components/premium_card.dart';
import '../components/premium_textfield.dart';
import '../config.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;

  Future<void> _register(BuildContext context) async {
    if (!validateForm(context)) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _fullNameController.text.trim(),
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        }),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 201) {
        _showSnackBar(context, "Registration successful! Please log in.",
            AppTheme.successColor);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      } else {
        final errorMsg = responseBody['error'] ?? "Unknown error";
        _showSnackBar(
            context, "Registration failed: $errorMsg", AppTheme.errorColor);
      }
    } catch (e) {
      _showSnackBar(context, "Error: $e", AppTheme.errorColor);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  bool validateForm(BuildContext context) {
    if (_fullNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackBar(context, "Please fill all the fields", AppTheme.errorColor);
      return false;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar(context, "Passwords do not match", AppTheme.errorColor);
      return false;
    }
    return true;
  }

  void _showSnackBar(
      BuildContext context, String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryColor.withAlpha(230),
              AppTheme.primaryColor.withAlpha(180),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.largeSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderWithPhoto(),
                  const SizedBox(height: AppTheme.mediumBorderRadius),
                  _buildRegistrationForm(context),
                  const SizedBox(height: AppTheme.mediumBorderRadius),
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderWithPhoto() {
    return Column(
      children: [
        Text(
          'Create Account',
          style: AppTheme.textTheme.displaySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppTheme.smallSpacing),
        Text(
          'Join the Jugaad Junction community',
          style: AppTheme.textTheme.titleMedium?.copyWith(
            color: Colors.white.withAlpha(204),
          ),
          textAlign: TextAlign.center,
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(150),
          child: Image.asset(
            'assets/images/register.png',
            height: 300,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationForm(BuildContext context) {
    return PremiumCard(
      useGlassmorphism: true,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.largeSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PremiumTextField(
              controller: _fullNameController,
              label: 'Full Name',
              hint: 'Enter your full name',
              prefixIcon: Icon(LucideIcons.user, color: AppTheme.accentColor),
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            PremiumTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'Enter your email',
              prefixIcon: Icon(LucideIcons.mail, color: AppTheme.accentColor),
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            PremiumTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Enter your password',
              obscureText: true,
              prefixIcon: Icon(LucideIcons.lock, color: AppTheme.accentColor),
            ),
            const SizedBox(height: AppTheme.mediumSpacing),
            PremiumTextField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              hint: 'Confirm your password',
              obscureText: true,
              prefixIcon: Icon(LucideIcons.lock, color: AppTheme.accentColor),
            ),
            SizedBox(height: AppTheme.mediumSpacing),
            ElevatedButton(
              onPressed: _isLoading ? null : () => _register(context),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("REGISTER"),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: AppTheme.accentColor,
                padding: const EdgeInsets.symmetric(
                    vertical: AppTheme.mediumSpacing),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppTheme.largeBorderRadius),
                ),
              ),
            ),
          ],
        ),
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
