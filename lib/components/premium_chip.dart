import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';

class PremiumChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const PremiumChip({
    Key? key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: AppTheme.chipTheme.backgroundColor,
      selectedColor: AppTheme.chipTheme.selectedColor,
      labelStyle: isSelected
          ? AppTheme.chipTheme.secondaryLabelStyle
          : AppTheme.chipTheme.labelStyle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 2,
      pressElevation: 4,
    );
  }
}
