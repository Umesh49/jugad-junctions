import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/util/register_page.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../bottom_nav_bar.dart';
import '../components/premium_card.dart';
import '../components/premium_textfield.dart';
import '../config.dart';
import '../models/User.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login(BuildContext context) async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar(
          context, "Please enter email and password", AppTheme.errorColor);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('${Config.apiUrl}/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': _emailController.text.trim(),
          'password': _passwordController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final user = User.fromJson(data['user']);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => BottomNavBar(userId: user.userId!),
          ),
          (Route<dynamic> route) => false,
        );
      } else {
        _showSnackBar(
            context, "Invalid email or password", AppTheme.errorColor);
      }
    } catch (e) {
      _showSnackBar(
          context, "An error occurred. Please try again.", AppTheme.errorColor);
    } finally {
      setState(() => _isLoading = false);
    }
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
                  _buildHeader(),
                  const SizedBox(height: AppTheme.largeSpacing),
                  _buildImage(),
                  const SizedBox(height: AppTheme.largeSpacing),
                  _buildLoginForm(context),
                  const SizedBox(height: AppTheme.largeSpacing),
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
          'Jugad Junction',
          style: AppTheme.textTheme.displaySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppTheme.smallSpacing),
        Text(
          'Need Solutions? Anytime, Anywhere – We got you!',
          style: AppTheme.textTheme.titleMedium?.copyWith(
            color: Colors.white.withAlpha(204),
          ),
        ),
      ],
    );
  }

  Widget _buildImage() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppTheme.largeSpacing),
        padding: const EdgeInsets.all(AppTheme.smallSpacing),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.largeBorderRadius),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.largeBorderRadius),
          child: Image.asset(
            'assets/images/login.png', // Replace with your image path
            height: 350,
            fit: BoxFit.cover, // Ensures the image fits well
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context) {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PremiumTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'Enter your email',
            prefixIcon: Icon(LucideIcons.mail, color: AppTheme.accentColor),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppTheme.mediumSpacing),
          PremiumTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Enter your password',
            obscureText: _obscurePassword,
            prefixIcon: Icon(LucideIcons.lock, color: AppTheme.accentColor),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? LucideIcons.eyeOff : LucideIcons.eye,
                color: AppTheme.accentColor,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          const SizedBox(height: AppTheme.largeSpacing),
          ElevatedButton(
            onPressed: _isLoading ? null : () => _login(context),
            child: _isLoading
                ? CircularProgressIndicator(color: Colors.white)
                : Text('LOGIN', style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: AppTheme.textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RegisterPage()),
          ),
          child: Text(
            'Register',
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
