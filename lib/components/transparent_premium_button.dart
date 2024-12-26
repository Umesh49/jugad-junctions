import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';

class TransparentPremiumButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isOutlined;
  final bool isLoading;

  const TransparentPremiumButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isOutlined = false,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final buttonStyle = isOutlined
        ? AppTheme.outlinedButtonTheme.style?.copyWith(
            side: WidgetStateProperty.all(
                BorderSide(color: AppTheme.primaryColor, width: 2)))
        : AppTheme.elevatedButtonTheme.style?.copyWith(
            backgroundColor: WidgetStateProperty.all(Colors.transparent));

    return AnimatedContainer(
      duration: AppTheme.shortAnimationDuration,
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppTheme.primaryColor, // Border color is primary color
          width: 2,
        ),
      ),
      child: isOutlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: buttonStyle,
              child: _buildButtonContent(),
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: buttonStyle,
              child: _buildButtonContent(),
            ),
    );
  }

  Widget _buildButtonContent() {
    return AnimatedSwitcher(
      duration: AppTheme.shortAnimationDuration,
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Text(
              text,
              style: TextStyle(
                color: AppTheme.primaryColor, // Text color matches the border
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }
}
