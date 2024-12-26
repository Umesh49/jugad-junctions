import 'package:flutter/material.dart';

import '../theme/theme.dart';

class DividerRow extends StatelessWidget {
  const DividerRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: Colors.white)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppTheme.smallSpacing),
          child: Text('OR', style: TextStyle(color: Colors.white)),
        ),
        Expanded(child: Divider(color: Colors.white)),
      ],
    );
  }
}
