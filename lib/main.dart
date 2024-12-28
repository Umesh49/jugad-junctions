import 'package:flutter/material.dart';
import 'package:jugad_junction/theme/theme.dart';
import 'package:jugad_junction/util/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(MyApp());
  // Pass it to the app
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jugad Junction',
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.system,
      home: LoginPage(), // Replace with actual user ID when available
    );
  }
}
