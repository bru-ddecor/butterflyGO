import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// O quadro de 402 × 874 do Figma reserva 27 pontos para a barra do sistema.
class Frame extends StatelessWidget {
  const Frame({super.key, required this.builder, this.photo = false});
  final Widget Function(double height) builder;
  final bool photo;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/floresta-splash.png', fit: BoxFit.cover),
        if (!photo)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  sky,
                  Color(0xefd1eff9),
                  Color(0xf193ab70),
                  Color(0xde93ab70),
                ],
                stops: [0, .10, .58, 1],
              ),
            ),
          ),
        SafeArea(
          top: !photo,
          child: LayoutBuilder(
            builder: (context, size) {
              final width = size.maxWidth.clamp(
                0.0,
                size.maxHeight * 402 / 710,
              );
              if (width == 0) return const SizedBox.shrink();
              final height = size.maxHeight * 402 / width;
              return Center(
                child: SizedBox(
                  width: width,
                  height: size.maxHeight,
                  child: FittedBox(
                    child: SizedBox(
                      width: 402,
                      height: height,
                      child: builder(height),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
