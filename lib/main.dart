import 'package:flutter/material.dart';

import 'screens/placeholder_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const ButterflyGoApp());

class ButterflyGoApp extends StatelessWidget {
  const ButterflyGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Butterfly GO!',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const PlaceholderScreen(),
    );
  }
}
