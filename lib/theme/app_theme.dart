import 'package:flutter/material.dart';

const leaf = Color(0xff93ab70);
const forest = Color(0xff313b28);
const sky = Color(0xffd1eff9);
const label = TextStyle(
  fontFamily: 'Nunito',
  fontSize: 13,
  height: 1.3,
  letterSpacing: 1.65,
  color: Colors.white,
  fontWeight: FontWeight.bold,
  fontVariations: [FontVariation("wght", 800)],
);

final appTheme = ThemeData(
  fontFamily: 'Nunito',
  scaffoldBackgroundColor: leaf,
  colorScheme: ColorScheme.fromSeed(
    seedColor: forest,
    primary: forest,
    secondary: leaf,
    surface: sky,
  ),
);

const greetingStyle = TextStyle(
  fontFamily: 'Fraunces',
  fontSize: 22,
  height: 1.16,
  letterSpacing: -0.45,
  color: Colors.black,
  fontVariations: [
    FontVariation('wght', 560),
    FontVariation('SOFT', 60),
    FontVariation('opsz', 30),
  ],
);
const verseStyle = TextStyle(
  fontFamily: 'Fraunces',
  fontSize: 22,
  height: 1.29,
  letterSpacing: -0.25,
  color: Colors.black,
  fontVariations: [
    FontVariation('wght', 405),
    FontVariation('SOFT', 45),
    FontVariation('opsz', 28),
  ],
);
const softShadow = [
  BoxShadow(color: Color(0x22313b28), blurRadius: 12, offset: Offset(0, 4)),
];
