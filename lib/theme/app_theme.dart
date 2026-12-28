import 'package:flutter/material.dart';

const leaf = Color(0xff93ab70);
const forest = Color(0xff313b28);
const sky = Color(0xffd1eff9);
const label = TextStyle(
  fontFamily: 'Inter',
  fontSize: 14,
  height: 17 / 14,
  letterSpacing: 0,
  color: Colors.white,
  fontWeight: FontWeight.bold,
  fontVariations: [FontVariation("wght", 700)],
);

final appTheme = ThemeData(
  fontFamily: 'Inter',
  scaffoldBackgroundColor: leaf,
  colorScheme: ColorScheme.fromSeed(
    seedColor: forest,
    primary: forest,
    secondary: leaf,
    surface: sky,
  ),
);
