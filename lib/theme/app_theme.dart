import 'package:flutter/material.dart';

const leaf = Color(0xff93ab70);
const forest = Color(0xff435036);
const sky = Color(0xffd1eff9);
const label = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 13,
  height: 1.3,
  letterSpacing: 1.65,
  color: Colors.white,
  fontWeight: FontWeight.bold,
  fontVariations: [FontVariation("wght", 800)],
);

final appTheme = ThemeData(
  fontFamily: 'DMSans',
  scaffoldBackgroundColor: leaf,
  colorScheme: ColorScheme.fromSeed(
    seedColor: forest,
    primary: forest,
    secondary: leaf,
    surface: sky,
  ),
);

const greetingStyle = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 18,
  height: 1.25,
  letterSpacing: -0.5,
  color: Color(0xff313b28),
  fontVariations: [FontVariation('wght', 720)],
);
const verseStyle = TextStyle(
  fontFamily: 'Fraunces',
  fontSize: 30,
  height: 1.22,
  letterSpacing: -0.25,
  color: Color(0xff313b28),
  fontVariations: [
    FontVariation('wght', 405),
    FontVariation('SOFT', 45),
    FontVariation('opsz', 28),
  ],
);
const softShadow = [
  BoxShadow(color: Color(0x20313b28), blurRadius: 24, offset: Offset(0, 8)),
];
