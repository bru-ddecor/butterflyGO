import 'package:flutter/material.dart';

const _green = Color(0xFF2E7D33);
const _navy = Color(0xFF0D1A59);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _green,
    primary: _green,
    secondary: _navy,
    surface: Colors.white,
  ),
);
